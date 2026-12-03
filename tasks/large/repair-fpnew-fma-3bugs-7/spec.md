# FPnew single-precision fused multiply-add unit (`fpnew_fma`)

## 1. Purpose and architecture

The unit computes a fused multiply-add on IEEE-754 binary32 values, `(A × B) + C`. The product is kept exact, and only the final result is rounded, once. FMADD, FNMSUB, ADD/SUB and MUL variants are obtained by modifying the operands before this common datapath. It produces a 32-bit result and five exception flags.

The data flows through these stages:

1. **Optional input pipeline**.
2. **Classification** (`fpnew_classifier`) of the three raw operands.
3. **Operand selection**, which applies the operation and modifier.
4. **Special-case resolution** (NaN, infinity, invalid), in parallel with the arithmetic path.
5. **Exponent processing and addend alignment**, the 24×24 significand multiply, and addition or subtraction.
6. **Optional middle pipeline**.
7. **Normalization**, using a leading-zero counter (`lzc`) and a final one-bit correction.
8. **Overflow pre-clamp, rounding** (`fpnew_rounding`) and flag generation.
9. **Selection** between the special and regular results.
10. **Optional output pipeline**.

## 2. Parameters in effect

| Parameter | Default | Effect |
|---|---|---|
| `FpFormat` | 0 (FP32) | 32-bit width, 8 exponent bits, 23 fraction bits, bias 127, precision p = 24 |
| `NumPipeRegs` | 0 | No pipeline registers |
| `PipeConfig` | 0 (before) | Any registers would be placed at the input |

With these defaults the unit is **purely combinational**:

- `result_o`, `status_o` and `out_valid_o` respond in the same cycle as the inputs (latency 0).
- There is no state, no FSM and no programmer-visible register.
- `clk_i`, `rst_ni`, `flush_i` and `reg_ena_i` have no effect.

## 3. Interface

### Inputs

| Port | Meaning |
|---|---|
| `operands_i[95:0]` | A in bits 31:0, B in bits 63:32, C in bits 95:64 |
| `is_boxed_i[2:0]` | Per-operand NaN-boxing validity (bit 0 = A). A 0 makes that operand be treated as a quiet NaN |
| `rnd_mode_i[2:0]` | Rounding mode (section 7) |
| `op_i[3:0]`, `op_mod_i` | Operation and modifier |
| `tag_i`, `mask_i`, `aux_i` | Sideband bits carried alongside the operation, unchanged |
| `in_valid_i` / `in_ready_o` | Input handshake |
| `out_ready_i` | Downstream ready |
| `flush_i` | Discards in-flight pipeline entries |
| `reg_ena_i` | External per-stage register enable override |

### Outputs

| Port | Meaning |
|---|---|
| `result_o[31:0]` | binary32 result |
| `status_o[4:0]` | Flags: bit 4 NV (invalid), bit 3 DZ (always 0), bit 2 OF, bit 1 UF, bit 0 NX (inexact) |
| `extension_bit_o` | Constant 1 |
| `tag_o`, `mask_o`, `aux_o` | Sideband bits belonging to the presented result |
| `out_valid_o` | Result valid |
| `busy_o` | OR of the valid bits at every pipeline position, including the input itself |
| `early_out_valid_o` | Advance notice of output valid; constant 0 with no registers |

A transfer occurs when valid and ready are both high. In the default configuration `in_ready_o = out_ready_i`, `out_valid_o = in_valid_i` and `busy_o = in_valid_i`. The datapath computes regardless of the valid signals.

### Behaviour when pipeline registers are configured

- A stage is ready if the next stage is ready or its own register holds no valid entry, so bubbles collapse.
- A stage's valid bit loads from the previous stage when the stage is ready. It is cleared asynchronously by reset (`rst_ni` low) and synchronously by `flush_i`.
- A stage's data registers (including sideband bits) load on a valid-and-ready transfer, or when that stage's `reg_ena_i` bit is set. They reset to 0.
- `reg_ena_i` bits are indexed input stages first, then middle, then output.
- Latency equals `NumPipeRegs` cycles without stalls.

## 4. Operations

`op_mod_i` first inverts the sign of C. The operation is then applied:

| `op_i` | Operation | Operand handling | Result (`op_mod` 0 / 1) |
|---|---|---|---|
| 0 | FMADD | unchanged | A·B + C / A·B − C |
| 1 | FNMSUB | sign of A inverted | −(A·B) + C / −(A·B) − C |
| 2 or 15 | ADD / ADDS | A replaced by +1.0, classed as a boxed normal | B + C / B − C |
| 3 | MUL | C replaced by a boxed zero: +0 if the rounding mode is RDN, otherwise −0 | A·B (`op_mod` irrelevant) |
| others | unsupported | outputs are don't-care | — |

Replaced operands also ignore the original value and boxing bit. The choice of zero sign in MUL preserves the sign of a zero product in all modes.

## 5. Classification and special cases

For a boxed operand:

| Class | Exponent field | Fraction |
|---|---|---|
| Zero | all 0 | 0 |
| Subnormal | all 0 | non-zero |
| Normal | neither all 0 nor all 1 | any |
| Infinity | all 1 | 0 |
| NaN | all 1 | non-zero |

A NaN is signalling if fraction bit 22 is 0, and quiet otherwise. An unboxed operand is a quiet NaN and belongs to no other class.

Two signs are derived from the modified operands. The **product sign** is sA⊕sB. **Effective subtraction** is sA⊕sB⊕sC.

Special cases, in priority order, override the arithmetic path. The canonical NaN is `0x7FC00000`.

| Priority | Condition | Result | Flags |
|---|---|---|---|
| 1 | One of A, B is infinity and the other is zero (whatever C is) | canonical NaN | NV |
| 2 | Any operand is NaN | canonical NaN | NV only if some operand is signalling |
| 3a | A or B infinite, C infinite, effective subtraction | canonical NaN | NV |
| 3b | A or B infinite | infinity with sign sA⊕sB | none |
| 3c | Only C infinite | infinity with sign of the modified C | none |

All flags not listed are 0 for special results.

## 6. Arithmetic path

### Exponents

Exponents are handled as 10-bit signed biased values. Ea, Eb and Ec are the raw exponent fields.

- **Addend exponent** = Ec, plus 1 if C is not normal.
- **Product exponent** = Ea + Eb − 127, plus 1 for each of A and B that is subnormal. If A or B is zero it is instead 2 − 127 = −125.
- **Difference** d = addend exponent − product exponent.
- **Tentative exponent** = addend exponent if d > 0, otherwise product exponent.

### Alignment

The significands are 24 bits, with the hidden bit equal to the "normal" classification. The internal sum field is 76 bits (3p+4). The exact 48-bit product is placed in it shifted left by 2, so bit 48 has the weight of the product exponent.

The C significand starts left-aligned at the top of the 76-bit field and is shifted right by:

| Range of d | Shift |
|---|---|
| d ≤ −49 | 76 (addend lies entirely in sticky) |
| −49 < d ≤ 26 | 27 − d |
| d > 26 | 0 |

Bits shifted below the field (24 positions are retained for this) are ORed into the **pre-add sticky** bit.

### Addition

- For effective subtraction the aligned addend is bitwise inverted. A carry-in of 1 is injected only if the pre-add sticky is 0.
- The sum is formed with one extra carry bit.
- If subtracting and there is **no** carry out, the difference is negative. The magnitude is then taken as aligned addend − shifted product.
- Otherwise the low 76 bits of the first sum are used.

**Result sign:** for effective addition it is the product sign. For effective subtraction it is the product sign if a carry out occurred, and its inverse if not.

### Normalization

A leading-zero count L is taken over the lower 51 bits (2p+3) of the sum.

**Product-anchored case** (d ≤ 0, or effective subtraction with d ≤ 2):

- If product exponent − L + 1 ≥ 0 and the lower 51 bits are not all zero: left shift = 26 + L, and the exponent is product exponent − L + 1.
- Otherwise (subnormal or zero): left shift = 26 + product exponent, and the exponent is 0.

**Addend-anchored case** (all others): left shift = the alignment shift amount, and the exponent is the tentative exponent.

The shifted value is 77 bits wide (bits 76:0). A final correction follows, in priority order:

1. If bit 76 is set, shift right by 1 and add 1 to the exponent.
2. Else if bit 75 is set, keep the value and exponent.
3. Else if the exponent is greater than 1, shift left by 1 and subtract 1.
4. Else keep the value and set the exponent to 0 (subnormal).

After correction, bits 75:51 form a 25-bit field: the hidden bit, 23 fraction bits, and the round bit (lowest). Bits 50:0 ORed with the pre-add sticky give the **sticky** bit.

## 7. Rounding, overflow, underflow

If the final exponent is ≥ 255 (**overflow before rounding**), the pre-round magnitude is forced to the largest finite value (exponent 254, fraction all ones) with round/sticky = 11. Otherwise it is the exponent and 23 fraction bits, with {round, sticky}.

The increment is added to the 31-bit {exponent, fraction}, so a carry propagates into the exponent and can produce infinity.

| `rnd_mode_i` | Mode | Increment when |
|---|---|---|
| 000 | RNE | RS = 11, or RS = 10 and LSB = 1 |
| 001 | RTZ | never |
| 010 | RDN | inexact and negative |
| 011 | RUP | inexact and positive |
| 100 | RMM | round bit = 1 |
| 101 | ROD | inexact and LSB = 0 |
| 110, 111 | unsupported | don't-care |

**Exact zero sign:** if the pre-round magnitude and RS are all zero and the operation was an effective subtraction, the sign is negative only in RDN. In all other cases the computed sign is kept, including for results that round to or from zero inexactly.

### Flags for regular results

- **NV** and **DZ** are 0.
- **OF** is set if overflow occurred before rounding, or the rounded exponent field is all ones.
- **NX** is set if the round or sticky bit is set, or OF applies.
- **UF** is set only if NX is set and the result is tiny after rounding. Tiny means either of:
  - the rounded exponent field is 0;
  - the pre-round exponent field was 0, the rounded field is 1, and either RS ≠ 11, or the bit just below the round bit (bit 50 of the corrected sum) is 0 and the mode is RNE or RMM.

The final result and flags come from the special-case path when it applies, and from the rounded path otherwise.

## Bugs

This copy of the design has **3 independent bugs**, in different places. Each one on its own makes `fpnew_fma` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `result_o`, `status_o`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `fpnew_classifier.v`, `fpnew_fma.v`, `fpnew_rounding.v`, `lzc.v`. Only these files are graded.

## Interface of `fpnew_fma`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `operands_i` | in | 96 |  |
| `is_boxed_i` | in | 3 |  |
| `rnd_mode_i` | in | 3 |  |
| `op_i` | in | 4 |  |
| `op_mod_i` | in | 1 |  |
| `tag_i` | in | 1 |  |
| `mask_i` | in | 1 |  |
| `aux_i` | in | 1 |  |
| `in_valid_i` | in | 1 |  |
| `flush_i` | in | 1 |  |
| `out_ready_i` | in | 1 |  |
| `reg_ena_i` | in | 1 |  |
| `in_ready_o` | out | 1 | |
| `result_o` | out | 32 | |
| `status_o` | out | 5 | |
| `extension_bit_o` | out | 1 | |
| `tag_o` | out | 1 | |
| `mask_o` | out | 1 | |
| `aux_o` | out | 1 | |
| `out_valid_o` | out | 1 | |
| `busy_o` | out | 1 | |
| `early_out_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v fpnew_classifier.v fpnew_fma.v fpnew_rounding.v lzc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
