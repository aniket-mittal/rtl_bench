# Implement `cv32e40p_prefetch_controller` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_prefetch_controller`, removed. `cv32e40p_prefetch_controller.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_prefetch_controller` is used.

It is instantiated in `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

Graded at parameter values: `PULP_OBI = 0`, `COREV_PULP = 1`, `DEPTH = 2`, `FIFO_ADDR_DEPTH = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_prefetch_controller` is the control logic of the instruction prefetch buffer. It:

- issues word fetch requests (address plus valid/ready) to the bus interface adapter;
- tracks how many accepted requests are still awaiting a response;
- redirects fetching on taken branches and hardware-loop (HWLP) jumps;
- discards stale responses after a redirect;
- controls an external fetch FIFO (push, pop, flush) and the valid signal to the fetch stage.

It holds no instruction data.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `PULP_OBI` | 0: a new request may be issued regardless of outstanding ones, space permitting. 1: legacy mode, where with outstanding requests a new one is issued only in a cycle with a response. | 0 |
| `COREV_PULP` | Nonzero enables the HWLP flush logic. | 1 |
| `DEPTH` | Fetch FIFO depth. It limits FIFO occupancy plus outstanding requests. | 2 |
| `FIFO_ADDR_DEPTH` | Counters and `fifo_cnt_i` are `FIFO_ADDR_DEPTH+1` bits wide (2 bits when graded). | 1 |

## Ports

**Clock and reset**
- `clk`: rising-edge clock.
- `rst_n`: asynchronous, active-low reset.

**Fetch stage and redirects**
- `req_i`: the fetch stage wants instructions.
- `branch_i`: taken branch, jump or exception redirect.
- `branch_addr_i`: branch target, meaningful with `branch_i`.
- `busy_o`: requests are outstanding or one is being offered.
- `hwlp_jump_i`: hardware-loop jump.
- `hwlp_target_i`: hardware-loop target.
- `fetch_ready_i`: the consumer accepts an instruction.
- `fetch_valid_o`: an instruction is available.

**Transaction request and response**
- `trans_valid_o`: request valid.
- `trans_ready_i`: request accepted when both valid and ready are 1.
- `trans_addr_o`: request address. It need not stay stable while waiting.
- `resp_valid_i`: a response arrives this cycle. It is always consumed.

**Fetch FIFO**
- `fifo_push_o`: write the response into the FIFO.
- `fifo_pop_o`: remove the FIFO head.
- `fifo_flush_o`: flush the whole FIFO.
- `fifo_flush_but_first_o`: flush all entries except the head.
- `fifo_cnt_i`: number of FIFO entries.
- `fifo_empty_i`: FIFO is empty. It is independent of `fifo_cnt_i`; under random stimulus the two may be inconsistent, so use each exactly where stated.

## Behaviour

### State

All registers use `clk` and are asynchronously reset (`rst_n` = 0) to zero.

| Register | Width | Meaning |
|---|---|---|
| FSM state | 1 | IDLE (reset state) or BRANCH_WAIT |
| `cnt_q` | `FIFO_ADDR_DEPTH+1` | outstanding transactions |
| `flush_cnt_q` | `FIFO_ADDR_DEPTH+1` | responses still to be discarded |
| `trans_addr_q` | 32 | last captured request address |
| `hwlp_flush_after_resp` | 1 | a delayed HWLP flush is pending |
| `hwlp_flush_cnt_delayed_q` | `FIFO_ADDR_DEPTH+1` | flush count saved for the delayed flush |

Below, "accept" means `trans_valid_o && trans_ready_i`.

### Request valid and busy (combinational)

- **Masked FIFO count:** zero if `branch_i || hwlp_jump_i`, otherwise `fifo_cnt_i`. This applies regardless of `COREV_PULP`.
- **Space condition:** (masked count + `cnt_q`) < `DEPTH`. Both operands are unsigned, and the sum must **not** be truncated to the counter width. It is evaluated at full integer width, so for example 3 + 3 = 6 is not less than 2.
- **`trans_valid_o`, `PULP_OBI` = 0:** `req_i` AND space.
- **`trans_valid_o`, `PULP_OBI` ≠ 0:** if `cnt_q` = 0, `req_i` AND space. Otherwise `req_i` AND space AND `resp_valid_i`.
- **`busy_o`:** (`cnt_q` ≠ 0) OR `trans_valid_o`.

### Request address and FSM

Definitions:
- *Aligned branch address* = `branch_addr_i[31:2]` followed by two zero bits.
- *Incremented address* = (`trans_addr_q` with bits [1:0] cleared) + 4, modulo 2^32.

| State | `trans_addr_o` (combinational), in priority order | Next state |
|---|---|---|
| IDLE | `branch_i`: aligned branch address. Else `hwlp_jump_i`: `hwlp_target_i`, all 32 bits unmodified. Else: incremented address. | BRANCH_WAIT if (`branch_i` or `hwlp_jump_i`) and not accept. Otherwise IDLE. |
| BRANCH_WAIT | `branch_i`: aligned branch address. Else: `trans_addr_q`, all 32 bits unmodified. `hwlp_jump_i` does not select `hwlp_target_i` here. | IDLE if accept (even if `branch_i` is also high). Otherwise stay. |

`trans_addr_q` loads the current `trans_addr_o` at the clock edge when `branch_i || hwlp_jump_i || accept`. Otherwise it holds. `trans_addr_o` is driven in every cycle, whether or not `trans_valid_o` is high.

### Outstanding counter `cnt_q`

- Accept without `resp_valid_i`: +1.
- `resp_valid_i` without accept: −1.
- Both or neither: hold.

It wraps modulo 2^(width), with no saturation. For example, a response at 0 gives 3.

### Fetch and FIFO outputs (combinational)

Let *nonempty* = NOT `fifo_empty_i`, and *discard* = `branch_i` OR (`flush_cnt_q` ≠ 0).

| Output | Function |
|---|---|
| `fetch_valid_o` | (nonempty OR `resp_valid_i`) AND NOT discard |
| `fifo_push_o` | `resp_valid_i` AND (nonempty OR NOT `fetch_ready_i`) AND NOT discard |
| `fifo_pop_o` | nonempty AND `fetch_ready_i` (not gated by discard) |
| `fifo_flush_o` (`COREV_PULP` ≠ 0) | `branch_i` OR (`hwlp_jump_i` AND nonempty AND `fetch_ready_i`) |
| `fifo_flush_but_first_o` (`COREV_PULP` ≠ 0) | `hwlp_jump_i` AND nonempty AND NOT `fetch_ready_i` (not gated by `branch_i`) |

`hwlp_jump_i` does not gate `fetch_valid_o` or `fifo_push_o`.

With `COREV_PULP` = 0: `fifo_flush_o` = `branch_i`, and `fifo_flush_but_first_o` = 0.

### HWLP flush terms (`COREV_PULP` ≠ 0)

- **Immediate flush:** `hwlp_jump_i` AND (nonempty OR `resp_valid_i`). The loop-end word is already available or arriving.
- **Wait flush:** `hwlp_jump_i` AND `fifo_empty_i` AND NOT `resp_valid_i`. The loop-end word is still in flight.
- **Delayed flush:** `hwlp_flush_after_resp` AND `resp_valid_i`.

All three are always 0 when `COREV_PULP` = 0, and the two delayed-flush registers are then constant 0.

`hwlp_flush_after_resp` and `hwlp_flush_cnt_delayed_q` update with this priority:

1. `branch_i`: both clear to 0.
2. Else wait flush: flag set to 1; saved count = `cnt_q` − 1, modulo the width (`cnt_q` = 0 saves all ones). The current `cnt_q` is used, ignoring any accept this cycle. This also overwrites an already pending delayed flush.
3. Else delayed flush: both clear to 0.
4. Else hold.

### Flush counter `flush_cnt_q`

Next value, in priority order:

1. `branch_i` OR immediate flush: if `resp_valid_i` and `cnt_q` > 0, then `cnt_q` − 1; otherwise `cnt_q`. A request accepted in this same cycle is not counted.
2. Else delayed flush: `hwlp_flush_cnt_delayed_q`, loaded as is, with no further decrement for the current response.
3. Else if `resp_valid_i` and `flush_cnt_q` > 0: `flush_cnt_q` − 1.
4. Else hold.

## Timing

- `trans_valid_o`, `trans_addr_o`, `busy_o` and all fetch/FIFO outputs are combinational (zero latency) from inputs and current state. No output is directly a register.
- A redirect can be requested in the same cycle it arrives. If it is not accepted, `trans_addr_o` replays the captured target from the next cycle until accepted. The cycle after acceptance resumes from target (word-aligned) + 4.
- After a branch, discarding starts in the branch cycle itself (through `branch_i`) and continues while `flush_cnt_q` ≠ 0.
- In a delayed-flush cycle, `fetch_valid_o` and `fifo_push_o` for that response still follow the current `flush_cnt_q`. The newly loaded count takes effect the next cycle.

## Corner cases

- Inputs may violate the protocol (responses with nothing outstanding, `branch_i` and `hwlp_jump_i` together, counts above `DEPTH`). No assertions or protection are added; the rules above apply literally.
- With `branch_i` and `hwlp_jump_i` together, the branch wins for the address and clears the delayed-flush registers. `fifo_flush_but_first_o` may be 1 at the same time as `fifo_flush_o`.
- A redirect with `req_i` = 0 gives no accept, so the FSM goes to (or stays in) BRANCH_WAIT and the target is captured.
- An immediate HWLP flush coinciding with a pending delayed flush and a response: the flush counter takes rule 1, and the pending flag and saved count clear.
- While reset is asserted, the registers are zero but the combinational outputs still follow the inputs.

## Submodules

None. The module is self-contained.

## Where it is used

It is instantiated once, as `prefetch_controller_i`, in `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`):

- `DEPTH` is set from the buffer's `FIFO_DEPTH`; `PULP_OBI` and `COREV_PULP` are passed through; `FIFO_ADDR_DEPTH` is not overridden.
- `clk`, `rst_n`, `req_i`, `branch_i`, `branch_addr_i`, `hwlp_jump_i`, `hwlp_target_i`, `fetch_ready_i`, `fetch_valid_o` and `busy_o` connect to the buffer's like-named ports.
- `trans_valid_o`, `trans_ready_i`, `trans_addr_o` and `resp_valid_i` connect to a `cv32e40p_obi_interface` (`TRANS_STABLE` = 0), which receives the address with bits [1:0] forced to zero.
- The `fifo_*` signals connect to a non-fall-through `cv32e40p_fifo` of 32-bit words: push, pop, flush and flush-but-first as inputs to it, count and empty back from it. Its write data is the response read data.
- The buffer's fetch read data is the response data when the FIFO is empty, and the FIFO output otherwise.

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
