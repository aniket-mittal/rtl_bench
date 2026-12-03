# Implement `fpnew_fma_90763` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_fma_90763`, removed. `fpnew_fma_90763.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_fma_90763` is used and which submodules you can instantiate (`fpnew_classifier`, `fpnew_rounding`, `lzc`).

It is instantiated in `design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`).

Graded at parameter values: `FpFormat = 3'b000`, `NumPipeRegs = 0`, `PipeConfig = 2'b00` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_fma_90763` is the fused multiply-add unit of one FPnew (cvfpu) SIMD lane. It computes (a × b) + c with a single rounding, and by operand substitution also add/subtract and multiply. It produces an IEEE-754 result and status flags, and passes handshake and sideband signals through an optional pipeline. **In the graded configuration there are no pipeline registers, so the module is purely combinational.**

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FpFormat` | Floating-point format. Value 0 is binary32: 8 exponent bits, 23 fraction bits, bias 127, `WIDTH` = 32 | 3'b000 |
| `NumPipeRegs` | Number of pipeline stages | 0 |
| `PipeConfig` | Stage placement: 0 before (input), 1 after (output), 2 inside (middle), 3 distributed | 2'b00 |

`ExtRegEnaWidth` is 1 here.

Constants used below: p = 24 (significand bits including the implicit bit). The internal exponent is **10-bit two's complement**. The addend shift amount is 7 bits. The main internal vector is 3p+4 = 76 bits.

For non-zero `NumPipeRegs` (not graded), registers are placed at the input, between the adder and normalization, and/or at the output. Distributed placement gives (N+2)/3 to the middle, (N+1)/3 to the input and N/3 to the output. They form an ordinary valid/ready pipeline with `flush_i` clearing the valid bits.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Clock and active-low asynchronous reset. Unused when graded |
| Operands | `operands_i` | Three packed operands: a = bits [31:0], b = [63:32], c = [95:64] |
| | `is_boxed_i` | Per-operand NaN-boxing validity: bit 0 for a, 1 for b, 2 for c |
| Control | `rnd_mode_i` | Rounding mode: 0 RNE, 1 RTZ, 2 RDN, 3 RUP, 4 RMM, others as handled by the rounding submodule |
| | `op_i`, `op_mod_i` | Operation and modifier |
| Sideband in | `tag_i`, `mask_i`, `aux_i` | Passed through |
| Input handshake | `in_valid_i`, `in_ready_o`, `flush_i` | Valid/ready and flush |
| Result | `result_o` | FP result |
| | `status_o` | Flags: bit 4 NV, bit 3 DZ, bit 2 OF, bit 1 UF, bit 0 NX |
| | `extension_bit_o` | NaN-box extension bit |
| Sideband out | `tag_o`, `mask_o`, `aux_o` | Copies of the inputs |
| Output handshake | `out_valid_o`, `out_ready_i` | Valid/ready |
| Misc | `busy_o`, `reg_ena_i`, `early_out_valid_o` | In-flight indicator, external register enable override, early valid |

## Behaviour (graded configuration)

### Pass-through and handshake

| Output | Value |
|---|---|
| `in_ready_o` | `out_ready_i` |
| `out_valid_o` | `in_valid_i` |
| `busy_o` | `in_valid_i` |
| `tag_o`, `mask_o`, `aux_o` | `tag_i`, `mask_i`, `aux_i` |
| `extension_bit_o` | constant 1 |
| `early_out_valid_o` | constant 0 |

`clk_i`, `rst_ni`, `flush_i` and `reg_ena_i` have no effect. `result_o` and `status_o` are computed regardless of valid, ready, flush or reset, and are never gated.

### 1. Classification

The raw operands and `is_boxed_i` are classified by `fpnew_classifier` (see Submodules). This happens before any operation-based modification. Each operand gets an 8-bit info word:

| Bit | Flag |
|---|---|
| 7 | is_normal |
| 6 | is_subnormal |
| 5 | is_zero |
| 4 | is_inf |
| 3 | is_nan |
| 2 | is_signalling |
| 1 | is_quiet |
| 0 | is_boxed |

An unboxed operand classifies as NaN and not normal. Use the submodule for the exact definitions.

### 2. Operation selection

Start with a, b, c and their info words. Invert the sign of c if `op_mod_i` = 1. Then apply `op_i`:

| `op_i` | Operation | Adjustment |
|---|---|---|
| 0 | FMADD | none |
| 1 | FNMSUB | invert the sign of a |
| 2 or 15 | ADD / ADDS | replace a with +1.0 (0x3F800000) and info_a with 8'h81 (normal, boxed) |
| 3 | MUL | replace c with +0 (0x00000000) if `rnd_mode_i` = 2, otherwise with −0 (0x80000000); info_c becomes 8'h21 (zero, boxed). This overrides the `op_mod_i` flip |
| 4–14 | unsupported | all three operands become 0x80800001 (sign 1, exponent 1, fraction 1) and all three info words become 8'hFF |

A consequence of the unsupported row is that, through the first special case below, ops 4–14 always give `result_o` = 0x7FC00000 and `status_o` = 5'b10000.

All following steps use the adjusted operands and info words. Let sa, sb, sc be the signs, Ea, Eb, Ec the exponent fields, and:
- eff_sub = sa ⊕ sb ⊕ sc
- tsign = sa ⊕ sb

### 3. Special cases (priority order; any match overrides the datapath result and status)

| Priority | Condition | Result | Status |
|---|---|---|---|
| 1 | (a inf and b zero) or (a zero and b inf) | 0x7FC00000 | NV |
| 2 | any of a, b, c is NaN | 0x7FC00000 | NV only if any of a, b, c is signalling; else all 0 |
| 3a | any inf, and (a or b inf) and c inf and eff_sub | 0x7FC00000 | NV |
| 3b | otherwise a or b inf | {tsign, 8'hFF, 23'b0} | 0 |
| 3c | otherwise c inf | {sc, 8'hFF, 23'b0} | 0 |

If none match, the result and status come from steps 4–8.

### 4. Exponents (10-bit signed)

- Eadd = Ec + (1 if c is **not** is_normal, else 0).
- Eprod = 2 − 127 = −125 if a or b is_zero. Otherwise Eprod = Ea + info_a[6] + Eb + info_b[6] − 127.
- d = Eadd − Eprod.
- Etent = Eadd if d > 0 (signed), else Eprod.
- Addend shift `sh` (7 bits):
  - d ≤ −49: sh = 76.
  - −49 < d ≤ 26: sh = 27 − d.
  - d > 26: sh = 0.

### 5. Significands and addition

- Each significand is 24 bits: {is_normal, fraction}.
- P = (ma × mb) shifted left by 2, in a 76-bit field (the 48-bit product occupies bits [49:2]).
- Form a 100-bit value with mc in bits [99:76] and zeros below, then shift it right logically by sh. A = bits [99:24] (76 bits). sticky0 = OR of bits [23:0].
- A' = bitwise NOT of A (76 bits) if eff_sub, else A.
- cin = eff_sub AND NOT sticky0.
- Spos (77 bits) = P + A' + cin, with all terms zero-extended. carry = Spos[76].
- Sneg = A − P (modular). No sticky or carry correction is applied to it.
- sum (76 bits) = Sneg[75:0] if eff_sub and carry = 0, else Spos[75:0].
- fsign = tsign if not eff_sub. If eff_sub, fsign = 1 when carry equals tsign, else 0.

### 6. Normalization

Count the leading zeros `lz` of sum[50:0], starting from bit 50, using the `lzc` module. Its `empty` output flags an all-zero field.

If d ≤ 0, or (eff_sub and d ≤ 2) (signed compares):
- If (Eprod − lz + 1 ≥ 0, evaluated signed) and not empty: nshift = 26 + lz and nexp = Eprod − lz + 1.
- Otherwise: nshift = (26 + Eprod) truncated to 7 bits and nexp = 0.

Else (addend-anchored): nshift = sh and nexp = Etent.

Let T = sum zero-extended to **77 bits**, then shifted left by nshift (bit 76 is kept; higher bits are lost).

Then select a 76-bit window W and the final exponent fexp, in priority order:

| Condition | W | fexp |
|---|---|---|
| T[76] = 1 | T[76:1] | nexp + 1 |
| else T[75] = 1 | T[75:0] | nexp |
| else nexp > 1 (signed) | {T[74:0], 0} | nexp − 1 |
| else | T[75:0] | 0 |

Split W into M = W[75:51] (25 bits) and L = W[50:0]. sticky1 = (OR of L) OR sticky0.

### 7. Rounding

- ofb = fexp ≥ 255 (signed compare).
- Pre-round magnitude (31 bits) = {exp, frac}:
  - If ofb: exp = 254 and frac = all ones.
  - Otherwise: exp = fexp[7:0] and frac = M[23:1] (M[24] is dropped).
- Round/sticky pair rs = 2'b11 if ofb, else {M[0], sticky1}.

Feed the magnitude, fsign, rs, the rounding mode (`rnd_mode_i`) and eff_sub into `fpnew_rounding`. It returns the rounded magnitude R and the final sign rsign. Its exact-zero output is unused.

### 8. Flags and result

- ofa = R[30:23] equals 8'hFF.
- ufa is true if either:
  - R[30:23] = 0, or
  - all of: the pre-round exponent field is 0; R[30:23] = 1; and either rs ≠ 2'b11, or (L[50] = 0 and `rnd_mode_i` is 0 or 4).
- Regular status:
  - NV = 0 and DZ = 0.
  - OF = ofb OR ofa.
  - NX = (rs ≠ 0) OR ofb OR ofa.
  - UF = ufa AND NX.
- Regular result = {rsign, R}.

`result_o` and `status_o` are the special-case values from step 3 if a special case matched, else these regular values.

## Timing

Latency is zero. All outputs respond combinationally in the same cycle, and nothing is held across cycles. Reset and flush behaviour is invisible.

## Corner cases

- MUL ignores operand c, `is_boxed_i[2]` and `op_mod_i`. The substituted zero's sign follows the rounding mode as described in step 2.
- ADD/ADDS ignore operand a and `is_boxed_i[0]`.
- Zero and subnormal inputs rely on the is_normal-derived implicit bit and the exponent adjustments above. A zero product forces Eprod = −125.
- Signs of exact-zero results from effective subtraction are determined inside `fpnew_rounding`.
- Reserved rounding modes (5–7) are passed unchanged to `fpnew_rounding`. Do not remap them.
- Keep the stated widths and truncations exactly, because formal equivalence checks every input combination.

## Submodules (reuse from the read-only design)

| Module | Parameters | Connections |
|---|---|---|
| `fpnew_classifier` | `FpFormat` = `FpFormat`, `NumOperands` = 3 | `operands_i` ← all three raw operands; `is_boxed_i` ← `is_boxed_i`; `info_o` → 24 bits, with a in [7:0], b in [15:8], c in [23:16] |
| `lzc` | `WIDTH` = 51, `MODE` = 1 (leading-zero count) | `in_i` ← sum[50:0]; `cnt_o` → 6-bit lz; `empty_o` → empty |
| `fpnew_rounding` | `AbsWidth` = 31 | `abs_value_i` ← pre-round magnitude; `sign_i` ← fsign; `round_sticky_bits_i` ← rs; `rnd_mode_i` ← rounding mode; `effective_subtraction_i` ← eff_sub; `abs_rounded_o` → R; `sign_o` → rsign; `exact_zero_o` → unused |

## Where it is used

`design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`) instantiates it once per lane (instance `i_fma`) for the FMA operation group, passing its own `FpFormat`, `NumPipeRegs` and `PipeConfig`.

| Port(s) | Connection in the slice |
|---|---|
| `clk_i`, `rst_ni`, `rnd_mode_i`, `op_i`, `op_mod_i`, `tag_i`, `flush_i`, `reg_ena_i` | the slice's signals of the same names |
| `operands_i` | `local_operands` (the lane's operands) |
| `is_boxed_i` | the low `NUM_OPERANDS` bits of the slice's `is_boxed_i` |
| `mask_i` | `simd_mask_i[lane]` |
| `aux_i` | `vectorial_op` |
| `in_valid_i`, `out_ready_i` | lane-local `in_valid` and `out_ready` |
| `result_o`, `status_o` | `op_result`, `op_status` |
| `in_ready_o`, `extension_bit_o`, `tag_o`, `mask_o`, `aux_o`, `busy_o`, `early_out_valid_o` | the per-lane vectors `lane_in_ready`, `lane_ext_bit`, `lane_tags`, `lane_masks`, `lane_vectorial`, `lane_busy`, `lane_early_out_valid` |
| `out_valid_o` | `out_valid` |

---

## Files

Edit: `fpnew_fma_90763.v`. Only these files are graded.
Read-only (restored before grading): `design/ct_vfdsu_ctrl.v`, `design/ct_vfdsu_double.v`, `design/ct_vfdsu_ff1.v`, `design/ct_vfdsu_pack.v`, `design/ct_vfdsu_prepare.v`, `design/ct_vfdsu_round.v`, `design/ct_vfdsu_scalar_dp.v`, `design/ct_vfdsu_srt.v`, `design/ct_vfdsu_srt_radix16_bound_table.v`, `design/ct_vfdsu_srt_radix16_with_sqrt.v`, `design/ct_vfdsu_top.v`, `design/fmalza.v`, `design/fpnew_cast_multi_3E15B_08E4E.v`, `design/fpnew_classifier.v`, `design/fpnew_divsqrt_th_32_A4710_B4B7A.v`, `design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v`, `design/fpnew_fma_multi_CA122_A2E8D.v`, `design/fpnew_noncomp_C2090.v`, `design/fpnew_opgroup_block_28857.v`, `design/fpnew_opgroup_fmt_slice_B0DD3.v`, `design/fpnew_opgroup_multifmt_slice_B17D8.v`, `design/fpnew_rounding.v`, `design/fpnew_top.v`, `design/gated_clk_cell.v`, `design/lzc.v`, `design/pa_fdsu_ctrl.v`, `design/pa_fdsu_ff1.v`, `design/pa_fdsu_pack_single.v`, `design/pa_fdsu_prepare.v`, `design/pa_fdsu_round_single.v`, `design/pa_fdsu_special.v`, `design/pa_fdsu_srt_single.v`, `design/pa_fdsu_top.v`, `design/pa_fpu_dp.v`, `design/pa_fpu_frbus.v`, `design/pa_fpu_src_type.v`, `design/rr_arb_tree_D71DB_88D54.v`, `design/rr_arb_tree_FF0CA_81131.v`.

## Interface of `fpnew_fma_90763`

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

    iverilog -g2012 -s tb -o sim public_tb.v fpnew_fma_90763.v design/ct_vfdsu_ctrl.v design/ct_vfdsu_double.v design/ct_vfdsu_ff1.v design/ct_vfdsu_pack.v design/ct_vfdsu_prepare.v design/ct_vfdsu_round.v design/ct_vfdsu_scalar_dp.v design/ct_vfdsu_srt.v design/ct_vfdsu_srt_radix16_bound_table.v design/ct_vfdsu_srt_radix16_with_sqrt.v design/ct_vfdsu_top.v design/fmalza.v design/fpnew_cast_multi_3E15B_08E4E.v design/fpnew_classifier.v design/fpnew_divsqrt_th_32_A4710_B4B7A.v design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v design/fpnew_fma_multi_CA122_A2E8D.v design/fpnew_noncomp_C2090.v design/fpnew_opgroup_block_28857.v design/fpnew_opgroup_fmt_slice_B0DD3.v design/fpnew_opgroup_multifmt_slice_B17D8.v design/fpnew_rounding.v design/fpnew_top.v design/gated_clk_cell.v design/lzc.v design/pa_fdsu_ctrl.v design/pa_fdsu_ff1.v design/pa_fdsu_pack_single.v design/pa_fdsu_prepare.v design/pa_fdsu_round_single.v design/pa_fdsu_special.v design/pa_fdsu_srt_single.v design/pa_fdsu_top.v design/pa_fpu_dp.v design/pa_fpu_frbus.v design/pa_fpu_src_type.v design/rr_arb_tree_D71DB_88D54.v design/rr_arb_tree_FF0CA_81131.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
