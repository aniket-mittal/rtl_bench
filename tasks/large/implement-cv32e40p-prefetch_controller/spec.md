# Implement `cv32e40p_prefetch_controller` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_prefetch_controller`, removed. `cv32e40p_prefetch_controller.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_prefetch_controller` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

Graded at parameter values: `PULP_OBI = 0`, `COREV_PULP = 1`, `DEPTH = 2`, `FIFO_ADDR_DEPTH = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_prefetch_controller` controls instruction prefetching. It issues word-fetch address requests, tracks responses still outstanding, steers each response either into an external prefetch FIFO or directly to the fetch stage, handles redirects (branches and hardware-loop jumps), and discards stale responses.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `PULP_OBI` | 0 | 0: new requests may be issued while earlier ones are outstanding, and `trans_valid_o` does not depend on `resp_valid_i`. (Nonzero is legacy behaviour: with requests outstanding, a new one also needs `resp_valid_i`.) |
| `COREV_PULP` | 1 | Enables hardware-loop jump handling (`hwlp_jump_i`). |
| `DEPTH` | 2 | Prefetch FIFO depth; limits FIFO occupancy plus outstanding requests. |
| `FIFO_ADDR_DEPTH` | 1 | `fifo_cnt_i` and all request/response counts are `FIFO_ADDR_DEPTH`+1 = 2 bits wide. |

## Ports

- **Clock/reset:** `clk` (rising edge); `rst_n` (asynchronous, active low).
- **Fetch control:** `req_i` (fetch stage wants instructions); `branch_i` with `branch_addr_i` (taken branch/exception redirect); `hwlp_jump_i` with `hwlp_target_i` (hardware-loop redirect); `busy_o`.
- **Request channel:** `trans_valid_o`, `trans_ready_i`, `trans_addr_o`. A request is **accepted** in a cycle where `trans_valid_o` and `trans_ready_i` are both 1.
- **Response channel:** `resp_valid_i`. Each cycle with it high is one response. There is no back-pressure.
- **Fetch handshake:** `fetch_valid_o`, `fetch_ready_i`.
- **FIFO:** `fifo_push_o`, `fifo_pop_o`, `fifo_flush_o`, `fifo_flush_but_first_o`; status inputs `fifo_cnt_i`, `fifo_empty_i`. These two are independent inputs and need not be consistent with each other.

## Behaviour and timing contract

All outputs are combinational in the current inputs and the port history since reset. History takes effect from the cycle after the rising edge at which the event was sampled.

### Outstanding count

The **outstanding count** in a cycle is (number of earlier accepted requests − number of earlier cycles with `resp_valid_i`) since reset, **modulo 4**. A cycle with both leaves it unchanged. It does not saturate: a response with count 0 makes it 3, and an acceptance at 3 makes it 0. Redirects do not clear it.

### Requests and busy

- `trans_valid_o` = `req_i` AND (occupancy + outstanding count < `DEPTH`). The sum is not truncated. Occupancy is 0 if `branch_i` or `hwlp_jump_i` is 1, otherwise `fifo_cnt_i`.
- `trans_valid_o` need not stay high until accepted.
- `busy_o` = (outstanding count ≠ 0) OR `trans_valid_o`.

### Request address

`trans_addr_o` is meaningful as shown even when `trans_valid_o` is 0.

Define the **last committed address** as the value `trans_addr_o` had in the most recent earlier cycle in which `branch_i`, `hwlp_jump_i`, or an acceptance occurred (0 if none since reset).

A **redirect is waiting** if some earlier cycle had `branch_i` or `hwlp_jump_i`, and no request was accepted in that cycle or in any later cycle before the current one.

| Redirect waiting | `branch_i` | `hwlp_jump_i` | `trans_addr_o` |
|---|---|---|---|
| any | 1 | any | {`branch_addr_i`[31:2], 2'b00} |
| no | 0 | 1 | `hwlp_target_i`, all 32 bits unmodified |
| no | 0 | 0 | (last committed address with bits [1:0] cleared) + 4, modulo 2^32 |
| yes | 0 | any | last committed address, unmodified |

So while a redirect is waiting, a new `hwlp_jump_i` does not change the address, but a new `branch_i` does.

### Response discarding

Some responses are **discarded**. "Discarding active" in a cycle means an earlier event still requires responses to be dropped.

- `fetch_valid_o` = (NOT `fifo_empty_i` OR `resp_valid_i`) AND NOT `branch_i` AND NOT discarding active.
- `fifo_push_o` = `resp_valid_i` AND (NOT `fifo_empty_i` OR NOT `fetch_ready_i`) AND NOT `branch_i` AND NOT discarding active.

Note that discarding also forces `fetch_valid_o` low when the FIFO is non-empty.

The discard obligation is a number of future response cycles (0 to 3). Discarding is active while it is nonzero. At each rising edge, the first matching rule applies:

1. **Immediate redirect:** `branch_i`, or `hwlp_jump_i` with (NOT `fifo_empty_i` OR `resp_valid_i`). The obligation is *replaced* by this cycle's outstanding count, minus 1 if `resp_valid_i` is 1 and that count is nonzero. A request accepted in this same cycle is not included.
2. **Completion of a deferred hardware-loop redirect** (below): the obligation is replaced by the deferred amount.
3. `resp_valid_i` with a nonzero obligation: it decreases by 1.
4. Otherwise it is unchanged.

**Deferred hardware-loop redirect:** a cycle with `hwlp_jump_i`=1, `branch_i`=0, `fifo_empty_i`=1 and `resp_valid_i`=0 records a deferred amount equal to (that cycle's outstanding count − 1) modulo 4. It completes at the first later cycle with `resp_valid_i`=1. That response is not itself discarded unless an earlier obligation is active or `branch_i` is 1. The deferred amount applies to responses after it.

- A later qualifying cycle before completion overwrites the amount.
- Any `branch_i` cycle cancels it.
- If the completing cycle also has `hwlp_jump_i` or `branch_i`, rule 1 sets the obligation and the deferred redirect is gone.

### FIFO control (independent of history)

- `fifo_pop_o` = NOT `fifo_empty_i` AND `fetch_ready_i`. It is not gated by branches or discarding.
- `fifo_flush_o` = `branch_i` OR (`hwlp_jump_i` AND NOT `fifo_empty_i` AND `fetch_ready_i`).
- `fifo_flush_but_first_o` = `hwlp_jump_i` AND NOT `fifo_empty_i` AND NOT `fetch_ready_i`. It is not gated by `branch_i`, so both flush outputs can be 1 together.

### Reset

Asserting `rst_n`=0 immediately clears all history: outstanding count 0, last committed address 0, no waiting redirect, no discard obligation, no deferred redirect. Outputs are not forced; they follow the formulas using this cleared history. For example, with no redirect inputs, `trans_addr_o` = 4 and `busy_o` = `trans_valid_o`.

## Port encodings

There are no opcode or command fields. All controls are single-bit and active high. `fifo_cnt_i` is an unsigned 0–3; values above `DEPTH` simply block requests unless a redirect masks occupancy. Address priority is `branch_i` over a waiting redirect's held address, which in turn overrides `hwlp_jump_i`.

## Corner cases

- Responses with no outstanding request wrap the count as described. A redirect in a cycle with count 0 and `resp_valid_i`=1 gives obligation 0.
- A deferred redirect recorded with count 0 yields amount 3.
- A redirect with `req_i`=0 still updates the last committed address and becomes waiting.
- A redirect accepted in its own cycle does not become waiting.
- Simultaneous `branch_i` and `hwlp_jump_i`: the branch sets the address and discard behaviour. The flush outputs still follow their formulas.

## Where it is used

It is instantiated in `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

- `req_i`, `branch_i`, `branch_addr_i`, `hwlp_jump_i`, `hwlp_target_i` and `fetch_ready_i` come from that module's ports.
- `trans_ready_i` and `resp_valid_i` come from a `cv32e40p_obi_interface`, which receives the request address with bits [1:0] forced to zero.
- `fifo_cnt_i` and `fifo_empty_i` come from a non-fall-through `cv32e40p_fifo` of 32-bit response data, which the four FIFO outputs control.

---

## Files

Edit: `cv32e40p_prefetch_controller.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_prefetch_controller`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `req_i` | in | 1 |  |
| `branch_i` | in | 1 |  |
| `branch_addr_i` | in | 32 |  |
| `hwlp_jump_i` | in | 1 |  |
| `hwlp_target_i` | in | 32 |  |
| `trans_ready_i` | in | 1 |  |
| `resp_valid_i` | in | 1 |  |
| `fetch_ready_i` | in | 1 |  |
| `fifo_cnt_i` | in | 2 |  |
| `fifo_empty_i` | in | 1 |  |
| `busy_o` | out | 1 | |
| `trans_valid_o` | out | 1 | |
| `trans_addr_o` | out | 32 | |
| `fetch_valid_o` | out | 1 | |
| `fifo_push_o` | out | 1 | |
| `fifo_pop_o` | out | 1 | |
| `fifo_flush_o` | out | 1 | |
| `fifo_flush_but_first_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_prefetch_controller.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
