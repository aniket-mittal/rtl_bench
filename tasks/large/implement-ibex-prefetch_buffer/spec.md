# Implement `ibex_prefetch_buffer` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_prefetch_buffer`, removed. `ibex_prefetch_buffer.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_prefetch_buffer` is used and which submodules you can instantiate (`ibex_fetch_fifo`).

It is instantiated in `design/ibex_if_stage.v` (module `ibex_if_stage`).

Graded at parameter values: `ResetAll = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_prefetch_buffer` is the instruction prefetcher of the Ibex IF stage when no instruction cache is used. It:

- issues word-aligned instruction fetch requests on a request/grant/rvalid memory interface, with at most 2 granted requests awaiting responses;
- holds an ungranted request and its address stable until it is granted;
- redirects on branches and discards responses belonging to pre-branch requests;
- buffers returned words in an `ibex_fetch_fifo` submodule, which presents instructions to the pipeline with a valid/ready handshake.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `ResetAll` | If 1, the two address registers are also asynchronously reset to 0. If 0, they have no reset. It is also passed to the FIFO. | 1'b0 |

The number of outstanding requests, called NUM_REQS here, is a local constant equal to 2. It is not a module parameter.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk_i` | Clock, rising edge. |
| | `rst_ni` | Asynchronous, active-low reset. |
| Control | `req_i` | The core wants instructions fetched. |
| | `branch_i` | Redirect: flush the FIFO and fetch from `addr_i`. |
| | `addr_i` | Branch target. It may be unaligned (any low bits). |
| Consumer | `ready_i` | Consumer accepts the FIFO output. |
| | `valid_o` | FIFO output valid. |
| | `rdata_o` | Instruction data. |
| | `addr_o` | Instruction address. |
| | `err_o` | Fetch error for this instruction. |
| | `err_plus2_o` | The error is attributed to the second halfword of an unaligned instruction. |
| Memory | `instr_req_o` | Request valid. |
| | `instr_gnt_i` | Request grant. |
| | `instr_addr_o` | Request address, word aligned. |
| | `instr_rdata_i` | Response data. |
| | `instr_err_i` | Response error. |
| | `instr_rvalid_i` | Response valid. |
| Status | `busy_o` | A request is being made or is outstanding. |

## Submodule: `ibex_fetch_fifo`

Instantiate it once (instance name `fifo_i`), with parameter NUM_REQS = 2 and `ResetAll` = `ResetAll`. All of `valid_o`, `rdata_o`, `addr_o`, `err_o` and `err_plus2_o` come directly from it.

| FIFO port | Connected to |
|---|---|
| `clk_i`, `rst_ni` | `clk_i`, `rst_ni` |
| `clear_i` | `branch_i` |
| `busy_o` (2 bits) | internal `fifo_busy[1:0]` |
| `in_valid_i` | `instr_rvalid_i` AND NOT `branch_discard_q[0]` (the registered bit) |
| `in_addr_i` | `addr_i`, directly and unmodified |
| `in_rdata_i` | `instr_rdata_i` |
| `in_err_i` | `instr_err_i` |
| `out_valid_o` | `valid_o` |
| `out_ready_i` | `ready_i` |
| `out_rdata_o` | `rdata_o` |
| `out_addr_o` | `addr_o` |
| `out_err_o` | `err_o` |
| `out_err_plus2_o` | `err_plus2_o` |

The FIFO input-valid is not additionally gated by `branch_i`, by `req_i`, or by whether any request is actually outstanding.

## Behaviour

### State

| Register | Width | Reset (async, `rst_ni` low) |
|---|---|---|
| `valid_req_q`: a request was made earlier and is still ungranted | 1 | 0 |
| `discard_req_q`: that pending request has been cancelled by a branch | 1 | 0 |
| `rdata_outstanding_q`: granted requests awaiting rvalid; bit 0 is the oldest | 2 | 00 |
| `branch_discard_q`: per outstanding entry, drop its response | 2 | 00 |
| `stored_addr_q`: address of a pending ungranted request | 32 | none |
| `fetch_addr_q`: next sequential fetch address | 32 | none |

### Request generation (combinational)

- **FIFO space:** `fifo_ready` is false only when both of these hold: (`fifo_busy[0]` OR `rdata_outstanding_q[1]`), and (`fifo_busy[1]` OR `rdata_outstanding_q[0]`). Note that the outstanding vector is bit-reversed before being ORed with the FIFO busy vector.
- **New request:** `valid_new_req` = `req_i` AND (`fifo_ready` OR `branch_i`) AND NOT `rdata_outstanding_q[1]`.
- **Request:** `valid_req` = `valid_req_q` OR `valid_new_req`.
- **First cycle of a request:** `first` = `valid_new_req` AND NOT `valid_req_q`.
- **Grant:** `grant` = `valid_req` AND `instr_gnt_i`.

### Outputs

- `instr_req_o` = `valid_req`.
- The selected address, in priority order, is:
  1. `stored_addr_q` if `valid_req_q`;
  2. otherwise `addr_i` if `branch_i`;
  3. otherwise `fetch_addr_q`.
- `instr_addr_o` is the selected address with bits [1:0] forced to 00. It is driven this way whether or not `instr_req_o` is high.
- `busy_o` = `rdata_outstanding_q[0]` OR `rdata_outstanding_q[1]` OR `instr_req_o`.
- The consumer outputs come from the FIFO (see above).

### Pending request and discard flag (updated every clock)

- Next `valid_req_q` = `valid_req` AND NOT `instr_gnt_i`.
- Next `discard_req_q` = `valid_req_q` AND (`branch_i` OR `discard_req_q`). Call this value `disc`.
  - A branch in the first cycle of a request does not mark it, because that request already uses the new address.
  - In the grant cycle of a pending request, `disc` is still computed this way and may be 1. It then falls once `valid_req_q` is 0.

### Address registers (`ResetAll` = 0)

Both are plain clocked registers with enables and **no reset**. They update on clock edges even while `rst_ni` is low, using the combinational values at that time (the other registers then read as 0). If `ResetAll` = 1, they instead clear asynchronously to 0.

**`stored_addr_q`**
- Loads when `first` AND NOT `instr_gnt_i`.
- The loaded value is the full 32-bit selected address, including its low bits.

**`fetch_addr_q`**
- Loads when `branch_i` OR `first`.
- The base is `addr_i` (all 32 bits) if `branch_i`, otherwise `fetch_addr_q` with bits [1:0] cleared.
- The loaded value is base + 4 if `first`, otherwise base + 0. The addition is 32-bit and wraps.
- Consequently, low bits of `addr_i` are retained in the register until a later non-branch increment clears them.

### Outstanding-request queue (updated every clock)

First compute the unshifted next values:

| Term | Value |
|---|---|
| out0 | `grant` OR `rdata_outstanding_q[0]` |
| out1 | (`grant` AND `rdata_outstanding_q[0]`) OR `rdata_outstanding_q[1]` |
| dis0 | (`grant` AND `disc`) OR (`branch_i` AND `rdata_outstanding_q[0]`) OR `branch_discard_q[0]` |
| dis1 | (`grant` AND `disc` AND `rdata_outstanding_q[0]`) OR (`branch_i` AND `rdata_outstanding_q[1]`) OR `branch_discard_q[1]` |

Then apply the response shift:

- If `instr_rvalid_i` is 1: next `rdata_outstanding_q` = {bit1: 0, bit0: out1}, and next `branch_discard_q` = {bit1: 0, bit0: dis1}.
- Otherwise: next `rdata_outstanding_q` = {out1, out0}, and next `branch_discard_q` = {dis1, dis0}.

## Timing

- A new request appears on `instr_req_o`/`instr_addr_o` combinationally, in the same cycle as `req_i` or `branch_i`.
- If it is not granted, `instr_req_o` stays high with the stored address from the next cycle until the cycle in which `instr_gnt_i` is high. This holds regardless of changes to `req_i`, `branch_i`, `addr_i` or FIFO space.
- A granted request enters the queue on the next cycle. Responses retire in order, one per `instr_rvalid_i`.
- A branch while a request is pending leaves the old address on the bus. `fetch_addr_q` captures `addr_i`, with no +4 because this is not a first cycle. The old request's response is marked for discard when it is granted. The target is requested afterwards.
- A branch with no pending request, when a new request is allowed, issues the target immediately, and `fetch_addr_q` becomes `addr_i` + 4.
- A branch marks all currently outstanding entries for discard. The request first issued and granted in that same cycle is not marked.

## Corner cases

- A response arriving in the branch cycle is passed to the FIFO input if `branch_discard_q[0]` is 0. The simultaneous FIFO clear takes care of flushing.
- `branch_i` overrides FIFO-full, but not `req_i` = 0 and not `rdata_outstanding_q[1]` = 1. In those cases `fetch_addr_q` still captures `addr_i`.
- `instr_gnt_i` without `valid_req` has no effect.
- `instr_rvalid_i` with an empty queue (illegal, but exercised by random testing) still applies the shift. In particular, a request granted in that same cycle with an empty queue is not recorded, since out1 is 0. It still feeds the FIFO if `branch_discard_q[0]` is 0.
- With one entry outstanding, a simultaneous grant and rvalid leaves exactly one entry: the new one, carrying its dis1 flag.
- Apply the equations literally, without assuming the queue is contiguous or that the protocol is legal.

## Where it is used

`design/ibex_if_stage.v` (module `ibex_if_stage`) instantiates it as `prefetch_buffer_i`, passing its own `ResetAll`.

| Port | Connection in `ibex_if_stage` |
|---|---|
| `clk_i`, `rst_ni`, `req_i` | the stage's `clk_i`, `rst_ni`, `req_i` |
| `branch_i` | `prefetch_branch` |
| `addr_i` | `prefetch_addr` |
| `ready_i` | `fetch_ready` |
| `valid_o` | `fetch_valid_raw` |
| `rdata_o`, `addr_o` | `fetch_rdata`, `fetch_addr` |
| `err_o`, `err_plus2_o` | `fetch_err`, `fetch_err_plus2` |
| `instr_req_o`, `instr_addr_o` | the stage's `instr_req_o`, `instr_addr_o` |
| `instr_gnt_i`, `instr_rvalid_i` | the stage's `instr_gnt_i`, `instr_rvalid_i` |
| `instr_rdata_i` | `instr_rdata_i[31:0]` |
| `instr_err_i` | `instr_err` |
| `busy_o` | `prefetch_busy`, which drives `if_busy_o` |

---

## Files

Edit: `ibex_prefetch_buffer.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_prefetch_buffer`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `req_i` | in | 1 |  |
| `branch_i` | in | 1 |  |
| `addr_i` | in | 32 |  |
| `ready_i` | in | 1 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_err_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `valid_o` | out | 1 | |
| `rdata_o` | out | 32 | |
| `addr_o` | out | 32 | |
| `err_o` | out | 1 | |
| `err_plus2_o` | out | 1 | |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `busy_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_prefetch_buffer.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
