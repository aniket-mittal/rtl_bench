# Implement `ibex_wb_stage` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_wb_stage`, removed. `ibex_wb_stage.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_wb_stage` is used.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `ResetAll = 1'b0`, `WritebackStage = 1'b1`, `DummyInstructions = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_wb_stage` is the writeback stage of the Ibex RISC-V core. With `WritebackStage = 1` it is a one-entry pipeline stage after ID/EX. It holds one instruction until that instruction completes. Loads and stores complete on an LSU response; "other" instructions complete in their first cycle in the stage.

It also:

- drives the register-file write port, merging the held ID/EX result with LSU load data;
- provides forwarding and hazard information to ID;
- reports outstanding loads and stores, the held PC, and instruction-retire pulses for the performance counters.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `ResetAll` | 0 | If 1, all payload registers are also asynchronously reset to 0. If 0, only the valid bit is reset. |
| `WritebackStage` | 1 | If 1, the registered stage exists. If 0, the module is a combinational pass-through. |
| `DummyInstructions` | 0 | If 1 (with the stage present), a dummy-instruction flag is registered. If 0, `dummy_instr_wb_o` is constant 0. |

The header declares these defaults, and they must be kept.

## Ports

**Clock and reset**
- `clk_i`: clock, rising edge.
- `rst_ni`: asynchronous reset, active low.

**Instruction entering from ID/EX**
- `en_wb_i`: ID/EX hands an instruction to writeback this cycle.
- `instr_type_wb_i`: instruction class. 0 = load, 1 = store, 2 = other. 3 is unused, but its behaviour is defined below.
- `pc_id_i`: PC of the entering instruction.
- `instr_is_compressed_id_i`: the instruction is a 16-bit compressed instruction.
- `instr_perf_count_id_i`: the instruction should count as retired.
- `rf_waddr_id_i`, `rf_wdata_id_i`, `rf_we_id_i`: register-file destination, result and write enable from ID/EX.
- `dummy_instr_id_i`: the instruction is a dummy instruction. It has no effect at the graded parameters.

**LSU**
- `rf_wdata_lsu_i`: load data.
- `rf_we_lsu_i`: write load data to the register file this cycle.
- `lsu_resp_valid_i`: a memory response arrived.
- `lsu_resp_err_i`: that response is an error. It is meaningful only together with `lsu_resp_valid_i`.

**Status outputs**
- `ready_wb_o`: the stage can accept an instruction.
- `rf_write_wb_o`: the held instruction will write the register file (used for hazard detection).
- `outstanding_load_wb_o`, `outstanding_store_wb_o`: a load or store is held in the stage.
- `pc_wb_o`: PC of the held instruction.
- `instr_done_wb_o`: the held instruction completes this cycle.

**Performance outputs**
- `perf_instr_ret_wb_o`, `perf_instr_ret_compressed_wb_o`: retire pulse, and its compressed-instruction variant.
- `perf_instr_ret_wb_spec_o`, `perf_instr_ret_compressed_wb_spec_o`: speculative versions, which ignore completion and errors.

**Register file and forwarding**
- `rf_waddr_wb_o`, `rf_wdata_wb_o`, `rf_we_wb_o`: register-file write port.
- `rf_wdata_fwd_wb_o`: forwarding data back to ID.
- `dummy_instr_wb_o`: dummy flag for the writeback instruction.

## Behaviour (graded configuration)

### State

| Register (suggested name) | Width | Reset | Next value at rising `clk_i` |
|---|---|---|---|
| `wb_valid_q` | 1 | asynchronously cleared to 0 while `rst_ni` = 0 | see below |
| `rf_we_wb_q` | 1 | none | `rf_we_id_i` if `en_wb_i`, else hold |
| `rf_waddr_wb_q` | 5 | none | `rf_waddr_id_i` if `en_wb_i`, else hold |
| `rf_wdata_wb_q` | 32 | none | `rf_wdata_id_i` if `en_wb_i`, else hold |
| `wb_instr_type_q` | 2 | none | `instr_type_wb_i` if `en_wb_i`, else hold |
| `wb_pc_q` | 32 | none | `pc_id_i` if `en_wb_i`, else hold |
| `wb_compressed_q` | 1 | none | `instr_is_compressed_id_i` if `en_wb_i`, else hold |
| `wb_count_q` | 1 | none | `instr_perf_count_id_i` if `en_wb_i`, else hold |

Using these names, inside a generate block named `g_writeback_stage`, may help formal state matching.

Important points about the payload registers (all except `wb_valid_q`):

- With `ResetAll` = 0 they are plain clocked, load-enabled flops. `rst_ni` must not appear in their logic at all. In particular, **they still load when `en_wb_i` = 1 during reset**.
- Their load enable is `en_wb_i` alone. It is **not** qualified by `ready_wb_o`, so an `en_wb_i` while the stage is busy overwrites the held payload.
- Do not give them initial values.

### Completion and valid bit

Define the internal signal `wb_done` = (`wb_instr_type_q` == 2) OR `lsu_resp_valid_i`.

- Types 0, 1 and **3** all wait for `lsu_resp_valid_i`.
- `wb_done` does not depend on `wb_valid_q`.
- `lsu_resp_err_i` does not affect completion.

Next value of `wb_valid_q` (when out of reset) = (`en_wb_i` AND `ready_wb_o`) OR (`wb_valid_q` AND NOT `wb_done`).

### Outputs

| Output | Function |
|---|---|
| `ready_wb_o` | NOT `wb_valid_q` OR `wb_done` |
| `instr_done_wb_o` | `wb_valid_q` AND `wb_done` |
| `rf_write_wb_o` | `wb_valid_q` AND (`rf_we_wb_q` OR `wb_instr_type_q` == 0) |
| `outstanding_load_wb_o` | `wb_valid_q` AND `wb_instr_type_q` == 0 |
| `outstanding_store_wb_o` | `wb_valid_q` AND `wb_instr_type_q` == 1 |
| `pc_wb_o` | `wb_pc_q` (not gated by valid) |
| `rf_waddr_wb_o` | `rf_waddr_wb_q` (not gated by valid) |
| `rf_wdata_fwd_wb_o` | `rf_wdata_wb_q` (not gated by valid, never includes LSU data) |
| `perf_instr_ret_wb_spec_o` | `wb_count_q` AND `wb_valid_q` |
| `perf_instr_ret_compressed_wb_spec_o` | `perf_instr_ret_wb_spec_o` AND `wb_compressed_q` |
| `perf_instr_ret_wb_o` | `instr_done_wb_o` AND `wb_count_q` AND NOT (`lsu_resp_valid_i` AND `lsu_resp_err_i`) |
| `perf_instr_ret_compressed_wb_o` | `perf_instr_ret_wb_o` AND `wb_compressed_q` |
| `dummy_instr_wb_o` | constant 0 |

### Register-file write merge

Let `we_id` = `rf_we_wb_q` AND `wb_valid_q`, and `we_lsu` = `rf_we_lsu_i`.

- `rf_we_wb_o` = `we_id` OR `we_lsu`.
- `rf_wdata_wb_o` = (`rf_wdata_wb_q` masked by `we_id`, replicated over 32 bits) bitwise-OR (`rf_wdata_lsu_i` masked by `we_lsu`).

There is no priority between the sources. If both enables are high (illegal in real operation, but it happens with random inputs), the data is the bitwise OR of both. If neither is high, the data is 0.

`rf_we_lsu_i` is not qualified by `wb_valid_q`, the instruction type, `lsu_resp_valid_i` or `lsu_resp_err_i`. Register address 0 gets no special treatment.

## Timing

- An instruction accepted in cycle N (`en_wb_i` and `ready_wb_o` both 1) is valid from cycle N+1.
- Type 2 completes in N+1: `instr_done_wb_o` = 1 and `ready_wb_o` = 1.
- Other types stay valid, with `ready_wb_o` = 0, until the first cycle in which `lsu_resp_valid_i` = 1. In that cycle done and ready are 1 combinationally.
- A new instruction can be accepted in the same cycle the old one completes. `wb_valid_q` then stays 1 and the payload is replaced at the edge. Outputs during that cycle still describe the old instruction.
- If an instruction completes and `en_wb_i` = 0, `wb_valid_q` is 0 in the next cycle.
- All paths from `lsu_resp_valid_i`, `lsu_resp_err_i`, `rf_we_lsu_i` and `rf_wdata_lsu_i` to outputs are combinational. No output depends combinationally on `en_wb_i` or the other ID-side inputs.

## Corner cases

- **Reset asserted:** `wb_valid_q` is 0 immediately. So `ready_wb_o` = 1, and the valid-gated status and speculative outputs are 0. `rf_we_wb_o` and `rf_wdata_wb_o` still follow the LSU inputs. `pc_wb_o`, `rf_waddr_wb_o` and `rf_wdata_fwd_wb_o` show the register contents.
- **`en_wb_i` while not ready:** the payload is overwritten and `wb_valid_q` remains 1, because the old instruction is not done. Subsequent behaviour, including `wb_done`, uses the new type.
- **LSU response with the stage empty:** `instr_done_wb_o` and the retire outputs stay 0.
- **Error response during a type 2 instruction:** `perf_instr_ret_wb_o` is still suppressed, while `instr_done_wb_o` stays 1.
- **`lsu_resp_err_i` without `lsu_resp_valid_i`:** no effect.

## Other parameter values (not graded, keep for completeness)

- **`ResetAll` = 1:** all payload registers are asynchronously reset to 0, and reset takes priority over `en_wb_i`.
- **`DummyInstructions` = 1:** `dummy_instr_wb_o` is a register loaded from `dummy_instr_id_i` on `en_wb_i`, with the same reset style selected by `ResetAll`.
- **`WritebackStage` = 0:** there is no state.
  - `rf_waddr_wb_o`, `dummy_instr_wb_o` and the ID-side write data and enable pass straight through from the ID inputs. The same OR-merge with the LSU applies, with `we_id` = `rf_we_id_i`.
  - `ready_wb_o` = 1.
  - `perf_instr_ret_wb_o` = `instr_perf_count_id_i` AND `en_wb_i` AND NOT (`lsu_resp_valid_i` AND `lsu_resp_err_i`).
  - The compressed retire output is that signal AND `instr_is_compressed_id_i`.
  - The speculative outputs, `rf_write_wb_o`, both outstanding flags, `pc_wb_o`, `rf_wdata_fwd_wb_o` and `instr_done_wb_o` are all 0.

## Submodules

None. The module instantiates no other design modules.

## Where it is used

It is instantiated once, as `wb_stage_i`, in `design/ibex_core.v` (module `ibex_core`), with all three parameters passed through from the core.

- Each port connects to a core net with the same name minus the `_i`/`_o` suffix (for example, `en_wb_i` to `en_wb` and `pc_id_i` to `pc_id`).
- The ID-side control, destination and result signals come from the ID/EX side of the core, and `pc_id` is the PC of the instruction in ID.
- `lsu_resp_valid`, `lsu_resp_err` and `rf_wdata_lsu` come from the load/store side.
- `rf_we_lsu` depends on `SecureIbex`. When it is set, `rf_we_lsu` is `lsu_rdata_valid` AND (`outstanding_load_wb` OR `expecting_load_resp_id`). Otherwise it is just `lsu_rdata_valid`.
- `outstanding_load_wb` and `outstanding_store_wb` also qualify the core's load and store error signals when `SecureIbex` is set.
- `rf_waddr_wb`, `rf_we_wb` and `dummy_instr_wb` are also exported on core outputs toward the register file.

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
