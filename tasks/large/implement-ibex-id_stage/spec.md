# Implement `ibex_id_stage` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_id_stage`, removed. `ibex_id_stage.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_id_stage` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `RV32E = 1'b0`, `RV32M = 1`, `RV32B = 1`, `DataIndTiming = 1'b0`, `BranchTargetALU = 1'b1`, `WritebackStage = 1'b1`, `BranchPredictor = 1'b0`, `MemECC = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_id_stage` is the instruction decode/execute-control stage of the Ibex core. It decodes the instruction presented by fetch, selects operands for the ALU, branch-target adder, multiplier/divider, LSU and CSR file, forwards from writeback, sequences multi-cycle instructions, and runs core control (redirects, exceptions, interrupts, debug, sleep).

**Normative companion definitions.** Two large parts of the contract are defined by files in the read-only design, and your outputs must match them exactly:

- **ISA decode** (`design/ibex_decoder.v`): instruction legality (including `illegal_c_insn_i`), system-instruction recognition, register addresses and read/write intent, immediates, operand selections, ALU/multiply/divide/LSU/CSR controls, `icache_inval_o`, and jump/branch/multi-cycle classification. Its first-cycle input corresponds to `instr_first_cycle_id_o`. At these parameters its branch-taken input is constantly 1.
- **Core control** (`design/ibex_controller.v`): `ctrl_busy_o`, `instr_req_o`, `instr_valid_clear_o`, `id_in_ready_o`, `pc_set_o`, `pc_mux_o`, `nt_branch_mispredict_o`, `exc_pc_mux_o`, `exc_cause_o`, `csr_save_*`, `csr_restore_*`, `csr_mtval_o`, `nmi_mode_o`, all `debug_*` outputs, and the conditions for normal running, flush, and instruction or writeback exceptions. It uses this module's final `illegal_insn_o`. Its memory integrity error is `lsu_load_resp_intg_err_i` OR `lsu_store_resp_intg_err_i`. The conditions it receives for stalls, redirects and CSR flush are defined below. Branch-not-taken notification is always 0.

## Parameters

| Parameter | Graded value and meaning |
|---|---|
| `RV32E` | 0: 32 registers |
| `RV32M` | 1: fast multiplier/divider ISA support |
| `RV32B` | 1: balanced bit-manipulation set |
| `DataIndTiming` | 0: see branch timing below; the `data_ind_timing_i` input is still honoured |
| `BranchTargetALU` | 1: separate branch target operands; jumps and taken branches redirect in their first cycle |
| `WritebackStage` | 1: separate writeback stage |
| `BranchPredictor` | 0: `nt_branch_addr_o` is constantly 0 |
| `MemECC` | 0: passed through to the core-control behaviour |

## Ports

- **Fetch:** `instr_*`, `pc_id_i`, `illegal_c_insn_i`, `id_in_ready_o`, `icache_inval_o`, and the PC/exception selectors.
- **Execute:** ALU, branch-target and multiply/divide controls and operands; `ex_valid_i`, `result_ex_i`, `branch_decision_i`; intermediate-value storage `imd_val_*`.
- **LSU:** request, attributes, store data, completion, response and error signals.
- **CSR, interrupt, debug:** access controls, state save/restore, privilege and status inputs.
- **Register file and writeback:** read addresses/data/enables, write port, forwarding, writeback handshake.
- **Performance:** `perf_*`, `instr_perf_count_id_o`, `instr_id_done_o`.

## Behaviour and timing contract

All outputs are combinational in the current inputs and history unless stated. Decode outputs are not forced to zero when `instr_valid_i`=0, except where gated below.

### Legality and register access

- `illegal_insn_o` = `instr_valid_i` AND any of: decode illegal; `illegal_csr_insn_i`; DRET while `debug_mode_o`=0; `priv_mode_i`≠3 with MRET, or with WFI while `csr_mstatus_tw_i`=1.
- `rf_ren_a_o`/`rf_ren_b_o` = decoded read intent AND `instr_valid_i` AND NOT `instr_fetch_err_i` AND NOT `illegal_insn_o`.
- `rf_rd_a_wb_match_o` = (`rf_waddr_wb_i` = `rf_raddr_a_o`) AND `rf_raddr_a_o`≠0; likewise for B. These are not gated by valid or write.
- Forwarded rs1 (rs2) is `rf_wdata_fwd_wb_i` when the corresponding match and `rf_write_wb_i` are both 1; otherwise `rf_rdata_a_i` (`rf_rdata_b_i`).

### Execution conditions

- **Load hazard:** `outstanding_load_wb_i` AND ((A match AND `rf_ren_a_o`) OR (B match AND `rf_ren_b_o`)).
- **Memory pending:** (`outstanding_load_wb_i` OR `outstanding_store_wb_i`) AND NOT `lsu_resp_valid_i`.
- **Speculatively executing:** `instr_valid_i`, no fetch error, core control in normal running, and no load hazard. Memory pending and exceptions do not block this.
- **Killed:** fetch error, writeback exception, instruction exception, or core not running.
- **Executing:** `instr_valid_i`, not killed, no load hazard, no memory pending.
- **Memory stall:** `instr_valid_i` AND (memory pending OR (decoded load/store AND NOT `lsu_req_done_i`)).

### Multi-cycle sequencing

An instruction is in either its first cycle or a continuation. `instr_first_cycle_id_o` = `instr_valid_i` AND not in continuation. Continuation status changes only at rising edges where the instruction is executing. It is retained otherwise, even if `instr_valid_i` drops or the instruction bits change.

**First cycle, while speculatively executing.** Only the first matching class applies:

| Class | Enters continuation if | Own stall now | Other effects |
|---|---|---|---|
| load/store | `lsu_req_done_i`=0 | none (memory stall covers it) | |
| multiply/divide | `ex_valid_i`=0 | when `ex_valid_i`=0 | register write suppressed when `ex_valid_i`=0 |
| conditional branch | `data_ind_timing_i`=1 | `data_ind_timing_i` | redirect request = `branch_decision_i` OR `data_ind_timing_i`; `perf_branch_o`=1 |
| jump | never | none | redirect request = decoded jump-set |
| multi-cycle ALU | always | yes | register write suppressed |
| other | never | none | |

**Continuation, while speculatively executing.** The finish condition is `ready_wb_i` AND (for a load/store: no memory stall; otherwise `ex_valid_i`). If this is true and the instruction is executing, the next cycle is no longer a continuation. If false, a multiply/divide, branch or jump stalls. A multi-cycle ALU instruction adds no stall in continuation, whatever the finish condition. A multiply/divide writes only when `ex_valid_i`=1. No new redirect request or `perf_branch_o` occurs.

When not speculatively executing there are no class stalls, redirect requests or `perf_branch_o`, and write intent is just the decoded one (still gated below).

**Redirect once.** A branch or jump request reaches core control only if no request (branch or jump) was made in an earlier cycle since the last rising edge with `instr_valid_clear_o`=1. A request in a cycle where `instr_valid_clear_o`=1 is passed on (if not already suppressed) but leaves no suppression. Requests are remembered even if the instruction was only speculatively executing.

### Completion

- Total stall = load hazard OR memory stall OR the class stall above. This is the ID stall seen by core control.
- `en_wb_o` = executing AND no total stall AND no core-control flush.
- `instr_id_done_o` = `en_wb_o` AND `ready_wb_i`. The writeback stall seen by core control is `en_wb_o` AND NOT `ready_wb_i`.

### Remaining outputs

| Output | Value |
|---|---|
| `rf_we_id_o` | write intent (after suppression) AND executing AND NOT `illegal_csr_insn_i` |
| `rf_waddr_id_o`, `rf_raddr_*_o` | decoded |
| `rf_wdata_id_o` | `csr_rdata_i` if decode selects CSR, else `result_ex_i` |
| `lsu_req_o`, `mult_en_ex_o`, `div_en_ex_o` | decoded request/enable AND executing. `lsu_req_o` is not limited to the first cycle |
| `lsu_we_o`, `lsu_type_o`, `lsu_sign_ext_o`, `mult_sel_ex_o`, `div_sel_ex_o`, `multdiv_operator_ex_o`, `multdiv_signed_mode_ex_o`, `csr_access_o`, `csr_op_o`, `csr_addr_o`, `alu_operator_ex_o` | decoded, ungated here |
| `lsu_wdata_o`, `multdiv_operand_b_ex_o` | forwarded rs2 |
| `multdiv_operand_a_ex_o` | forwarded rs1 |
| `multdiv_ready_id_o` | `ready_wb_i` |
| `csr_op_en_o` | `csr_access_o` AND executing AND `instr_id_done_o` |
| `instr_type_wb_o` | 0 load, 1 store, 2 anything not load/store |
| `perf_dside_wait_o` | `instr_valid_i` AND not killed AND (memory pending OR load hazard) |
| `perf_mul_wait_o`, `perf_div_wait_o` | multiply/divide class stall (either cycle kind) AND decoded multiply (divide) enable |
| `perf_jump_o`, `perf_tbranch_o` | per core control, from the filtered redirects |
| `expecting_load_resp_o`, `expecting_store_resp_o`, `nt_branch_addr_o` | 0 |
| `instr_perf_count_id_o` | 0 for decoded EBREAK, ECALL or decode-illegal; `illegal_csr_insn_i`; `instr_fetch_err_i`; a minstret write; or `instr_gets_expanded_i` 1 or 2. Otherwise 1, regardless of `instr_valid_i` |

A **minstret write** is `csr_access_o` with `csr_op_o` in {1,2,3} and address 0xB02 or 0xB82. The **CSR flush** request to core control is `csr_op_en_o` with `csr_op_o` in {1,2,3} and address other than 0x340 or 0x341.

### State visible at ports and reset

`imd_val_q_ex_o[67:34]` takes `imd_val_d_ex_i[67:34]` at a rising edge when `imd_val_we_ex_i[0]`=1. `[33:0]` does the same with `imd_val_we_ex_i[1]`. Each half otherwise holds, independently of instruction validity.

Reset is asynchronous and active low. It zeroes `imd_val_q_ex_o`, ends any continuation, and clears redirect suppression. Core control takes its reset behaviour. Combinational outputs keep following the inputs.

## Port encodings

| Field | Values |
|---|---|
| `csr_op_o` | 0 read, 1 write, 2 set, 3 clear |
| `instr_type_wb_o` | 0 load, 1 store, 2 other |
| `instr_gets_expanded_i` | 0 not expanded; 1, 2 expanded forms |
| `priv_mode_i` | 3 machine |
| `multdiv_operator_ex_o` | 0 MULL, 1 MULH, 2 DIV, 3 REM |

**ALU operand A:** forwarded rs1, `lsu_addr_last_i`, `pc_id_i`, or an immediate (zero-extended CSR immediate or 0), as decoded.

**ALU operand B:** forwarded rs2, or the decoded I, S or U immediate, instruction length (2 if `instr_is_compressed_i`, else 4), or 4.

**Override:** `lsu_addr_incr_req_i`=1 forces A=`lsu_addr_last_i` and B=4, even without a valid instruction.

**Branch target:** `bt_a_operand_o` is forwarded rs1 or `pc_id_i`. `bt_b_operand_o` is the I, B or J immediate, or instruction length. Unlisted selections give `pc_id_i` and instruction length respectively. The override does not affect these.

## Corner cases

- Load hazard and memory pending suppress `lsu_req_o`, register writes and completion. A response in the same cycle removes memory pending, but not a load hazard.
- Illegal instructions do not by themselves gate "executing"; suppression comes through decode and core-control exception behaviour.
- Decode uses both `instr_rdata_i` and `instr_rdata_alu_i`, which random tests drive independently. Follow the decode definition for which bits affect which output.
- Continuation behaviour is applied to whatever instruction is currently decoded.

## Where it is used

`design/ibex_core.v` (module `ibex_core`) instantiates it. Fetch drives the instruction, PC and fetch-error inputs. The execute block drives results, `ex_valid_i`, branch decision and intermediate-value writes. The LSU drives request, response, address and error inputs. CSR logic drives CSR data, privilege, status, interrupt and debug configuration. The register file and writeback stage drive read data, forwarding, readiness and outstanding-access inputs. Core-level logic supplies `instr_exec_i` and external debug and non-maskable interrupt requests.

---

## Files

Edit: `ibex_id_stage.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_id_stage`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `instr_valid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_rdata_alu_i` | in | 32 |  |
| `instr_rdata_c_i` | in | 16 |  |
| `instr_is_compressed_i` | in | 1 |  |
| `instr_gets_expanded_i` | in | 2 |  |
| `instr_bp_taken_i` | in | 1 |  |
| `instr_exec_i` | in | 1 |  |
| `branch_decision_i` | in | 1 |  |
| `illegal_c_insn_i` | in | 1 |  |
| `instr_fetch_err_i` | in | 1 |  |
| `instr_fetch_err_plus2_i` | in | 1 |  |
| `pc_id_i` | in | 32 |  |
| `ex_valid_i` | in | 1 |  |
| `lsu_resp_valid_i` | in | 1 |  |
| `imd_val_we_ex_i` | in | 2 |  |
| `imd_val_d_ex_i` | in | 68 |  |
| `priv_mode_i` | in | 2 |  |
| `csr_mstatus_tw_i` | in | 1 |  |
| `illegal_csr_insn_i` | in | 1 |  |
| `data_ind_timing_i` | in | 1 |  |
| `lsu_req_done_i` | in | 1 |  |
| `lsu_addr_incr_req_i` | in | 1 |  |
| `lsu_addr_last_i` | in | 32 |  |
| `csr_mstatus_mie_i` | in | 1 |  |
| `irq_pending_i` | in | 1 |  |
| `irqs_i` | in | 18 |  |
| `irq_nm_i` | in | 1 |  |
| `lsu_load_err_i` | in | 1 |  |
| `lsu_load_resp_intg_err_i` | in | 1 |  |
| `lsu_store_err_i` | in | 1 |  |
| `lsu_store_resp_intg_err_i` | in | 1 |  |
| `debug_req_i` | in | 1 |  |
| `debug_single_step_i` | in | 1 |  |
| `debug_ebreakm_i` | in | 1 |  |
| `debug_ebreaku_i` | in | 1 |  |
| `trigger_match_i` | in | 1 |  |
| `result_ex_i` | in | 32 |  |
| `csr_rdata_i` | in | 32 |  |
| `rf_rdata_a_i` | in | 32 |  |
| `rf_rdata_b_i` | in | 32 |  |
| `rf_waddr_wb_i` | in | 5 |  |
| `rf_wdata_fwd_wb_i` | in | 32 |  |
| `rf_write_wb_i` | in | 1 |  |
| `ready_wb_i` | in | 1 |  |
| `outstanding_load_wb_i` | in | 1 |  |
| `outstanding_store_wb_i` | in | 1 |  |
| `ctrl_busy_o` | out | 1 | |
| `illegal_insn_o` | out | 1 | |
| `instr_req_o` | out | 1 | |
| `instr_first_cycle_id_o` | out | 1 | |
| `instr_valid_clear_o` | out | 1 | |
| `id_in_ready_o` | out | 1 | |
| `icache_inval_o` | out | 1 | |
| `pc_set_o` | out | 1 | |
| `pc_mux_o` | out | 3 | |
| `nt_branch_mispredict_o` | out | 1 | |
| `nt_branch_addr_o` | out | 32 | |
| `exc_pc_mux_o` | out | 2 | |
| `exc_cause_o` | out | 7 | |
| `alu_operator_ex_o` | out | 7 | |
| `alu_operand_a_ex_o` | out | 32 | |
| `alu_operand_b_ex_o` | out | 32 | |
| `imd_val_q_ex_o` | out | 68 | |
| `bt_a_operand_o` | out | 32 | |
| `bt_b_operand_o` | out | 32 | |
| `mult_en_ex_o` | out | 1 | |
| `div_en_ex_o` | out | 1 | |
| `mult_sel_ex_o` | out | 1 | |
| `div_sel_ex_o` | out | 1 | |
| `multdiv_operator_ex_o` | out | 2 | |
| `multdiv_signed_mode_ex_o` | out | 2 | |
| `multdiv_operand_a_ex_o` | out | 32 | |
| `multdiv_operand_b_ex_o` | out | 32 | |
| `multdiv_ready_id_o` | out | 1 | |
| `csr_access_o` | out | 1 | |
| `csr_op_o` | out | 2 | |
| `csr_addr_o` | out | 12 | |
| `csr_op_en_o` | out | 1 | |
| `csr_save_if_o` | out | 1 | |
| `csr_save_id_o` | out | 1 | |
| `csr_save_wb_o` | out | 1 | |
| `csr_restore_mret_id_o` | out | 1 | |
| `csr_restore_dret_id_o` | out | 1 | |
| `csr_save_cause_o` | out | 1 | |
| `csr_mtval_o` | out | 32 | |
| `lsu_req_o` | out | 1 | |
| `lsu_we_o` | out | 1 | |
| `lsu_type_o` | out | 2 | |
| `lsu_sign_ext_o` | out | 1 | |
| `lsu_wdata_o` | out | 32 | |
| `nmi_mode_o` | out | 1 | |
| `expecting_load_resp_o` | out | 1 | |
| `expecting_store_resp_o` | out | 1 | |
| `debug_mode_o` | out | 1 | |
| `debug_mode_entering_o` | out | 1 | |
| `debug_cause_o` | out | 3 | |
| `debug_csr_save_o` | out | 1 | |
| `rf_raddr_a_o` | out | 5 | |
| `rf_raddr_b_o` | out | 5 | |
| `rf_ren_a_o` | out | 1 | |
| `rf_ren_b_o` | out | 1 | |
| `rf_waddr_id_o` | out | 5 | |
| `rf_wdata_id_o` | out | 32 | |
| `rf_we_id_o` | out | 1 | |
| `rf_rd_a_wb_match_o` | out | 1 | |
| `rf_rd_b_wb_match_o` | out | 1 | |
| `en_wb_o` | out | 1 | |
| `instr_type_wb_o` | out | 2 | |
| `instr_perf_count_id_o` | out | 1 | |
| `perf_jump_o` | out | 1 | |
| `perf_branch_o` | out | 1 | |
| `perf_tbranch_o` | out | 1 | |
| `perf_dside_wait_o` | out | 1 | |
| `perf_mul_wait_o` | out | 1 | |
| `perf_div_wait_o` | out | 1 | |
| `instr_id_done_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_id_stage.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
