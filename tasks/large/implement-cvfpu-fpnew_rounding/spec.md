# Implement `fpnew_rounding` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_rounding`, removed. `fpnew_rounding.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_rounding` is used. You may instantiate modules from `design/`.

It is instantiated in `design/fpnew_cast_multi_3E15B_08E4E.v` (module `fpnew_cast_multi_3E15B_08E4E`), `design/fpnew_fma_90763.v` (module `fpnew_fma_90763`), `design/fpnew_fma_multi_CA122_A2E8D.v` (module `fpnew_fma_multi_CA122_A2E8D`).

Graded at parameter values: `AbsWidth = 8` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_rounding` is the rounding step of a floating-point datapath. It takes an unsigned magnitude, its sign, two bits describing the discarded fraction, and a rounding mode. It produces the rounded magnitude, the final sign, and a flag marking an exact zero. It is purely combinational.

## Parameters

| Parameter | Meaning |
|---|---|
| `AbsWidth` | Width in bits of the unsigned magnitude (sign excluded), for both `abs_value_i` and `abs_rounded_o`. Graded at 8. |

## Ports

**Value inputs**
- `abs_value_i`: unsigned magnitude before rounding. Bit 0 is the LSB (units in the last place).
- `sign_i`: sign of the value (1 = negative).

**Rounding information**
- `round_sticky_bits_i`: bit 1 is the round bit (the first discarded bit, worth half an LSB). Bit 0 is the sticky bit (OR of all lower discarded bits).
- `rnd_mode_i`: rounding mode (encoding below).
- `effective_subtraction_i`: 1 if the value came from adding operands of effectively opposite signs. It affects only the sign of an exact zero.

**Outputs**
- `abs_rounded_o`: rounded magnitude.
- `sign_o`: result sign.
- `exact_zero_o`: 1 if the unrounded result is exactly zero.

## Behaviour and timing contract, at the ports

- There is no clock, reset, handshake, stall or flush, and no state.
- All three outputs are combinational functions of the current inputs, with zero cycles of latency. Previous inputs never affect them.
- No valid qualifier exists, so the outputs always reflect whatever is on the inputs.

## Port encodings

### Rounding modes and increment condition

`abs_rounded_o` is `abs_value_i + 1` when the condition below is true, and `abs_value_i` otherwise. "Inexact" means `round_sticky_bits_i` is not `2'b00`.

| `rnd_mode_i` | Mode | Increment when |
|---|---|---|
| 0 (`000`) | RNE, nearest, ties to even | bits are `11`; or bits are `10` and `abs_value_i[0]` = 1. Never for `00` or `01`. |
| 1 (`001`) | RTZ, toward zero | never |
| 2 (`010`) | RDN, toward −∞ | inexact and `sign_i` = 1 |
| 3 (`011`) | RUP, toward +∞ | inexact and `sign_i` = 0 |
| 4 (`100`) | RMM, nearest, ties to max magnitude | `round_sticky_bits_i[1]` = 1 |
| 5 (`101`) | ROD, toward odd | inexact and `abs_value_i[0]` = 0 |
| 6 (`110`) | reserved / invalid | **always**, regardless of all other inputs |
| 7 (`111`) | reserved / invalid | **always**, regardless of all other inputs |

The behaviour for modes 6 and 7 is part of the graded contract and must be matched exactly.

The addition is unsigned and `AbsWidth` bits wide. It wraps modulo 2^`AbsWidth`, so an all-ones magnitude that is incremented gives all zeros. There is no saturation and no carry output. The increment decision uses `sign_i`, not `sign_o`.

### Exact zero

`exact_zero_o` = 1 if and only if `abs_value_i` is all zeros and `round_sticky_bits_i` = `00`. It depends on the unrounded input only. It does not depend on `rnd_mode_i`, `sign_i`, `effective_subtraction_i` or `abs_rounded_o`.

### Result sign

- If `exact_zero_o` = 1 and `effective_subtraction_i` = 1, then `sign_o` is 1 when `rnd_mode_i` = 2 (RDN). It is 0 for every other mode, including 6 and 7. `sign_i` is ignored.
- In all other cases, `sign_o` = `sign_i`.

## Corner cases

- **Exact zero in modes 6 or 7:** `exact_zero_o` = 1 while `abs_rounded_o` = 1.
- **Zero magnitude but inexact:** `exact_zero_o` = 0 and `sign_o` = `sign_i`, even under effective subtraction. The magnitude may or may not round up to 1.
- **Wrap-around:** an incremented all-ones input gives `abs_rounded_o` = 0, but `exact_zero_o` stays 0.
- **Exact nonzero input in modes 0–5:** the magnitude passes through unchanged.
- **Exact zero without effective subtraction:** `sign_o` = `sign_i`.
- **Overflow into the exponent:** when the magnitude is a concatenated exponent and mantissa, a mantissa carry propagates naturally into the exponent field. No special handling is applied.

## Where it is used

| File / module | `AbsWidth` | Input sources |
|---|---|---|
| `design/fpnew_cast_multi_3E15B_08E4E.v` (`fpnew_cast_multi_3E15B_08E4E`) | the cast unit's `WIDTH` | Pre-rounding magnitude and round/sticky bits of the conversion, the registered input sign and rounding mode. `effective_subtraction_i` is tied to 0. The outputs feed floating-point and integer result assembly and underflow/overflow detection. |
| `design/fpnew_fma_90763.v` (`fpnew_fma_90763`) | `EXP_BITS + MAN_BITS` | Pre-rounding exponent/mantissa concatenation, pre-rounding sign, round/sticky bits, and the pipelined rounding mode and effective-subtraction flag of the FMA. The outputs form the regular result and feed status flags and zero detection. |
| `design/fpnew_fma_multi_CA122_A2E8D.v` (`fpnew_fma_multi_CA122_A2E8D`) | `SUPER_EXP_BITS + SUPER_MAN_BITS` | Same kind of sources as the single-format FMA, in the multi-format FMA. The outputs are then packed per destination format. |

---

## Files

Edit: `fpnew_rounding.v`. Only these files are graded.
Read-only (restored before grading): `design/ct_vfdsu_ctrl.v`, `design/ct_vfdsu_double.v`, `design/ct_vfdsu_ff1.v`, `design/ct_vfdsu_pack.v`, `design/ct_vfdsu_prepare.v`, `design/ct_vfdsu_round.v`, `design/ct_vfdsu_scalar_dp.v`, `design/ct_vfdsu_srt.v`, `design/ct_vfdsu_srt_radix16_bound_table.v`, `design/ct_vfdsu_srt_radix16_with_sqrt.v`, `design/ct_vfdsu_top.v`, `design/fmalza.v`, `design/fpnew_cast_multi_3E15B_08E4E.v`, `design/fpnew_classifier.v`, `design/fpnew_divsqrt_th_32_A4710_B4B7A.v`, `design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v`, `design/fpnew_fma_90763.v`, `design/fpnew_fma_multi_CA122_A2E8D.v`, `design/fpnew_noncomp_C2090.v`, `design/fpnew_opgroup_block_28857.v`, `design/fpnew_opgroup_fmt_slice_B0DD3.v`, `design/fpnew_opgroup_multifmt_slice_B17D8.v`, `design/fpnew_top.v`, `design/gated_clk_cell.v`, `design/lzc.v`, `design/pa_fdsu_ctrl.v`, `design/pa_fdsu_ff1.v`, `design/pa_fdsu_pack_single.v`, `design/pa_fdsu_prepare.v`, `design/pa_fdsu_round_single.v`, `design/pa_fdsu_special.v`, `design/pa_fdsu_srt_single.v`, `design/pa_fdsu_top.v`, `design/pa_fpu_dp.v`, `design/pa_fpu_frbus.v`, `design/pa_fpu_src_type.v`, `design/rr_arb_tree_D71DB_88D54.v`, `design/rr_arb_tree_FF0CA_81131.v`.

## Interface of `fpnew_rounding`

| port | dir | width | note |
|---|---|---|---|
| `abs_value_i` | in | 8 |  |
| `sign_i` | in | 1 |  |
| `round_sticky_bits_i` | in | 2 |  |
| `rnd_mode_i` | in | 3 |  |
| `effective_subtraction_i` | in | 1 |  |
| `abs_rounded_o` | out | 8 | |
| `sign_o` | out | 1 | |
| `exact_zero_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v fpnew_rounding.v design/ct_vfdsu_ctrl.v design/ct_vfdsu_double.v design/ct_vfdsu_ff1.v design/ct_vfdsu_pack.v design/ct_vfdsu_prepare.v design/ct_vfdsu_round.v design/ct_vfdsu_scalar_dp.v design/ct_vfdsu_srt.v design/ct_vfdsu_srt_radix16_bound_table.v design/ct_vfdsu_srt_radix16_with_sqrt.v design/ct_vfdsu_top.v design/fmalza.v design/fpnew_cast_multi_3E15B_08E4E.v design/fpnew_classifier.v design/fpnew_divsqrt_th_32_A4710_B4B7A.v design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v design/fpnew_fma_90763.v design/fpnew_fma_multi_CA122_A2E8D.v design/fpnew_noncomp_C2090.v design/fpnew_opgroup_block_28857.v design/fpnew_opgroup_fmt_slice_B0DD3.v design/fpnew_opgroup_multifmt_slice_B17D8.v design/fpnew_top.v design/gated_clk_cell.v design/lzc.v design/pa_fdsu_ctrl.v design/pa_fdsu_ff1.v design/pa_fdsu_pack_single.v design/pa_fdsu_prepare.v design/pa_fdsu_round_single.v design/pa_fdsu_special.v design/pa_fdsu_srt_single.v design/pa_fdsu_top.v design/pa_fpu_dp.v design/pa_fpu_frbus.v design/pa_fpu_src_type.v design/rr_arb_tree_D71DB_88D54.v design/rr_arb_tree_FF0CA_81131.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
