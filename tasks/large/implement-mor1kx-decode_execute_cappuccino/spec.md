# Implement `mor1kx_decode_execute_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_decode_execute_cappuccino`, removed. `mor1kx_decode_execute_cappuccino.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_decode_execute_cappuccino` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_DELAY_SLOT = "ENABLED"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_FPU = "NONE"`, `FEATURE_INBUILT_CHECKERS = "ENABLED"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

This block is the decode-to-execute boundary of the cappuccino OpenRISC pipeline. It passes decoded instruction information to the execute stage, detects hazards that require a bubble, resolves jumps and branches in decode, computes link and mispredict addresses, and forwards fetch and decode exceptions.

## Parameters

| Name | Meaning (graded value) |
|---|---|
| OPTION_OPERAND_WIDTH | Data and address width (32) |
| OPTION_RESET_PC | Reset vector (256). It has no observable effect here. |
| OPTION_RF_ADDR_WIDTH | Register address width (5) |
| FEATURE_SYSCALL / FEATURE_TRAP | "ENABLED": the corresponding exception is forwarded. Otherwise that output never leaves its reset value of 0. |
| FEATURE_DELAY_SLOT | "ENABLED": the return/fall-through address is `pc_decode_i`+8, otherwise +4 |
| FEATURE_MULTIPLIER | Only "PIPELINED" adds multiply hazards. With "THREESTAGE", `ctrl_op_mul_i`, `decode_op_mul_i` and `execute_op_mul_o` cause no hazards. |
| FEATURE_FPU | "NONE": `execute_op_fpu_o` is constantly 0 |
| FEATURE_INBUILT_CHECKERS | No functional effect |

## Ports

- **Control:** `clk`; `rst`; `padv_i` (advance decode into execute); `pipeline_flush_i`.
- **Decode inputs:** `decode_*_i` and `pc_decode_i` describe the instruction in decode. `decode_rfb_i` and `execute_rfb_i` are register B values. `predicted_flag_i` is the predicted flag.
- **Control-stage inputs:** `ctrl_rfd_adr_i`, `ctrl_op_lsu_load_i`, `ctrl_op_mfspr_i` and `ctrl_op_mul_i` describe the instruction in the control stage.
- **Execute outputs:** `execute_*_o` and `pc_execute_o` describe the instruction handed to execute.
- **Other outputs:** `decode_branch_o` and `decode_branch_target_o` redirect fetch. `decode_bubble_o` requests a bubble. `decode_valid_o` reports an advance.

## Behaviour and timing

Only `decode_bubble_o`, `decode_branch_o` and `decode_branch_target_o` are combinational. They depend on current inputs and, where stated, current output values. All other outputs (except the constant `execute_op_fpu_o`) change at clock edges, with one cycle of latency, and otherwise hold. Reset follows the `` `OR_ASYNC_RST `` convention of `mor1kx-defines.v`.

### Hazards and bubble

A **register-B execute dependency** exists when `execute_rf_wb_o` is 1 and `decode_rfb_adr_i` equals `execute_rfd_adr_o`.

A **control-stage hazard** exists when (`ctrl_op_lsu_load_i` or `ctrl_op_mfspr_i`) is 1, and `ctrl_rfd_adr_i` equals `decode_rfa_adr_i` or `decode_rfb_adr_i`.

Register 0 gets no exemption, and no "operand used" qualification applies.

`decode_bubble_o` is 1 only if `padv_i` is 1 and at least one of these holds:
1. (`execute_op_lsu_load_o` or `execute_op_mfspr_o`) is 1, and `execute_rfd_adr_o` equals `decode_rfa_adr_i` or `decode_rfb_adr_i`. This does not require `execute_rf_wb_o`.
2. `decode_op_jr_i` is 1, and there is a control-stage hazard or a register-B execute dependency.
3. `execute_op_lsu_store_o` and `execute_op_lsu_atomic_o` are both 1.
4. `decode_op_rfe_i` is 1.

`pipeline_flush_i` and `rst` do not directly gate it.

With "PIPELINED" only: condition 1 also applies for `execute_op_mul_o`; the control-stage hazard also includes `ctrl_op_mul_i`; and `decode_op_mul_i` with a control-stage hazard, or with `execute_rf_wb_o` and an A or B match against `execute_rfd_adr_o`, also bubbles.

### Branch

An **immediate branch** is taken when `decode_op_jbr_i` is 1 and either `decode_opc_insn_i[2:1]` = 00, or `decode_opc_insn_i[2]` equals `predicted_flag_i`.

A **register branch** is taken when `decode_op_jr_i` is 1 and there is neither a control-stage hazard nor a register-B execute dependency.

`decode_branch_o` is 1 if either is taken and `pipeline_flush_i` is 0. It does not depend on `padv_i`.

The **immediate target** is `pc_decode_i` plus the 32-bit sign extension of the 28-bit value {`decode_immjbr_upper_i`, `decode_imm16_i`, 2'b00}, modulo 2^32.

`decode_branch_target_o` is always driven, even with no branch or during a flush:
- If the immediate-branch condition holds, it is the immediate target. This has priority over `decode_op_jr_i`.
- Otherwise, it is `execute_rfb_i` if `execute_bubble_o` or `execute_op_jr_o` is 1.
- Otherwise, it is `decode_rfb_i`.

### Registered outputs cleared by reset, flush and bubble

Priority is `rst`, then `pipeline_flush_i` (regardless of `padv_i`), then `padv_i`. Otherwise the value holds. Reset and flush give the cleared value. On an advance, the output takes the cleared value if `decode_bubble_o` is 1, else its corresponding decode input.

This applies to:
- `execute_rf_wb_o`
- `execute_op_{alu,add,mul,mul_signed,mul_unsigned,div,div_signed,div_unsigned,shift,ffl1,movhi,ext,msync,lsu_load,lsu_store,lsu_atomic,setflag,jbr,jr,jal,brcond,branch,bf,bnf}_o`
- `execute_adder_do_sub_o`, `execute_adder_do_carry_o`
- `execute_opc_insn_o`, whose cleared value is `` `OR1K_OPCODE_NOP ``

All other cleared values are 0.

**Exceptions to that rule:**
- `execute_op_mfspr_o` and `execute_op_mtspr_o`: reset and bubbled advances clear them, but a flush does **not** clear them. They **hold** during any flush cycle, even if `padv_i` is 1.
- `execute_op_rfe_o`: reset and flush clear it. On an advance it takes `decode_op_rfe_i` **even when bubbling**.
- `execute_bubble_o`: reset and flush clear it. On an advance it takes `decode_bubble_o`.

### Exceptions

All are 0 on reset and load only when `padv_i` is 1. Flush and bubble do **not** affect them.
- `execute_except_{ibus_err,itlb_miss,ipagefault,illegal,syscall,trap}_o` take their matching `decode_except_*_i` input.
- `execute_except_ibus_align_o` takes (`decode_branch_o` and `decode_branch_target_o[1:0]` ≠ 0), using the values of that cycle. A flush cycle with `padv_i` therefore loads 0.

### Other registered outputs

- `decode_valid_o`: 0 on reset. Otherwise, after each edge it equals the `padv_i` sampled at that edge, regardless of flush or bubble.
- The following have **no reset value** and load on every edge with `padv_i` = 1, regardless of flush, bubble or `rst`; otherwise they hold:
  - `execute_rfd_adr_o`, `execute_lsu_length_o`, `execute_lsu_zext_o`
  - `execute_imm16_o`, `execute_immediate_o`, `execute_immediate_sel_o`, `execute_immjbr_upper_o`
  - `execute_opc_alu_o`, `execute_opc_alu_secondary_o`
  - `pc_execute_o` (from `pc_decode_i`; no clearing on reset)
  - `execute_jal_result_o` (`pc_decode_i`+8 in the graded configuration)
- `execute_predicted_flag_o` and `execute_mispredict_target_o` have no reset. They load only when `padv_i` and `decode_op_brcond_i` are both 1, regardless of flush, bubble or `rst`.
  - The flag takes `predicted_flag_i`.
  - The target takes the immediate target if (`decode_op_bf_i` and not `predicted_flag_i`) or (`decode_op_bnf_i` and `predicted_flag_i`). Otherwise it takes `pc_decode_i`+8 (+4 without a delay slot).

## Encodings and corner cases

- Opcodes are the 6-bit OR1K major opcodes. For jumps and branches: l.j=0x00, l.jal=0x01, l.bnf=0x03, l.bf=0x04. The bit rule above applies to **any** opcode value when `decode_op_jbr_i` is 1.
- ALU opcodes, LSU length, immediates and register addresses pass through without validation.
- Decode operation flags need not be one-hot. Each is handled independently, and illegal combinations follow the formulas above.
- Back-to-back conditions use the current registered outputs. For example, a bubble clears `execute_op_lsu_load_o` at the next advancing edge, ending that hazard.

## Where it is used

`design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`) instantiates it. There:
- `padv_i` and `pipeline_flush_i` come from pipeline control (`padv_decode_o`, `pipeline_flush_o`).
- `pc_decode_i` is the fetch-to-decode PC (`pc_fetch_to_decode`).
- Most `decode_*_i` signals come from the instruction decoder.
- `decode_rfb_i` and `execute_rfb_i` come from the register file.
- `predicted_flag_i` comes from branch prediction.
- The `ctrl_*` inputs come from the execute-to-control stage.
- `pc_execute_o` drives `pc_decode_to_execute`.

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
