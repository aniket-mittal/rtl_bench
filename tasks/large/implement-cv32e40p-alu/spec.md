# Implement `cv32e40p_alu` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_alu`, removed. `cv32e40p_alu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_alu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_alu` is the integer ALU of the CV32E40P execute stage. It performs logic, add/subtract with normalisation and rounding, shifts, comparisons, min/max/abs/clip, bit manipulation, bit counting and byte shuffling, including packed 16-bit and 8-bit vector forms. These are all single-cycle and combinational. It also performs multi-cycle 32-bit division and remainder.

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst_n` | Rising-edge clock; asynchronous active-low reset. Only division uses them. |
| Command | `enable_i`, `operator_i`, `vector_mode_i` | `enable_i` matters only for starting a division. |
| Operands | `operand_a_i`, `operand_b_i`, `operand_c_i` | Source operands. |
| Immediates | `bmask_a_i`, `bmask_b_i`, `imm_vec_ext_i` | Bit-field length minus 1, bit-field position or normalisation shift, lane index. |
| Complex | `is_clpx_i`, `is_subrot_i`, `clpx_shift_i` | Complex-arithmetic modifiers. |
| Outputs | `result_o`, `comparison_result_o`, `ready_o` | Result, branch/compare flag, ALU ready. |
| Handshake | `ex_ready_i` | The consumer accepts a finished division. |

## Behaviour and timing contract

- `comparison_result_o` is always a combinational function of the current inputs.
- `result_o` is combinational (zero latency, independent of `enable_i`, `ex_ready_i` and `ready_o`) for every non-division opcode. These results are correct even while a division is in progress.
- For division opcodes (48–51), `result_o` shows the division value defined below. It depends on history, not directly on the current operands or opcode.

### Division handshake and `ready_o`

The ALU is in one of three observable phases.

1. **Free** (the phase after reset). `ready_o` = 0 if `enable_i`=1 and `operator_i` is 48–51; otherwise 1. A rising edge with `rst_n`=1 in such a request cycle *starts* a division.
2. **Computing.** Let the start cycle be t, and N the step count below, taken from the start cycle. Cycles t+1 … t+N+1 have `ready_o`=0, whatever the inputs. Nothing aborts or restarts the division, including dropping `enable_i` or changing the opcode.
3. **Finished**, from cycle t+N+2. `ready_o`=1 whatever the inputs. This phase lasts until the first rising edge with `ex_ready_i`=1, and the ALU is free in the following cycle. No new division starts at that edge, even if one is requested. `ex_ready_i` is ignored in the other phases.

So a back-to-back request can start at the earliest in the cycle after acceptance. `ready_o` is therefore low for N+2 cycles per division, counting the start cycle.

### Reset

Asserting `rst_n`=0 immediately abandons any division and returns the ALU to free. The division value becomes 0. During reset `ready_o` still follows the free-phase formula, and non-division outputs stay combinational.

### Division value

The dividend is `operand_b_i` and the divisor is `operand_a_i` (note the order). Opcode bit 0 means signed; bit 1 means remainder. The following are all fixed by the **start cycle**:

- **N**: if signed and `operand_a_i[31]`=1, N = (number of leading ones of `operand_a_i`) − 1. Otherwise N = number of leading zeros (32 for zero).
- **Aligned divisor V**:
  - `vector_mode_i` 0/1: `operand_a_i` shifted left by N mod 32.
  - Mode 2: bits [15:0] shifted left within 16 bits by N mod 16; bits [31:16] unchanged.
  - Mode 3: bits [7:0] shifted left within 8 bits by N mod 8; bits [31:8] unchanged.
- **s** = signed AND `operand_a_i[31]`.
- **d** = signed AND (`operand_a_i[31]` XOR `operand_b_i[31]`).
- **Initial partial remainder**: `operand_b_i`, two's-complement negated if d.
- **Initial quotient**: 0.
- **Negate flag**: d AND (remainder operation OR `operand_a_i` ≠ 0).

Exactly N+1 long-division steps follow, one in each of cycles t+1 … t+N+1, numbered k = 0…N. Each takes effect at the edge ending its cycle.

- The trial value for step 0 is V. Each later trial value is the previous one shifted right by 1, with s entering bit 31.
- A step *succeeds* if both of these hold:
  - (partial remainder equals trial value) OR ((partial remainder > trial value, unsigned) XOR s).
  - (partial remainder ≠ 0) OR (`operand_a_i` **in that step's cycle** equals 0). This term uses the live input.
- On success, the trial value is subtracted from the partial remainder (mod 2^32).
- The quotient becomes 2·quotient + (1 if success, else 0), mod 2^32.

In any cycle with a division opcode, `result_o` is the quotient or partial remainder (chosen by the start-cycle opcode bit 1), two's-complement negated if the negate flag is set. It reflects all steps completed at earlier edges:

- It shows intermediate values while computing.
- It shows the final value when finished.
- It keeps that final value while free, including during the next start cycle, until that start's edge.

With operands held stable and `vector_mode_i`=0, the final value is the RISC-V DIVU/DIV/REMU/REM result. Divide by zero gives all-ones quotient and remainder = dividend.

## Port encodings and functions

**Lanes (`vector_mode_i`):** 0 or 1 = one 32-bit lane; 2 = two 16-bit lanes; 3 = four 8-bit lanes. Below, A, B, C mean `operand_a_i`, `operand_b_i`, `operand_c_i`.

### Opcodes (`operator_i`, decimal)

| Value | Operation |
|---|---|
| 21, 46, 47 | AND, OR, XOR of A and B |
| 24, 25, 26, 27 | ADD, SUB, ADDU, SUBU |
| 28, 29, 30, 31 | ADDR, SUBR, ADDUR, SUBUR |
| 36, 37, 38, 39 | SRA, SRL, ROR, SLL |
| 0, 1, 4, 5 | LTS, LTU, LES, LEU |
| 2, 3, 6, 7 | SLTS, SLTU, SLETS, SLETU |
| 8, 9, 10, 11, 12, 13 | GTS, GTU, GES, GEU, EQ, NE |
| 16, 17, 18, 19 | MIN, MINU, MAX, MAXU |
| 20, 22, 23 | ABS, CLIP, CLIPU |
| 40, 41, 42, 43, 44 | BEXT, BEXTU, BINS, BCLR, BSET |
| 73 | BREV |
| 52, 53, 54, 55 | CNT, CLB, FF1, FL1 |
| 45, 56, 57, 58, 59, 62, 63 | INS, PCKLO, PCKHI, SHUF, SHUF2, EXTS, EXT |
| 48, 49, 50, 51 | DIVU, DIV, REMU, REM |

Every other value gives `result_o`=0.

### Comparisons

Comparisons are per lane, A versus B. They are signed for opcodes 0, 2, 4, 6, 8, 10, 16, 18, 20, 22, 23 and unsigned otherwise.

- The lane predicate is: greater for 8/9; greater-or-equal for 10/11; less for 0–3; less-or-equal for 4–7; equal for 12; not-equal for 13.
- For **every other opcode** (including division and unused values) the predicate is equality.
- `comparison_result_o` is the predicate of the lane containing bit 31.
- For opcodes 0, 1, 4, 5, 8–13, each lane of `result_o` is all ones or all zeros according to its predicate.
- For opcodes 2, 3, 6, 7, `result_o` = `comparison_result_o` zero-extended.

### Lane adder sum S (used by 20, 22 and 24–31)

- Subtracting means opcode 25, 27, 29 or 31, or `is_subrot_i`=1.
- First addend X: ~A for opcode 20. Otherwise, if `is_subrot_i`, {B[15:0], A[31:16]}; otherwise A.
- Second addend Y: if subtracting with `is_subrot_i`, ~{A[15:0], B[31:16]}; if subtracting without it, ~B; otherwise B.
- S = X + Y + c in each lane independently, modulo the lane width, with no carry between lanes. c = 1 if subtracting or the opcode is 20 or 22; else 0.

### Bit mask M

M has ones in bit positions `bmask_b_i` through `bmask_b_i`+`bmask_a_i`, truncated at bit 31.

### Add/sub (24–31)

1. For 28–31 only, add (M logically shifted right by 1) to S as a full 32-bit addition, ignoring lanes. Otherwise add nothing.
2. Shift each lane right: arithmetically for 24, 25, 28, 29; logically for 26, 27, 30, 31.

Shift amounts:

| `vector_mode_i` | `is_clpx_i`=0 | `is_clpx_i`=1 |
|---|---|---|
| 0/1 | `bmask_b_i` | `clpx_shift_i` |
| 2 | `bmask_b_i[3:0]` in both lanes | `clpx_shift_i` in both lanes |
| 3 | `bmask_b_i[2:0]` in all lanes | byte lanes 0 and 2: `clpx_shift_i`; lanes 1 and 3: 0 |

### Shifts

Each lane of A is shifted by an amount from the same lane of B: B[4:0]; or B[3:0] and B[19:16]; or B[2:0], B[10:8], B[18:16], B[26:24].

- SRA is arithmetic, SRL logical, SLL left.
- ROR rotates A right by B[4:0] in modes 0/1. In modes 2/3 it behaves as SRL.

### Bit-field operations

Let H be A shifted per lane as above: arithmetic right for 40, logical right for 41, left for 42 and 73.

- 40: M bits come from H. All other bits equal H[`bmask_a_i`].
- 41: H & M.
- 42: (H & M) | (C & ~M).
- 43: A & ~M. 44: A | M.
- 73 (BREV), selected by `bmask_a_i[1:0]`:
  - 0 or 3: full bit reversal of H.
  - 1: reverse the order of the 16 bit pairs of H, keeping bit order within each pair.
  - 2: for j = 0…9, result[3j+2:3j] = H[31−3j : 29−3j]; result[31:30] = 0.

### Min/max/abs/clip

- 16/17: per-lane minimum. 18/19: per-lane maximum.
- 20: each lane is A if A > B (signed), else S. If `is_clpx_i`=1, `result_o` is instead {S[31:16], A[15:0]}, regardless of the comparison.
- 22 (CLIP): if A equals ~B over all 32 bits, **or** the exact (non-overflowing) signed sum X+Y+c of the top lane, including carries within that lane, is negative, then `result_o` = ~B (all 32 bits). Otherwise it is the per-lane signed minimum of A and B.
- 23 (CLIPU): if A[31]=1 or A=0, the result is 0. Otherwise it is the per-lane signed minimum of A and B.

### Bit counting (32-bit; ignores lanes)

- 52: population count of A.
- 54: index of the lowest set bit, or 32 if A=0.
- 55: index of the highest set bit, or 32 if A=0.
- 53: (number of leading bits equal to A[31]) − 1, except A=0 gives 0. A = all ones gives 31.

The result is zero-extended.

### Shuffle/pack/extract/insert

Notation: byte n of W is W[8n+7:8n]. "Modes 0/1" are listed because they have defined results.

| Op | Mode 3 | Mode 2 | Modes 0/1 |
|---|---|---|---|
| 58 SHUF | result byte i = byte B[8i+1:8i] of A | upper half = half B[16] of A; lower half = half B[0] of A | A[7:0] in all four bytes |
| 59 SHUF2 | as SHUF, but byte i is taken from A if B[8i+2]=1, else from C | upper: source A if B[17] else C, half B[16]; lower: source A if B[1] else C, half B[0] | A[7:0] in all four bytes |
| 56 PCKLO | {C[31:16], A[7:0], B[7:0]} | {A[15:0], B[15:0]} | {A[7:0], A[7:0], B[7:0], B[7:0]} |
| 57 PCKHI | {A[7:0], B[7:0], C[15:0]} | {A[31:16], B[31:16]} | {A[7:0], A[7:0], B[7:0], B[7:0]} |
| 63 EXT, n=`imm_vec_ext_i` | low byte = byte n of A; each of the 3 upper bytes = byte n of C | h=`imm_vec_ext_i[0]`: low half = half h of A; each of the 2 upper bytes = byte 2h+1 of C | {C[7:0], C[7:0], A[7:0], A[7:0]} |
| 62 EXTS | byte n of A, sign-extended to 32 bits | half h of A, sign-extended | low half {A[7:0], A[7:0]}; upper 16 bits all A[7] |
| 45 INS | C with byte `imm_vec_ext_i` replaced by A[7:0] | `imm_vec_ext_i[0]`=0: {C[31:16], A[15:0]}; =1: {A[15:0], C[15:0]} | A |

## Corner cases

- `is_subrot_i` and `is_clpx_i` act on the opcodes described above whatever the vector mode. They have no effect on division.
- `enable_i`=0 never blocks combinational results.
- `imm_vec_ext_i[1]` is ignored in mode 2.
- A division with N=0 computes for one cycle. A zero divisor computes for 33 cycles.

## Where it is used

It is instantiated once, in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`).

- `enable_i`, `operator_i`, the operands, `vector_mode_i` and the complex controls come from the stage's `alu_*` inputs, driven by the ID stage.
- `bmask_a_i`, `bmask_b_i` and `imm_vec_ext_i` come from the stage inputs of the same names.
- `ex_ready_i` is the stage's own `ex_ready_o`.
- `result_o`, `comparison_result_o` and `ready_o` feed the stage's result/forwarding, branch decision and stall logic.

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
