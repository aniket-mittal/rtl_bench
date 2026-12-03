# Implement `cv32e40p_core` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_core`, removed. `cv32e40p_core.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_core` is used and which submodules you can instantiate (`cv32e40p_cs_registers`, `cv32e40p_ex_stage`, `cv32e40p_id_stage`, `cv32e40p_if_stage`, `cv32e40p_load_store_unit`, `cv32e40p_sleep_unit`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `COREV_PULP = 1`, `COREV_CLUSTER = 0`, `FPU = 0`, `FPU_ADDMUL_LAT = 0`, `FPU_OTHERS_LAT = 0`, `ZFINX = 0`, `NUM_MHPMCOUNTERS = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_core` is the top level of the CV32E40P RISC-V core. It is purely structural: it instantiates six submodules from the read-only files and connects them with a small amount of combinational glue. It has **no registers or state machines of its own**. All sequential behaviour, handshakes and latencies come from the submodules, so exact connectivity reproduces exact cycle behaviour.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `COREV_PULP` | PULP ISA extensions (custom instructions/CSRs, hardware loops) | 1 |
| `COREV_CLUSTER` | PULP cluster interface (`cv.elw`) | 0 |
| `FPU` | FPU present, attached over the APU interface | 0 |
| `FPU_ADDMUL_LAT` | FPU add/mul pipeline registers | 0 |
| `FPU_OTHERS_LAT` | FPU comparison/conversion pipeline registers | 0 |
| `ZFINX` | Floating-point values held in integer registers | 0 |
| `NUM_MHPMCOUNTERS` | Number of performance counters | 1 |

Internal constants:

| Constant | Value |
|---|---|
| `PULP_SECURE` | 0 |
| `N_PMP_ENTRIES` | 16 |
| `USE_PMP` | 0 |
| `A_EXTENSION` | 0 |
| `DEBUG_TRIGGER_EN` | 1 |
| `PULP_OBI` | 0 |
| `N_HWLP` | 2 |
| `APU` | 1 if `FPU` == 1, else 0 |
| APU argument count | 3 (32 bits each) |
| APU opcode width | 6 |
| APU downstream flags width | 15 |
| APU upstream flags width | 5 |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Free-running clock; active-low reset |
| Clock control | `pulp_clock_en_i`, `scan_cg_en_i` | Cluster clock enable; test override for clock gates |
| Static config | `boot_addr_i`, `mtvec_addr_i`, `dm_halt_addr_i`, `hart_id_i`, `dm_exception_addr_i` | Boot address, initial trap vector, debug halt address, hart ID, debug exception address |
| Instruction bus | `instr_req_o`, `instr_gnt_i`, `instr_rvalid_i`, `instr_addr_o`, `instr_rdata_i` | OBI-style fetch interface |
| Data bus | `data_req_o`, `data_gnt_i`, `data_rvalid_i`, `data_we_o`, `data_be_o`, `data_addr_o`, `data_wdata_o`, `data_rdata_i` | OBI-style load/store interface |
| APU/FPU | `apu_busy_o`, `apu_req_o`, `apu_gnt_i`, `apu_operands_o`, `apu_op_o`, `apu_flags_o`, `apu_rvalid_i`, `apu_result_i`, `apu_flags_i` | Busy status, request handshake and payload, response |
| Interrupts | `irq_i`, `irq_ack_o`, `irq_id_o` | Interrupt lines, acknowledge, acknowledged ID |
| Debug | `debug_req_i`, `debug_havereset_o`, `debug_running_o`, `debug_halted_o` | Debug request and core debug status |
| Control | `fetch_enable_i`, `core_sleep_o` | Start execution; core is asleep |

## Submodules

Instantiate the following, and preferably keep these instance names and the internal net names used below (this helps formal equivalence).

| Module | Instance | Parameter overrides |
|---|---|---|
| `cv32e40p_sleep_unit` | `sleep_unit_i` | `COREV_CLUSTER` |
| `cv32e40p_if_stage` | `if_stage_i` | `COREV_PULP`, `PULP_OBI`, `PULP_SECURE`, `FPU`, `ZFINX` |
| `cv32e40p_id_stage` | `id_stage_i` | `COREV_PULP`, `COREV_CLUSTER`, `N_HWLP`, `PULP_SECURE`, `USE_PMP`, `A_EXTENSION`, `APU`, `FPU`, `FPU_ADDMUL_LAT`, `FPU_OTHERS_LAT`, `ZFINX`, `APU_NARGS_CPU`=3, `APU_WOP_CPU`=6, `APU_NDSFLAGS_CPU`=15, `APU_NUSFLAGS_CPU`=5, `DEBUG_TRIGGER_EN` |
| `cv32e40p_ex_stage` | `ex_stage_i` | `COREV_PULP`, `FPU`, `APU_NARGS_CPU`=3, `APU_WOP_CPU`=6, `APU_NDSFLAGS_CPU`=15, `APU_NUSFLAGS_CPU`=5 |
| `cv32e40p_load_store_unit` | `load_store_unit_i` | `PULP_OBI` |
| `cv32e40p_cs_registers` | `cs_registers_i` | `N_HWLP`, `A_EXTENSION`, `FPU`, `ZFINX`, `APU`, `PULP_SECURE`, `USE_PMP`, `N_PMP_ENTRIES`, `NUM_MHPMCOUNTERS`, `COREV_PULP`, `COREV_CLUSTER`, `DEBUG_TRIGGER_EN` |

No PMP is instantiated (`cv32e40p_pmp` is not used).

### Clocking and reset

- `sleep_unit_i` receives `clk_i` on `clk_ungated_i` and produces the gated clock `clk` on `clk_gated_o`.
- `if_stage_i`, `id_stage_i`, `ex_stage_i`, `load_store_unit_i` and `cs_registers_i` all use the **gated** `clk` on their `clk` port.
- `id_stage_i` additionally receives `clk_i` on `clk_ungated_i`.
- Every submodule's `rst_n` is `rst_ni` directly.
- `scan_cg_en_i` goes to the same-named port of `sleep_unit_i` and `id_stage_i`.

## Behaviour: top-level glue

All of this is combinational.

| Signal (width) | Function |
|---|---|
| `m_exc_vec_pc_mux_id` (5) | 0 if `mtvec_mode` == 0, else `exc_cause` (all nonzero modes, including 2 and 3) |
| `u_exc_vec_pc_mux_id` (5) | 0 if `utvec_mode` == 0, else `exc_cause` |
| `csr_addr` (12) | `alu_operand_b_ex[11:0]` if `csr_access_ex`, else 0 |
| `csr_wdata` (32) | `alu_operand_a_ex` (not gated) |
| `csr_op` (2) | `csr_op_ex` (not gated) |
| `apu_flags_o` (15) | `apu_flags_ex` |
| `fregs_we` (1) | If `FPU` == 1 and `ZFINX` == 0: (`regfile_alu_we_fw` and `regfile_alu_waddr_fw[5]`) or (`regfile_we_wb` and `regfile_waddr_fw_wb_o[5]`). Otherwise 0, so it is 0 at the graded values. |
| `instr_req_o` | `instr_req_pmp` |
| `instr_addr_o` | `instr_addr_pmp` |
| `instr_gnt_pmp` | `instr_gnt_i` |
| `instr_err_pmp` | constant 0 |
| `data_req_o` | `data_req_pmp` |
| `data_addr_o` | `data_addr_pmp` |
| `data_gnt_pmp` | `data_gnt_i` |
| `data_err_pmp` | constant 0 |

`irq_sec_i` is a constant 0. `wb_valid` equals `lsu_ready_wb` and has no load.

## Output sources

| Output | Source |
|---|---|
| `core_sleep_o` | `sleep_unit_i` |
| `instr_req_o`, `instr_addr_o` | `if_stage_i`, through the glue above |
| `data_req_o`, `data_addr_o` | `load_store_unit_i`, through the glue above |
| `data_we_o`, `data_be_o`, `data_wdata_o` | `load_store_unit_i`, directly |
| `apu_busy_o`, `apu_req_o`, `apu_operands_o`, `apu_op_o` | `ex_stage_i` |
| `apu_flags_o` | `apu_flags_ex` from `id_stage_i` |
| `irq_ack_o`, `irq_id_o`, `debug_havereset_o`, `debug_running_o`, `debug_halted_o` | `id_stage_i` |

## Connections

Notation is `submodule_port` ← source for inputs, and `submodule_port` → net (width) for outputs. A width of 1 is omitted. "Same: a, b" means each listed port connects to the top-level port or internal net of the identical name.

### `sleep_unit_i`

Inputs:
- `clk_ungated_i` ← `clk_i`; `rst_n` ← `rst_ni`
- Same: `scan_cg_en_i`, `fetch_enable_i`, `pulp_clock_en_i`
- `if_busy_i` ← `if_busy`; `ctrl_busy_i` ← `ctrl_busy`; `lsu_busy_i` ← `lsu_busy`; `apu_busy_i` ← `apu_busy_o`
- `p_elw_start_i` ← `p_elw_start`; `p_elw_finish_i` ← `p_elw_finish`
- `debug_p_elw_no_sleep_i` ← `debug_p_elw_no_sleep`; `wake_from_sleep_i` ← `wake_from_sleep`

Outputs:
- `clk_gated_o` → `clk`
- `core_sleep_o` → `core_sleep_o`
- `fetch_enable_o` → `fetch_enable`

### `if_stage_i`

Inputs:
- Same: `boot_addr_i`, `dm_exception_addr_i`, `dm_halt_addr_i`, `instr_rvalid_i`, `instr_rdata_i`
- `m_trap_base_addr_i` ← `mtvec`; `u_trap_base_addr_i` ← `utvec`; `trap_addr_mux_i` ← `trap_addr_mux`
- `req_i` ← `instr_req_int`
- `instr_gnt_i` ← `instr_gnt_pmp`
- `instr_err_i` ← 0; `instr_err_pmp_i` ← `instr_err_pmp`
- `clear_instr_valid_i` ← `clear_instr_valid`; `pc_set_i` ← `pc_set`
- `mepc_i` ← `mepc`; `uepc_i` ← `uepc`; `depc_i` ← `depc`
- `pc_mux_i` ← `pc_mux_id`; `exc_pc_mux_i` ← `exc_pc_mux_id`
- `m_exc_vec_pc_mux_i` ← `m_exc_vec_pc_mux_id`; `u_exc_vec_pc_mux_i` ← `u_exc_vec_pc_mux_id`
- `hwlp_jump_i` ← `hwlp_jump`; `hwlp_target_i` ← `hwlp_target`
- `jump_target_id_i` ← `jump_target_id`; `jump_target_ex_i` ← `jump_target_ex`
- `halt_if_i` ← `halt_if`; `id_ready_i` ← `id_ready`

Outputs:
- `instr_req_o` → `instr_req_pmp`; `instr_addr_o` → `instr_addr_pmp` (32)
- `instr_valid_id_o` → `instr_valid_id`; `instr_rdata_id_o` → `instr_rdata_id` (32)
- `is_fetch_failed_o` → `is_fetch_failed_id`
- `pc_id_o` → `pc_id` (32); `pc_if_o` → `pc_if` (32)
- `is_compressed_id_o` → `is_compressed_id`; `illegal_c_insn_id_o` → `illegal_c_insn_id`
- `csr_mtvec_init_o` → `csr_mtvec_init`
- `if_busy_o` → `if_busy`; `perf_imiss_o` → `perf_imiss`

### `id_stage_i` inputs

- Same: `scan_cg_en_i`, `irq_i`, `debug_req_i`
- `fetch_enable_i` ← `fetch_enable` (the sleep unit output, **not** the top port)
- `instr_valid_i` ← `instr_valid_id`; `instr_rdata_i` ← `instr_rdata_id`
- `branch_decision_i` ← `branch_decision`
- `is_fetch_failed_i` ← `is_fetch_failed_id`; `pc_id_i` ← `pc_id`
- `is_compressed_i` ← `is_compressed_id`; `illegal_c_insn_i` ← `illegal_c_insn_id`
- `ex_ready_i` ← `ex_ready`; `wb_ready_i` ← `lsu_ready_wb`; `ex_valid_i` ← `ex_valid`
- `fs_off_i` ← `fs_off`; `frm_i` ← `frm_csr`
- `apu_read_dep_i` ← `apu_read_dep`; `apu_read_dep_for_jalr_i` ← `apu_read_dep_for_jalr`; `apu_write_dep_i` ← `apu_write_dep`; `apu_busy_i` ← `apu_busy_o`
- `current_priv_lvl_i` ← `current_priv_lvl`
- `data_misaligned_i` ← `data_misaligned`; `data_err_i` ← `data_err_pmp`
- `irq_sec_i` ← 0
- `mie_bypass_i` ← `mie_bypass`; `m_irq_enable_i` ← `m_irq_enable`; `u_irq_enable_i` ← `u_irq_enable`
- `debug_single_step_i` ← `debug_single_step`; `debug_ebreakm_i` ← `debug_ebreakm`; `debug_ebreaku_i` ← `debug_ebreaku`; `trigger_match_i` ← `trigger_match`
- `regfile_waddr_wb_i` ← `regfile_waddr_fw_wb_o`; `regfile_we_wb_i` ← `regfile_we_wb`; `regfile_we_wb_power_i` ← `regfile_we_wb_power`; `regfile_wdata_wb_i` ← `regfile_wdata`
- `regfile_alu_waddr_fw_i` ← `regfile_alu_waddr_fw`; `regfile_alu_we_fw_i` ← `regfile_alu_we_fw`; `regfile_alu_we_fw_power_i` ← `regfile_alu_we_fw_power`; `regfile_alu_wdata_fw_i` ← `regfile_alu_wdata_fw`
- `mult_multicycle_i` ← `mult_multicycle`
- `perf_imiss_i` ← `perf_imiss`; `mcounteren_i` ← `mcounteren`

### `id_stage_i` outputs

- Control: `ctrl_busy_o` → `ctrl_busy`; `is_decoding_o` → `is_decoding`; `instr_req_o` → `instr_req_int`; `halt_if_o` → `halt_if`; `id_ready_o` → `id_ready`; `id_valid_o` → `id_valid` (no load)
- Branch/PC: `branch_in_ex_o` → `branch_in_ex`; `jump_target_o` → `jump_target_id` (32); `ctrl_transfer_insn_in_dec_o` → `ctrl_transfer_insn_in_dec` (2); `clear_instr_valid_o` → `clear_instr_valid`; `pc_set_o` → `pc_set`; `pc_mux_o` → `pc_mux_id` (4); `exc_pc_mux_o` → `exc_pc_mux_id` (3); `exc_cause_o` → `exc_cause` (5); `trap_addr_mux_o` → `trap_addr_mux` (2); `pc_ex_o` → `pc_ex` (32)
- ALU: `alu_en_ex_o` → `alu_en_ex`; `alu_operator_ex_o` → `alu_operator_ex` (7); `alu_operand_a_ex_o`, `_b_`, `_c_` → `alu_operand_a_ex`, `alu_operand_b_ex`, `alu_operand_c_ex` (32 each); `bmask_a_ex_o`, `bmask_b_ex_o` → `bmask_a_ex`, `bmask_b_ex` (5); `imm_vec_ext_ex_o` → `imm_vec_ext_ex` (2); `alu_vec_mode_ex_o` → `alu_vec_mode_ex` (2); `alu_is_clpx_ex_o` → `alu_is_clpx_ex`; `alu_is_subrot_ex_o` → `alu_is_subrot_ex`; `alu_clpx_shift_ex_o` → `alu_clpx_shift_ex` (2)
- Register write: `regfile_waddr_ex_o` → `regfile_waddr_ex` (6); `regfile_we_ex_o` → `regfile_we_ex`; `regfile_alu_we_ex_o` → `regfile_alu_we_ex`; `regfile_alu_waddr_ex_o` → `regfile_alu_waddr_ex` (6)
- Multiplier: each port `mult_X_ex_o` → net `mult_X_ex`, for X = `operator` (3), `en`, `sel_subword`, `signed_mode` (2), `operand_a`, `operand_b`, `operand_c` (32), `imm` (5), `dot_op_a`, `dot_op_b`, `dot_op_c` (32), `dot_signed` (2), `is_clpx`, `clpx_shift` (2), `clpx_img`
- APU: `apu_en_ex_o` → `apu_en_ex`; `apu_op_ex_o` → `apu_op_ex` (6); `apu_lat_ex_o` → `apu_lat_ex` (2); `apu_operands_ex_o` → `apu_operands_ex` (96); `apu_flags_ex_o` → `apu_flags_ex` (15); `apu_waddr_ex_o` → `apu_waddr_ex` (6); `apu_read_regs_o` → `apu_read_regs` (18); `apu_read_regs_valid_o` → `apu_read_regs_valid` (3); `apu_write_regs_o` → `apu_write_regs` (12); `apu_write_regs_valid_o` → `apu_write_regs_valid` (2); `apu_perf_dep_o` → `perf_apu_dep`
- CSR: `csr_access_ex_o` → `csr_access_ex`; `csr_op_ex_o` → `csr_op_ex` (2); `csr_irq_sec_o` → `csr_irq_sec`; `csr_cause_o` → `csr_cause` (6); `csr_save_if_o`, `csr_save_id_o`, `csr_save_ex_o`, `csr_save_cause_o` → same names without `_o`; `csr_restore_mret_id_o`, `csr_restore_uret_id_o`, `csr_restore_dret_id_o` → same names without `_o`
- Hardware loops: `hwlp_start_o`, `hwlp_end_o`, `hwlp_cnt_o` → `hwlp_start`, `hwlp_end`, `hwlp_cnt` (64 each); `hwlp_jump_o` → `hwlp_jump`; `hwlp_target_o` → `hwlp_target` (32)
- LSU: `data_req_ex_o` → `data_req_ex`; `data_we_ex_o` → `data_we_ex`; `atop_ex_o` → `data_atop_ex` (6); `data_type_ex_o` → `data_type_ex` (2); `data_sign_ext_ex_o` → `data_sign_ext_ex` (2); `data_reg_offset_ex_o` → `data_reg_offset_ex` (2); `data_load_event_ex_o` → `data_load_event_ex`; `data_misaligned_ex_o` → `data_misaligned_ex`; `prepost_useincr_ex_o` → `useincr_addr_ex`; `data_err_ack_o` → `data_err_ack` (no load)
- IRQ/debug: `mip_o` → `mip` (32); `irq_ack_o`, `irq_id_o` → top ports; `debug_mode_o` → `debug_mode`; `debug_cause_o` → `debug_cause` (3); `debug_csr_save_o` → `debug_csr_save`; `debug_havereset_o`, `debug_running_o`, `debug_halted_o` → top ports; `debug_p_elw_no_sleep_o` → `debug_p_elw_no_sleep`; `wake_from_sleep_o` → `wake_from_sleep`
- Performance events: `mhpmevent_X_o` → `mhpmevent_X`, for X = `minstret`, `load`, `store`, `jump`, `branch`, `branch_taken`, `compressed`, `jr_stall`, `imiss`, `ld_stall`, `pipe_stall`

### `ex_stage_i`

Inputs:
- ALU: `alu_en_i`, `alu_operator_i`, `alu_operand_a_i`, `alu_operand_b_i`, `alu_operand_c_i`, `bmask_a_i`, `bmask_b_i`, `imm_vec_ext_i`, `alu_vec_mode_i`, `alu_is_clpx_i`, `alu_is_subrot_i`, `alu_clpx_shift_i` ← the corresponding `..._ex` nets
- Multiplier: every `mult_X_i` ← `mult_X_ex`, for all the X listed under the ID multiplier outputs
- `data_req_i` ← `data_req_o` (the **bus request**, not `data_req_ex`)
- Same: `data_rvalid_i`, `apu_gnt_i`, `apu_rvalid_i`, `apu_result_i`, `apu_flags_i`
- `data_misaligned_ex_i` ← `data_misaligned_ex`; `data_misaligned_i` ← `data_misaligned`
- `ctrl_transfer_insn_in_dec_i` ← `ctrl_transfer_insn_in_dec`
- `apu_en_i`, `apu_op_i`, `apu_lat_i`, `apu_operands_i`, `apu_waddr_i` ← the corresponding `apu_..._ex` nets
- `apu_read_regs_i`, `apu_read_regs_valid_i`, `apu_write_regs_i`, `apu_write_regs_valid_i` ← the corresponding nets
- `lsu_en_i` ← `data_req_ex`; `lsu_rdata_i` ← `lsu_rdata`
- `csr_access_i` ← `csr_access_ex`; `csr_rdata_i` ← `csr_rdata`
- `branch_in_ex_i` ← `branch_in_ex`
- `regfile_alu_waddr_i` ← `regfile_alu_waddr_ex`; `regfile_alu_we_i` ← `regfile_alu_we_ex`; `regfile_waddr_i` ← `regfile_waddr_ex`; `regfile_we_i` ← `regfile_we_ex`
- `is_decoding_i` ← `is_decoding`; `lsu_ready_ex_i` ← `lsu_ready_ex`; `lsu_err_i` ← `data_err_pmp`; `wb_ready_i` ← `lsu_ready_wb`

Outputs:
- `mult_multicycle_o` → `mult_multicycle`
- `fpu_fflags_we_o` → `fflags_we`; `fpu_fflags_o` → `fflags_csr` (5)
- `apu_read_dep_o`, `apu_read_dep_for_jalr_o`, `apu_write_dep_o` → same names without `_o`
- `apu_perf_type_o` → `perf_apu_type`; `apu_perf_cont_o` → `perf_apu_cont`; `apu_perf_wb_o` → `perf_apu_wb`; `apu_ready_wb_o` → `apu_ready_wb` (no load)
- `apu_busy_o`, `apu_req_o`, `apu_operands_o`, `apu_op_o` → top ports
- `regfile_waddr_wb_o` → `regfile_waddr_fw_wb_o` (6); `regfile_we_wb_o` → `regfile_we_wb`; `regfile_we_wb_power_o` → `regfile_we_wb_power`; `regfile_wdata_wb_o` → `regfile_wdata` (32)
- `jump_target_o` → `jump_target_ex` (32); `branch_decision_o` → `branch_decision`
- `regfile_alu_waddr_fw_o` → `regfile_alu_waddr_fw` (6); `regfile_alu_we_fw_o` → `regfile_alu_we_fw`; `regfile_alu_we_fw_power_o` → `regfile_alu_we_fw_power`; `regfile_alu_wdata_fw_o` → `regfile_alu_wdata_fw` (32)
- `ex_ready_o` → `ex_ready`; `ex_valid_o` → `ex_valid`

### `load_store_unit_i`

Inputs:
- Same: `data_rvalid_i`, `data_rdata_i`
- `data_gnt_i` ← `data_gnt_pmp`; `data_err_i` ← 0; `data_err_pmp_i` ← `data_err_pmp`
- `data_we_ex_i` ← `data_we_ex`; `data_atop_ex_i` ← `data_atop_ex`; `data_type_ex_i` ← `data_type_ex`
- `data_wdata_ex_i` ← `alu_operand_c_ex`
- `data_reg_offset_ex_i` ← `data_reg_offset_ex`; `data_load_event_ex_i` ← `data_load_event_ex`; `data_sign_ext_ex_i` ← `data_sign_ext_ex`; `data_req_ex_i` ← `data_req_ex`
- `operand_a_ex_i` ← `alu_operand_a_ex`; `operand_b_ex_i` ← `alu_operand_b_ex`
- `addr_useincr_ex_i` ← `useincr_addr_ex`; `data_misaligned_ex_i` ← `data_misaligned_ex`

Outputs:
- `data_req_o` → `data_req_pmp`; `data_addr_o` → `data_addr_pmp` (32)
- `data_we_o`, `data_be_o`, `data_wdata_o` → top ports
- `data_atop_o` → internal `data_atop_o` (6, no load)
- `data_rdata_ex_o` → `lsu_rdata` (32)
- `data_misaligned_o` → `data_misaligned`
- `p_elw_start_o` → `p_elw_start`; `p_elw_finish_o` → `p_elw_finish`
- `lsu_ready_ex_o` → `lsu_ready_ex`; `lsu_ready_wb_o` → `lsu_ready_wb`
- `busy_o` → `lsu_busy`

### `cs_registers_i`

Inputs:
- Same: `hart_id_i`, `mtvec_addr_i`
- `csr_mtvec_init_i` ← `csr_mtvec_init`
- `csr_addr_i` ← `csr_addr`; `csr_wdata_i` ← `csr_wdata`; `csr_op_i` ← `csr_op`
- `fflags_i` ← `fflags_csr`; `fflags_we_i` ← `fflags_we`; `fregs_we_i` ← `fregs_we`
- `mip_i` ← `mip`; `csr_irq_sec_i` ← `csr_irq_sec`
- `debug_mode_i`, `debug_cause_i`, `debug_csr_save_i` ← the same names without `_i`
- `pc_if_i` ← `pc_if`; `pc_id_i` ← `pc_id`; `pc_ex_i` ← `pc_ex`
- `csr_save_if_i`, `csr_save_id_i`, `csr_save_ex_i`, `csr_cause_i`, `csr_save_cause_i` ← the same names without `_i`
- `csr_restore_mret_i` ← `csr_restore_mret_id`; `csr_restore_uret_i` ← `csr_restore_uret_id`; `csr_restore_dret_i` ← `csr_restore_dret_id`
- `hwlp_start_i`, `hwlp_end_i`, `hwlp_cnt_i` ← `hwlp_start`, `hwlp_end`, `hwlp_cnt`
- `mhpmevent_X_i` ← `mhpmevent_X`, for all eleven events
- `apu_typeconflict_i` ← `perf_apu_type`; `apu_contention_i` ← `perf_apu_cont`; `apu_dep_i` ← `perf_apu_dep`; `apu_wb_i` ← `perf_apu_wb`

Outputs:
- `mtvec_o` → `mtvec` (24); `utvec_o` → `utvec` (24); `mtvec_mode_o` → `mtvec_mode` (2); `utvec_mode_o` → `utvec_mode` (2)
- `csr_rdata_o` → `csr_rdata` (32)
- `fs_off_o` → `fs_off`; `frm_o` → `frm_csr` (3)
- `mie_bypass_o` → `mie_bypass` (32); `m_irq_enable_o` → `m_irq_enable`; `u_irq_enable_o` → `u_irq_enable`
- `sec_lvl_o` → `sec_lvl_o` (internal, no load)
- `mepc_o` → `mepc` (32); `uepc_o` → `uepc` (32); `depc_o` → `depc` (32); `mcounteren_o` → `mcounteren` (32)
- `debug_single_step_o`, `debug_ebreakm_o`, `debug_ebreaku_o`, `trigger_match_o` → the same names without `_o`
- `priv_lvl_o` → `current_priv_lvl` (2)
- `pmp_addr_o` → `pmp_addr` (512, no load); `pmp_cfg_o` → `pmp_cfg` (128, no load)

## Timing and corner cases

- The top level adds no latency or registers. Every path through the glue is combinational.
- Because inputs are randomized, protocol violations occur (for example `instr_rvalid_i` or `data_rvalid_i` with nothing outstanding). Add no filtering or protection; pass the signals straight to the submodules.
- `rst_ni` is not synchronized or gated at this level.
- Use no behaviour from the assertion or tracer code in the original SystemVerilog; it is not part of the graded logic.

## Where it is used

`cv32e40p_core` is the top module of this design configuration. No module in the design instantiates it, so all its ports are driven by the external environment (the testbench or equivalence harness).

---

## Files

Edit: `cv32e40p_core.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_core`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `pulp_clock_en_i` | in | 1 |  |
| `scan_cg_en_i` | in | 1 |  |
| `boot_addr_i` | in | 32 |  |
| `mtvec_addr_i` | in | 32 |  |
| `dm_halt_addr_i` | in | 32 |  |
| `hart_id_i` | in | 32 |  |
| `dm_exception_addr_i` | in | 32 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `data_gnt_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_rdata_i` | in | 32 |  |
| `apu_gnt_i` | in | 1 |  |
| `apu_rvalid_i` | in | 1 |  |
| `apu_result_i` | in | 32 |  |
| `apu_flags_i` | in | 5 |  |
| `irq_i` | in | 32 |  |
| `debug_req_i` | in | 1 |  |
| `fetch_enable_i` | in | 1 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `data_req_o` | out | 1 | |
| `data_we_o` | out | 1 | |
| `data_be_o` | out | 4 | |
| `data_addr_o` | out | 32 | |
| `data_wdata_o` | out | 32 | |
| `apu_busy_o` | out | 1 | |
| `apu_req_o` | out | 1 | |
| `apu_operands_o` | out | 96 | |
| `apu_op_o` | out | 6 | |
| `apu_flags_o` | out | 15 | |
| `irq_ack_o` | out | 1 | |
| `irq_id_o` | out | 5 | |
| `debug_havereset_o` | out | 1 | |
| `debug_running_o` | out | 1 | |
| `debug_halted_o` | out | 1 | |
| `core_sleep_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_core.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
