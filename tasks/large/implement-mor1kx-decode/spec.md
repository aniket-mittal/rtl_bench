# Implement `mor1kx_decode` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_decode`, removed. `mor1kx_decode.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_decode` is used.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_MAC = "NONE"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_ATOMIC = "ENABLED"`, `FEATURE_MSYNC = "ENABLED"`, `FEATURE_PSYNC = "NONE"`, `FEATURE_CSYNC = "NONE"`, `FEATURE_FPU = "NONE"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_decode` is the instruction decoder of the mor1kx OpenRISC (OR1K) CPU. It takes the 32-bit instruction from fetch and produces operation-class flags, ALU opcodes, immediates, register addresses, load/store attributes, adder controls and decode-stage exceptions.

It is **purely combinational**. It has no registers, state machines, latency or handshakes. `clk` and `rst` are unused, and no output depends on them. Every output is a function of the current `decode_insn_i` only, including while reset is asserted. It instantiates no submodules.

## Parameters

| Parameter | Graded value | Effect |
|---|---|---|
| OPTION_OPERAND_WIDTH | 32 | Width of `decode_immediate_o`. l.ld and l.sd are legal only if it is 64 |
| OPTION_RESET_PC | 256 | Unused |
| OPTION_RF_ADDR_WIDTH | 5 | Register address width |
| FEATURE_SYSCALL, FEATURE_TRAP | "ENABLED" | l.sys and l.trap are legal only when "ENABLED" |
| FEATURE_RANGE | "ENABLED" | Unused |
| FEATURE_MAC | "NONE" | "NONE" makes l.maci and the MAC opcode illegal |
| FEATURE_MULTIPLIER | "THREESTAGE" | "NONE" would make l.muli, l.mul and l.mulu illegal |
| FEATURE_DIVIDER | "SERIAL" | "NONE" would make l.div and l.divu illegal |
| FEATURE_ADDC | "ENABLED" | "NONE" would make l.addic and l.addc illegal and force `decode_adder_do_carry_o` to 0 |
| FEATURE_SRA | "ENABLED" | "NONE" would make arithmetic right shifts illegal |
| FEATURE_ROR | "NONE" | "NONE" makes rotates illegal |
| FEATURE_EXT | "NONE" | "NONE" makes the extend ops illegal and holds `decode_op_ext_o` at 0 |
| FEATURE_CMOV, FEATURE_FFL1 | "ENABLED" | "NONE" would make l.cmov or l.ff1/l.fl1 illegal |
| FEATURE_ATOMIC | "ENABLED" | When not "NONE", l.lwa and l.swa are decoded and legal |
| FEATURE_MSYNC | "ENABLED" | When not "NONE", enables `decode_op_msync_o` (it does not affect legality) |
| FEATURE_PSYNC, FEATURE_CSYNC | "NONE" | "NONE" makes l.psync and l.csync illegal |
| FEATURE_FPU | "NONE" | "NONE" makes `decode_op_fpu_o` all zero and the FPU opcode illegal. If enabled, its MSB is (opcode is FPU) AND NOT insn[double bit, `OR1K_FPUOP_DOUBLE_BIT`], and its lower bits are insn[`OR1K_FPUOP_WIDTH`-2:0] |
| FEATURE_CUST1..8 | "NONE" | "NONE" makes the corresponding custom opcode illegal |

## Ports

- **Inputs:** `clk` and `rst` (unused); `decode_insn_i` (the instruction).
- **ALU:** `decode_opc_alu_o` (primary ALU opcode), `decode_opc_alu_secondary_o` (compare condition or secondary opcode).
- **Immediates:** `decode_imm16_o` (reassembled 16-bit immediate), `decode_immediate_o` (extended immediate), `decode_immediate_sel_o` (an immediate is used), `decode_immjbr_upper_o` (upper jump/branch offset bits).
- **Register file:** `decode_rfd_adr_o`, `decode_rfa_adr_o`, `decode_rfb_adr_o` (D, A and B addresses), `decode_rf_wb_o` (writeback).
- **Branches:** `decode_op_jbr_o` (PC-relative), `decode_op_jr_o` (register target), `decode_op_jal_o` (link), `decode_op_bf_o`, `decode_op_bnf_o`, `decode_op_brcond_o`, `decode_op_branch_o` (any branch).
- **LSU:** `decode_op_lsu_load_o`, `decode_op_lsu_store_o`, `decode_op_lsu_atomic_o`, `decode_lsu_length_o` (access size), `decode_lsu_zext_o` (zero-extend a load).
- **Other operation flags:** the remaining `decode_op_*_o` outputs.
- **Adder:** `decode_adder_do_sub_o`, `decode_adder_do_carry_o`.
- **Exceptions:** `decode_except_illegal_o`, `decode_except_syscall_o`, `decode_except_trap_o`.
- `decode_opc_insn_o`: the major opcode.

## Behaviour

### Fields

Use the macros in `mor1kx-defines.v`. They are authoritative for the field positions and numeric encodings. The numbers below are the standard OR1K/mor1kx values; confirm them against that file.

| Name used here | Bits | Macro |
|---|---|---|
| `opc` | [31:26] | `OR1K_OPCODE_SELECT` |
| D | [25:21] | `OR1K_RD_SELECT` |
| A | [20:16] | `OR1K_RA_SELECT` |
| B | [15:11] | `OR1K_RB_SELECT` |
| imm | [15:0] | `OR1K_IMM_SELECT` |
| `aop` | [3:0] | `OR1K_ALU_OPC_SELECT` |
| `sec` | nominally [8:6] | `OR1K_ALU_OPC_SECONDARY_SELECT` |
| `cmp` | nominally [24:21] | `OR1K_COMP_OPC_SELECT` |
| `sys` | nominally [25:23] | `OR1K_SYSTRAPSYNC_OPC_SELECT` |

### Major opcodes (hex)

J 00, JAL 01, BNF 03, BF 04, NOP 05, MOVHI 06, SYSTRAPSYNC 08, RFE 09, JR 11, JALR 12, MACI 13, LWA 1B, CUST1–4 1C–1F, LD 20, LWZ 21, LWS 22, LBZ 23, LBS 24, LHZ 25, LHS 26, ADDI 27, ADDIC 28, ANDI 29, ORI 2A, XORI 2B, MULI 2C, MFSPR 2D, SHRTI 2E, SFIMM 2F, MTSPR 30, MAC 31, FPU 32, SWA 33, SD 34, SW 35, SB 36, SH 37, ALU 38, SF 39, CUST5–8 3C–3F.

### ALU encodings

- `aop`: ADD 0, ADDC 1, SUB 2, AND 3, OR 4, XOR 5, MUL 6, SHRT 8, DIV 9, DIVU A, MULU B, EXTBH C, EXTW D, CMOV E, FFL1 F. Value 7 is not accepted.
- `sec` shift types: SLL 0, SRL 1, SRA 2, ROR 3. The whole `sec` field is compared, so any other value is unlisted.
- `sys`: SYSCALL 000, TRAP 010, MSYNC 100, PSYNC 101, CSYNC 110.

### Straight field outputs

- `decode_opc_insn_o` = `opc`.
- `decode_rfa_adr_o` = A. `decode_rfb_adr_o` = B.
- `decode_rfd_adr_o` = 9 (link register) if `decode_op_jal_o`, else D.
- `decode_immjbr_upper_o` = insn[25:16].
- `decode_imm16_o` = {insn[25:21], insn[10:0]} if `opc` is MTSPR or `decode_op_lsu_store_o` is 1. Otherwise it is insn[15:0].

### ALU opcodes

- `decode_opc_alu_o`: OR (4) if `opc` is ORI; AND (3) if ANDI; XOR (5) if XORI. Otherwise it is `aop` = insn[3:0], for **every** other opcode, including ADDI, MULI, loads and so on.
- `decode_opc_alu_secondary_o`: `cmp` if `opc` is SF or SFIMM. Otherwise it is `sec` zero-extended to the output width, again for every other opcode.

### Immediate

Let the following be true:

- **S** (sign-extend): (`opc` in 20..2F, excluding ANDI 29 and ORI 2A) or `opc` in {SWA, LWA, SW, SH, SB}. This includes LD, XORI, MFSPR, SHRTI and SFIMM.
- **Z** (zero-extend): `opc` in {ANDI, ORI, MTSPR}.
- **H** (high): `opc` is MOVHI.

`decode_immediate_o` is the sign extension of `decode_imm16_o` to 32 bits if S; else its zero extension if Z; else {`decode_imm16_o`, 16 zero bits}. The high form is therefore the **default for all remaining opcodes**, not only MOVHI.

`decode_immediate_sel_o` = S or Z or H.

### Load/store

| Output | Function |
|---|---|
| `decode_op_lsu_load_o` | `opc` in 20..26 (includes LD 20, even though it is illegal), or LWA |
| `decode_op_lsu_store_o` | `opc` in {SW, SB, SH, SWA}. SD is **not** included |
| `decode_op_lsu_atomic_o` | `opc` in {LWA, SWA} |
| `decode_lsu_length_o` | 00 for SB, LBZ, LBS; 01 for SH, LHZ, LHS; 10 for **everything else** |
| `decode_lsu_zext_o` | `opc` bit 0 (insn[26]), for every opcode |

The LWA and SWA terms depend on FEATURE_ATOMIC not being "NONE".

### Branches

- `decode_op_jbr_o`: `opc` numerically less than NOP, i.e. 00..04, including the unused 02.
- `decode_op_jr_o`: JR or JALR.
- `decode_op_jal_o`: JAL or JALR.
- `decode_op_bf_o`: BF. `decode_op_bnf_o`: BNF. `decode_op_brcond_o`: BF or BNF.
- `decode_op_branch_o`: jbr or jr or jal.

### Operation flags

None of these depend on `decode_except_illegal_o`, and apart from msync and ext none are gated by feature parameters.

| Output | True when |
|---|---|
| `decode_op_alu_o` | `opc` in {ALU, ORI, ANDI, XORI} (any `aop`; ADDI is not included) |
| `decode_op_add_o` | (ALU and `aop` in {ADD, ADDC, SUB}) or ADDI or ADDIC |
| `decode_op_mul_signed_o` | (ALU and `aop`=MUL) or MULI |
| `decode_op_mul_unsigned_o` | ALU and `aop`=MULU |
| `decode_op_mul_o` | either of the two above |
| `decode_op_div_signed_o` | ALU and `aop`=DIV |
| `decode_op_div_unsigned_o` | ALU and `aop`=DIVU |
| `decode_op_div_o` | either of the two above |
| `decode_op_shift_o` | (ALU and `aop`=SHRT) or SHRTI, with any `sec` |
| `decode_op_ffl1_o` | ALU and `aop`=FFL1 and insn[9]=0 (insn[9:8] is 00 or 01) |
| `decode_op_movhi_o` | MOVHI |
| `decode_op_ext_o` | ALU, `aop` in {EXTBH, EXTW} and FEATURE_EXT not "NONE", so constant 0 as graded |
| `decode_op_setflag_o` | SF or SFIMM |
| `decode_op_mfspr_o` | MFSPR |
| `decode_op_mtspr_o` | MTSPR |
| `decode_op_rfe_o` | RFE |
| `decode_op_msync_o` | SYSTRAPSYNC, `sys`=MSYNC and FEATURE_MSYNC not "NONE" |
| `decode_op_fpu_o` | all zeros as graded |

### Register writeback

`decode_rf_wb_o` is 1 if any of these hold:

- `opc` in {JAL, JALR, MOVHI, LWA}. LWA is included regardless of FEATURE_ATOMIC.
- `opc` in 20..2F except SFIMM.
- `opc` in 30..3F except SF, MTSPR and the opcodes for which `decode_op_lsu_store_o` is 1. With FPU enabled, it is also suppressed when `decode_op_fpu_o`'s MSB and insn[3] are both 1; this never happens as graded.

As graded, the opcodes in 30..3F that write back are therefore 31, 32, 34, 38 and 3A..3F, even though most of them are illegal. Destination register 0 gets no special treatment.

### Adder control

- `decode_adder_do_sub_o` = (ALU and `aop`=SUB) or `decode_op_setflag_o`.
- `decode_adder_do_carry_o` = FEATURE_ADDC not "NONE" and ((ALU and `aop`=ADDC) or ADDIC).

### Exceptions

- `decode_except_syscall_o` = SYSTRAPSYNC and `sys`=SYSCALL.
- `decode_except_trap_o` = SYSTRAPSYNC and `sys`=TRAP.
- Neither is gated by its feature parameter.

`decode_except_illegal_o` (a combinational `output reg`) is determined by `opc` as follows, with graded results:

| `opc` | Illegal |
|---|---|
| J, JAL, BNF, BF, NOP, MOVHI, RFE, JR, JALR | 0 |
| LWZ, LWS, LBZ, LBS, LHZ, LHS | 0 |
| ADDI, ANDI, ORI, XORI, MFSPR, SFIMM, MTSPR, SW, SB, SH, SF | 0 (no sub-field checks, including the compare condition) |
| LWA, SWA | 1 only if FEATURE_ATOMIC is "NONE" → 0 |
| ADDIC | per FEATURE_ADDC → 0 |
| MULI | per FEATURE_MULTIPLIER → 0 |
| LD, SD | 1 unless OPTION_OPERAND_WIDTH is 64 → 1 |
| MAC, MACI | per FEATURE_MAC → 1 |
| FPU | FEATURE_FPU is "NONE", or the FPU double bit of the instruction is set → 1 |
| CUST1..CUST8 | per the matching FEATURE_CUSTn → 1 |
| SHRTI | by `sec`: SLL and SRL → 0; SRA per FEATURE_SRA → 0; ROR per FEATURE_ROR → 1; any other → 1 |
| ALU | by `aop`, see below |
| SYSTRAPSYNC | by `sys`, see below |
| any other value | 1 (e.g. 02, 07, 0A–10, 14–1A, 3A, 3B) |

**ALU, by `aop`:**

- ADD, SUB, AND, OR, XOR → 0.
- ADDC, CMOV, FFL1, DIV, DIVU, MUL, MULU → illegal only if the corresponding feature is "NONE", so 0 as graded.
- EXTBH, EXTW → per FEATURE_EXT, so 1.
- SHRT → the same `sec` rule as SHRTI.
- Any other value (7) → 1.

Other instruction bits are not checked. For example, FFL1 with insn[9]=1 is legal although `decode_op_ffl1_o` is 0.

**SYSTRAPSYNC, by `sys`:** legal (0) for:

- SYSCALL, if FEATURE_SYSCALL is "ENABLED".
- TRAP, if FEATURE_TRAP is "ENABLED".
- MSYNC, always.
- PSYNC, if FEATURE_PSYNC is not "NONE".
- CSYNC, if FEATURE_CSYNC is not "NONE".

Everything else is 1. As graded, only 000, 010 and 100 are legal. Lower instruction bits are ignored.

## Timing

There is zero latency: all outputs follow `decode_insn_i` within the same cycle. Nothing is carried between cycles, and reset has no effect. The design must not infer latches, so `decode_lsu_length_o` and `decode_except_illegal_o` must be assigned for every input.

## Where it is used

It is instantiated as `mor1kx_decode` in:

- `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`)
- `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`)
- `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`)

In all three, `decode_insn_i` is driven by `insn_fetch_to_decode`, `clk` and `rst` are the CPU clock and reset, and parameters are passed down from the CPU module. Espresso and prontoespresso leave `decode_op_lsu_atomic_o` unconnected. The instantiation excerpts for those two do not pass FEATURE_ATOMIC or FEATURE_FPU, so the module defaults apply. The other outputs feed the surrounding pipeline control and execute logic.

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
