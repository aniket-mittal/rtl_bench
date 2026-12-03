# Implement `fpnew_classifier` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_classifier`, removed. `fpnew_classifier.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_classifier` is used. You may instantiate modules from `design/`.

It is instantiated in `design/fpnew_cast_multi_3E15B_08E4E.v` (module `fpnew_cast_multi_3E15B_08E4E`), `design/fpnew_fma_90763.v` (module `fpnew_fma_90763`), `design/fpnew_fma_multi_CA122_A2E8D.v` (module `fpnew_fma_multi_CA122_A2E8D`).

Graded at parameter values: `FpFormat = 3'b000`, `NumOperands = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_classifier` classifies one or more floating-point operands of a single format. For each operand it produces an 8-bit set of flags: normal, subnormal, zero, infinity, NaN, signalling NaN, quiet NaN and boxed. The floating-point datapaths use these flags for special-case handling and to derive the implicit leading significand bit.

## Parameters

| Parameter | Meaning |
|---|---|
| `FpFormat` (3 bits) | Selects the floating-point format, as (exponent bits E, mantissa bits M): 0 = (8, 23), 1 = (11, 52), 2 = (5, 10), 3 = (5, 2), 4 = (8, 7). |
| `NumOperands` | Number of operands classified independently and in parallel. |
| `WIDTH` (local) | 1 + E + M. |

Grading uses `FpFormat` = 0 and `NumOperands` = 1, so `WIDTH` = 32, E = 8 and M = 23. The design also instantiates the module with other formats and with `NumOperands` = 3, so it should stay correctly parameterized.

## Ports

| Port | Direction | Meaning |
|---|---|---|
| `operands_i` | in | Packed operands. Operand k occupies bits k·`WIDTH` through (k+1)·`WIDTH`−1, with operand 0 in the least significant bits. |
| `is_boxed_i` | in | Bit k is 1 if operand k is properly NaN-boxed (a valid value of this format), and 0 otherwise. |
| `info_o` | out | Packed classification results. Operand k occupies bits 8k through 8k+7. |

Within each operand, from MSB to LSB, the fields are: sign (1 bit), exponent (E bits), mantissa (M bits). For the graded configuration, sign is bit 31, exponent is bits 30:23 and mantissa is bits 22:0.

## Behaviour and timing contract

- The module is purely combinational. It has no clock, reset, handshake, stall or flush, and holds no state.
- `info_o` is a function of the current `operands_i` and `is_boxed_i` only, with zero cycles of latency.
- Every bit of `info_o` is defined for every input combination. There is no "invalid" or idle condition, and nothing is held from earlier inputs.
- Operand k's result depends only on operand k and `is_boxed_i[k]`.

## Port encodings

Layout of each operand's 8-bit result (bit positions relative to 8k). Here "exp" is the operand's exponent field, "man" is its mantissa field, and B is `is_boxed_i[k]`.

| Bit | Flag | Equals 1 exactly when |
|---|---|---|
| 7 | normal | B = 1, exp is not all zeros, and exp is not all ones |
| 6 | subnormal | B = 1, exp is all zeros, and man ≠ 0 |
| 5 | zero | B = 1, exp is all zeros, and man = 0 |
| 4 | infinity | B = 1, exp is all ones, and man = 0 |
| 3 | NaN | B = 0, or (exp is all ones and man ≠ 0) |
| 2 | signalling NaN | B = 1, exp is all ones, man ≠ 0, and the mantissa MSB (bit M−1) is 0 |
| 1 | quiet NaN | NaN (bit 3) is 1 and signalling NaN (bit 2) is 0 |
| 0 | boxed | Equal to B |

The sign bit has no effect on any flag.

## Corner cases

Results below are `info_o[7:0]` for the 32-bit format. Either sign gives the same result.

| `is_boxed_i` | exp | man | `info_o` |
|---|---|---|---|
| 0 | any | any | 8'b0000_1010 (NaN and quiet only; never signalling) |
| 1 | 1 to 254 | any | 8'b1000_0001 |
| 1 | 0 | 0 | 8'b0010_0001 |
| 1 | 0 | nonzero | 8'b0100_0001 |
| 1 | 255 | 0 | 8'b0001_0001 |
| 1 | 255 | nonzero, bit 22 = 1 | 8'b0000_1011 |
| 1 | 255 | nonzero, bit 22 = 0 | 8'b0000_1101 |

- For a boxed operand, exactly one of normal, subnormal, zero, infinity and NaN is set.
- For any NaN, exactly one of signalling and quiet is set. For any non-NaN, both are 0.
- Uniformly random 32-bit operands rarely produce all-zero or all-one exponents, or a zero mantissa. These boundaries must still be exact, since formal equivalence checks them.

## Where it is used

- **`design/fpnew_cast_multi_3E15B_08E4E.v`, module `fpnew_cast_multi_3E15B_08E4E`:** one instance per active FP format, with `NumOperands` = 1. `operands_i` is the low format-width bits of the parent's pipelined input operand, and `is_boxed_i` is that format's pipelined boxing bit. The parent uses the normal flag as the implicit leading mantissa bit.
- **`design/fpnew_fma_90763.v`, module `fpnew_fma_90763`:** one instance with `NumOperands` = 3. It is fed by the three operands and three boxing bits coming out of the parent's input pipeline. The results describe the FMA operands a, b and c (indices 0, 1 and 2). For some operations the parent substitutes its own constant operand and flags.
- **`design/fpnew_fma_multi_CA122_A2E8D.v`, module `fpnew_fma_multi_CA122_A2E8D`:** one instance per active FP format, with `NumOperands` = 3. `operands_i` holds the three pipelined operands, each trimmed to the low bits of that format's width and packed contiguously. `is_boxed_i` holds that format's three pipelined boxing bits. The parent selects results by source format and uses the normal flag as the implicit leading mantissa bit.

---

## Files

Edit: `fpnew_classifier.v`. Only these files are graded.
Read-only (restored before grading): `design/ct_vfdsu_ctrl.v`, `design/ct_vfdsu_double.v`, `design/ct_vfdsu_ff1.v`, `design/ct_vfdsu_pack.v`, `design/ct_vfdsu_prepare.v`, `design/ct_vfdsu_round.v`, `design/ct_vfdsu_scalar_dp.v`, `design/ct_vfdsu_srt.v`, `design/ct_vfdsu_srt_radix16_bound_table.v`, `design/ct_vfdsu_srt_radix16_with_sqrt.v`, `design/ct_vfdsu_top.v`, `design/fmalza.v`, `design/fpnew_cast_multi_3E15B_08E4E.v`, `design/fpnew_divsqrt_th_32_A4710_B4B7A.v`, `design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v`, `design/fpnew_fma_90763.v`, `design/fpnew_fma_multi_CA122_A2E8D.v`, `design/fpnew_noncomp_C2090.v`, `design/fpnew_opgroup_block_28857.v`, `design/fpnew_opgroup_fmt_slice_B0DD3.v`, `design/fpnew_opgroup_multifmt_slice_B17D8.v`, `design/fpnew_rounding.v`, `design/fpnew_top.v`, `design/gated_clk_cell.v`, `design/lzc.v`, `design/pa_fdsu_ctrl.v`, `design/pa_fdsu_ff1.v`, `design/pa_fdsu_pack_single.v`, `design/pa_fdsu_prepare.v`, `design/pa_fdsu_round_single.v`, `design/pa_fdsu_special.v`, `design/pa_fdsu_srt_single.v`, `design/pa_fdsu_top.v`, `design/pa_fpu_dp.v`, `design/pa_fpu_frbus.v`, `design/pa_fpu_src_type.v`, `design/rr_arb_tree_D71DB_88D54.v`, `design/rr_arb_tree_FF0CA_81131.v`.

## Interface of `fpnew_classifier`

| port | dir | width | note |
|---|---|---|---|
| `operands_i` | in | 32 |  |
| `is_boxed_i` | in | 1 |  |
| `info_o` | out | 8 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v fpnew_classifier.v design/ct_vfdsu_ctrl.v design/ct_vfdsu_double.v design/ct_vfdsu_ff1.v design/ct_vfdsu_pack.v design/ct_vfdsu_prepare.v design/ct_vfdsu_round.v design/ct_vfdsu_scalar_dp.v design/ct_vfdsu_srt.v design/ct_vfdsu_srt_radix16_bound_table.v design/ct_vfdsu_srt_radix16_with_sqrt.v design/ct_vfdsu_top.v design/fmalza.v design/fpnew_cast_multi_3E15B_08E4E.v design/fpnew_divsqrt_th_32_A4710_B4B7A.v design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v design/fpnew_fma_90763.v design/fpnew_fma_multi_CA122_A2E8D.v design/fpnew_noncomp_C2090.v design/fpnew_opgroup_block_28857.v design/fpnew_opgroup_fmt_slice_B0DD3.v design/fpnew_opgroup_multifmt_slice_B17D8.v design/fpnew_rounding.v design/fpnew_top.v design/gated_clk_cell.v design/lzc.v design/pa_fdsu_ctrl.v design/pa_fdsu_ff1.v design/pa_fdsu_pack_single.v design/pa_fdsu_prepare.v design/pa_fdsu_round_single.v design/pa_fdsu_special.v design/pa_fdsu_srt_single.v design/pa_fdsu_top.v design/pa_fpu_dp.v design/pa_fpu_frbus.v design/pa_fpu_src_type.v design/rr_arb_tree_D71DB_88D54.v design/rr_arb_tree_FF0CA_81131.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
