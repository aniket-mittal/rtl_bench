# Implement `fpnew_rounding` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_rounding`, removed. `fpnew_rounding.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_rounding` is used.

It is instantiated in `design/fpnew_cast_multi_3E15B_08E4E.v` (module `fpnew_cast_multi_3E15B_08E4E`), `design/fpnew_fma_90763.v` (module `fpnew_fma_90763`), `design/fpnew_fma_multi_CA122_A2E8D.v` (module `fpnew_fma_multi_CA122_A2E8D`).

Graded at parameter values: `AbsWidth = 8` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_rounding` is the shared rounding stage of the FPU. It takes an unsigned magnitude (for floating-point results, typically the concatenated exponent and mantissa), its sign, a round bit and a sticky bit, and a rounding mode. It decides whether to increment the magnitude by one ULP, detects an exact zero, and determines the final sign, including the sign rule for zeros produced by effective subtraction.

The module is **purely combinational**. It has no clock, reset, registers, state or handshake. All outputs depend only on the current inputs, with zero latency. The random reset used by the test bench has no corresponding port here.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `AbsWidth` (32-bit, header default 8) | Width in bits of the magnitude input and output (sign excluded). | 8 |

The logic should be written generically in `AbsWidth`, because the instantiating modules use other widths.

## Ports

**Inputs**

| Port | Meaning |
|---|---|
| `abs_value_i` | Unsigned magnitude before rounding. Bit 0 is the LSB, used for parity decisions. |
| `sign_i` | Sign before rounding (1 = negative). |
| `round_sticky_bits_i` | Bit 1 is the round bit R (half ULP). Bit 0 is the sticky bit S (OR of everything below R). |
| `rnd_mode_i` | Rounding mode, encoded as below. |
| `effective_subtraction_i` | 1 if the producing operation was an effective subtraction (operand signs effectively differed). It affects only the sign of an exact zero. |

**Outputs**

| Port | Meaning |
|---|---|
| `abs_rounded_o` | Magnitude after rounding. |
| `sign_o` | Final sign. |
| `exact_zero_o` | The pre-rounding value is a true zero. |

## Behaviour

### Round-up decision (internal 1-bit value, called U here)

Let R = `round_sticky_bits_i[1]`, S = `round_sticky_bits_i[0]`, inexact = R OR S, and L = `abs_value_i[0]`.

| `rnd_mode_i` | Mnemonic | U |
|---|---|---|
| 0 (`000`) | RNE, nearest, ties to even | R AND (S OR L). So RS=00 or 01 gives 0, RS=10 gives L, RS=11 gives 1. |
| 1 (`001`) | RTZ, toward zero | 0 |
| 2 (`010`) | RDN, toward −∞ | inexact AND `sign_i` |
| 3 (`011`) | RUP, toward +∞ | inexact AND NOT `sign_i` |
| 4 (`100`) | RMM, nearest, ties to max magnitude | R |
| 5 (`101`) | ROD, toward odd | inexact AND NOT L |
| 6 (`110`) | unused/invalid | **1, unconditionally** |
| 7 (`111`) | unused/invalid (also the "dynamic" encoding) | **1, unconditionally** |

For modes 6 and 7 the original assigns the package's "don't care" constant, whose value is 1. This must be reproduced exactly: U = 1 regardless of R, S, L or the sign. It is checked both in simulation and by equivalence.

### `abs_rounded_o`

`abs_rounded_o` = (`abs_value_i` + U), truncated to `AbsWidth` bits.

The addition is unsigned, with U zero-extended. There is no saturation and no carry output. An all-ones input with U = 1 wraps to all zeros. In normal floating-point use, a carry from the mantissa field into the exponent field is intended and happens naturally through this single addition.

### `exact_zero_o`

`exact_zero_o` is 1 exactly when `abs_value_i` is all zeros **and** `round_sticky_bits_i` = `00`. It is otherwise 0. It does not depend on the rounding mode, the sign, `effective_subtraction_i` or the rounded result.

### `sign_o`

- If `exact_zero_o` is 1 **and** `effective_subtraction_i` is 1: `sign_o` is 1 when `rnd_mode_i` = 2 (RDN), and 0 for every other mode value, including 5, 6 and 7.
- Otherwise: `sign_o` = `sign_i`.

The round-up decision for RDN and RUP uses the incoming `sign_i`, not `sign_o`.

## Timing

All three outputs are combinational. They change in the same cycle as the inputs, and nothing is remembered between cycles.

## Corner cases

| Situation | Result |
|---|---|
| Zero magnitude, RS=00, modes 0–5 | `abs_rounded_o` = 0, `exact_zero_o` = 1 |
| Zero magnitude, RS=00, mode 6 or 7 | `abs_rounded_o` = 1 while `exact_zero_o` is still 1; the zero sign rule still applies (gives 0 if effective subtraction, else `sign_i`) |
| Zero magnitude, RS≠00 | `exact_zero_o` = 0 and `sign_o` = `sign_i`, even if the rounded magnitude stays 0 |
| `abs_value_i` = 8'hFF with U = 1 | `abs_rounded_o` = 8'h00; `exact_zero_o` = 0 |
| ROD with odd L | never increments |
| RNE tie (RS=10) | increments only if L = 1 |

## Submodules

None. The module instantiates nothing and needs only simple combinational logic. It does not need to import any package: use the numeric mode values above.

## Where it is used

Each parent instantiates it once, as `i_fpnew_rounding`. In all three, `abs_value_i` is driven by `pre_round_abs`, `round_sticky_bits_i` by `round_sticky_bits`, `rnd_mode_i` by the pipelined `rnd_mode_q`, `abs_rounded_o` drives `rounded_abs`, and `sign_o` drives `rounded_sign`.

| File (module) | `AbsWidth` | `sign_i` | `effective_subtraction_i` | `exact_zero_o` drives |
|---|---|---|---|---|
| `design/fpnew_cast_multi_3E15B_08E4E.v` (`fpnew_cast_multi_3E15B_08E4E`) | `WIDTH` | `input_sign_q` | tied to 0 | `result_true_zero` |
| `design/fpnew_fma_90763.v` (`fpnew_fma_90763`) | `EXP_BITS + MAN_BITS` | `pre_round_sign` | `effective_subtraction_q` | `result_zero` |
| `design/fpnew_fma_multi_CA122_A2E8D.v` (`fpnew_fma_multi_CA122_A2E8D`) | `SUPER_EXP_BITS + SUPER_MAN_BITS` | `pre_round_sign` | `effective_subtraction_q` | `result_zero` |

The parents use `rounded_abs` and `rounded_sign` to assemble the packed results (the cast unit also derives integer results from them) and, from the exponent field of `rounded_abs`, to detect overflow and underflow after rounding.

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
