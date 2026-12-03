# Implement `fpnew_classifier` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_classifier`, removed. `fpnew_classifier.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_classifier` is used.

It is instantiated in `design/fpnew_cast_multi_3E15B_08E4E.v` (module `fpnew_cast_multi_3E15B_08E4E`), `design/fpnew_fma_90763.v` (module `fpnew_fma_90763`), `design/fpnew_fma_multi_CA122_A2E8D.v` (module `fpnew_fma_multi_CA122_A2E8D`).

Graded at parameter values: `FpFormat = 3'b000`, `NumOperands = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `fpnew_classifier` specification

### Purpose

`fpnew_classifier` is a purely combinational IEEE-754 operand classifier. For each of `NumOperands` floating-point values in format `FpFormat`, it looks at the exponent field, the mantissa field and a "properly NaN-boxed" flag, and produces an 8-bit vector of class flags. The FMA and cast units use these flags for special-case handling and to form the implicit (hidden) mantissa bit.

There is no clock, reset, state, handshake or latency. `info_o` is a function of the current `operands_i` and `is_boxed_i` only. It is declared `reg` in the header only because it is assigned from combinational procedural logic. Do not infer any flip-flops or latches.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FpFormat` (3 bits) | Floating-point format selector | `3'b000` (FP32) |
| `NumOperands` (32 bits) | Number of operands classified independently in parallel | `1` |

`WIDTH` is a localparam already in the header: 1 + exponent bits + mantissa bits. It is 32 for the graded format.

The format table is the header constant `fpnew_pkg_FP_ENCODINGS`. It holds five 64-bit entries, with format 0 in the most significant 64 bits and format 4 in the least significant. In each entry, the upper 32 bits give the exponent width (EXP_BITS) and the lower 32 bits give the mantissa width (MAN_BITS). The module should derive both from `FpFormat` in the same way `WIDTH` is derived, since other instances in the design may use other formats and operand counts.

| `FpFormat` | EXP_BITS | MAN_BITS | WIDTH |
|---|---|---|---|
| 0 | 8 | 23 | 32 |
| 1 | 11 | 52 | 64 |
| 2 | 5 | 10 | 16 |
| 3 | 5 | 2 | 8 |
| 4 | 8 | 7 | 16 |

### Ports

**Inputs**
- `operands_i`: `NumOperands` packed values of `WIDTH` bits each. Operand `k` occupies the `WIDTH` bits starting at bit `k*WIDTH`. Within an operand, from MSB to LSB, the fields are: sign (1 bit), exponent (EXP_BITS), mantissa (MAN_BITS). For FP32 these are sign = bit 31, exponent = bits 30:23, mantissa = bits 22:0.
- `is_boxed_i`: one bit per operand. Bit `k` = 1 means operand `k` is correctly NaN-boxed (valid in this format). The module takes this as given and does not compute it.

**Output**
- `info_o`: 8 bits per operand. Operand `k` occupies bits `8k+7 : 8k`.

| Bit within the byte | Flag |
|---|---|
| 7 | is_normal |
| 6 | is_subnormal |
| 5 | is_zero |
| 4 | is_inf |
| 3 | is_nan |
| 2 | is_signalling |
| 1 | is_quiet |
| 0 | is_boxed |

### Behaviour

Each operand is classified independently, using only its own value and its own boxed bit. Let B be the boxed bit, E the exponent field and M the mantissa field. "E all ones" means all EXP_BITS bits are set.

| Flag | Condition |
|---|---|
| is_normal | B, and E ≠ 0, and E not all ones |
| is_zero | B, and E = 0, and M = 0 |
| is_subnormal | B, and E = 0, and M ≠ 0 |
| is_inf | B, and E all ones, and M = 0 |
| is_nan | (not B), or (E all ones and M ≠ 0) |
| is_signalling | B, and is_nan, and the MSB of M (bit MAN_BITS−1 of the operand, bit 22 for FP32) is 0 |
| is_quiet | is_nan, and not is_signalling |
| is_boxed | equal to B |

The sign bit has no effect on any output.

Resulting output bytes:

| Case | `info_o` byte |
|---|---|
| Not boxed (any value) | `8'b0000_1010` (0x0A) |
| Boxed normal | `8'b1000_0001` (0x81) |
| Boxed subnormal | `8'b0100_0001` (0x41) |
| Boxed zero (±0) | `8'b0010_0001` (0x21) |
| Boxed infinity (±) | `8'b0001_0001` (0x11) |
| Boxed signalling NaN | `8'b0000_1101` (0x0D) |
| Boxed quiet NaN | `8'b0000_1011` (0x0B) |

### Timing

Zero latency. Outputs follow the inputs combinationally in the same cycle. The testbench's reset has no effect, because the module has no reset port and no state.

### Corner cases

- An unboxed operand is always reported as a quiet NaN, whatever its bits are. This includes patterns that look like zero, infinity, a normal number or a signalling NaN. All other class flags and is_boxed are 0.
- A signalling NaN requires M ≠ 0 with the mantissa MSB clear. E all ones with M = 0 is infinity, not a NaN.
- E all ones with only the mantissa MSB set (for example 0x7FC00000) is a quiet NaN.
- For every input, exactly one of normal, subnormal, zero, inf and nan is set. When nan is set, exactly one of signalling and quiet is set. When nan is clear, both are 0.

### Submodules

None.

### Where it is used

- **`design/fpnew_fma_90763.v` (`fpnew_fma_90763`)**: one instance, with the module's `FpFormat` and `NumOperands` = 3. `operands_i` is the three operands from the last input pipeline stage, and `is_boxed_i` is the matching three boxed bits from that stage. `info_o` drives `info_q`. Byte 0, 1 and 2 become the info for operands a, b and c. The FMA may then override some of these according to the operation.
- **`design/fpnew_fma_multi_CA122_A2E8D.v` (`fpnew_fma_multi_CA122_A2E8D`)**: one instance per active format, with that format as `FpFormat` and `NumOperands` = 3. `operands_i` is the low format-width bits of each of the three wider pipeline operands, concatenated with operand 0 lowest. `is_boxed_i` is the three boxed bits for that format from the last input pipeline stage. `info_o` drives that format's 24-bit slice of `info_q`. The is_normal bit is used as the implicit mantissa bit.
- **`design/fpnew_cast_multi_3E15B_08E4E.v` (`fpnew_cast_multi_3E15B_08E4E`)**: one instance per active format, with `NumOperands` = 1. `operands_i` is the low format-width bits of the registered input operand `operands_q`. `is_boxed_i` is `is_boxed_q[fmt]`. `info_o` drives that format's byte `info[fmt*8+:8]`. The is_normal bit (bit 7) is used as the implicit mantissa bit.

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
