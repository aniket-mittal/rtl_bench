# Implement `mor1kx_decode` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_decode`, removed. `mor1kx_decode.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_decode` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_MAC = "NONE"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_ATOMIC = "ENABLED"`, `FEATURE_MSYNC = "ENABLED"`, `FEATURE_PSYNC = "NONE"`, `FEATURE_CSYNC = "NONE"`, `FEATURE_FPU = "NONE"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_decode` is the OpenRISC 1000 (ORBIS32) instruction decoder of the mor1kx CPUs. It turns the current 32-bit instruction word into operation flags, register addresses, immediates, ALU and load/store controls, and decode-time exception flags.

**The module is entirely combinational.** Every output depends only on `decode_insn_i` in the same cycle (latency 0). `clk` and `rst` have no effect on any output. There is no state, handshake, stall, flush or reset value. During reset, outputs still decode `decode_insn_i`.

## Parameters

- `OPTION_OPERAND_WIDTH` (32): width of `decode_immediate_o`. The 64-bit load/store opcodes are legal only if it is 64.
- `OPTION_RF_ADDR_WIDTH` (5): width of the register addresses.
- `OPTION_RESET_PC`, `FEATURE_RANGE`: no effect.
- `FEATURE_SYSCALL`, `FEATURE_TRAP`: when "ENABLED", the corresponding system instruction is legal.
- `FEATURE_ATOMIC`: unless "NONE", enables l.lwa/l.swa (legality, load/store/atomic flags).
- `FEATURE_MSYNC`: unless "NONE", enables `decode_op_msync_o`. l.msync is never illegal, whatever this value.
- `FEATURE_PSYNC`, `FEATURE_CSYNC`, `FEATURE_MAC`, `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER`, `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_CMOV`, `FEATURE_FFL1`, `FEATURE_CUST1`..`FEATURE_CUST8`: the value "NONE" makes the matching instructions illegal.
- `FEATURE_ADDC`: "NONE" also forces `decode_adder_do_carry_o` to 0.
- `FEATURE_EXT`: "NONE" makes extend instructions illegal and holds `decode_op_ext_o` at 0.
- `FEATURE_FPU`: when "NONE", `decode_op_fpu_o` is all zeros and the FPU opcode is illegal.

## Ports

- Inputs: `clk`, `rst` (unused); `decode_insn_i` (instruction word).
- ALU: `decode_opc_alu_o`, `decode_opc_alu_secondary_o`, `decode_adder_do_sub_o`, `decode_adder_do_carry_o`.
- Immediates: `decode_imm16_o`, `decode_immediate_o`, `decode_immediate_sel_o` (an immediate is selected), `decode_immjbr_upper_o`.
- Registers: `decode_rfd_adr_o`, `decode_rfa_adr_o`, `decode_rfb_adr_o`, `decode_rf_wb_o` (writes a register).
- Class flags: the `decode_op_*` outputs. `decode_lsu_length_o` and `decode_lsu_zext_o` qualify memory accesses.
- Exceptions: `decode_except_illegal_o`, `decode_except_syscall_o`, `decode_except_trap_o`.
- `decode_opc_insn_o`: the major opcode.

## Port encodings

Fields of `decode_insn_i` (the macros are in `mor1kx-defines.v`):

| Field | Bits |
|---|---|
| OP (major opcode) | 31:26 |
| D / A / B | 25:21 / 20:16 / 15:11 |
| K (immediate) | 15:0 |
| F (compare condition) | 24:21 |
| Y (system/sync sub-op) | 25:23 |
| S (ALU secondary, `OR1K_ALU_OPC_SECONDARY_SELECT`) | 8:6 |
| L (ALU op) | 3:0 |

Major opcodes (hex):
- 00 J, 01 JAL, 03 BNF, 04 BF, 05 NOP, 06 MOVHI, 08 SYS/TRAP/SYNC, 09 RFE
- 11 JR, 12 JALR, 13 MACI, 1B LWA, 1C–1F CUST1–4
- 20 LD, 21 LWZ, 22 LWS, 23 LBZ, 24 LBS, 25 LHZ, 26 LHS
- 27 ADDI, 28 ADDIC, 29 ANDI, 2A ORI, 2B XORI, 2C MULI, 2D MFSPR, 2E shift-immediate, 2F SFIMM
- 30 MTSPR, 31 MAC, 32 FPU, 33 SWA, 34 SD, 35 SW, 36 SB, 37 SH, 38 ALU, 39 SF, 3C–3F CUST5–8

ALU L values: 0 ADD, 1 ADDC, 2 SUB, 3 AND, 4 OR, 5 XOR, 6 MUL, 8 shift, 9 DIV, A DIVU, B MULU, C EXTBH, D EXTW, E CMOV, F FF1/FL1.

Shift S values: 0 SLL, 1 SRL, 2 SRA, 3 ROR.

Y values: 0 syscall, 2 trap, 4 msync, 5 psync, 6 csync.

## Behaviour and timing contract

"ALU:n" means OP=38 with L=n. Flags are 1 exactly for the listed cases and 0 otherwise. They depend on no other bits unless stated.

| Output | Asserted when |
|---|---|
| `decode_op_jbr_o` | OP 00–04 (includes the unused 02) |
| `decode_op_jr_o` | OP 11, 12 |
| `decode_op_jal_o` | OP 01, 12 |
| `decode_op_bf_o` / `decode_op_bnf_o` | OP 04 / OP 03 |
| `decode_op_brcond_o` | bf or bnf |
| `decode_op_branch_o` | jbr, jr or jal |
| `decode_op_alu_o` | OP 38, 29, 2A, 2B (not ADDI, MULI or shift-immediate) |
| `decode_op_lsu_load_o` | OP 20–26, or 1B with atomics |
| `decode_op_lsu_store_o` | OP 35, 36, 37, or 33 with atomics (not 34) |
| `decode_op_lsu_atomic_o` | OP 1B, 33, with atomics |
| `decode_op_mfspr_o` / `decode_op_mtspr_o` | OP 2D / OP 30 |
| `decode_op_rfe_o` | OP 09 |
| `decode_op_setflag_o` | OP 39, 2F |
| `decode_op_add_o` | ALU:0, ALU:1, ALU:2, OP 27, 28 |
| `decode_op_mul_signed_o` | ALU:6, OP 2C |
| `decode_op_mul_unsigned_o` | ALU:B |
| `decode_op_div_signed_o` / `decode_op_div_unsigned_o` | ALU:9 / ALU:A |
| `decode_op_mul_o` / `decode_op_div_o` | OR of the corresponding signed and unsigned flags |
| `decode_op_shift_o` | ALU:8, OP 2E (any S) |
| `decode_op_ffl1_o` | ALU:F with instruction bit 9 = 0 |
| `decode_op_movhi_o` | OP 06 (any other bits) |
| `decode_op_ext_o` | ALU:C or ALU:D, only if `FEATURE_EXT` is not "NONE" |
| `decode_op_msync_o` | OP 08, Y=4, msync enabled |
| `decode_except_syscall_o` / `decode_except_trap_o` | OP 08 with Y=0 / Y=2 |
| `decode_adder_do_sub_o` | ALU:2, or setflag |
| `decode_adder_do_carry_o` | ALU:1 or OP 28, if ADDC is enabled |

Other outputs:
- `decode_opc_insn_o` = OP.
- `decode_opc_alu_o` = 4 if OP=2A, 3 if OP=29, 5 if OP=2B; otherwise L, for every other opcode.
- `decode_opc_alu_secondary_o` = F when setflag; otherwise S zero-extended to 4 bits.
- `decode_rfa_adr_o` = A and `decode_rfb_adr_o` = B, always.
- `decode_rfd_adr_o` = 9 when jal; otherwise D.
- `decode_immjbr_upper_o` = instruction bits 25:16, always.
- `decode_lsu_length_o`: 0 for OP 23, 24, 36; 1 for OP 25, 26, 37; **2 for every other opcode**.
- `decode_lsu_zext_o` = instruction bit 26, always.
- `decode_op_fpu_o` = 0 when there is no FPU. If an FPU is configured, bits [width−2:0] copy the same instruction bits. The MSB is 1 when OP=32 and instruction bit `OR1K_FPUOP_DOUBLE_BIT` is 0.
- `decode_rf_wb_o` = 1 for OP 01, 06, 12, 1B (regardless of atomic support), for every OP 20–2E, and for every OP 30–3F except 30, 39 and stores as defined above. Thus 31, 32, 34, 38 and 3A–3F assert it, even when illegal. With an FPU, it is additionally cleared for OP 30–3F when the `decode_op_fpu_o` MSB and instruction bit 3 are both 1.

### Immediates

- `decode_imm16_o` = {bits 25:21, bits 10:0} when mtspr or store; otherwise K.
- `decode_immediate_o` takes one of these forms:
  - Sign-extended `decode_imm16_o`: OP 20–28, 2B–2F, 1B, 33, 35, 36, 37 (these include 1B and 33 regardless of atomic support).
  - Zero-extended `decode_imm16_o`: OP 29, 2A, 30.
  - Otherwise, including MOVHI and all non-immediate opcodes: `decode_imm16_o` shifted left 16, low 16 bits zero.
- `decode_immediate_sel_o` = 1 for the sign-extended set, the zero-extended set, and OP 06; else 0.

### Illegal instruction (graded configuration)

`decode_except_illegal_o` = 0 only for:
- OP 00, 01, 03, 04, 05, 06, 09, 11, 12, 1B, 21–2D, 2F, 30, 33, 35, 36, 37, 39, with any other bits.
- OP 2E with S = 0, 1 or 2.
- OP 38 with L in {0–6, 9, A, B, E, F}, with any other bits.
- OP 38 with L=8 and S = 0, 1 or 2.
- OP 08 with Y = 0, 2 or 4.

Everything else gives 1. This includes OP 02, 13, 1C–1F, 20, 31, 32, 34, 3C–3F, all unlisted opcodes, ALU L=7, C or D, ROR, and S = 4–7 on shifts.

## Corner cases

- `decode_except_illegal_o` never gates other outputs. Illegal encodings still drive every flag, address and immediate by the rules above (for example, ROR still sets `decode_op_shift_o`, and OP 20 sets load and writeback).
- ALU:F with bit 9 = 1 is legal but does not set `decode_op_ffl1_o`.
- Setflag condition values are not checked for legality.

## Where it is used

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`) and `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`). In each, `decode_insn_i` is driven by `insn_fetch_to_decode`, the instruction from the fetch stage, and `clk`/`rst` are the CPU clock and reset. The espresso and prontoespresso CPUs leave `decode_op_lsu_atomic_o` unconnected.

---

## Files

Edit: `mor1kx_decode.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_decode`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `decode_insn_i` | in | 32 |  |
| `decode_opc_alu_o` | out | 4 | |
| `decode_opc_alu_secondary_o` | out | 4 | |
| `decode_imm16_o` | out | 16 | |
| `decode_immediate_o` | out | 32 | |
| `decode_immediate_sel_o` | out | 1 | |
| `decode_immjbr_upper_o` | out | 10 | |
| `decode_rfd_adr_o` | out | 5 | |
| `decode_rfa_adr_o` | out | 5 | |
| `decode_rfb_adr_o` | out | 5 | |
| `decode_rf_wb_o` | out | 1 | |
| `decode_op_jbr_o` | out | 1 | |
| `decode_op_jr_o` | out | 1 | |
| `decode_op_jal_o` | out | 1 | |
| `decode_op_bf_o` | out | 1 | |
| `decode_op_bnf_o` | out | 1 | |
| `decode_op_brcond_o` | out | 1 | |
| `decode_op_branch_o` | out | 1 | |
| `decode_op_alu_o` | out | 1 | |
| `decode_op_lsu_load_o` | out | 1 | |
| `decode_op_lsu_store_o` | out | 1 | |
| `decode_op_lsu_atomic_o` | out | 1 | |
| `decode_lsu_length_o` | out | 2 | |
| `decode_lsu_zext_o` | out | 1 | |
| `decode_op_mfspr_o` | out | 1 | |
| `decode_op_mtspr_o` | out | 1 | |
| `decode_op_rfe_o` | out | 1 | |
| `decode_op_setflag_o` | out | 1 | |
| `decode_op_add_o` | out | 1 | |
| `decode_op_mul_o` | out | 1 | |
| `decode_op_mul_signed_o` | out | 1 | |
| `decode_op_mul_unsigned_o` | out | 1 | |
| `decode_op_div_o` | out | 1 | |
| `decode_op_div_signed_o` | out | 1 | |
| `decode_op_div_unsigned_o` | out | 1 | |
| `decode_op_shift_o` | out | 1 | |
| `decode_op_ffl1_o` | out | 1 | |
| `decode_op_movhi_o` | out | 1 | |
| `decode_op_ext_o` | out | 1 | |
| `decode_op_msync_o` | out | 1 | |
| `decode_op_fpu_o` | out | 8 | |
| `decode_adder_do_sub_o` | out | 1 | |
| `decode_adder_do_carry_o` | out | 1 | |
| `decode_except_illegal_o` | out | 1 | |
| `decode_except_syscall_o` | out | 1 | |
| `decode_except_trap_o` | out | 1 | |
| `decode_opc_insn_o` | out | 6 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_decode.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
