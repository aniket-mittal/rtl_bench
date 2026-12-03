# Implement `cv32e40p_ex_stage` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_ex_stage`, removed. `cv32e40p_ex_stage.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_ex_stage` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `COREV_PULP = 1`, `FPU = 0`, `APU_NARGS_CPU = 3`, `APU_WOP_CPU = 6`, `APU_NDSFLAGS_CPU = 15`, `APU_NUSFLAGS_CPU = 5` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_ex_stage` is the execute stage of the CV32E40P core. It:

- produces integer ALU, multiplier or CSR results on the ALU register-file write/forwarding port;
- supplies the branch decision and jump target;
- carries a load's destination register into write-back, where load data is written on a second port;
- generates the stage's ready/valid stall signals.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `COREV_PULP` | PULP extensions; affects the "power" write enables as described below | 1 |
| `FPU` | 1 attaches an FPU/APU path. Only 0 is in scope | 0 |
| `APU_NARGS_CPU` | Number of 32-bit APU operands | 3 |
| `APU_WOP_CPU` | APU opcode width | 6 |
| `APU_NDSFLAGS_CPU` | APU downstream flag width (no effect here) | 15 |
| `APU_NUSFLAGS_CPU` | APU upstream (status) flag width | 5 |

## Ports

- **Clock/reset:** `clk` (rising edge); `rst_n` (asynchronous, active low).
- **ALU request:** `alu_en_i`, `alu_operator_i`, `alu_operand_a_i`/`b`/`c`, `bmask_a_i`, `bmask_b_i`, `imm_vec_ext_i`, `alu_vec_mode_i`, `alu_is_clpx_i`, `alu_is_subrot_i`, `alu_clpx_shift_i`.
- **Multiplier request:** `mult_en_i`, all other `mult_*_i` ports, and status output `mult_multicycle_o`.
- **LSU/memory:** `lsu_en_i` (LSU instruction in EX), `lsu_ready_ex_i` (LSU's EX part is done), `lsu_err_i`, `lsu_rdata_i`, `data_req_i`, `data_rvalid_i`, `data_misaligned_i`, `data_misaligned_ex_i`.
- **CSR:** `csr_access_i`, `csr_rdata_i`.
- **Destinations:** `regfile_alu_we_i`/`regfile_alu_waddr_i` (EX-result destination); `regfile_we_i`/`regfile_waddr_i` (load destination, written in WB).
- **Write-back outputs:** `regfile_*_wb_o` (load port); `regfile_alu_*_fw_o` (EX port and forwarding).
- **Control:** `branch_in_ex_i`, `branch_decision_o`, `jump_target_o`, `ctrl_transfer_insn_in_dec_i`, `is_decoding_i`, `ex_ready_o`, `ex_valid_o`, `wb_ready_i`.
- **APU/FPU:** `apu_*` and `fpu_*`.

## Behaviour and timing contract

### Arithmetic units: function and readiness

The ALU and multiplier arithmetic is too large to restate here. The normative definitions are the core's existing ALU and multiplier, in the read-only design (`cv32e40p_alu`, `cv32e40p_mult`). Your outputs must match their port behaviour cycle for cycle:

- Each receives the correspondingly named request inputs, its enable (`alu_en_i` or `mult_en_i`), `clk` and `rst_n`.
- For both, the "downstream ready/accept" condition is this module's `ex_ready_o`, including when it is high only because of `branch_in_ex_i`.
- Each definition yields a 32-bit result and a ready (not busy) indication. The ALU also yields a comparison result, and the multiplier a multicycle indication.

Below, "ALU ready" and "multiplier ready" mean those indications. Multi-cycle operations (division/remainder, high-half multiply) can hold them low for several cycles. They depend on history, so do not assume they are high just because the enable is currently low.

### Combinational outputs

- `branch_decision_o` is the ALU comparison result, not gated by `alu_en_i` or `branch_in_ex_i`.
- `jump_target_o` = `alu_operand_c_i`, always.
- `mult_multicycle_o` is the multiplier's multicycle indication.
- `ex_ready_o` = (ALU ready AND multiplier ready AND `lsu_ready_ex_i` AND `wb_ready_i`) OR `branch_in_ex_i`.
- `ex_valid_o` = (`alu_en_i` OR `mult_en_i` OR `csr_access_i` OR `lsu_en_i`) AND ALU ready AND multiplier ready AND `lsu_ready_ex_i` AND `wb_ready_i`. `branch_in_ex_i` does not force it, and `apu_en_i` alone does not raise it.

### EX result port (combinational)

- `regfile_alu_waddr_fw_o` = `regfile_alu_waddr_i`, always.
- `regfile_alu_we_fw_o` = `regfile_alu_we_i` AND NOT `apu_en_i`.
- `regfile_alu_we_fw_power_o` (with `COREV_PULP` = 1) = `regfile_alu_we_fw_o` AND ALU ready AND multiplier ready AND `lsu_ready_ex_i`. It does not include `wb_ready_i`. With `COREV_PULP` = 0 it equals `regfile_alu_we_fw_o`.
- `regfile_alu_wdata_fw_o` is selected by priority:
  1. `csr_access_i`: `csr_rdata_i`.
  2. Otherwise `mult_en_i`: multiplier result.
  3. Otherwise `alu_en_i`: ALU result.
  4. Otherwise zero.

  The data selection does not depend on write enables, readiness or `apu_en_i`.

### Load write-back port

- `regfile_we_wb_o` changes only on clock edges or reset. It equals the value of (`ex_valid_o` AND `regfile_we_i` AND NOT `lsu_err_i`) at the most recent rising edge, out of reset, at which `wb_ready_i` was 1. It is 0 if there has been no such edge since reset. While `wb_ready_i` is 0 it holds. An accepting edge with no valid load write clears it.
- `regfile_waddr_wb_o` equals `regfile_waddr_i` as sampled at the most recent rising edge since reset where `ex_valid_o`, `regfile_we_i` and NOT `lsu_err_i` were all true. Otherwise it holds, even after the write enable drops. It is 0 if there has been no such edge.
- `regfile_wdata_wb_o` = `lsu_rdata_i`, combinationally and always.
- `regfile_we_wb_power_o` (with `COREV_PULP` = 1) = `regfile_we_wb_o` AND NOT `data_misaligned_ex_i` AND `wb_ready_i`, using the current inputs. With `COREV_PULP` = 0 it equals `regfile_we_wb_o`.

The latency from an accepted load to its write enable and address is therefore one edge. Back-to-back accepted loads update on every edge.

### Reset

While `rst_n` is 0, `regfile_we_wb_o`, `regfile_we_wb_power_o` and `regfile_waddr_wb_o` are 0, taking effect asynchronously. ALU and multiplier history is also reset. Other outputs keep following their combinational definitions.

### APU outputs with `FPU` = 0

These are constant: `apu_ready_wb_o` = 1. All of the following are 0 (all bits): `apu_req_o`, `apu_operands_o`, `apu_op_o`, `apu_busy_o`, `apu_read_dep_o`, `apu_read_dep_for_jalr_o`, `apu_write_dep_o`, `apu_perf_type_o`, `apu_perf_cont_o`, `apu_perf_wb_o`, `fpu_fflags_we_o`, `fpu_fflags_o`.

All APU inputs are ignored, except that `apu_en_i` still suppresses both EX-port write enables. `is_decoding_i`, `data_req_i`, `data_rvalid_i`, `data_misaligned_i` and `ctrl_transfer_insn_in_dec_i` have no effect.

## Port encodings

| `mult_operator_i` | Operation |
|---|---|
| 0 | MAC32 |
| 1 | MSU32 |
| 2 | MUL_I |
| 3 | MUL_IR |
| 4 | DOT8 |
| 5 | DOT16 |
| 6 | MULH (multi-cycle) |
| 7 | unused; behaviour as in the multiplier definition |

For `alu_operator_i`, the division group is DIVU = 48, DIV = 49, REMU = 50 and REM = 51. All other values, including unused ones, and the vector, immediate and complex-number fields follow the ALU definition and `cv32e40p_pkg`.

`ctrl_transfer_insn_in_dec_i` = 2 means JALR (irrelevant when `FPU` = 0).

## Corner cases

- Several of `alu_en_i`, `mult_en_i` and `csr_access_i` may be high together. Only the data priority above applies, and both arithmetic units still see their own enables.
- `branch_in_ex_i` = 1 forces `ex_ready_o` high even if a unit, the LSU or WB is not ready. It does not change `ex_valid_o`, the power enables or the load write-back update rule.
- `lsu_err_i` on an accepting edge clears `regfile_we_wb_o` and leaves `regfile_waddr_wb_o` unchanged.
- `lsu_en_i` is not required for a load destination to be captured. Any source of `ex_valid_o` with `regfile_we_i` suffices.

## Where it is used

It is instantiated once, as `ex_stage_i` in `design/cv32e40p_core.v` (module `cv32e40p_core`).

- `clk` is the core's `clk`, and `rst_n` is `rst_ni`.
- ALU, multiplier and APU request fields come from the ID stage's EX-side signals (`*_ex`).
- `data_req_i` is the core's `data_req_o`, and `data_rvalid_i` is the data-memory response.
- `data_misaligned_ex_i` and `data_misaligned_i` come from `data_misaligned_ex` and `data_misaligned`.
- `ctrl_transfer_insn_in_dec_i` and the APU register-dependency inputs come from decode.
- The remaining LSU, CSR, destination and handshake inputs connect to the corresponding ID-stage, load/store, CSR and write-back logic of the core.

---

## Files

Edit: `cv32e40p_ex_stage.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_ex_stage`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `alu_operator_i` | in | 7 |  |
| `alu_operand_a_i` | in | 32 |  |
| `alu_operand_b_i` | in | 32 |  |
| `alu_operand_c_i` | in | 32 |  |
| `alu_en_i` | in | 1 |  |
| `bmask_a_i` | in | 5 |  |
| `bmask_b_i` | in | 5 |  |
| `imm_vec_ext_i` | in | 2 |  |
| `alu_vec_mode_i` | in | 2 |  |
| `alu_is_clpx_i` | in | 1 |  |
| `alu_is_subrot_i` | in | 1 |  |
| `alu_clpx_shift_i` | in | 2 |  |
| `mult_operator_i` | in | 3 |  |
| `mult_operand_a_i` | in | 32 |  |
| `mult_operand_b_i` | in | 32 |  |
| `mult_operand_c_i` | in | 32 |  |
| `mult_en_i` | in | 1 |  |
| `mult_sel_subword_i` | in | 1 |  |
| `mult_signed_mode_i` | in | 2 |  |
| `mult_imm_i` | in | 5 |  |
| `mult_dot_op_a_i` | in | 32 |  |
| `mult_dot_op_b_i` | in | 32 |  |
| `mult_dot_op_c_i` | in | 32 |  |
| `mult_dot_signed_i` | in | 2 |  |
| `mult_is_clpx_i` | in | 1 |  |
| `mult_clpx_shift_i` | in | 2 |  |
| `mult_clpx_img_i` | in | 1 |  |
| `data_req_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_misaligned_ex_i` | in | 1 |  |
| `data_misaligned_i` | in | 1 |  |
| `ctrl_transfer_insn_in_dec_i` | in | 2 |  |
| `apu_en_i` | in | 1 |  |
| `apu_op_i` | in | 6 |  |
| `apu_lat_i` | in | 2 |  |
| `apu_operands_i` | in | 96 |  |
| `apu_waddr_i` | in | 6 |  |
| `apu_flags_i` | in | 5 |  |
| `apu_read_regs_i` | in | 18 |  |
| `apu_read_regs_valid_i` | in | 3 |  |
| `apu_write_regs_i` | in | 12 |  |
| `apu_write_regs_valid_i` | in | 2 |  |
| `apu_gnt_i` | in | 1 |  |
| `apu_rvalid_i` | in | 1 |  |
| `apu_result_i` | in | 32 |  |
| `lsu_en_i` | in | 1 |  |
| `lsu_rdata_i` | in | 32 |  |
| `branch_in_ex_i` | in | 1 |  |
| `regfile_alu_waddr_i` | in | 6 |  |
| `regfile_alu_we_i` | in | 1 |  |
| `regfile_we_i` | in | 1 |  |
| `regfile_waddr_i` | in | 6 |  |
| `csr_access_i` | in | 1 |  |
| `csr_rdata_i` | in | 32 |  |
| `is_decoding_i` | in | 1 |  |
| `lsu_ready_ex_i` | in | 1 |  |
| `lsu_err_i` | in | 1 |  |
| `wb_ready_i` | in | 1 |  |
| `mult_multicycle_o` | out | 1 | |
| `fpu_fflags_we_o` | out | 1 | |
| `fpu_fflags_o` | out | 5 | |
| `apu_read_dep_o` | out | 1 | |
| `apu_read_dep_for_jalr_o` | out | 1 | |
| `apu_write_dep_o` | out | 1 | |
| `apu_perf_type_o` | out | 1 | |
| `apu_perf_cont_o` | out | 1 | |
| `apu_perf_wb_o` | out | 1 | |
| `apu_busy_o` | out | 1 | |
| `apu_ready_wb_o` | out | 1 | |
| `apu_req_o` | out | 1 | |
| `apu_operands_o` | out | 96 | |
| `apu_op_o` | out | 6 | |
| `regfile_waddr_wb_o` | out | 6 | |
| `regfile_we_wb_o` | out | 1 | |
| `regfile_we_wb_power_o` | out | 1 | |
| `regfile_wdata_wb_o` | out | 32 | |
| `regfile_alu_waddr_fw_o` | out | 6 | |
| `regfile_alu_we_fw_o` | out | 1 | |
| `regfile_alu_we_fw_power_o` | out | 1 | |
| `regfile_alu_wdata_fw_o` | out | 32 | |
| `jump_target_o` | out | 32 | |
| `branch_decision_o` | out | 1 | |
| `ex_ready_o` | out | 1 | |
| `ex_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_ex_stage.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
