# Implement `cv32e40p_alu` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_alu`, removed. `cv32e40p_alu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_alu` is used and which submodules you can instantiate (`cv32e40p_alu_div`, `cv32e40p_ff_one`, `cv32e40p_popcnt`).

It is instantiated in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_alu` is the integer ALU of the CV32E40P core's execute stage. It implements:

- partitioned (32, 2×16, 4×8) add/subtract, with optional rounding and normalisation shift
- shifts and rotate
- comparisons, min/max/abs and clip
- byte/halfword shuffle, pack, extract and insert
- bit-field extract, insert, clear and set, and bit reverse
- bit counting (find first/last one, count leading bits, popcount)
- serial division and remainder, through a sequential divider submodule

Everything is combinational except what lives inside the divider submodule. The module has no registers of its own.

## Parameters

The module has no parameters, so there are no graded parameter values.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst_n` | Clock and active-low reset. Used only by the divider. |
| Control | `enable_i` | ALU enable. Only affects division (see "Division"). It does **not** gate any other output. |
| | `operator_i` | Operation code (table below). |
| | `vector_mode_i` | `2'b10` = 16-bit lanes, `2'b11` = 8-bit lanes, `2'b00` and `2'b01` = 32-bit. |
| Operands | `operand_a_i`, `operand_b_i`, `operand_c_i` | Source operands (A, B, C below). |
| Immediates/modifiers | `bmask_a_i` | Bit-mask width minus 1. Also the sign-bit index for signed extract, and in bits [1:0] the bit-reverse radix. |
| | `bmask_b_i` | Bit-mask position. Also the normalisation shift amount. |
| | `imm_vec_ext_i` | Lane index for extract and insert. |
| | `is_clpx_i` | Complex-number mode. Changes the normalisation shift amount and the ABS result. |
| | `is_subrot_i` | Subtract-with-rotation mode. Changes the adder operands. |
| | `clpx_shift_i` | Normalisation shift amount in complex mode. |
| Outputs | `result_o` | Result (combinational). |
| | `comparison_result_o` | Comparison flag (combinational). |
| | `ready_o` | The divider's output-valid signal. |
| Handshake | `ex_ready_i` | Downstream ready, passed to the divider. |

## Behaviour

Notation: A, B, C are the three operands. rev(x) is the 32-bit bit reversal (output bit k = x[31−k]). Byte i means bits [8i+7:8i].

### Operator codes (hex values of the 7-bit `operator_i`)

| Group | Codes |
|---|---|
| Compare, lane mask result | LTS 00, LTU 01, LES 04, LEU 05, GTS 08, GTU 09, GES 0A, GEU 0B, EQ 0C, NE 0D |
| Compare, set-bit result | SLTS 02, SLTU 03, SLETS 06, SLETU 07 |
| Min/max/abs/clip | MIN 10, MINU 11, MAX 12, MAXU 13, ABS 14, CLIP 16, CLIPU 17 |
| Logic | AND 15, OR 2E, XOR 2F |
| Add/sub | ADD 18, SUB 19, ADDU 1A, SUBU 1B, ADDR 1C, SUBR 1D, ADDUR 1E, SUBUR 1F |
| Shift | SRA 24, SRL 25, ROR 26, SLL 27 |
| Bit field | BEXT 28, BEXTU 29, BINS 2A, BCLR 2B, BSET 2C, BREV 49 |
| Shuffle/pack | INS 2D, PCKLO 38, PCKHI 39, SHUF 3A, SHUF2 3B, EXTS 3E, EXT 3F |
| Divide | DIVU 30, DIV 31, REMU 32, REM 33 |
| Bit count | CNT 34, CLB 35, FF1 36, FL1 37 |

### Adder

All the following apply for **any** operator, since the signals are shared.

- `neg` is true if the operator is SUB, SUBR, SUBU or SUBUR, **or** `is_subrot_i` = 1.
- Adder operand X:
  - if the operator is ABS: ~A (this has priority over subrot)
  - else if `is_subrot_i`: {B[15:0], A[31:16]}
  - else: A
- Adder operand Y:
  - if `neg` and `is_subrot_i`: ~{A[15:0], B[31:16]}
  - else if `neg`: ~B
  - else: B
- Lane carry-in c = 1 if `neg`, or the operator is ABS or CLIP; otherwise 0. CLIPU does not set it.
- The sum S is computed independently per lane (32, 16 or 8 bits according to `vector_mode_i`) as X + Y + c, modulo the lane width. No carry crosses lane boundaries, and every lane gets the same carry-in c.
- T is the sign of the exact (non-overflowing) signed sum for the **top** lane only: sign-extend the top lane of X and of Y by at least one bit, add c, and take the sign bit. The top lane is [31:0], [31:16] or [31:24] according to the mode.

**Rounding.** For ADDR, SUBR, ADDUR and SUBUR, R = S + (`bmask` >> 1) as a plain 32-bit addition (logical shift of the mask, carries cross lanes in every vector mode). For all other operators R = S. `bmask` is defined under "Bit-field operations".

### Shifter

Classification by operator:

- **left**: SLL, BINS, FL1, CLB, DIV, DIVU, REM, REMU, BREV
- **norm**: all of 0x18–0x1F (the add/sub group)
- **arith**: SRA, BEXT, ADD, SUB, ADDR, SUBR

Shifter input P:
- left: rev(A)
- else norm: R
- else: A

Raw amount M (32 bits):
- if `div_valid` (see "Division"): the 6-bit `div_shift`, zero-extended
- else: B

Left-reordered amount ML:
- 16-bit mode: the two halfwords of M swapped
- 8-bit mode: the bytes of M in reverse order
- otherwise: M

Effective amount N:
- if norm:
  - if `is_clpx_i`: both halfwords equal `clpx_shift_i` zero-extended to 16 bits
  - else: all four bytes equal `bmask_b_i` zero-extended to 8 bits
- else if left: ML
- else: M

Right-shift output Q:

- **32-bit modes:** form a 64-bit value. For ROR it is {P, P}. Otherwise the upper 32 bits are copies of (arith AND P[31]) and the lower 32 bits are P. Q is the low 32 bits of this value shifted logically right by N[4:0].
- **16-bit mode:** each halfword is shifted right on its own, filling with (arith AND that halfword's MSB). The amount is N[3:0] for the low half and N[19:16] for the high half.
- **8-bit mode:** each byte is shifted right on its own, filling with (arith AND that byte's MSB). The amounts for bytes 0..3 are N[2:0], N[10:8], N[18:16] and N[26:24].
- ROR has no rotate behaviour in vector modes; it acts as a logical right shift per lane.

The shift result SH is rev(Q) if left, else Q. The signal rev(Q) also always feeds the divider, whatever the operator.

### Comparisons

Signed byte comparison applies to LTS, LES, GTS, GES, SLTS, SLETS, MIN, MAX, ABS, CLIP and CLIPU. All other operators compare unsigned. In the signed case only the **most significant byte of each lane** is treated as signed: bytes 3..0 in 8-bit mode, bytes 3 and 1 in 16-bit mode, byte 3 in 32-bit modes. All other bytes compare unsigned.

For each byte compute eq (A byte = B byte) and gt (A byte > B byte, with the signedness above). Combine them lexicographically over each lane (most significant byte first) into lane equality E and lane greater G. Replicate each lane's value onto all of its bytes, giving 4-bit vectors E[3:0] and G[3:0]. The comparisons always use A and B directly, regardless of subrot or the adder.

The 4-bit comparison vector K is:

| Operators | K |
|---|---|
| NE | ~E |
| GTS, GTU | G |
| GES, GEU | G \| E |
| LTS, LTU, SLTS, SLTU | ~(G \| E) |
| LES, LEU, SLETS, SLETU | ~G |
| EQ and **every other code** | E |

`comparison_result_o` = K[3], for every operator.

### Min / max / abs / clip

- The alternative operand W is S (unrounded adder sum) for ABS, otherwise B.
- `do_min` is true for MIN, MINU, CLIP and CLIPU.
- MM byte i = A byte i if (G[i] XOR `do_min`) = 1, else W byte i.
- **ABS result:** if `is_clpx_i`, {S[31:16], A[15:0]}; else MM.
- **CLIP result:** if T = 1 or A = ~B (full 32-bit compare), the result is ~B; else MM. This override is 32 bits wide in every vector mode.
- **CLIPU result:** if A[31] = 1 or A = 0, the result is 0; else MM. Again 32 bits wide in every mode.

### Shuffle / pack / extract / insert

Each output byte i (3..0) has:

- a 2-bit byte selector s_i
- a source-choice bit u_i (1 = source V1, 0 = source V0)
- a pass bit t_i

The output byte is: if t_i = 1, byte s_i of (u_i ? V1 : V0); else byte i of C.

Defaults: V0 = A, V1 = C, u = 0000, t = 1111, all s_i = 0. Vectors are written as bits [3..0]. In the table, "other" means any mode not listed in the same row group.

| Op | Mode | u[3:0] | s3, s2, s1, s0 | Other changes |
|---|---|---|---|---|
| EXT, EXTS | 8 | 1110 | all = `imm_vec_ext_i` | see V1 note |
| EXT, EXTS | 16 | 1100 | with h = imm[0]: {h,1}, {h,1}, {h,1}, {h,0} | see V1 note |
| EXT, EXTS | 32 | 1100 | all 0 | see V1 note |
| PCKLO | 8 | 0001 | all 0 | V1 = B, t = 0011 |
| PCKLO | 16 | 0011 | 1, 0, 1, 0 | V1 = B |
| PCKLO | 32 | 0011 | all 0 | V1 = B |
| PCKHI | 8 | 0100 | all 0 | V1 = B, t = 1100 |
| PCKHI | 16 | 0011 | 3, 2, 3, 2 | V1 = B |
| PCKHI | 32 | 0011 | all 0 | V1 = B |
| SHUF, SHUF2 | 8 | SHUF: 0000. SHUF2: {~B[26], ~B[18], ~B[10], ~B[2]} | B[25:24], B[17:16], B[9:8], B[1:0] | |
| SHUF, SHUF2 | 16 | SHUF: 0000. SHUF2: {~B[17], ~B[17], ~B[1], ~B[1]} | {B[16],1}, {B[16],0}, {B[0],1}, {B[0],0} | |
| SHUF, SHUF2 | 32 | 0000 | all 0 | |
| INS | 8 | imm 0: 1110, 1: 1101, 2: 1011, 3: 0111 | 3, 2, 1, 0 | V0 = A[7:0] replicated four times |
| INS | 16 | {~imm[0], ~imm[0], imm[0], imm[0]} | 3, 2, 1, 0 | V0 = {A[15:0], A[15:0]} |
| INS | 32 | 0000 | 3, 2, 1, 0 | V0 = A |

In the table, "imm" is `imm_vec_ext_i`.

V1 note: for EXT, V1 = C. For EXTS, V1 is a sign-fill word whose byte k is eight copies of A[8k+7], for k = 0..3. The byte selector indexes it in the same way as any other source.

### Bit-field operations

`bmask` is (`bmask_a_i` + 1) contiguous ones starting at bit 0, then shifted left by `bmask_b_i` and truncated to 32 bits. It is computed for every operator.

| Op | Result |
|---|---|
| BINS | (SH & `bmask`) \| (C & ~`bmask`) |
| BEXT | (SH & `bmask`) \| (F & ~`bmask`), where F is 32 copies of SH[`bmask_a_i`] |
| BEXTU | SH & `bmask` |
| BCLR | A & ~`bmask` |
| BSET | A \| `bmask` |

**BREV** reorders SH according to `bmask_a_i[1:0]`:

- 00 or 11: rev(SH)
- 01: reverse the order of the sixteen 2-bit groups, keeping the bit order inside each group (out[2j+1:2j] = SH[31−2j : 30−2j], j = 0..15)
- 10: for j = 0..9, out[3j+2:3j] = SH[31−3j : 29−3j]; out[31:30] = 0

### Bit counting

The input to the find-first-one unit, Z, is chosen by operator:

| Operators | Z |
|---|---|
| FF1 | A |
| FL1, DIVU, REMU | rev(A) |
| CLB, DIV, REM | A[31] ? rev(~A) : rev(A) |
| all others | 0 |

The find-first-one submodule gives f (5 bits, index of the lowest set bit of Z) and a flag `none` (Z has no ones). Define L = (f − 1) computed in **6 bits**, so f = 0 gives 63.

| Op | 6-bit count |
|---|---|
| FF1 | `none` ? 32 : f |
| FL1 | `none` ? 32 : 31 − f |
| CNT | popcount of A |
| CLB | if `none`: (A[31] ? 31 : 0); else L |

The result is the count zero-extended to 32 bits.

### Division

These signals are computed continuously:

- sgn = A[31] AND `operator_i[0]`
- `div_shift` (6 bits, wrapping modulo 64) = (`none` ? 31 : L) + (sgn ? 0 : 1). For example, DIVU with A[31] = 1 gives f = 0, L = 63, and `div_shift` = 0.
- `div_valid` = `enable_i` AND (operator is DIV, DIVU, REM or REMU)

`div_valid` also redirects the shifter amount M to `div_shift`. In vector modes the normal lane reordering and lane amount fields still apply to that value.

The divider is connected as listed under "Submodules". Note that operands A and B are swapped going into it. All its inputs are driven unconditionally, for every operator, with no extra gating. `result_o` for the four divide codes is the divider's result, whether or not `enable_i` is set.

### Result selection

| Operators | `result_o` |
|---|---|
| AND / OR / XOR | A & B / A \| B / A ^ B |
| 0x18–0x1F, SLL, SRL, SRA, ROR | SH |
| BINS, BEXT, BEXTU, BCLR, BSET, BREV | as in "Bit-field operations" |
| SHUF, SHUF2, PCKLO, PCKHI, EXT, EXTS, INS | shuffle/pack output |
| MIN, MINU, MAX, MAXU | MM |
| ABS, CLIP, CLIPU | as in "Min / max / abs / clip" |
| LTS, LTU, LES, LEU, GTS, GTU, GES, GEU, EQ, NE | byte i = eight copies of K[i] |
| SLTS, SLTU, SLETS, SLETU | {31 zeros, K[3]} |
| FF1, FL1, CLB, CNT | zero-extended count |
| DIVU, DIV, REMU, REM | divider result |
| any other code | 0 |

## Timing

- All non-division results and `comparison_result_o` are combinational, with zero latency.
- `ready_o` is the divider's `OutVld_SO` directly, for every operator and independent of `enable_i`. Its reset value, latency and handshake behaviour come entirely from the divider.
- A division starts when `div_valid` is presented to the divider. Completion is signalled on `ready_o`, and `ex_ready_i` is the divider's output-ready input.
- Inputs may change mid-division. The module adds no holding registers or protection.

## Corner cases

- `vector_mode_i` values 00 and 01 behave identically everywhere.
- `is_subrot_i`, `is_clpx_i`, `bmask_*` and `vector_mode_i` take effect whenever the formulas above use them, even for operators that would not normally set them. For example, subrot changes S, and therefore ADD results and CLIP's T; `is_clpx_i` changes the normalisation amount for all of 0x18–0x1F.
- The rounding mask is derived from both `bmask_a_i` and `bmask_b_i`. The normalisation shift uses `bmask_b_i` only (or `clpx_shift_i`).
- The divider's zero-divisor flag is "popcount of A = 0".

## Submodules

Reuse these existing design modules; none needs parameter overrides.

| Module | Connections |
|---|---|
| `cv32e40p_popcnt` | `in_i` = `operand_a_i`; `result_o` → 6-bit popcount |
| `cv32e40p_ff_one` | `in_i` = Z; `first_one_o` → f (5 bits); `no_ones_o` → `none` |
| `cv32e40p_alu_div` | `Clk_CI` = `clk`; `Rst_RBI` = `rst_n`; `OpA_DI` = `operand_b_i`; `OpB_DI` = rev(Q), the bit-reversed right-shifter output; `OpBShift_DI` = `div_shift`; `OpBIsZero_SI` = (popcount == 0); `OpBSign_SI` = sgn; `OpCode_SI` = `operator_i[1:0]`; `Res_DO` → divider result; `InVld_SI` = `div_valid`; `OutRdy_SI` = `ex_ready_i`; `OutVld_SO` → `ready_o` |

## Where it is used

`design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`) instantiates it as `alu_i`:

| ALU port | Driven by / drives |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `enable_i` | `alu_en_i` |
| `operator_i` | `alu_operator_i` |
| `operand_a_i`, `operand_b_i`, `operand_c_i` | `alu_operand_a_i`, `alu_operand_b_i`, `alu_operand_c_i` |
| `vector_mode_i` | `alu_vec_mode_i` |
| `bmask_a_i`, `bmask_b_i`, `imm_vec_ext_i` | signals of the same names |
| `is_clpx_i`, `clpx_shift_i`, `is_subrot_i` | `alu_is_clpx_i`, `alu_clpx_shift_i`, `alu_is_subrot_i` |
| `result_o` | `alu_result` |
| `comparison_result_o` | `alu_cmp_result` |
| `ready_o` | `alu_ready` |
| `ex_ready_i` | the stage's `ex_ready_o` |

---

## Files

Edit: `cv32e40p_alu.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_alu`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `enable_i` | in | 1 |  |
| `operator_i` | in | 7 |  |
| `operand_a_i` | in | 32 |  |
| `operand_b_i` | in | 32 |  |
| `operand_c_i` | in | 32 |  |
| `vector_mode_i` | in | 2 |  |
| `bmask_a_i` | in | 5 |  |
| `bmask_b_i` | in | 5 |  |
| `imm_vec_ext_i` | in | 2 |  |
| `is_clpx_i` | in | 1 |  |
| `is_subrot_i` | in | 1 |  |
| `clpx_shift_i` | in | 2 |  |
| `ex_ready_i` | in | 1 |  |
| `result_o` | out | 32 | |
| `comparison_result_o` | out | 1 | |
| `ready_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_alu.v design/cv32e40p_aligner.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
