# Implement `mor1kx_decode_execute_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_decode_execute_cappuccino`, removed. `mor1kx_decode_execute_cappuccino.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_decode_execute_cappuccino` is used.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_DELAY_SLOT = "ENABLED"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_FPU = "NONE"`, `FEATURE_INBUILT_CHECKERS = "ENABLED"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_decode_execute_cappuccino` is the decode-to-execute pipeline stage of the Cappuccino mor1kx CPU. It:

- registers decoded control signals, operands and exception flags into the execute stage when the pipeline advances;
- resolves, combinationally in decode, immediate jumps and branches (using the predicted flag) and register jumps, and produces the branch strobe and target;
- detects data hazards and `l.rfe`, requesting a bubble;
- computes the link-register value and the branch misprediction recovery target.

The file includes `mor1kx-defines.v`. The module has **no submodules**.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| OPTION_OPERAND_WIDTH | 32 | Data and PC width. |
| OPTION_RESET_PC | 256 | Reset PC. Not used by any logic in this module. |
| OPTION_RF_ADDR_WIDTH | 5 | Register-number width. |
| FEATURE_SYSCALL | "ENABLED" | If "ENABLED", the syscall exception register updates. Otherwise it only takes its reset value and so stays 0. |
| FEATURE_TRAP | "ENABLED" | Same rule, for the trap exception register. |
| FEATURE_DELAY_SLOT | "ENABLED" | "ENABLED": the post-branch PC is pc_decode_i + 8. Otherwise it is pc_decode_i + 4. |
| FEATURE_MULTIPLIER | "THREESTAGE" | Only the value "PIPELINED" enables the multiply hazard terms (P below). |
| FEATURE_FPU | "NONE" | If "NONE", execute_op_fpu_o is constant zero. Otherwise it is a register (see below). |
| FEATURE_INBUILT_CHECKERS | "ENABLED" | No effect on functional behaviour. |

Any `FORMAL`-only assertion code is not required. In particular, do not assume decode operation inputs are one-hot: grading drives arbitrary combinations.

## Ports

**Clocking and pipeline control**
- `clk`, `rst`: clock and reset (active high).
- `padv_i`: advance the decode-to-execute stage.
- `pipeline_flush_i`: flush the pipeline.
- `decode_valid_o`: registered copy of padv_i.
- `decode_bubble_o`: combinational request to insert a bubble.
- `execute_bubble_o`: registered version of the bubble.

**PC, operands and branch**
- `pc_decode_i`: PC of the instruction in decode. `pc_execute_o`: the registered PC.
- `decode_rfb_i`, `execute_rfb_i`: register B value as seen from decode and from execute.
- `predicted_flag_i`: predicted compare flag. `execute_predicted_flag_o`: its captured copy.
- `execute_mispredict_target_o`: PC to use if a conditional branch was mispredicted.
- `decode_branch_o`, `decode_branch_target_o`: branch taken in decode, and its target.
- `execute_jal_result_o`: link address.

**Decode fields, each registered to the corresponding `execute_*` output**
- ALU opcodes: `decode_opc_alu_i`, `decode_opc_alu_secondary_i`.
- Immediates: `decode_imm16_i`, `decode_immediate_i`, `decode_immediate_sel_i`, and `decode_immjbr_upper_i` (upper 10 bits of the jump/branch offset).
- Adder controls: `decode_adder_do_sub_i`, `decode_adder_do_carry_i`.
- `decode_rfd_adr_i`: destination register number.
- `decode_rf_wb_i`: register write-back enable.
- Operation flags `decode_op_*_i`: alu, setflag, jbr (immediate jump/branch), jr (register jump), jal, bf, bnf, brcond, branch, lsu_load, lsu_store, lsu_atomic, mfspr, mtspr, rfe, add, mul, mul_signed, mul_unsigned, div, div_signed, div_unsigned, shift, ffl1, movhi, ext, msync, and the multi-bit fpu.
- LSU attributes: `decode_lsu_length_i`, `decode_lsu_zext_i`.
- `decode_opc_insn_i`: the 6-bit major opcode, registered to `execute_opc_insn_o`.

**Hazard inputs**
- `decode_rfa_adr_i`, `decode_rfb_adr_i`: source register numbers in decode.
- `ctrl_rfd_adr_i`: destination register number in the ctrl stage.
- `ctrl_op_lsu_load_i`, `ctrl_op_mfspr_i`, `ctrl_op_mul_i`: operation in the ctrl stage.

**Exceptions**
- Inputs `decode_except_{ibus_err, itlb_miss, ipagefault, illegal, syscall, trap}_i`.
- Registered outputs `execute_except_*_o` for the same six, plus `execute_except_ibus_align_o`, which is generated internally.

## Behaviour: combinational logic

Let P = 1 if FEATURE_MULTIPLIER is "PIPELINED", else 0 (0 when graded). Register-number comparisons are plain full-width equality. Register 0 is not special, and there is no check of whether the instruction actually uses the register.

**Internal terms**

- **Ctrl interlock** CI = (ctrl_op_lsu_load_i OR ctrl_op_mfspr_i OR (ctrl_op_mul_i AND P)) AND (decode_rfa_adr_i == ctrl_rfd_adr_i OR decode_rfb_adr_i == ctrl_rfd_adr_i).
- **EXA** = (decode_rfa_adr_i == execute_rfd_adr_o).
- **EXB** = (decode_rfb_adr_i == execute_rfd_adr_o).
- **Immediate branch** BI = decode_op_jbr_i AND (decode_opc_insn_i[2:1] == 00 OR decode_opc_insn_i[2] == predicted_flag_i). The intended opcodes are l.j = 0 and l.jal = 1 (always taken), l.bnf = 3 (taken if the predicted flag is 0) and l.bf = 4 (taken if it is 1). The formula applies to every opcode value.
- **Immediate target** TI = pc_decode_i + offset, modulo 2^32. The offset is the 28-bit value {decode_immjbr_upper_i[9:0], decode_imm16_i[15:0], 2'b00}, sign-extended from decode_immjbr_upper_i[9] with 4 extra bits.
- **Register branch** BR = decode_op_jr_i AND NOT (CI OR (execute_rf_wb_o AND EXB)). Only rfb counts in the execute term, but CI includes both rfa and rfb.
- **Next PC** NP = pc_decode_i + 8 with a delay slot, else pc_decode_i + 4.

**Outputs**

- **decode_branch_o** = (BI OR BR) AND NOT pipeline_flush_i.
- **decode_branch_target_o**, driven at all times, even when there is no branch:
  - if BI: TI (BI here is not gated by flush);
  - else if execute_bubble_o OR execute_op_jr_o: execute_rfb_i;
  - else: decode_rfb_i.
- **Alignment exception (internal)** = decode_branch_o AND (decode_branch_target_o[1:0] != 0).
- **Mispredict target (internal)** = TI if (decode_op_bf_i AND NOT predicted_flag_i) OR (decode_op_bnf_i AND predicted_flag_i), else NP. It does not depend on decode_op_jbr_i.
- **decode_bubble_o** = padv_i AND (any of the following):
  1. (execute_op_lsu_load_o OR execute_op_mfspr_o OR (execute_op_mul_o AND P)) AND (EXA OR EXB). This term is not qualified by execute_rf_wb_o.
  2. P AND decode_op_mul_i AND (CI OR (execute_rf_wb_o AND (EXA OR EXB))).
  3. decode_op_jr_i AND (CI OR (execute_rf_wb_o AND EXB)).
  4. execute_op_lsu_store_o AND execute_op_lsu_atomic_o.
  5. decode_op_rfe_i.

  decode_bubble_o is not gated by rst or pipeline_flush_i.
- **execute_op_fpu_o** is constant all-zero when FEATURE_FPU is "NONE".

## Behaviour: registers

All outputs named `execute_*` (except the constant FPU output), plus `pc_execute_o` and `decode_valid_o`, are registers clocked on the rising edge of clk. For every register described with a reset, and also for `pc_execute_o`, put the `` `OR_ASYNC_RST `` macro from the defines file in the sensitivity list after `posedge clk`, following the design's convention. The registers in group F have no such macro.

Where several conditions are listed, the priority is rst, then pipeline_flush_i, then padv_i, and otherwise the register holds.

### Group A: cleared by reset and flush; zeroed by a bubble
Members: `execute_op_{bf, bnf, alu, add, mul, mul_signed, mul_unsigned, div, div_signed, div_unsigned, shift, ffl1, movhi, ext, msync, lsu_load, lsu_store, lsu_atomic, setflag, jbr, jr, jal, brcond, branch}_o`, `execute_rf_wb_o`, `execute_adder_do_sub_o`, `execute_adder_do_carry_o`, and `execute_opc_insn_o`.

- rst or flush: 0. The exception is execute_opc_insn_o, which becomes the NOP opcode `OR1K_OPCODE_NOP` (6'h05).
- padv_i: if decode_bubble_o is 1, the same cleared value; else the matching decode input.

If FEATURE_FPU is not "NONE", the FPU op register behaves the same way, with cleared value 0.

### Group B: `execute_op_mfspr_o`, `execute_op_mtspr_o`
- rst: 0.
- **pipeline_flush_i does NOT clear these. While flush is high (and rst low) they hold their value, even if padv_i = 1.**
- Otherwise, on padv_i: 0 if decode_bubble_o, else the decode input.

### Group C: `execute_op_rfe_o`
- rst or flush: 0.
- padv_i: decode_op_rfe_i. It is **not** cleared by a bubble, so an rfe keeps propagating even though it causes decode_bubble_o.

### Group D: `execute_bubble_o`
- rst or flush: 0.
- padv_i: decode_bubble_o.

### Group E: exceptions and decode_valid_o
For the exception registers: rst gives 0; otherwise padv_i loads the source. **Neither flush nor bubble affects them.**

| Register | Source |
|---|---|
| execute_except_syscall_o | decode_except_syscall_i (only if FEATURE_SYSCALL is "ENABLED") |
| execute_except_trap_o | decode_except_trap_i (only if FEATURE_TRAP is "ENABLED") |
| execute_except_illegal_o | decode_except_illegal_i |
| execute_except_ibus_err_o | decode_except_ibus_err_i |
| execute_except_itlb_miss_o | decode_except_itlb_miss_i |
| execute_except_ipagefault_o | decode_except_ipagefault_i |
| execute_except_ibus_align_o | internal alignment exception |

`decode_valid_o`: rst gives 0; otherwise it takes padv_i on every clock, regardless of flush or bubble.

`pc_execute_o`: it has **no reset value**. Whenever its process triggers and padv_i = 1, it loads pc_decode_i, whatever the state of rst, flush or bubble. Its sensitivity list includes the macro, as noted above.

### Group F: datapath registers
These have no reset, and rst, flush and bubble have no effect on them. They are clocked on `posedge clk` only.

| Register(s) | Load condition | Value |
|---|---|---|
| execute_rfd_adr_o | padv_i | decode_rfd_adr_i |
| execute_lsu_length_o, execute_lsu_zext_o | padv_i | matching decode inputs |
| execute_imm16_o, execute_immediate_o, execute_immediate_sel_o | padv_i | matching decode inputs |
| execute_immjbr_upper_o | padv_i | decode_immjbr_upper_i |
| execute_opc_alu_o, execute_opc_alu_secondary_o | padv_i | matching decode inputs |
| execute_jal_result_o | padv_i | NP |
| execute_mispredict_target_o | padv_i AND decode_op_brcond_i | internal mispredict target |
| execute_predicted_flag_o | padv_i AND decode_op_brcond_i | predicted_flag_i |

## Timing

- Registered outputs show decode values one cycle after an edge with padv_i = 1. decode_valid_o is high in exactly the cycle following each such edge (when not in reset).
- decode_branch_o, decode_branch_target_o and decode_bubble_o are zero-latency combinational functions of the current inputs and state.
- A bubble on an advancing edge loads group A and B with the cleared values and sets execute_bubble_o. Group C, E and F still capture their decode inputs, including execute_rfd_adr_o.
- After a load or mfspr bubble, execute_op_lsu_load_o and execute_op_mfspr_o are 0, so term 1 drops on the next advance.
- For a register jump that was bubbled, the next cycle has execute_bubble_o = 1, so the target comes from execute_rfb_i.

## Corner cases

- With padv_i = 0, decode_bubble_o is 0, but decode_branch_o can still be 1.
- With flush and padv_i both high:
  - groups A, C and D clear;
  - group B holds;
  - groups E and F and pc_execute_o load (the align exception loads 0 because decode_branch_o is 0);
  - decode_valid_o becomes 1.
- Because group B survives a flush, a stale execute_op_mfspr_o can still raise decode_bubble_o afterwards.
- A rfe in decode with padv_i = 1 gives a bubble on every such cycle. execute_op_rfe_o becomes 1 unless flush or rst is active.
- BI and BR can both be true; BI selects the target.
- An immediate-branch target is always word-aligned relative to pc_decode_i, so an unaligned pc_decode_i can raise the align exception.

## Where it is used

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`). `clk`, `rst` and the `execute_*` outputs follow the design's name-based (Verilog-mode AUTOINST) wiring, except where the template renames them.

| Port(s) | Connected to |
|---|---|
| padv_i | padv_decode_o |
| pipeline_flush_i | pipeline_flush_o |
| pc_decode_i | pc_fetch_to_decode |
| pc_execute_o | pc_decode_to_execute |
| decode_rfb_i, execute_rfb_i | decode_rfb_o, execute_rfb_o (register file) |
| predicted_flag_i | predicted_flag_o (branch prediction) |
| ctrl_rfd_adr_i, ctrl_op_lsu_load_i, ctrl_op_mfspr_i, ctrl_op_mul_i | the corresponding ctrl_*_o signals |
| decode_lsu_length_i | decode_lsu_length_o[1:0] |
| decode_opc_insn_i | decode_opc_insn_o (6 bits) |
| other decode_*_i | the same-named decode_*_o signals from the decoder |

The template also lists a `flag_i` mapping (to ctrl_flag_o), but the module has no such port.

---

## Files

Edit: `mor1kx_decode_execute_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_decode_execute_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_i` | in | 1 |  |
| `pc_decode_i` | in | 32 |  |
| `decode_rfb_i` | in | 32 |  |
| `execute_rfb_i` | in | 32 |  |
| `predicted_flag_i` | in | 1 |  |
| `pipeline_flush_i` | in | 1 |  |
| `decode_opc_alu_i` | in | 4 |  |
| `decode_opc_alu_secondary_i` | in | 4 |  |
| `decode_imm16_i` | in | 16 |  |
| `decode_immediate_i` | in | 32 |  |
| `decode_immediate_sel_i` | in | 1 |  |
| `decode_adder_do_sub_i` | in | 1 |  |
| `decode_adder_do_carry_i` | in | 1 |  |
| `decode_immjbr_upper_i` | in | 10 |  |
| `decode_rfd_adr_i` | in | 5 |  |
| `decode_rfa_adr_i` | in | 5 |  |
| `decode_rfb_adr_i` | in | 5 |  |
| `ctrl_rfd_adr_i` | in | 5 |  |
| `ctrl_op_lsu_load_i` | in | 1 |  |
| `ctrl_op_mfspr_i` | in | 1 |  |
| `ctrl_op_mul_i` | in | 1 |  |
| `decode_rf_wb_i` | in | 1 |  |
| `decode_op_alu_i` | in | 1 |  |
| `decode_op_setflag_i` | in | 1 |  |
| `decode_op_jbr_i` | in | 1 |  |
| `decode_op_jr_i` | in | 1 |  |
| `decode_op_jal_i` | in | 1 |  |
| `decode_op_bf_i` | in | 1 |  |
| `decode_op_bnf_i` | in | 1 |  |
| `decode_op_brcond_i` | in | 1 |  |
| `decode_op_branch_i` | in | 1 |  |
| `decode_op_lsu_load_i` | in | 1 |  |
| `decode_op_lsu_store_i` | in | 1 |  |
| `decode_op_lsu_atomic_i` | in | 1 |  |
| `decode_lsu_length_i` | in | 2 |  |
| `decode_lsu_zext_i` | in | 1 |  |
| `decode_op_mfspr_i` | in | 1 |  |
| `decode_op_mtspr_i` | in | 1 |  |
| `decode_op_rfe_i` | in | 1 |  |
| `decode_op_add_i` | in | 1 |  |
| `decode_op_mul_i` | in | 1 |  |
| `decode_op_mul_signed_i` | in | 1 |  |
| `decode_op_mul_unsigned_i` | in | 1 |  |
| `decode_op_div_i` | in | 1 |  |
| `decode_op_div_signed_i` | in | 1 |  |
| `decode_op_div_unsigned_i` | in | 1 |  |
| `decode_op_shift_i` | in | 1 |  |
| `decode_op_ffl1_i` | in | 1 |  |
| `decode_op_movhi_i` | in | 1 |  |
| `decode_op_ext_i` | in | 1 |  |
| `decode_op_msync_i` | in | 1 |  |
| `decode_op_fpu_i` | in | 8 |  |
| `decode_opc_insn_i` | in | 6 |  |
| `decode_except_ibus_err_i` | in | 1 |  |
| `decode_except_itlb_miss_i` | in | 1 |  |
| `decode_except_ipagefault_i` | in | 1 |  |
| `decode_except_illegal_i` | in | 1 |  |
| `decode_except_syscall_i` | in | 1 |  |
| `decode_except_trap_i` | in | 1 |  |
| `execute_predicted_flag_o` | out | 1 | |
| `execute_mispredict_target_o` | out | 32 | |
| `execute_opc_alu_o` | out | 4 | |
| `execute_opc_alu_secondary_o` | out | 4 | |
| `execute_imm16_o` | out | 16 | |
| `execute_immediate_o` | out | 32 | |
| `execute_immediate_sel_o` | out | 1 | |
| `execute_adder_do_sub_o` | out | 1 | |
| `execute_adder_do_carry_o` | out | 1 | |
| `execute_immjbr_upper_o` | out | 10 | |
| `execute_rfd_adr_o` | out | 5 | |
| `execute_rf_wb_o` | out | 1 | |
| `execute_op_alu_o` | out | 1 | |
| `execute_op_setflag_o` | out | 1 | |
| `execute_op_jbr_o` | out | 1 | |
| `execute_op_jr_o` | out | 1 | |
| `execute_op_jal_o` | out | 1 | |
| `execute_op_brcond_o` | out | 1 | |
| `execute_op_branch_o` | out | 1 | |
| `execute_op_lsu_load_o` | out | 1 | |
| `execute_op_lsu_store_o` | out | 1 | |
| `execute_op_lsu_atomic_o` | out | 1 | |
| `execute_lsu_length_o` | out | 2 | |
| `execute_lsu_zext_o` | out | 1 | |
| `execute_op_mfspr_o` | out | 1 | |
| `execute_op_mtspr_o` | out | 1 | |
| `execute_op_rfe_o` | out | 1 | |
| `execute_op_add_o` | out | 1 | |
| `execute_op_mul_o` | out | 1 | |
| `execute_op_mul_signed_o` | out | 1 | |
| `execute_op_mul_unsigned_o` | out | 1 | |
| `execute_op_div_o` | out | 1 | |
| `execute_op_div_signed_o` | out | 1 | |
| `execute_op_div_unsigned_o` | out | 1 | |
| `execute_op_shift_o` | out | 1 | |
| `execute_op_ffl1_o` | out | 1 | |
| `execute_op_movhi_o` | out | 1 | |
| `execute_op_ext_o` | out | 1 | |
| `execute_op_bf_o` | out | 1 | |
| `execute_op_bnf_o` | out | 1 | |
| `execute_op_msync_o` | out | 1 | |
| `execute_op_fpu_o` | out | 8 | |
| `execute_jal_result_o` | out | 32 | |
| `execute_opc_insn_o` | out | 6 | |
| `decode_branch_o` | out | 1 | |
| `decode_branch_target_o` | out | 32 | |
| `execute_except_ibus_err_o` | out | 1 | |
| `execute_except_itlb_miss_o` | out | 1 | |
| `execute_except_ipagefault_o` | out | 1 | |
| `execute_except_illegal_o` | out | 1 | |
| `execute_except_ibus_align_o` | out | 1 | |
| `execute_except_syscall_o` | out | 1 | |
| `execute_except_trap_o` | out | 1 | |
| `pc_execute_o` | out | 32 | |
| `decode_valid_o` | out | 1 | |
| `decode_bubble_o` | out | 1 | |
| `execute_bubble_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_decode_execute_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
