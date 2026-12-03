# Implement `ibex_id_stage` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_id_stage`, removed. `ibex_id_stage.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_id_stage` is used and which submodules you can instantiate (`ibex_controller`, `ibex_decoder`).

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `RV32E = 1'b0`, `RV32M = 1`, `RV32B = 1`, `DataIndTiming = 1'b0`, `BranchTargetALU = 1'b1`, `WritebackStage = 1'b1`, `BranchPredictor = 1'b0`, `MemECC = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_id_stage` is the instruction decode / execute-control stage of the Ibex core. It:

- instantiates the instruction decoder and the main controller;
- selects ALU, branch-target ALU, multiplier/divider and LSU operands, including forwarding from writeback;
- holds the intermediate-value registers used by multicycle EX operations;
- sequences multicycle instructions with a two-state FSM;
- generates stalls, register-file write control, the hand-off to writeback, CSR enable and performance events.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| RV32E | 16-register ISA variant (passed to decoder) | 0 |
| RV32M | multiplier/divider variant (passed to decoder) | 1 |
| RV32B | bit-manipulation variant (passed to decoder) | 1 |
| DataIndTiming | hardware support for data-independent timing | 0 |
| BranchTargetALU | separate adder for branch/jump targets (also passed to decoder) | 1 |
| WritebackStage | separate writeback stage exists (passed to controller) | 1 |
| BranchPredictor | branch prediction support (passed to controller) | 0 |
| MemECC | memory integrity support (passed to controller) | 0 |

Everything below describes the graded values.

## Ports

**Clock, reset, status**
- `clk_i`: rising-edge clock.
- `rst_ni`: asynchronous active-low reset.
- `ctrl_busy_o`: controller busy.
- `illegal_insn_o`: the current instruction is illegal.

**IF stage**
- `instr_valid_i`: the ID instruction is valid.
- `instr_rdata_i`: instruction word.
- `instr_rdata_alu_i`: duplicate copy of the instruction word for ALU decode.
- `instr_rdata_c_i`: original compressed halfword.
- `instr_is_compressed_i`: the instruction was compressed.
- `instr_gets_expanded_i`: expansion status of a multi-instruction compressed sequence.
- `instr_bp_taken_i`: the instruction was predicted taken.
- `instr_fetch_err_i`, `instr_fetch_err_plus2_i`: fetch error, and error in the second half.
- `illegal_c_insn_i`: illegal compressed encoding.
- `pc_id_i`: PC of the instruction.
- `instr_exec_i`: instruction execution enable.
- `instr_req_o`: fetch request enable.
- `instr_first_cycle_id_o`: valid instruction in its first cycle.
- `instr_valid_clear_o`: clear the IF/ID instruction.
- `id_in_ready_o`: ID can accept a new instruction.
- `icache_inval_o`: instruction-cache invalidate.

**PC control**
- `pc_set_o`, `pc_mux_o`: redirect the PC and select its source.
- `exc_pc_mux_o`, `exc_cause_o`: exception target select and cause.
- `nt_branch_mispredict_o`, `nt_branch_addr_o`: not-taken mispredict and its recovery address.
- `branch_decision_i`: branch condition result from EX.

**EX: ALU and multiply/divide**
- `alu_operator_ex_o`, `alu_operand_a_ex_o`, `alu_operand_b_ex_o`: ALU operation and operands.
- `bt_a_operand_o`, `bt_b_operand_o`: branch-target adder operands.
- `imd_val_we_ex_i`, `imd_val_d_ex_i`, `imd_val_q_ex_o`: write enables, data and contents of two 34-bit intermediate registers.
- `mult_en_ex_o`, `div_en_ex_o`: dynamic enables.
- `mult_sel_ex_o`, `div_sel_ex_o`: static unit selects.
- `multdiv_operator_ex_o`, `multdiv_signed_mode_ex_o`, `multdiv_operand_a_ex_o`, `multdiv_operand_b_ex_o`: multiply/divide operation and operands.
- `multdiv_ready_id_o`: ID can accept the multiply/divide result.
- `ex_valid_i`: EX result is valid.
- `result_ex_i`: EX result.

**CSR**
- `csr_access_o`, `csr_op_o`, `csr_addr_o`: decoded CSR access.
- `csr_op_en_o`: perform the CSR operation now.
- `csr_rdata_i`: CSR read data.
- `illegal_csr_insn_i`: illegal CSR access.
- `csr_save_if_o`, `csr_save_id_o`, `csr_save_wb_o`, `csr_save_cause_o`, `csr_restore_mret_id_o`, `csr_restore_dret_id_o`, `csr_mtval_o`: exception save/restore controls.
- `priv_mode_i`: current privilege (3 = M).
- `csr_mstatus_tw_i`: timeout-wait bit.
- `csr_mstatus_mie_i`: global interrupt enable.
- `data_ind_timing_i`: runtime constant-time branch mode.

**LSU**
- `lsu_req_o`, `lsu_we_o`, `lsu_type_o`, `lsu_sign_ext_o`, `lsu_wdata_o`: memory request.
- `lsu_req_done_i`: request phase complete.
- `lsu_resp_valid_i`: response arrived.
- `lsu_addr_incr_req_i`: LSU needs the incremented address for a misaligned access.
- `lsu_addr_last_i`: last LSU address.
- `lsu_load_err_i`, `lsu_store_err_i`, `lsu_load_resp_intg_err_i`, `lsu_store_resp_intg_err_i`: memory errors.
- `expecting_load_resp_o`, `expecting_store_resp_o`: ID expects a response.

**Interrupts and debug**
- Inputs: `irq_pending_i`, `irqs_i`, `irq_nm_i`, `debug_req_i`, `debug_single_step_i`, `debug_ebreakm_i`, `debug_ebreaku_i`, `trigger_match_i`.
- Outputs: `nmi_mode_o`, `debug_mode_o`, `debug_mode_entering_o`, `debug_cause_o`, `debug_csr_save_o`.

**Register file and writeback**
- `rf_raddr_a_o`, `rf_raddr_b_o`, `rf_ren_a_o`, `rf_ren_b_o`, `rf_rdata_a_i`, `rf_rdata_b_i`: read ports.
- `rf_waddr_id_o`, `rf_wdata_id_o`, `rf_we_id_o`: write from ID.
- `rf_waddr_wb_i`, `rf_wdata_fwd_wb_i`, `rf_write_wb_i`: writeback destination and forwarding data.
- `rf_rd_a_wb_match_o`, `rf_rd_b_wb_match_o`: read address matches the writeback destination.
- `en_wb_o`, `instr_type_wb_o`, `instr_perf_count_id_o`, `ready_wb_i`: hand-off to writeback.
- `outstanding_load_wb_i`, `outstanding_store_wb_i`: memory access pending in writeback.
- `instr_id_done_o`: instruction leaves ID this cycle.

**Performance events**: `perf_jump_o`, `perf_branch_o`, `perf_tbranch_o`, `perf_dside_wait_o`, `perf_mul_wait_o`, `perf_div_wait_o`.

## Submodules

Reuse `ibex_decoder` (instance `decoder_i`) and `ibex_controller` (instance `controller_i`). Keeping these instance names, and the register names `imd_val_q`, `id_fsm_q` and `branch_jump_set_done_q`, helps equivalence matching. Names ending in `_dec` below are internal wires from the decoder.

### `ibex_decoder`

Parameters passed: RV32E, RV32M, RV32B, BranchTargetALU.

| Decoder port(s) | Connection |
|---|---|
| `clk_i`, `rst_ni`, `instr_rdata_i`, `instr_rdata_alu_i`, `illegal_c_insn_i` | same-named stage inputs |
| `instr_first_cycle_i` | internal `instr_first_cycle` |
| `branch_taken_i` | constant 1 (since DataIndTiming = 0) |
| `illegal_insn_o` | `illegal_insn_dec` |
| `ebrk_insn_o`, `mret_insn_o`, `dret_insn_o`, `ecall_insn_o`, `wfi_insn_o` | `ebrk_insn`, `mret_insn_dec`, `dret_insn_dec`, `ecall_insn_dec`, `wfi_insn_dec` |
| `jump_set_o`, `jump_in_dec_o`, `branch_in_dec_o` | `jump_set_dec`, `jump_in_dec`, `branch_in_dec` |
| `icache_inval_o` | `icache_inval_o` |
| `imm_a_mux_sel_o`, `imm_b_mux_sel_o`, `bt_a_mux_sel_o`, `bt_b_mux_sel_o` | internal selects (widths 1, 3, 2, 3) |
| `imm_i_type_o`, `imm_s_type_o`, `imm_b_type_o`, `imm_u_type_o`, `imm_j_type_o`, `zimm_rs1_type_o` | internal 32-bit immediates |
| `rf_wdata_sel_o`, `rf_we_o` | `rf_wdata_sel`, `rf_we_dec` |
| `rf_raddr_a_o`, `rf_raddr_b_o`, `rf_waddr_o` | `rf_raddr_a_o`, `rf_raddr_b_o`, `rf_waddr_id_o` |
| `rf_ren_a_o`, `rf_ren_b_o` | `rf_ren_a_dec`, `rf_ren_b_dec` |
| `alu_operator_o` | `alu_operator_ex_o` |
| `alu_op_a_mux_sel_o`, `alu_op_b_mux_sel_o`, `alu_multicycle_o` | `alu_op_a_mux_sel_dec` (2 bits), `alu_op_b_mux_sel_dec` (1 bit), `alu_multicycle_dec` |
| `mult_en_o`, `div_en_o` | `mult_en_dec`, `div_en_dec` |
| `mult_sel_o`, `div_sel_o` | `mult_sel_ex_o`, `div_sel_ex_o` |
| `multdiv_operator_o`, `multdiv_signed_mode_o` | `multdiv_operator_ex_o`, `multdiv_signed_mode_ex_o` |
| `csr_access_o`, `csr_op_o`, `csr_addr_o` | same-named stage outputs |
| `data_req_o`, `data_we_o`, `data_type_o`, `data_sign_extension_o` | `lsu_req_dec`, `lsu_we_o`, `lsu_type_o`, `lsu_sign_ext_o` |

### `ibex_controller`

Parameters passed: WritebackStage, BranchPredictor, MemECC.

| Controller port(s) | Connection |
|---|---|
| `illegal_insn_i` | `illegal_insn_o` (the combined signal, not the decoder's) |
| `ecall_insn_i`, `mret_insn_i`, `dret_insn_i`, `wfi_insn_i`, `ebrk_insn_i` | decoder flags |
| `csr_pipe_flush_i` | `csr_pipe_flush` (below) |
| `instr_i`, `instr_compressed_i` | `instr_rdata_i`, `instr_rdata_c_i` |
| `load_err_i`, `store_err_i` | `lsu_load_err_i`, `lsu_store_err_i` |
| `mem_resp_intg_err_i` | `lsu_load_resp_intg_err_i` OR `lsu_store_resp_intg_err_i` |
| `irq_nm_ext_i` | `irq_nm_i` |
| `branch_set_i`, `branch_not_set_i`, `jump_set_i` | `branch_set`, `branch_not_set`, `jump_set` |
| `stall_id_i`, `stall_wb_i` | `stall_id`, `stall_wb` |
| `controller_run_o`, `flush_id_o`, `wb_exception_o`, `id_exception_o` | internal `controller_run`, `flush_id`, `wb_exception`, `id_exception` |
| all other ports (`clk_i`, `rst_ni`, `ctrl_busy_o`, `instr_valid_i`, `instr_is_compressed_i`, `instr_gets_expanded_i`, `instr_bp_taken_i`, `instr_fetch_err_i`, `instr_fetch_err_plus2_i`, `pc_id_i`, `instr_valid_clear_o`, `id_in_ready_o`, `instr_exec_i`, `instr_req_o`, `pc_set_o`, `pc_mux_o`, `nt_branch_mispredict_o`, `exc_pc_mux_o`, `exc_cause_o`, `lsu_addr_last_i`, `csr_mstatus_mie_i`, `irq_pending_i`, `irqs_i`, `nmi_mode_o`, `csr_save_*`, `csr_restore_*`, `csr_mtval_o`, `priv_mode_i`, `debug_*`, `trigger_match_i`, `ready_wb_i`, `perf_jump_o`, `perf_tbranch_o`) | same-named stage ports |

## Behaviour

### Legality and CSR flush

- `illegal_insn_o` = `instr_valid_i` AND (`illegal_insn_dec` OR `illegal_csr_insn_i` OR (`dret_insn_dec` AND NOT `debug_mode_o`) OR (`priv_mode_i` ≠ 3 AND (`mret_insn_dec` OR (`csr_mstatus_tw_i` AND `wfi_insn_dec`)))).
- `csr_pipe_flush` = `csr_op_en_o` AND `csr_op_o` ∈ {1, 2, 3} AND `csr_addr_o` ∉ {0x340, 0x341}.

### Register reads, hazards and forwarding

- `rf_ren_a_o` = `instr_valid_i` AND NOT `instr_fetch_err_i` AND NOT `illegal_insn_o` AND `rf_ren_a_dec`. `rf_ren_b_o` is the same using `rf_ren_b_dec`.
- `rf_rd_a_wb_match_o` = (`rf_waddr_wb_i` == `rf_raddr_a_o`) AND (`rf_raddr_a_o` ≠ 0). Likewise for B. These are not gated by instruction validity or `rf_write_wb_i`.
- Forwarded operand A (`rdA`) = `rf_wdata_fwd_wb_i` if match A AND `rf_write_wb_i`, else `rf_rdata_a_i`. `rdB` is defined likewise.
- `stall_ld_hz` = `outstanding_load_wb_i` AND ((match A AND `rf_ren_a_o`) OR (match B AND `rf_ren_b_o`)).
- `lsu_wdata_o` = `multdiv_operand_b_ex_o` = `rdB`.
- `multdiv_operand_a_ex_o` = `rdA`.

### Operand muxes

When `lsu_addr_incr_req_i` = 1, it overrides three decoder selects: ALU A select = 1, ALU B select = 1, immediate-B select = 6. It does not affect the immediate-A select or the branch-target selects.

`alu_operand_a_ex_o` by effective A select:

| Select | Value |
|---|---|
| 0 | `rdA` |
| 1 | `lsu_addr_last_i` |
| 2 | `pc_id_i` |
| 3 | immediate A: zimm_rs1 if imm-A select = 0, otherwise 0 |

`alu_operand_b_ex_o` is immediate B if the effective B select = 1, else `rdB`.

Let `INC` = 2 if `instr_is_compressed_i`, else 4 (32-bit values).

| 3-bit select | Immediate B (main ALU) | `bt_b_operand_o` (decoder `bt_b` select) |
|---|---|---|
| 0 | I immediate | I immediate |
| 1 | S immediate | INC |
| 2 | 4 | B immediate |
| 3 | U immediate | INC |
| 4 | 4 | J immediate |
| 5 | INC | INC |
| 6 | 4 | INC |
| 7 | 4 | INC |

`bt_a_operand_o` is `rdA` if the decoder's `bt_a` select = 0. For 1, 2 and 3 it is `pc_id_i`.

### Intermediate value registers

- `imd_val_q` is 68 bits and drives `imd_val_q_ex_o` directly (a registered output).
- Both halves reset to 0.
- `imd_val_we_ex_i[0]` loads bits [67:34] from `imd_val_d_ex_i[67:34]`.
- `imd_val_we_ex_i[1]` loads bits [33:0] from `imd_val_d_ex_i[33:0]`.
- Note the reversed index-to-position order. The two writes are independent and are not gated by any stall or valid signal.

### Execution qualifiers

- `outstanding_mem` = (`outstanding_load_wb_i` OR `outstanding_store_wb_i`) AND NOT `lsu_resp_valid_i`.
- `instr_kill` = `instr_fetch_err_i` OR `wb_exception` OR `id_exception` OR NOT `controller_run`.
- `instr_executing_spec` = `instr_valid_i` AND NOT `instr_fetch_err_i` AND `controller_run` AND NOT `stall_ld_hz`.
- `instr_executing` = `instr_valid_i` AND NOT `instr_kill` AND NOT `stall_ld_hz` AND NOT `outstanding_mem`.
- `stall_mem` = `instr_valid_i` AND (`outstanding_mem` OR (`lsu_req_dec` AND NOT `lsu_req_done_i`)).
- `multicycle_done` = NOT `stall_mem` if `lsu_req_dec`, else `ex_valid_i`.

Note that `illegal_insn_o` does not directly gate `instr_executing`. The controller handles it.

### ID FSM

There are two states, FIRST (reset) and MULTI. The state register loads its next state **only when `instr_executing` = 1**; otherwise it holds, including across flushes and invalid cycles. The next state and the outputs below are computed using `instr_executing_spec`.

Defaults (these apply whenever `instr_executing_spec` = 0, and wherever a row says nothing else): next state = current state; `rf_we_raw` = `rf_we_dec`; all four FSM stalls (`stall_multdiv`, `stall_jump`, `stall_branch`, `stall_alu`), `branch_set_raw`, `jump_set_raw` and `perf_branch_o` are 0.

**FIRST state, with `instr_executing_spec` = 1.** Only the first matching row applies. The priority matters, because the two instruction inputs are independent under random stimulus and so several decoder flags can be set at once.

| Priority / condition | Effect |
|---|---|
| 1. `lsu_req_dec` | next = MULTI if NOT `lsu_req_done_i`, else FIRST |
| 2. `mult_en_dec` OR `div_en_dec` | if NOT `ex_valid_i`: next = MULTI, `rf_we_raw` = 0, `stall_multdiv` = 1; else defaults |
| 3. `branch_in_dec` | next = MULTI if `data_ind_timing_i`, else FIRST; `stall_branch` = `data_ind_timing_i`; `branch_set_raw` = `branch_decision_i` OR `data_ind_timing_i`; `perf_branch_o` = 1 |
| 4. `jump_in_dec` | next = FIRST; no stall; `jump_set_raw` = `jump_set_dec` |
| 5. `alu_multicycle_dec` | `stall_alu` = 1, next = MULTI, `rf_we_raw` = 0 |
| otherwise | next = FIRST |

`data_ind_timing_i` therefore matters even though DataIndTiming = 0. `branch_set_raw` is combinational (not flopped) in this configuration. `branch_not_set` is always 0.

**MULTI state, with `instr_executing_spec` = 1.**
- If multiply or divide is decoded, `rf_we_raw` = `rf_we_dec` AND `ex_valid_i`. Otherwise it is `rf_we_dec`.
- If `multicycle_done` AND `ready_wb_i`: next = FIRST, with no stalls.
- Otherwise it stays in MULTI, with `stall_multdiv` = (`mult_en_dec` OR `div_en_dec`), `stall_branch` = `branch_in_dec`, and `stall_jump` = `jump_in_dec`. These can be set together.
- `stall_alu`, `branch_set_raw`, `jump_set_raw` and `perf_branch_o` are 0 in MULTI.

`instr_first_cycle` = `instr_first_cycle_id_o` = `instr_valid_i` AND state is FIRST.

### Branch/jump set suppression

- One flop, `branch_jump_set_done_q`, resets to 0 and updates every cycle.
- Its next value is (`branch_set_raw` OR `jump_set_raw` OR `branch_jump_set_done_q`) AND NOT `instr_valid_clear_o`. The clear therefore wins.
- `branch_set` = `branch_set_raw` AND NOT `branch_jump_set_done_q`.
- `jump_set` = `jump_set_raw` AND NOT `branch_jump_set_done_q`.

### Completion, writeback and enables

| Signal | Function |
|---|---|
| `stall_id` | OR of `stall_ld_hz`, `stall_mem`, `stall_multdiv`, `stall_jump`, `stall_branch`, `stall_alu` |
| `en_wb_o` | NOT `stall_id` AND NOT `flush_id` AND `instr_executing` |
| `instr_id_done_o` | `en_wb_o` AND `ready_wb_i` |
| `stall_wb` | `en_wb_o` AND NOT `ready_wb_i` |
| `lsu_req_o` | `instr_executing` AND NOT `outstanding_mem` AND `lsu_req_dec` |
| `mult_en_ex_o`, `div_en_ex_o` | `instr_executing` AND the respective `_dec` enable |
| `csr_op_en_o` | `csr_access_o` AND `instr_executing` AND `instr_id_done_o` |
| `rf_we_id_o` | `rf_we_raw` AND `instr_executing` AND NOT `illegal_csr_insn_i` |
| `rf_wdata_id_o` | `csr_rdata_i` if `rf_wdata_sel` = 1, else `result_ex_i` |
| `multdiv_ready_id_o` | `ready_wb_i` |
| `instr_type_wb_o` | 2 if NOT `lsu_req_dec`; else 1 if `lsu_we_o`; else 0 |
| `expecting_load_resp_o`, `expecting_store_resp_o` | constant 0 |
| `nt_branch_addr_o` | constant 0 |

`lsu_we_o`, `lsu_type_o`, `lsu_sign_ext_o`, `alu_operator_ex_o`, the multdiv operator, signed mode and selects, the CSR decode outputs and the register addresses are ungated decoder outputs.

### Performance outputs

- `perf_dside_wait_o` = `instr_valid_i` AND NOT `instr_kill` AND (`outstanding_mem` OR `stall_ld_hz`).
- `perf_mul_wait_o` = `stall_multdiv` AND `mult_en_dec`.
- `perf_div_wait_o` = `stall_multdiv` AND `div_en_dec`.
- `perf_branch_o` comes from the FSM. `perf_jump_o` and `perf_tbranch_o` come from the controller.
- `instr_perf_count_id_o` is 1 only if all of the following are false: `ebrk_insn`, `ecall_insn_dec`, `illegal_insn_dec`, `illegal_csr_insn_i`, `instr_fetch_err_i`, `minstret_write`, and `instr_gets_expanded_i` ∈ {1, 2}.
  - `minstret_write` = `csr_access_o` AND `csr_op_o` ∈ {1, 2, 3} AND `csr_addr_o` ∈ {0xB02, 0xB82}.
  - It does not depend on `instr_valid_i`, nor on the DRET or user-mode illegality terms.

## Timing

- Apart from `imd_val_q_ex_o` and the state inside the submodules, outputs are combinational from inputs and the stage's registers.
- A single-cycle instruction completes (`en_wb_o`) in the same cycle it executes, provided there is no stall or flush.
- A load or store with no older access outstanding raises `lsu_req_o` and stalls until `lsu_req_done_i`. It can complete in that same cycle. If it entered MULTI, it returns to FIRST when `stall_mem` = 0 and `ready_wb_i` = 1 while executing.
- Multiply/divide completes in the first cycle if `ex_valid_i` is already high. Otherwise it waits in MULTI for `ex_valid_i` and `ready_wb_i`.
- An ALU multicycle instruction takes at least two cycles.
- A branch pulses `branch_set` in its first cycle if taken, or always when `data_ind_timing_i` is set; in the latter case it takes at least two cycles. A jump pulses `jump_set` from the decoder's `jump_set_dec`.

## Corner cases

- `instr_executing_spec` can be 1 while `instr_executing` is 0 (writeback or ID exception, or outstanding memory). The FSM combinational outputs, including `perf_branch_o` and the set signals, are then active, and `branch_jump_set_done_q` records them, but the state does not advance.
- A flush does not stop the FSM state from updating if `instr_executing` is 1.
- In FIRST with `ready_wb_i` = 0, a single-cycle instruction can still assert `en_wb_o`. `instr_id_done_o` is then 0 and `stall_wb` is 1.
- With `rst_ni` low, the stage registers are held at their reset values while the combinational logic keeps responding to inputs.

## Where it is used

`design/ibex_core.v`, module `ibex_core`, instantiates this module as `id_stage_i` and passes all eight parameters through under the same names. The connections covered here are:

| Ports | Core nets |
|---|---|
| `clk_i`, `rst_ni` | same names |
| `ctrl_busy_o`, `illegal_insn_o` | `ctrl_busy`, `illegal_insn_id` |
| `instr_valid_i`, `instr_rdata_i`, `instr_rdata_alu_i`, `instr_rdata_c_i` | `instr_valid_id`, `instr_rdata_id`, `instr_rdata_alu_id`, `instr_rdata_c_id` |
| `instr_is_compressed_i`, `instr_gets_expanded_i`, `instr_bp_taken_i` | `instr_is_compressed_id`, `instr_gets_expanded_id`, `instr_bp_taken_id` |
| `branch_decision_i`, `instr_exec_i`, `instr_req_o` | `branch_decision`, `instr_exec`, `instr_req_int` |
| `instr_first_cycle_id_o`, `instr_valid_clear_o`, `id_in_ready_o`, `icache_inval_o` | `instr_first_cycle_id`, `instr_valid_clear`, `id_in_ready`, `icache_inval` |
| `pc_set_o`, `pc_mux_o`, `nt_branch_mispredict_o`, `nt_branch_addr_o` | `pc_set`, `pc_mux_id`, `nt_branch_mispredict`, `nt_branch_addr` |
| `exc_pc_mux_o`, `exc_cause_o` | `exc_pc_mux_id`, `exc_cause` |
| `instr_fetch_err_i`, `instr_fetch_err_plus2_i`, `illegal_c_insn_i`, `pc_id_i` | `instr_fetch_err`, `instr_fetch_err_plus2`, `illegal_c_insn_id`, `pc_id` |
| `ex_valid_i`, `lsu_resp_valid_i` | `ex_valid`, `lsu_resp_valid` |
| ALU, intermediate-value, branch-target and multdiv ports | core nets named after the port without the `_i`/`_o` suffix (e.g. `alu_operator_ex`, `imd_val_q_ex`, `bt_a_operand`, `multdiv_ready_id`) |
| `csr_access_o`, `csr_op_o`, `csr_addr_o` | `csr_access`, `csr_op`, `csr_addr` |

The connections for the remaining ports (CSR controls, LSU, interrupt, debug, register file, writeback and performance) are not reproduced here. See the rest of that instantiation in `design/ibex_core.v`; their roles are as listed under Ports.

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
