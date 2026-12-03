# Implement `mor1kx_execute_ctrl_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_execute_ctrl_cappuccino`, removed. `mor1kx_execute_ctrl_cappuccino.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_execute_ctrl_cappuccino` is used.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_FPU = "NONE"`, `FEATURE_MULTIPLIER = "THREESTAGE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_execute_ctrl_cappuccino` is the pipeline boundary between the execute stage and the control/memory stage of the Cappuccino mor1kx pipeline. It:

- registers execute-stage results, operation strobes and exception flags into `ctrl_*` outputs;
- registers the register-file write-back enable and destination address one stage further, into `wb_*` outputs;
- generates the combinational `ctrl_valid_o` and `execute_valid_o` signals used for stalling.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Data and address width | 32 |
| `OPTION_RESET_PC` | Reset value of `pc_ctrl_o` (use the parameter, not a literal) | 256 (0x00000100) |
| `OPTION_RF_ADDR_WIDTH` | Register-file address width | 5 |
| `FEATURE_FPU` | `"NONE"` or enabled (any other string); controls the FPCSR registers | `"NONE"` |
| `FEATURE_MULTIPLIER` | Only the value `"PIPELINED"` changes behaviour here (`ctrl_op_mul_o`) | `"THREESTAGE"` |

## Ports

**Clock, reset and pipeline control**
- `clk`: rising-edge clock.
- `rst`: active-high reset. Registers listed as "reset" below use the sensitivity `posedge clk` followed by the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v`. Use that macro the same way.
- `padv_i`: advance the execute-to-ctrl registers.
- `padv_ctrl_i`: advance the ctrl stage (used only for write-back).
- `pipeline_flush_i`: flush request.
- `execute_bubble_i`: the instruction leaving execute is an inserted bubble.

**Exception inputs**
- From the execute stage: `execute_except_ibus_err_i`, `execute_except_itlb_miss_i`, `execute_except_ipagefault_i`, `execute_except_illegal_i`, `execute_except_ibus_align_i`, `execute_except_syscall_i`, `execute_except_trap_i`.
- From the LSU: `lsu_except_dbus_i`, `lsu_except_align_i`, `lsu_except_dtlb_miss_i`, `lsu_except_dpagefault_i`.

**Operation inputs (execute stage)**
- `op_mul_i`: multiply.
- `op_lsu_load_i`, `op_lsu_store_i`, `op_lsu_atomic_i`: load, store, atomic.
- `lsu_length_i` (access size), `lsu_zext_i` (zero-extend load).
- `op_msync_i`, `op_mfspr_i`, `op_mtspr_i`, `op_rfe_i`: msync, SPR read, SPR write, return from exception.
- `op_jal_i`: jump-and-link.
- `op_jr_i`: jump register. It is **unused**.

**Status inputs**
- `alu_valid_i`: ALU result ready.
- `lsu_valid_i`: LSU access complete.
- `msync_stall_i`: msync still pending.
- `ctrl_mfspr_ack_i`, `ctrl_mtspr_ack_i`: SPR access acknowledges for the ctrl stage.

**Data inputs**
- `alu_result_i`: ALU result.
- `adder_result_i`: adder result (load/store address).
- `rfb_i`: operand B.
- `execute_jal_result_i`: link value.
- `pc_execute_i`: PC of the execute instruction.
- `flag_set_i`, `flag_clear_i`, `carry_set_i`, `carry_clear_i`, `overflow_set_i`, `overflow_clear_i`: SR bit update requests.
- `fpcsr_i`, `fpcsr_set_i`: FPU status value and update strobe.
- `execute_rf_wb_i`: instruction writes the register file.
- `execute_rfd_adr_i`: destination register.

**Outputs**
- `ctrl_*`: ctrl-stage copies of the corresponding inputs. `ctrl_lsu_adr_o` holds the load/store address, and `ctrl_except_align_o` and `ctrl_except_dbus_o` etc. hold the LSU exceptions.
- `pc_ctrl_o`: PC of the ctrl-stage instruction.
- `wb_rf_wb_o`, `wb_rfd_adr_o`: write-back enable and address.
- `execute_valid_o`, `ctrl_valid_o`: stage completion signals.

All outputs declared `reg` are registers. Only the two `*_valid_o` outputs are combinational.

## Behaviour

### Combinational outputs

A ctrl-stage stall, `ctrl_stall`, is the OR of:

1. (`ctrl_op_lsu_load_o` OR `ctrl_op_lsu_store_o`) AND NOT `lsu_valid_i`
2. `ctrl_op_msync_o` AND `msync_stall_i`
3. `ctrl_op_mfspr_o` AND NOT `ctrl_mfspr_ack_i`
4. `ctrl_op_mtspr_o` AND NOT `ctrl_mtspr_ack_i`

Then:

- `ctrl_valid_o` = NOT `ctrl_stall`
- `execute_valid_o` = `alu_valid_i` AND NOT `ctrl_stall`

These use the current registered `ctrl_op_*` values and the current inputs. They are not gated by `rst` or `pipeline_flush_i`.

### Sequential outputs

In the tables below, priority runs top to bottom, the first true condition wins, and "otherwise" means hold. All conditions and right-hand sides use pre-edge values.

#### Exception registers

These come in three groups with **different** behaviour.

| Outputs | `rst` | else `pipeline_flush_i` | else |
|---|---|---|---|
| `ctrl_except_ibus_err_o`, `ctrl_except_itlb_miss_o`, `ctrl_except_ipagefault_o`, `ctrl_except_ibus_align_o`, `ctrl_except_illegal_o`, `ctrl_except_syscall_o`, `ctrl_except_trap_o` | 0 | 0 | if `padv_i`, load the matching `execute_except_*_i`; otherwise hold |
| `ctrl_except_dbus_o`, `ctrl_except_align_o` | 0 | 0 | load `lsu_except_dbus_i` / `lsu_except_align_i` **every cycle**, regardless of `padv_i` |
| `ctrl_except_dtlb_miss_o`, `ctrl_except_dpagefault_o` | **hold (no reset value)** | **hold (not cleared)** | load `lsu_except_dtlb_miss_i` / `lsu_except_dpagefault_i` every cycle |

The last row is intentional and must be reproduced. These two registers are written only when both `rst` and `pipeline_flush_i` are low. They sit in a reset-sensitive process but are not assigned in its reset branch.

#### LSU operation registers

This applies to `ctrl_op_lsu_load_o`, `ctrl_op_lsu_store_o` and `ctrl_op_lsu_atomic_o`:

1. `rst`: 0.
2. Else if any of the **registered** outputs `ctrl_except_align_o`, `ctrl_except_dbus_o`, `ctrl_except_dtlb_miss_o`, `ctrl_except_dpagefault_o` is 1: 0. This overrides `padv_i`.
3. Else if `padv_i`: load `op_lsu_load_i`, `op_lsu_store_i`, `op_lsu_atomic_i` respectively.
4. Else if `pipeline_flush_i`: 0.
5. Otherwise hold.

#### Other operation registers

This applies to `ctrl_op_mfspr_o`, `ctrl_op_mtspr_o`, `ctrl_op_rfe_o` and `ctrl_op_msync_o`:

1. `rst`: 0.
2. Else if `padv_i`: load the matching `op_*_i`.
3. Else if `pipeline_flush_i`: 0.
4. Otherwise hold.

`padv_i` has priority over the flush.

#### `ctrl_op_mul_o`

- If `FEATURE_MULTIPLIER` is `"PIPELINED"`: reset to 0; else `padv_i` loads `op_mul_i`; else `pipeline_flush_i` clears it; otherwise hold.
- For any other value, including the graded `"THREESTAGE"`: it is a register clocked on `posedge clk` only that loads 0 every cycle.

#### SR update registers

This applies to `ctrl_flag_set_o`, `ctrl_flag_clear_o`, `ctrl_carry_set_o`, `ctrl_carry_clear_o`, `ctrl_overflow_set_o` and `ctrl_overflow_clear_o`:

1. `rst`: 0.
2. Else if `padv_i`: load the matching input.
3. Otherwise hold.

`pipeline_flush_i` has **no effect**. Set and clear are independent, so both may be 1.

#### `pc_ctrl_o`

1. `rst`: `OPTION_RESET_PC`.
2. Else if `padv_i` AND NOT `execute_bubble_i`: load `pc_execute_i`.
3. Otherwise hold.

Flush has no effect.

#### FPCSR registers (`ctrl_fpcsr_o`, `ctrl_fpcsr_set_o`)

- With `FEATURE_FPU` = `"NONE"` (graded): reset to 0 and never loaded with anything else. `fpcsr_i` and `fpcsr_set_i` are ignored.
- Otherwise: `rst` gives 0; else `pipeline_flush_i` gives 0; else `padv_i` loads `fpcsr_i` and `fpcsr_set_i`; otherwise hold. Here flush beats `padv_i`.

#### `ctrl_rf_wb_o`

1. `rst`: 0.
2. Else if `padv_i`: load `execute_rf_wb_i`.
3. Else if (`ctrl_op_mfspr_o` AND `ctrl_mfspr_ack_i`) OR (`ctrl_op_lsu_load_o` AND `lsu_valid_i`): 0. This stops repeated writes and false ctrl-stage bypass once the access has completed.
4. Else if `pipeline_flush_i`: 0.
5. Otherwise hold.

#### `wb_rf_wb_o` (assigned every clock)

1. `rst`: 0.
2. Else if `pipeline_flush_i`: 0.
3. Else if `ctrl_op_mfspr_o`: `ctrl_rf_wb_o` AND `ctrl_mfspr_ack_i`.
4. Else if `ctrl_op_lsu_load_o`: `ctrl_rf_wb_o` AND `lsu_valid_i`.
5. Else: `ctrl_rf_wb_o` AND `padv_ctrl_i`.

In cases 3 and 4, `padv_ctrl_i` is irrelevant. mfspr takes precedence over load if both are set.

#### Datapath registers without reset

These are clocked on `posedge clk` only. They ignore both `rst` and `pipeline_flush_i`, so they **still load while `rst` is high** if their condition holds.

| Output | Load condition | Value |
|---|---|---|
| `ctrl_alu_result_o` | `padv_i` | `execute_jal_result_i` if `op_jal_i`, else `alu_result_i` |
| `ctrl_lsu_adr_o` | `padv_i` AND (`op_lsu_load_i` OR `op_lsu_store_i`) | `adder_result_i` (`op_lsu_atomic_i` alone does not load it) |
| `ctrl_rfb_o` | `padv_i` | `rfb_i` |
| `ctrl_lsu_length_o` | `padv_i` | `lsu_length_i` (all four 2-bit codes pass unchanged) |
| `ctrl_lsu_zext_o` | `padv_i` | `lsu_zext_i` |
| `ctrl_rfd_adr_o` | `padv_i` | `execute_rfd_adr_i` |
| `wb_rfd_adr_o` | every clock | `ctrl_rfd_adr_o` (its previous value) |

## Timing

- Execute-to-ctrl latency is one clock edge with `padv_i` high. Write-back signals follow one edge after the ctrl stage.
- `wb_rfd_adr_o` is always `ctrl_rfd_adr_o` delayed by one cycle.
- An LSU exception input appears on its `ctrl_except_*` output after one edge. The LSU operation registers are then cleared at the **following** edge, and are held at 0 for as long as any of those four registered flags remains 1.
- For a load in ctrl with `lsu_valid_i` high, `padv_i` low and no flush or reset, the next cycle has `wb_rf_wb_o` equal to the old `ctrl_rf_wb_o`, and `ctrl_rf_wb_o` = 0. `ctrl_op_lsu_load_o` itself stays set until `padv_i`, a flush or an exception changes it. mfspr with its ack behaves the same way.

## Corner cases

- Inputs are not assumed one-hot. Any combination of operation strobes may be registered simultaneously, and each formula above applies independently. The original's formal-only assumptions and assertions need not be implemented.
- With `padv_i` and `pipeline_flush_i` both high:
  - the operation registers and `ctrl_rf_wb_o` load their inputs (LSU operations still yield to registered LSU exceptions);
  - the execute exception flags, `ctrl_except_dbus_o`, `ctrl_except_align_o` and `wb_rf_wb_o` clear;
  - `ctrl_except_dtlb_miss_o` and `ctrl_except_dpagefault_o` hold.
- Because the dtlb-miss and page-fault flags survive reset and flush, they can keep the LSU operation registers cleared after a flush, until a later cycle without `rst` or flush reloads them.

## Submodules

None. The module instantiates nothing.

## Where it is used

It is instantiated once, in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`). `OPTION_OPERAND_WIDTH`, `OPTION_RESET_PC`, `FEATURE_FPU` and `FEATURE_MULTIPLIER` are passed through. `OPTION_RF_ADDR_WIDTH` is left at its default.

| Port | Driven by |
|---|---|
| `padv_i` | `padv_execute_o` |
| `padv_ctrl_i` | `padv_ctrl_o` |
| `execute_except_*_i` | the matching `execute_except_*_o` |
| `lsu_except_*_i` | the matching `lsu_except_*_o` |
| `op_mul_i`, `op_lsu_load_i`, `op_lsu_store_i`, `op_lsu_atomic_i`, `op_msync_i`, `op_mfspr_i`, `op_mtspr_i`, `op_jr_i`, `op_jal_i`, `op_rfe_i` | the matching `execute_op_*_o` |
| `lsu_length_i`, `lsu_zext_i` | `execute_lsu_length_o`, `execute_lsu_zext_o` |
| `alu_valid_i`, `lsu_valid_i`, `msync_stall_i` | `alu_valid_o`, `lsu_valid_o`, `msync_stall_o` |
| `alu_result_i`, `adder_result_i`, `execute_jal_result_i`, `rfb_i` | `alu_result_o`, `adder_result_o`, `execute_jal_result_o`, `execute_rfb_o` |
| `flag_*_i`, `carry_*_i`, `overflow_*_i`, `fpcsr_i`, `fpcsr_set_i` | the same names with the `_o` suffix |
| `pc_execute_i` | `pc_decode_to_execute` |
| `execute_rf_wb_i`, `execute_rfd_adr_i` | `execute_rf_wb_o`, `execute_rfd_adr_o` |
| `ctrl_mfspr_ack_i`, `ctrl_mtspr_ack_i` | `ctrl_mfspr_ack_o`, `ctrl_mtspr_ack_o` |
| `pipeline_flush_i`, `execute_bubble_i` | `pipeline_flush_o`, `execute_bubble_o` |

The output `pc_ctrl_o` connects to `pc_execute_to_ctrl`.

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
