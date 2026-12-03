# Implement `mor1kx_execute_ctrl_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_execute_ctrl_cappuccino`, removed. `mor1kx_execute_ctrl_cappuccino.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_execute_ctrl_cappuccino` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_FPU = "NONE"`, `FEATURE_MULTIPLIER = "THREESTAGE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_execute_ctrl_cappuccino` is the boundary between the execute stage and the control/memory stage of the Cappuccino pipeline. It presents execute-stage results, operation requests, exceptions, PC and register write-back information to the control stage and write-back. It also generates the execute and control stage "valid" (not stalled) indications.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Data and PC width | 32 |
| `OPTION_RESET_PC` | Reset value of `pc_ctrl_o` | 256 |
| `OPTION_RF_ADDR_WIDTH` | Register-file address width | 5 |
| `FEATURE_FPU` | `"NONE"` disables FPCSR forwarding | `"NONE"` |
| `FEATURE_MULTIPLIER` | Only `"PIPELINED"` forwards the multiply request | `"THREESTAGE"` |

## Ports

- **Control:** `clk`; `rst`; `padv_i` (execute-to-control advance); `padv_ctrl_i` (control stage advance); `pipeline_flush_i`; `execute_bubble_i` (the instruction advancing is a bubble).
- **Exceptions:** `execute_except_*_i` come from the execute stage and `lsu_except_*_i` from the LSU. They appear on the corresponding `ctrl_except_*_o`. Note that `lsu_except_dbus_i`, `lsu_except_align_i`, `lsu_except_dtlb_miss_i` and `lsu_except_dpagefault_i` map to `ctrl_except_dbus_o`, `ctrl_except_align_o`, `ctrl_except_dtlb_miss_o` and `ctrl_except_dpagefault_o`.
- **Operations:** `op_*_i`, `lsu_length_i`, `lsu_zext_i` map to `ctrl_op_*_o`, `ctrl_lsu_length_o`, `ctrl_lsu_zext_o`.
- **Completion:** `alu_valid_i`, `lsu_valid_i`, `msync_stall_i`, `ctrl_mfspr_ack_i`, `ctrl_mtspr_ack_i`.
- **Data:** ALU, adder, operand B, link (`execute_jal_result_i`), PC, flag/carry/overflow set and clear requests, FPCSR, destination register address and write-enable.

## Behaviour and timing contract

"Captures X" means: after a rising `clk` edge where the stated condition holds, the output equals the value X had at that edge. Otherwise it holds, unless stated otherwise. All conditions, including any `ctrl_*` outputs used in them, use values from just before the edge. Reset follows the design's `OR_ASYNC_RST` convention (`mor1kx-defines.v`) for outputs described as reset.

### Combinational outputs

`ctrl_valid_o` is 0 if any of these holds, and 1 otherwise:
- (`ctrl_op_lsu_load_o` or `ctrl_op_lsu_store_o`) and not `lsu_valid_i`
- `ctrl_op_msync_o` and `msync_stall_i`
- `ctrl_op_mfspr_o` and not `ctrl_mfspr_ack_i`
- `ctrl_op_mtspr_o` and not `ctrl_mtspr_ack_i`

`execute_valid_o` = `ctrl_valid_o` and `alu_valid_i`.

Neither output depends directly on `rst`, `padv_i` or `pipeline_flush_i`. All other outputs change only on clock edges (or on reset), one cycle after the causing input.

### Data outputs (no reset; unaffected by `rst` and `pipeline_flush_i`, and still capture while `rst` is 1)

- `ctrl_alu_result_o`: when `padv_i`, captures `execute_jal_result_i` if `op_jal_i`, else `alu_result_i`.
- `ctrl_lsu_adr_o`: captures `adder_result_i` when `padv_i` and (`op_lsu_load_i` or `op_lsu_store_i`).
- `ctrl_rfb_o`, `ctrl_lsu_length_o`, `ctrl_lsu_zext_o`, `ctrl_rfd_adr_o`: capture `rfb_i`, `lsu_length_i`, `lsu_zext_i`, `execute_rfd_adr_i` when `padv_i`.
- `wb_rfd_adr_o`: on every rising edge, takes the previous `ctrl_rfd_adr_o`, regardless of any control input.

### Flags and PC (flush has no effect)

- The six `ctrl_{flag,carry,overflow}_{set,clear}_o`: reset to 0; capture their inputs when `padv_i`. Set and clear are independent, and both may be 1.
- `pc_ctrl_o`: reset to `OPTION_RESET_PC`; captures `pc_execute_i` when `padv_i` and not `execute_bubble_i`.

### Exception outputs

- `ctrl_except_{ibus_err,itlb_miss,ipagefault,ibus_align,illegal,syscall,trap}_o`: reset to 0. At an edge, `pipeline_flush_i` clears them (it wins over `padv_i`); otherwise they capture on `padv_i`.
- `ctrl_except_dbus_o`, `ctrl_except_align_o`: reset to 0. At each edge they become 0 if `pipeline_flush_i`, else take their LSU input (independent of `padv_i`).
- `ctrl_except_dtlb_miss_o`, `ctrl_except_dpagefault_o`: take their LSU input at every edge where both `rst` and `pipeline_flush_i` are 0. **Reset and flush do not clear them; they hold their previous value.**

### Operation outputs

- `ctrl_op_mfspr_o`, `ctrl_op_mtspr_o`, `ctrl_op_rfe_o`, `ctrl_op_msync_o`: reset to 0. At an edge, `padv_i` captures the input (**wins over flush**); else `pipeline_flush_i` clears; else hold. Acks and `msync_stall_i` do not clear them.
- `ctrl_op_lsu_load_o`, `ctrl_op_lsu_store_o`, `ctrl_op_lsu_atomic_o`: reset to 0. At an edge, in priority order:
  1. Clear if any of `ctrl_except_align_o`, `ctrl_except_dbus_o`, `ctrl_except_dtlb_miss_o`, `ctrl_except_dpagefault_o` is 1. This wins over `padv_i`.
  2. Otherwise capture if `padv_i`.
  3. Otherwise clear if `pipeline_flush_i`.
  4. Otherwise hold.

  `lsu_valid_i` does not clear them.

### Register write-back

- `ctrl_rf_wb_o`: reset to 0. At an edge, `padv_i` captures `execute_rf_wb_i` (highest priority). Otherwise it clears if (`ctrl_op_mfspr_o` and `ctrl_mfspr_ack_i`), or (`ctrl_op_lsu_load_o` and `lsu_valid_i`), or `pipeline_flush_i`. Otherwise it holds.
- `wb_rf_wb_o`: reset to 0 and newly determined at every edge (never held). It becomes 0 if `pipeline_flush_i`. Otherwise it becomes `ctrl_rf_wb_o` AND a qualifier:
  - `ctrl_mfspr_ack_i` if `ctrl_op_mfspr_o`;
  - else `lsu_valid_i` if `ctrl_op_lsu_load_o`;
  - else `padv_ctrl_i`.

### Constant outputs in the graded configuration

`ctrl_op_mul_o`, `ctrl_fpcsr_o` and `ctrl_fpcsr_set_o` are always 0. `op_mul_i`, `fpcsr_i` and `fpcsr_set_i` have no effect. (With `"PIPELINED"`, `ctrl_op_mul_o` behaves like `ctrl_op_rfe_o` for `op_mul_i`. With the FPU enabled, the FPCSR outputs reset to 0, are cleared by flush with priority over `padv_i`, and otherwise capture on `padv_i`.)

## Port encodings

The module decodes no opcodes. `lsu_length_i` is passed through unchanged, including all four 2-bit values. FPCSR width is `` `OR1K_FPCSR_WIDTH ``. `op_jr_i` is unused.

## Corner cases

- Input operation requests need not be one-hot. Each is handled independently, and several stall causes may be active together.
- `execute_bubble_i` affects only `pc_ctrl_o`.
- `ctrl_lsu_adr_o` captures on a load or store request even if flush or an LSU exception suppresses the `ctrl_op_lsu_*_o` outputs.
- Back-to-back advances replace the captured values every cycle. `padv_i` is honoured even when `ctrl_valid_o` or `execute_valid_o` is 0.

## Where it is used

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`):
- `padv_i`, `padv_ctrl_i` and `pipeline_flush_i` are driven by `padv_execute_o`, `padv_ctrl_o` and `pipeline_flush_o`.
- `execute_except_*_i`, `lsu_except_*_i`, the operation and data inputs, valids and acks are driven by the like-named `*_o` nets (e.g. `execute_op_lsu_load_o`, `alu_valid_o`, `lsu_valid_o`, `ctrl_mfspr_ack_o`, `msync_stall_o`).
- `pc_execute_i` is driven by `pc_decode_to_execute`.
- `pc_ctrl_o` drives `pc_execute_to_ctrl`.
- `OPTION_RF_ADDR_WIDTH` is left at its default.

---

## Files

Edit: `mor1kx_execute_ctrl_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_execute_ctrl_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_i` | in | 1 |  |
| `padv_ctrl_i` | in | 1 |  |
| `execute_except_ibus_err_i` | in | 1 |  |
| `execute_except_itlb_miss_i` | in | 1 |  |
| `execute_except_ipagefault_i` | in | 1 |  |
| `execute_except_illegal_i` | in | 1 |  |
| `execute_except_ibus_align_i` | in | 1 |  |
| `execute_except_syscall_i` | in | 1 |  |
| `lsu_except_dbus_i` | in | 1 |  |
| `lsu_except_align_i` | in | 1 |  |
| `lsu_except_dtlb_miss_i` | in | 1 |  |
| `lsu_except_dpagefault_i` | in | 1 |  |
| `execute_except_trap_i` | in | 1 |  |
| `pipeline_flush_i` | in | 1 |  |
| `op_mul_i` | in | 1 |  |
| `op_lsu_load_i` | in | 1 |  |
| `op_lsu_store_i` | in | 1 |  |
| `op_lsu_atomic_i` | in | 1 |  |
| `lsu_length_i` | in | 2 |  |
| `lsu_zext_i` | in | 1 |  |
| `op_msync_i` | in | 1 |  |
| `op_mfspr_i` | in | 1 |  |
| `op_mtspr_i` | in | 1 |  |
| `alu_valid_i` | in | 1 |  |
| `lsu_valid_i` | in | 1 |  |
| `msync_stall_i` | in | 1 |  |
| `op_jr_i` | in | 1 |  |
| `op_jal_i` | in | 1 |  |
| `op_rfe_i` | in | 1 |  |
| `alu_result_i` | in | 32 |  |
| `adder_result_i` | in | 32 |  |
| `rfb_i` | in | 32 |  |
| `execute_jal_result_i` | in | 32 |  |
| `flag_set_i` | in | 1 |  |
| `flag_clear_i` | in | 1 |  |
| `carry_set_i` | in | 1 |  |
| `carry_clear_i` | in | 1 |  |
| `overflow_set_i` | in | 1 |  |
| `overflow_clear_i` | in | 1 |  |
| `fpcsr_i` | in | 12 |  |
| `fpcsr_set_i` | in | 1 |  |
| `pc_execute_i` | in | 32 |  |
| `execute_rf_wb_i` | in | 1 |  |
| `execute_rfd_adr_i` | in | 5 |  |
| `execute_bubble_i` | in | 1 |  |
| `ctrl_mfspr_ack_i` | in | 1 |  |
| `ctrl_mtspr_ack_i` | in | 1 |  |
| `ctrl_rf_wb_o` | out | 1 | |
| `wb_rf_wb_o` | out | 1 | |
| `ctrl_rfd_adr_o` | out | 5 | |
| `wb_rfd_adr_o` | out | 5 | |
| `ctrl_alu_result_o` | out | 32 | |
| `ctrl_lsu_adr_o` | out | 32 | |
| `ctrl_rfb_o` | out | 32 | |
| `ctrl_flag_set_o` | out | 1 | |
| `ctrl_flag_clear_o` | out | 1 | |
| `ctrl_carry_set_o` | out | 1 | |
| `ctrl_carry_clear_o` | out | 1 | |
| `ctrl_overflow_set_o` | out | 1 | |
| `ctrl_overflow_clear_o` | out | 1 | |
| `ctrl_fpcsr_o` | out | 12 | |
| `ctrl_fpcsr_set_o` | out | 1 | |
| `pc_ctrl_o` | out | 32 | |
| `ctrl_op_mul_o` | out | 1 | |
| `ctrl_op_lsu_load_o` | out | 1 | |
| `ctrl_op_lsu_store_o` | out | 1 | |
| `ctrl_op_lsu_atomic_o` | out | 1 | |
| `ctrl_lsu_length_o` | out | 2 | |
| `ctrl_lsu_zext_o` | out | 1 | |
| `ctrl_op_msync_o` | out | 1 | |
| `ctrl_op_mfspr_o` | out | 1 | |
| `ctrl_op_mtspr_o` | out | 1 | |
| `ctrl_op_rfe_o` | out | 1 | |
| `ctrl_except_ibus_err_o` | out | 1 | |
| `ctrl_except_itlb_miss_o` | out | 1 | |
| `ctrl_except_ipagefault_o` | out | 1 | |
| `ctrl_except_ibus_align_o` | out | 1 | |
| `ctrl_except_illegal_o` | out | 1 | |
| `ctrl_except_syscall_o` | out | 1 | |
| `ctrl_except_dbus_o` | out | 1 | |
| `ctrl_except_dtlb_miss_o` | out | 1 | |
| `ctrl_except_dpagefault_o` | out | 1 | |
| `ctrl_except_align_o` | out | 1 | |
| `ctrl_except_trap_o` | out | 1 | |
| `execute_valid_o` | out | 1 | |
| `ctrl_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_execute_ctrl_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
