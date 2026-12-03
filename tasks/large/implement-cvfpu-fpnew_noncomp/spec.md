# Implement `fpnew_noncomp_C2090` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_noncomp_C2090`, removed. `fpnew_noncomp_C2090.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_noncomp_C2090` is used and which submodules you can instantiate (`fpnew_classifier`).

It is instantiated in `design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`).

Graded at parameter values: `FpFormat = 3'b000`, `NumPipeRegs = 0`, `PipeConfig = 2'b00` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_noncomp_C2090` is the non-computational floating-point unit of the FPU. It operates on two operands, `a` and `b`, and performs sign injection, minimum/maximum, comparison and classification. It has a valid/ready handshake and carries side-band signals (tag, mask, aux) along with the operation. The design has optional pipeline registers, but in the graded configuration there are none.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FpFormat` | FP format index. Value 0 is binary32: 8 exponent bits, 23 mantissa bits, `WIDTH` = 32 | `3'b000` |
| `NumPipeRegs` | Number of pipeline stages | 0 |
| `PipeConfig` | Stage placement: 0 before, 1 after, 2 inside (same as before here), 3 distributed | `2'b00` |

In general, the input-side stage count is `NumPipeRegs` for configs 0 and 2, `(NumPipeRegs+1)/2` for config 3, and 0 for config 1. The output-side count is `NumPipeRegs` for config 1, `NumPipeRegs/2` for config 3, and 0 otherwise. **With the graded values both are 0, so the module is purely combinational.**

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Clock and active-low asynchronous reset (only relevant if pipelined) |
| Operands | `operands_i` | Operand `a` is bits `[31:0]`; operand `b` is bits `[63:32]` |
| | `is_boxed_i` | NaN-boxing validity: bit 0 for `a`, bit 1 for `b` |
| Control | `rnd_mode_i` | Selects the sub-operation |
| | `op_i`, `op_mod_i` | Operation code and modifier |
| Side-band in | `tag_i`, `mask_i`, `aux_i` | Passed through |
| Input handshake | `in_valid_i`, `in_ready_o`, `flush_i` | Valid, ready, and pipeline flush |
| Results | `result_o`, `status_o`, `extension_bit_o` | Result; flags `{NV, DZ, OF, UF, NX}` with NV in bit 4; upper-bit extension value |
| | `class_mask_o`, `is_class_o` | Classification mask; indicates a classify operation |
| Side-band out | `tag_o`, `mask_o`, `aux_o` | Delayed copies of the inputs |
| Output handshake | `out_valid_o`, `out_ready_i` | Valid and ready |
| Misc | `busy_o`, `reg_ena_i`, `early_out_valid_o` | Data in flight; external register-enable override; early valid |

## Submodules

Reuse `fpnew_classifier` from the design, with parameters `FpFormat` = `FpFormat` and `NumOperands` = 2. Its inputs are `operands_i` (both operands, 64 bits) and `is_boxed_i` (2 bits). Its output `info_o` is 16 bits: bits `[7:0]` describe `a` and bits `[15:8]` describe `b`.

Each 8-bit info field is laid out as follows:

| Bit | Flag | Definition (E = bits [30:23], M = bits [22:0]) |
|---|---|---|
| 7 | normal | boxed, E ≠ 0 and E ≠ 255 |
| 6 | subnormal | boxed, E = 0, M ≠ 0 |
| 5 | zero | boxed, E = 0, M = 0 |
| 4 | infinity | boxed, E = 255, M = 0 |
| 3 | NaN | not boxed, or (E = 255 and M ≠ 0) |
| 2 | signalling | boxed, NaN, and M[22] = 0 |
| 1 | quiet | NaN and not signalling |
| 0 | boxed | copy of the `is_boxed_i` bit |

An unboxed operand is therefore a quiet NaN.

## Behaviour

### Fixed constants

- **CNAN** (canonical NaN) = `0x7FC00000`.
- **DC** (the value used for all "don't care" results) = `0x80800001`: bit 31, bit 23 and bit 0 set. These values are concrete and must be matched exactly.

### Shared terms

- `snan`: either operand is signalling.
- `anynan`: either operand is NaN.
- `eq`: the raw 32-bit `a` equals the raw 32-bit `b`, **or** both operands have the zero flag. The raw equality ignores boxing.
- `lt`: (unsigned 32-bit `a < b`) XOR (`a[31]` OR `b[31]`). Use exactly this formula, including when `a == b` (then `lt` = `a[31]`).

### Operation select (`op_i`)

| `op_i` | Operation | `result_o` | `status_o` | `extension_bit_o` |
|---|---|---|---|---|
| 6 | SGNJ | sign-injection result | 0 | sign-injection extension |
| 7 | MINMAX | min/max result | min/max status | 1 |
| 8 | CMP | compare result | compare status | 0 |
| 9 | CLASSIFY | DC | 0 | 0 |
| all other values (0–5, 10–15) | unused | DC | `5'b11111` | 1 |

`is_class_o` is 1 exactly when `op_i` = 9.

### Sign injection

Define `sa` = `a[31]` AND boxed(a), and `sb` = `b[31]` AND boxed(b). The base value is `a` if `a` is boxed, otherwise CNAN.

| `rnd_mode_i` | Result |
|---|---|
| 0 | base with bit 31 replaced by `sb` |
| 1 | base with bit 31 replaced by NOT `sb` |
| 2 | base with bit 31 replaced by `sa` XOR `sb` |
| 3 | raw `a`, unchanged, even if unboxed |
| 4–7 | DC |

The extension bit is bit 31 of this result if `op_mod_i` = 1, and 1 if `op_mod_i` = 0.

### Min/max

The status has NV = `snan` and all other bits 0, for every `rnd_mode_i`.

The result is chosen with this priority:

1. Both operands NaN: CNAN.
2. Only `a` NaN: raw `b`.
3. Only `b` NaN: raw `a`.
4. `rnd_mode_i` = 0 (min): `a` if `lt`, else `b`.
5. `rnd_mode_i` = 1 (max): `b` if `lt`, else `a`.
6. `rnd_mode_i` = 2–7: DC.

`op_mod_i` has no effect.

### Compare

A boolean result occupies bit 0, with bits `[31:1]` zero. Flags other than NV are always 0.

If `snan` is true, which takes priority over everything else: NV = 1, and the result is 1 only if `rnd_mode_i` = 2 and `op_mod_i` = 1. Otherwise it is 0. This applies to all rounding modes, including 3–7.

If `snan` is false:

| `rnd_mode_i` | `anynan` true | `anynan` false |
|---|---|---|
| 0 (LE) | result 0 (not inverted), NV = 1 | (`lt` OR `eq`) XOR `op_mod_i`, NV = 0 |
| 1 (LT) | result 0 (not inverted), NV = 1 | (`lt` AND NOT `eq`) XOR `op_mod_i`, NV = 0 |
| 2 (EQ) | result = `op_mod_i`, NV = 0 | `eq` XOR `op_mod_i`, NV = 0 |
| 3–7 | DC (all 32 bits), NV = 0 | DC, NV = 0 |

### Classification mask

`class_mask_o` is **always** computed from operand `a`, whatever `op_i` and `rnd_mode_i` are. The sign used is raw `a[31]`. Conditions are checked in the order listed.

| Class of `a` | Negative (`a[31]` = 1) | Positive |
|---|---|---|
| normal | `10'h002` | `10'h040` |
| subnormal | `10'h004` | `10'h020` |
| zero | `10'h008` | `10'h010` |
| infinity | `10'h001` | `10'h080` |

For NaN, the mask is `10'h100` if signalling and `10'h200` otherwise (this includes unboxed `a`), independent of sign. The fallback default is also `10'h200`.

## Timing and handshake (graded configuration)

All paths have zero latency, there is no state, and every output follows its inputs in the same cycle:

| Output | Value |
|---|---|
| `in_ready_o` | `out_ready_i` |
| `out_valid_o` | `in_valid_i` |
| `busy_o` | `in_valid_i` |
| `tag_o`, `mask_o`, `aux_o` | `tag_i`, `mask_i`, `aux_i` |
| `early_out_valid_o` | constant 0 |

Result, status, extension, class mask and `is_class_o` are **not** gated by `in_valid_i`, reset or flush. `clk_i`, `rst_ni`, `flush_i` and `reg_ena_i` have no effect.

### Pipelined configurations (not graded, for completeness)

- Input stages sit before the logic above, and output stages after it.
- A stage is ready if the following stage is ready or the following stage's valid is 0. The final readiness is `out_ready_i`.
- Each stage valid resets to 0, is synchronously cleared by `flush_i` (highest priority after reset), and otherwise loads the previous valid when the stage is ready.
- Stage data loads when (ready AND previous valid) OR that stage's `reg_ena_i` bit. Input stages are indexed first, then output stages.
- Data registers reset to 0, except the output-side class mask, which resets to `10'h200`.
- `busy_o` is the OR of all valids, including the unregistered input valid.
- `early_out_valid_o` is (last valid AND NOT downstream ready) OR (the preceding stage's valid). This is taken from the output pipeline if it exists, otherwise from the input pipeline.

## Corner cases

- +0 and −0 compare equal. LE is true and LT is false for either ordering.
- For min/max with (+0, −0) in either order, the `lt` formula makes min return −0 and max return +0.
- Unboxed operands count as quiet NaNs. They never raise NV by themselves in MINMAX or EQ, but do raise NV in LE and LT.
- Infinities need no special handling beyond the `lt` and `eq` formulas.

## Where it is used

It is instantiated as `i_noncomp`, once per active lane, in `design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`). The parameters are forwarded from the slice.

**Inputs:**
- `operands_i` is the lane's `local_operands`.
- `is_boxed_i` is the low `NUM_OPERANDS` bits of the slice's `is_boxed_i`.
- `rnd_mode_i`, `op_i`, `op_mod_i`, `tag_i`, `flush_i`, `reg_ena_i`, `clk_i` and `rst_ni` come directly from the slice.
- `mask_i` is `simd_mask_i[lane]`.
- `aux_i` is `vectorial_op`.
- `in_valid_i` is the lane's `in_valid`.
- `out_ready_i` is the slice's `out_ready_i` AND (lane is 0 OR the result is vectorial).

**Outputs:**
- `in_ready_o`, `out_valid_o`, `result_o` and `status_o` feed the lane's ready, valid, result and status logic.
- `extension_bit_o`, `class_mask_o`, `is_class_o`, `tag_o`, `mask_o`, `busy_o` and `early_out_valid_o` go into per-lane vectors.
- `aux_o` becomes `lane_vectorial`; lane 0's value indicates that the result is vectorial.
- The slice also encodes `class_mask_o` into the vectorial classify result.

---

## Files

Edit: `fpnew_noncomp_C2090.v`. Only these files are graded.
Read-only (restored before grading): `design/ct_vfdsu_ctrl.v`, `design/ct_vfdsu_double.v`, `design/ct_vfdsu_ff1.v`, `design/ct_vfdsu_pack.v`, `design/ct_vfdsu_prepare.v`, `design/ct_vfdsu_round.v`, `design/ct_vfdsu_scalar_dp.v`, `design/ct_vfdsu_srt.v`, `design/ct_vfdsu_srt_radix16_bound_table.v`, `design/ct_vfdsu_srt_radix16_with_sqrt.v`, `design/ct_vfdsu_top.v`, `design/fmalza.v`, `design/fpnew_cast_multi_3E15B_08E4E.v`, `design/fpnew_classifier.v`, `design/fpnew_divsqrt_th_32_A4710_B4B7A.v`, `design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v`, `design/fpnew_fma_90763.v`, `design/fpnew_fma_multi_CA122_A2E8D.v`, `design/fpnew_opgroup_block_28857.v`, `design/fpnew_opgroup_fmt_slice_B0DD3.v`, `design/fpnew_opgroup_multifmt_slice_B17D8.v`, `design/fpnew_rounding.v`, `design/fpnew_top.v`, `design/gated_clk_cell.v`, `design/lzc.v`, `design/pa_fdsu_ctrl.v`, `design/pa_fdsu_ff1.v`, `design/pa_fdsu_pack_single.v`, `design/pa_fdsu_prepare.v`, `design/pa_fdsu_round_single.v`, `design/pa_fdsu_special.v`, `design/pa_fdsu_srt_single.v`, `design/pa_fdsu_top.v`, `design/pa_fpu_dp.v`, `design/pa_fpu_frbus.v`, `design/pa_fpu_src_type.v`, `design/rr_arb_tree_D71DB_88D54.v`, `design/rr_arb_tree_FF0CA_81131.v`.

## Interface of `fpnew_noncomp_C2090`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `operands_i` | in | 64 |  |
| `is_boxed_i` | in | 2 |  |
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
| `class_mask_o` | out | 10 | |
| `is_class_o` | out | 1 | |
| `tag_o` | out | 1 | |
| `mask_o` | out | 1 | |
| `aux_o` | out | 1 | |
| `out_valid_o` | out | 1 | |
| `busy_o` | out | 1 | |
| `early_out_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v fpnew_noncomp_C2090.v design/ct_vfdsu_ctrl.v design/ct_vfdsu_double.v design/ct_vfdsu_ff1.v design/ct_vfdsu_pack.v design/ct_vfdsu_prepare.v design/ct_vfdsu_round.v design/ct_vfdsu_scalar_dp.v design/ct_vfdsu_srt.v design/ct_vfdsu_srt_radix16_bound_table.v design/ct_vfdsu_srt_radix16_with_sqrt.v design/ct_vfdsu_top.v design/fmalza.v design/fpnew_cast_multi_3E15B_08E4E.v design/fpnew_classifier.v design/fpnew_divsqrt_th_32_A4710_B4B7A.v design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v design/fpnew_fma_90763.v design/fpnew_fma_multi_CA122_A2E8D.v design/fpnew_opgroup_block_28857.v design/fpnew_opgroup_fmt_slice_B0DD3.v design/fpnew_opgroup_multifmt_slice_B17D8.v design/fpnew_rounding.v design/fpnew_top.v design/gated_clk_cell.v design/lzc.v design/pa_fdsu_ctrl.v design/pa_fdsu_ff1.v design/pa_fdsu_pack_single.v design/pa_fdsu_prepare.v design/pa_fdsu_round_single.v design/pa_fdsu_special.v design/pa_fdsu_srt_single.v design/pa_fdsu_top.v design/pa_fpu_dp.v design/pa_fpu_frbus.v design/pa_fpu_src_type.v design/rr_arb_tree_D71DB_88D54.v design/rr_arb_tree_FF0CA_81131.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
