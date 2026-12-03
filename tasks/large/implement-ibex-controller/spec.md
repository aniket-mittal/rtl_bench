# Implement `ibex_controller` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_controller`, removed. `ibex_controller.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_controller` is used.

It is instantiated in `design/ibex_id_stage.v` (module `ibex_id_stage`).

Graded at parameter values: `WritebackStage = 1'b1`, `BranchPredictor = 1'b0`, `MemECC = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

Bash{"command":"ls . design 2>/dev/null | head -50; f=design/ibex_id_stage.v; [ -f $f ] && grep -nE 'controller_i|debug_single_step|debug_ebreak|trigger_match|stall_id|stall_wb|flush_id|ready_wb|perf_jump|perf_tbranch|branch_set|branch_not_set|jump_set|csr_pipe_flush|ebrk_insn|illegal_insn_o|controller_run|instr_exec|wb_exception|id_exception|mem_resp_intg_err|instr_valid_clear|id_in_ready' $f","description":"Inspect instantiation context in ibex_id_stage"}

result
.:

---

## Files

Edit: `ibex_controller.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_controller`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `illegal_insn_i` | in | 1 |  |
| `ecall_insn_i` | in | 1 |  |
| `mret_insn_i` | in | 1 |  |
| `dret_insn_i` | in | 1 |  |
| `wfi_insn_i` | in | 1 |  |
| `ebrk_insn_i` | in | 1 |  |
| `csr_pipe_flush_i` | in | 1 |  |
| `instr_valid_i` | in | 1 |  |
| `instr_i` | in | 32 |  |
| `instr_compressed_i` | in | 16 |  |
| `instr_is_compressed_i` | in | 1 |  |
| `instr_gets_expanded_i` | in | 2 |  |
| `instr_bp_taken_i` | in | 1 |  |
| `instr_fetch_err_i` | in | 1 |  |
| `instr_fetch_err_plus2_i` | in | 1 |  |
| `pc_id_i` | in | 32 |  |
| `instr_exec_i` | in | 1 |  |
| `lsu_addr_last_i` | in | 32 |  |
| `load_err_i` | in | 1 |  |
| `store_err_i` | in | 1 |  |
| `mem_resp_intg_err_i` | in | 1 |  |
| `branch_set_i` | in | 1 |  |
| `branch_not_set_i` | in | 1 |  |
| `jump_set_i` | in | 1 |  |
| `csr_mstatus_mie_i` | in | 1 |  |
| `irq_pending_i` | in | 1 |  |
| `irqs_i` | in | 18 |  |
| `irq_nm_ext_i` | in | 1 |  |
| `debug_req_i` | in | 1 |  |
| `debug_single_step_i` | in | 1 |  |
| `debug_ebreakm_i` | in | 1 |  |
| `debug_ebreaku_i` | in | 1 |  |
| `trigger_match_i` | in | 1 |  |
| `priv_mode_i` | in | 2 |  |
| `stall_id_i` | in | 1 |  |
| `stall_wb_i` | in | 1 |  |
| `ready_wb_i` | in | 1 |  |
| `ctrl_busy_o` | out | 1 | |
| `instr_valid_clear_o` | out | 1 | |
| `id_in_ready_o` | out | 1 | |
| `controller_run_o` | out | 1 | |
| `instr_req_o` | out | 1 | |
| `pc_set_o` | out | 1 | |
| `pc_mux_o` | out | 3 | |
| `nt_branch_mispredict_o` | out | 1 | |
| `exc_pc_mux_o` | out | 2 | |
| `exc_cause_o` | out | 7 | |
| `wb_exception_o` | out | 1 | |
| `id_exception_o` | out | 1 | |
| `nmi_mode_o` | out | 1 | |
| `debug_cause_o` | out | 3 | |
| `debug_csr_save_o` | out | 1 | |
| `debug_mode_o` | out | 1 | |
| `debug_mode_entering_o` | out | 1 | |
| `csr_save_if_o` | out | 1 | |
| `csr_save_id_o` | out | 1 | |
| `csr_save_wb_o` | out | 1 | |
| `csr_restore_mret_id_o` | out | 1 | |
| `csr_restore_dret_id_o` | out | 1 | |
| `csr_save_cause_o` | out | 1 | |
| `csr_mtval_o` | out | 32 | |
| `flush_id_o` | out | 1 | |
| `perf_jump_o` | out | 1 | |
| `perf_tbranch_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_controller.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
