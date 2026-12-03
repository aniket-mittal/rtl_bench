# Implement `cv32e40p_ex_stage` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_ex_stage`, removed. `cv32e40p_ex_stage.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_ex_stage` is used and which submodules you can instantiate (`cv32e40p_alu`, `cv32e40p_apu_disp`, `cv32e40p_mult`).

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `COREV_PULP = 1`, `FPU = 0`, `APU_NARGS_CPU = 3`, `APU_WOP_CPU = 6`, `APU_NDSFLAGS_CPU = 15`, `APU_NUSFLAGS_CPU = 5` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_ex_stage` is the execute stage of the CV32E40P RISC-V core. It:

- instantiates the ALU and the multiplier;
- selects the result for the ALU register-file write / forwarding port (ALU, multiplier or CSR data);
- passes the branch decision and jump target to the fetch side;
- holds a small EX/WB pipeline register (load write enable and destination address) that drives the LSU register-file write port;
- generates the EX stage `ready` and `valid` handshake signals.

An optional APU/FPU dispatcher exists only when `FPU == 1`. It is **not** present at the graded configuration.

## Parameters

| Name | Graded value | Meaning |
|---|---|---|
| `COREV_PULP` | 1 | PULP extensions. In this module it only selects how the two `*_we_*_power_o` write enables are gated (see below). With value 0 they would equal the corresponding non-power enables. |
| `FPU` | 0 | When 1, an APU dispatcher and result buffering are generated. When 0, all APU/FPU behaviour is tied off. Only 0 is graded. |
| `APU_NARGS_CPU` | 3 | Number of 32-bit APU operands. |
| `APU_WOP_CPU` | 6 | APU opcode width. |
| `APU_NDSFLAGS_CPU` | 15 | APU downstream flag width. Unused in this module. |
| `APU_NUSFLAGS_CPU` | 5 | APU upstream (FP exception) flag width. |

Everything below describes `FPU = 0` and `COREV_PULP = 1`.

## Ports

- **Clock and reset:** `clk` (rising edge) and `rst_n` (asynchronous, active low).
- **ALU controls and data (from ID/EX):**
  - `alu_en_i`: ALU instruction valid.
  - `alu_operator_i`: ALU opcode.
  - `alu_operand_a_i`, `alu_operand_b_i`, `alu_operand_c_i`: operands. Operand c is also the jump/branch target.
  - `bmask_a_i`, `bmask_b_i`: bit-manipulation masks.
  - `imm_vec_ext_i`, `alu_vec_mode_i`: vector controls.
  - `alu_is_clpx_i`, `alu_is_subrot_i`, `alu_clpx_shift_i`: complex-number controls.
- **Multiplier:**
  - `mult_en_i`: multiply instruction valid.
  - `mult_operator_i`: multiply opcode.
  - `mult_operand_a_i`, `mult_operand_b_i`, `mult_operand_c_i`: operands.
  - `mult_sel_subword_i`, `mult_signed_mode_i`, `mult_imm_i`: subword, sign and immediate controls.
  - `mult_dot_op_a_i`, `mult_dot_op_b_i`, `mult_dot_op_c_i`, `mult_dot_signed_i`: dot-product operands and signedness.
  - `mult_is_clpx_i`, `mult_clpx_shift_i`, `mult_clpx_img_i`: complex-number controls.
  - `mult_multicycle_o`: the multiplier's multicycle indication.
- **LSU and data-interface status:**
  - `lsu_en_i`: load/store in EX.
  - `lsu_rdata_i`: load data for the WB write port.
  - `lsu_ready_ex_i`: the EX part of the LSU is done.
  - `lsu_err_i`: LSU error, which suppresses the pending load write.
  - `data_misaligned_ex_i`: misaligned access in EX.
  - `data_req_i`, `data_rvalid_i`, `data_misaligned_i`: used only by the FPU logic.
- **APU/FPU:**
  - Inputs: `apu_en_i`, `apu_op_i`, `apu_lat_i`, `apu_operands_i`, `apu_waddr_i`, `apu_flags_i`, `apu_read_regs_i`, `apu_read_regs_valid_i`, `apu_write_regs_i`, `apu_write_regs_valid_i`, `apu_gnt_i`, `apu_rvalid_i`, `apu_result_i`.
  - Outputs: `apu_read_dep_o`, `apu_read_dep_for_jalr_o`, `apu_write_dep_o`, `apu_perf_type_o`, `apu_perf_cont_o`, `apu_perf_wb_o`, `apu_busy_o`, `apu_ready_wb_o`, `apu_req_o`, `apu_operands_o`, `apu_op_o`, `fpu_fflags_we_o`, `fpu_fflags_o`.
- **Decode information:** `ctrl_transfer_insn_in_dec_i` and `is_decoding_i`, used only by the FPU logic.
- **Writeback requests from ID/EX:**
  - `regfile_alu_we_i`, `regfile_alu_waddr_i`: ALU-port write request and address.
  - `regfile_we_i`, `regfile_waddr_i`: LSU-port (load) write request and address, carried into WB.
  - `csr_access_i`, `csr_rdata_i`: CSR instruction and CSR read data.
- **WB (LSU) write port:** `regfile_we_wb_o`, `regfile_we_wb_power_o`, `regfile_waddr_wb_o`, `regfile_wdata_wb_o`.
- **ALU write / forwarding port:** `regfile_alu_we_fw_o`, `regfile_alu_we_fw_power_o`, `regfile_alu_waddr_fw_o`, `regfile_alu_wdata_fw_o`.
- **Branch:** `branch_in_ex_i` (branch in EX), `branch_decision_o`, `jump_target_o`.
- **Handshake:** `ex_ready_o` (EX can accept new data), `ex_valid_o` (EX completes and hands over this cycle), `wb_ready_i` (WB can accept).

## Submodules

Reuse the two existing modules, with instance names `alu_i` and `mult_i`. Define two internal ready signals, `alu_ready` and `mult_ready`, plus the ALU result, ALU comparison result and multiplier result.

### `cv32e40p_alu` (`alu_i`)

| Submodule port | Connected to |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `enable_i` | `alu_en_i` |
| `operator_i` | `alu_operator_i` |
| `operand_a_i`, `operand_b_i`, `operand_c_i` | `alu_operand_a_i`, `alu_operand_b_i`, `alu_operand_c_i` |
| `vector_mode_i` | `alu_vec_mode_i` |
| `bmask_a_i`, `bmask_b_i` | `bmask_a_i`, `bmask_b_i` |
| `imm_vec_ext_i` | `imm_vec_ext_i` |
| `is_clpx_i` | `alu_is_clpx_i` |
| `clpx_shift_i` | `alu_clpx_shift_i` |
| `is_subrot_i` | `alu_is_subrot_i` |
| `result_o` | internal ALU result |
| `comparison_result_o` | internal comparison result |
| `ready_o` | `alu_ready` |
| `ex_ready_i` | `ex_ready_o` (this module's final value) |

### `cv32e40p_mult` (`mult_i`)

| Submodule port | Connected to |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `enable_i` | `mult_en_i` |
| `operator_i` | `mult_operator_i` |
| `short_subword_i` | `mult_sel_subword_i` |
| `short_signed_i` | `mult_signed_mode_i` |
| `op_a_i`, `op_b_i`, `op_c_i` | `mult_operand_a_i`, `mult_operand_b_i`, `mult_operand_c_i` |
| `imm_i` | `mult_imm_i` |
| `dot_op_a_i`, `dot_op_b_i`, `dot_op_c_i` | `mult_dot_op_a_i`, `mult_dot_op_b_i`, `mult_dot_op_c_i` |
| `dot_signed_i` | `mult_dot_signed_i` |
| `is_clpx_i` | `mult_is_clpx_i` |
| `clpx_shift_i` | `mult_clpx_shift_i` |
| `clpx_img_i` | `mult_clpx_img_i` |
| `result_o` | internal multiplier result |
| `multicycle_o` | `mult_multicycle_o` |
| `mulh_active_o` | internal wire, unused when `FPU = 0` |
| `ready_o` | `mult_ready` |
| `ex_ready_i` | `ex_ready_o` |

The APU dispatcher `cv32e40p_apu_disp` is instantiated only for `FPU == 1` and is not needed for the graded configuration.

## Behaviour

### APU/FPU outputs (`FPU = 0`)

- `apu_ready_wb_o` is constant **1**.
- All of the following are constant 0, over their full widths: `apu_req_o`, `apu_operands_o` (all 96 bits), `apu_op_o`, `apu_busy_o`, `apu_read_dep_o`, `apu_read_dep_for_jalr_o`, `apu_write_dep_o`, `apu_perf_type_o`, `apu_perf_cont_o`, `apu_perf_wb_o`, `fpu_fflags_we_o`, `fpu_fflags_o`.
- No APU result, APU stall or writeback contention ever exists.
- All APU inputs other than `apu_en_i` have no effect. `data_req_i`, `data_rvalid_i`, `data_misaligned_i`, `ctrl_transfer_insn_in_dec_i` and `is_decoding_i` also have no effect.
- `apu_en_i` **still** matters for the ALU write port (below).

### Branch outputs (combinational)

- `branch_decision_o` is the ALU's `comparison_result_o`. It is not gated by `alu_en_i` or `branch_in_ex_i`.
- `jump_target_o` equals `alu_operand_c_i`, unconditionally.

### ALU write / forwarding port (combinational)

- `regfile_alu_we_fw_o` = `regfile_alu_we_i` AND NOT `apu_en_i`.
- `regfile_alu_we_fw_power_o` = `regfile_alu_we_i` AND NOT `apu_en_i` AND `mult_ready` AND `alu_ready` AND `lsu_ready_ex_i`. It does **not** include `wb_ready_i` or `branch_in_ex_i`.
- `regfile_alu_waddr_fw_o` = `regfile_alu_waddr_i`, always.
- `regfile_alu_wdata_fw_o` is chosen by this priority, highest first. The enables need not be one-hot, and the write enable does not affect the data.

| Condition | Data |
|---|---|
| `csr_access_i` | `csr_rdata_i` |
| else `mult_en_i` | multiplier result |
| else `alu_en_i` | ALU result |
| else | 32'h0 |

### EX/WB pipeline register (sequential)

There are two registers:

| Register | Width | Reset value |
|---|---|---|
| `regfile_we_lsu` | 1 | 0 |
| `regfile_waddr_lsu` | 6 | 0 |

Reset is asynchronous, on the falling edge of `rst_n`, and holds while `rst_n` is low.

On each rising `clk` edge out of reset:

1. If `ex_valid_o` is 1:
   - `regfile_we_lsu` takes `regfile_we_i` AND NOT `lsu_err_i`.
   - `regfile_waddr_lsu` takes `regfile_waddr_i` only if that same expression is 1. Otherwise it holds.
2. Else if `wb_ready_i` is 1: `regfile_we_lsu` is cleared to 0 and the address holds.
3. Else both registers hold.

### WB (LSU) write port (combinational from the registers and inputs)

- `regfile_we_wb_o` = `regfile_we_lsu`.
- `regfile_we_wb_power_o` = `regfile_we_lsu` AND NOT `data_misaligned_ex_i` AND `wb_ready_i`.
- `regfile_waddr_wb_o` = `regfile_waddr_lsu`, even when the write enable is 0.
- `regfile_wdata_wb_o` = `lsu_rdata_i`, always.

`lsu_err_i` affects these outputs only through the register update. It does not gate them combinationally.

### Handshake (combinational)

Let R = `alu_ready` AND `mult_ready` AND `lsu_ready_ex_i` AND `wb_ready_i`.

- `ex_ready_o` = R OR `branch_in_ex_i`.
- `ex_valid_o` = (`alu_en_i` OR `mult_en_i` OR `csr_access_i` OR `lsu_en_i`) AND R.

`apu_en_i` does not contribute to `ex_valid_o` when `FPU = 0`. `ex_valid_o` does not depend on `ex_ready_o` or `branch_in_ex_i`.

## Timing

- Both write ports, the branch outputs and the handshake respond in the same cycle. ALU and multiplier latency and any multicycle sequencing are entirely inside the submodules, and are visible here through their ready, result and multicycle outputs.
- A load accepted in cycle N (`ex_valid_o` = 1, `regfile_we_i` = 1, `lsu_err_i` = 0) produces `regfile_we_wb_o` = 1 with the captured address from cycle N+1. The data is whatever `lsu_rdata_i` is in the cycle being observed.
- The pending write stays asserted while `ex_valid_o` = 0 and `wb_ready_i` = 0. It is cleared or replaced at the first edge with `wb_ready_i` = 1. A new accepted instruction replaces it; otherwise it is flushed.

## Corner cases

- `branch_in_ex_i` = 1 forces `ex_ready_o` = 1 even if the ALU, multiplier, LSU or WB is not ready. This forced value also reaches the submodules' `ex_ready_i`. It does not force `ex_valid_o`, and so does not by itself update the EX/WB register.
- When `ex_valid_o` = 1, `wb_ready_i` is necessarily 1.
- `ex_valid_o` = 1 with `regfile_we_i` = 0, or with `lsu_err_i` = 1, clears `regfile_we_lsu` and keeps the old address.
- While `rst_n` is low, `regfile_we_wb_o`, `regfile_we_wb_power_o` and `regfile_waddr_wb_o` are 0. The combinational outputs keep following their inputs and the submodule outputs.
- Illegal or unused ALU and multiplier opcodes need no special handling here. Pass them straight to the submodules.

## Where it is used

The module is instantiated once, as `ex_stage_i` in `design/cv32e40p_core.v` (module `cv32e40p_core`). Parameters `COREV_PULP` and `FPU` are passed from the core, and the APU width parameters come from the `cv32e40p_apu_core_pkg_*` constants.

Connections:

- `clk` is driven by the core's `clk`, and `rst_n` by `rst_ni`.
- The ALU, multiplier and APU operation inputs come from the ID/EX pipeline signals with the matching `_ex` names, for example `alu_en_ex`, `alu_operator_ex`, `mult_operand_a_ex`, `mult_clpx_img_ex`, `apu_en_ex` and `apu_waddr_ex`.
- `data_req_i` is driven by `data_req_o`, `data_rvalid_i` by `data_rvalid_i`, `data_misaligned_ex_i` by `data_misaligned_ex`, and `data_misaligned_i` by `data_misaligned`.
- `ctrl_transfer_insn_in_dec_i` is driven by `ctrl_transfer_insn_in_dec`.
- The APU dependency-check inputs come from `apu_read_regs`, `apu_read_regs_valid`, `apu_write_regs` and `apu_write_regs_valid`.
- Outputs go to `mult_multicycle`, `fflags_we`, `fflags_csr`, `apu_read_dep`, `apu_read_dep_for_jalr`, `apu_write_dep`, `perf_apu_type`, `perf_apu_cont` and `perf_apu_wb`.

The instantiation excerpt available for this specification ends at `apu_perf_wb_o`. See the rest of that instance in the read-only core file for the remaining connections (the remaining APU, LSU, writeback, forwarding, branch and handshake ports).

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
