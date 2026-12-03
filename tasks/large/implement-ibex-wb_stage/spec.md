# Implement `ibex_wb_stage` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_wb_stage`, removed. `ibex_wb_stage.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_wb_stage` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `ResetAll = 1'b0`, `WritebackStage = 1'b1`, `DummyInstructions = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_wb_stage` is the writeback stage of the Ibex core. It accepts an instruction from ID/EX and lets it complete one or more cycles later; loads and stores wait for the LSU response. It also drives the register-file write port, supplies forwarding and hazard information to ID/EX, and reports retirement to the performance counters.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `ResetAll` | When 1, the retained instruction attributes (below) are also asynchronously cleared to 0 by reset. When 0, reset does not affect them. | 0 |
| `WritebackStage` | 1: a real writeback stage, as specified here. 0: a combinational bypass with no stage. | 1 |
| `DummyInstructions` | When 1, `dummy_instr_wb_o` reports the retained `dummy_instr_id_i`. When 0, it is constant 0. | 0 |

## Ports

- **Clock and reset:** `clk_i` (rising edge); `rst_ni` (asynchronous, active low).
- **Instruction hand-off from ID/EX:** `en_wb_i` (hand over an instruction), `instr_type_wb_i`, `pc_id_i`, `instr_is_compressed_id_i`, `instr_perf_count_id_i` (instruction counts as retired), `rf_waddr_id_i`, `rf_wdata_id_i`, `rf_we_id_i`, `dummy_instr_id_i`.
- **LSU:** `lsu_resp_valid_i` (memory response this cycle), `lsu_resp_err_i` (that response is an error), `rf_we_lsu_i` and `rf_wdata_lsu_i` (load data write).
- **Status:** `ready_wb_o`, `instr_done_wb_o`, `rf_write_wb_o`, `outstanding_load_wb_o`, `outstanding_store_wb_o`, `pc_wb_o`.
- **Performance:** `perf_instr_ret_wb_o`, `perf_instr_ret_compressed_wb_o`, and their `_spec_o` versions.
- **Register file and forwarding:** `rf_waddr_wb_o`, `rf_wdata_wb_o`, `rf_we_wb_o`, `rf_wdata_fwd_wb_o`, `dummy_instr_wb_o`.

## Behaviour and timing contract

### Definitions

**Attributes.** For an ID-side input `x`, last(`x`) is the value `x` had at the most recent rising edge where `en_wb_i` was 1. This applies to the instruction type, PC, compressed flag, count flag, write address, write data and write enable.

- This depends **only** on `en_wb_i`, not on `ready_wb_o`. Asserting `en_wb_i` while not ready still replaces all these attributes.
- With `ResetAll`=0, it also applies to edges while `rst_ni`=0, and reset never clears these values.
- Before the first such edge they are undefined.

**Pending instruction.** An instruction is *accepted* at a rising edge where `rst_ni`=1, `en_wb_i`=1 and `ready_wb_o`=1. It is pending from the following cycle up to and including the first cycle in which it completes (`instr_done_wb_o`=1).

- After the completing edge nothing is pending, unless a new instruction is accepted at that same edge (back-to-back).
- Asserting `rst_ni`=0 immediately discards any pending instruction, and nothing is accepted while it is low.
- There is no other flush or kill input.

**Completion condition.** C is true when last(`instr_type_wb_i`) = 2, or `lsu_resp_valid_i` = 1 in the current cycle.

### Outputs

"Pending" below means an instruction is pending in the current cycle.

| Output | Value |
|---|---|
| `ready_wb_o` | not pending, OR C |
| `instr_done_wb_o` | pending AND C |
| `outstanding_load_wb_o` | pending AND last(`instr_type_wb_i`)=0 |
| `outstanding_store_wb_o` | pending AND last(`instr_type_wb_i`)=1 |
| `rf_write_wb_o` | pending AND (last(`rf_we_id_i`) OR last(`instr_type_wb_i`)=0) |
| `pc_wb_o` | last(`pc_id_i`), whether or not pending |
| `rf_waddr_wb_o` | last(`rf_waddr_id_i`), whether or not pending, including during LSU writes |
| `rf_wdata_fwd_wb_o` | last(`rf_wdata_id_i`), whether or not pending; never contains LSU data |
| `rf_we_wb_o` | (pending AND last(`rf_we_id_i`)) OR `rf_we_lsu_i` |
| `rf_wdata_wb_o` | bitwise OR of two terms: last(`rf_wdata_id_i`) if (pending AND last(`rf_we_id_i`)), else 0; and `rf_wdata_lsu_i` if `rf_we_lsu_i`, else 0 |
| `perf_instr_ret_wb_spec_o` | pending AND last(`instr_perf_count_id_i`) |
| `perf_instr_ret_compressed_wb_spec_o` | `perf_instr_ret_wb_spec_o` AND last(`instr_is_compressed_id_i`) |
| `perf_instr_ret_wb_o` | `instr_done_wb_o` AND last(`instr_perf_count_id_i`) AND NOT (`lsu_resp_valid_i` AND `lsu_resp_err_i`) |
| `perf_instr_ret_compressed_wb_o` | `perf_instr_ret_wb_o` AND last(`instr_is_compressed_id_i`) |
| `dummy_instr_wb_o` | constant 0 at the graded parameters |

### Timing

- ID-side inputs affect outputs only from the cycle after a rising edge. No ID-side input has a same-cycle path to any output.
- `lsu_resp_valid_i` combinationally affects `ready_wb_o`, `instr_done_wb_o` and the non-spec performance outputs.
- `lsu_resp_err_i` affects only the non-spec performance outputs.
- `rf_we_lsu_i` and `rf_wdata_lsu_i` combinationally affect `rf_we_wb_o` and `rf_wdata_wb_o`.
- The minimum latency from acceptance to completion is one cycle.

### Reset values

While `rst_ni`=0:

- `ready_wb_o`=1.
- `instr_done_wb_o`, `rf_write_wb_o`, both outstanding flags and all four performance outputs are 0.
- `rf_we_wb_o`=`rf_we_lsu_i`.
- `rf_wdata_wb_o` is `rf_wdata_lsu_i` if `rf_we_lsu_i`, else 0.
- `pc_wb_o`, `rf_waddr_wb_o` and `rf_wdata_fwd_wb_o` still show the retained attributes.

## Port encodings

| `instr_type_wb_i` | Meaning | Completes when pending |
|---|---|---|
| 0 | load | cycle with `lsu_resp_valid_i`=1 |
| 1 | store | cycle with `lsu_resp_valid_i`=1 |
| 2 | other | its first pending cycle (unless its type is replaced) |
| 3 | unused/reserved | cycle with `lsu_resp_valid_i`=1; neither outstanding flag is set, and `rf_write_wb_o` follows only the write enable |

## Corner cases

- `lsu_resp_valid_i` with nothing pending causes no completion or retirement.
- `rf_we_lsu_i` is independent of `lsu_resp_valid_i`, pending status and instruction type.
- A pending instruction with its write enable set drives `rf_we_wb_o`=1 in every pending cycle, including while waiting and on an error response.
- Simultaneous ID and LSU writes OR their data; there is no priority.
- An error response suppresses retirement even for type 2, but only if `lsu_resp_valid_i` is also 1. It does not block completion.
- `en_wb_i` while not ready changes the pending instruction's attributes, including its type. For example, changing it to type 2 makes it complete in the next cycle. Nothing is queued.
- Register address 0 gets no special treatment.

## Parameter variant: `WritebackStage`=0 (not graded)

- `ready_wb_o`=1.
- The write address and ID write data and enable pass through combinationally, merged with the LSU write as above.
- `perf_instr_ret_wb_o` = `instr_perf_count_id_i` AND `en_wb_i` AND NOT (`lsu_resp_valid_i` AND `lsu_resp_err_i`). The compressed version also ANDs `instr_is_compressed_id_i`.
- `dummy_instr_wb_o`=`dummy_instr_id_i`.
- All other outputs are 0.

## Where it is used

It is instantiated once, as `wb_stage_i`, in `design/ibex_core.v` (module `ibex_core`), with parameters passed through from the core.

- The hand-off controls, register write address, data and enable come from the ID/EX side of the core. The PC, compressed flag and dummy flag describe the instruction currently in ID.
- `lsu_resp_valid_i` and `lsu_resp_err_i` come from the load/store unit's response.
- `rf_wdata_lsu_i` is the LSU read data.
- `rf_we_lsu_i` is the LSU read-data-valid signal. When `SecureIbex` is set, it is additionally qualified by an outstanding or expected load.

---

## Files

Edit: `ibex_wb_stage.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_wb_stage`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `en_wb_i` | in | 1 |  |
| `instr_type_wb_i` | in | 2 |  |
| `pc_id_i` | in | 32 |  |
| `instr_is_compressed_id_i` | in | 1 |  |
| `instr_perf_count_id_i` | in | 1 |  |
| `rf_waddr_id_i` | in | 5 |  |
| `rf_wdata_id_i` | in | 32 |  |
| `rf_we_id_i` | in | 1 |  |
| `dummy_instr_id_i` | in | 1 |  |
| `rf_wdata_lsu_i` | in | 32 |  |
| `rf_we_lsu_i` | in | 1 |  |
| `lsu_resp_valid_i` | in | 1 |  |
| `lsu_resp_err_i` | in | 1 |  |
| `ready_wb_o` | out | 1 | |
| `rf_write_wb_o` | out | 1 | |
| `outstanding_load_wb_o` | out | 1 | |
| `outstanding_store_wb_o` | out | 1 | |
| `pc_wb_o` | out | 32 | |
| `perf_instr_ret_wb_o` | out | 1 | |
| `perf_instr_ret_compressed_wb_o` | out | 1 | |
| `perf_instr_ret_wb_spec_o` | out | 1 | |
| `perf_instr_ret_compressed_wb_spec_o` | out | 1 | |
| `rf_wdata_fwd_wb_o` | out | 32 | |
| `rf_waddr_wb_o` | out | 5 | |
| `rf_wdata_wb_o` | out | 32 | |
| `rf_we_wb_o` | out | 1 | |
| `dummy_instr_wb_o` | out | 1 | |
| `instr_done_wb_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_wb_stage.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
