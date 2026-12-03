# Implement `fpnew_noncomp_C2090` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_noncomp_C2090`, removed. `fpnew_noncomp_C2090.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_noncomp_C2090` is used. You may instantiate modules from `design/`.

It is instantiated in `design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`).

Graded at parameter values: `FpFormat = 3'b000`, `NumPipeRegs = 0`, `PipeConfig = 2'b00` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_noncomp_C2090` is the non-computational floating-point unit of one FPU lane. It performs sign injection, minimum/maximum, comparisons and classification on two operands. It also passes sideband information through with a valid/ready handshake. No operation rounds.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FpFormat` | Floating-point format, which sets `WIDTH` | 3'b000: IEEE binary32 (`WIDTH` = 32; sign bit 31, exponent bits 30:23, mantissa bits 22:0) |
| `NumPipeRegs` | Number of pipeline register levels (latency) | 0 |
| `PipeConfig` | Placement of those levels | 2'b00 (irrelevant when there are none) |

`ExtRegEnaWidth` is 1 when `NumPipeRegs` is 0. Only the graded configuration needs to be supported.

## Ports

- **Clock and reset:** `clk_i`; `rst_ni` (active low).
- **Operation inputs:**
  - `operands_i`: operand A is bits 31:0, operand B is bits 63:32.
  - `is_boxed_i`: bit 0 for A, bit 1 for B. A 1 means the operand is correctly NaN-boxed.
  - `op_i` selects the operation group. `rnd_mode_i` selects the variant. `op_mod_i` is a modifier.
- **Sideband:** `tag_i`, `mask_i`, `aux_i`, returned on `tag_o`, `mask_o`, `aux_o`.
- **Handshake and control:** `in_valid_i`, `in_ready_o`, `out_valid_o`, `out_ready_i`, `flush_i`, `reg_ena_i`, `busy_o`, `early_out_valid_o`.
- **Results:** `result_o`, `status_o` (bit 4 NV, 3 DZ, 2 OF, 1 UF, 0 NX), `extension_bit_o`, `class_mask_o`, `is_class_o`.

## Behaviour and timing contract

With `NumPipeRegs` = 0, latency is **zero cycles**. Every output is a combinational function of the current inputs or a constant. Nothing depends on history.

| Output | Value |
|---|---|
| `out_valid_o` | `in_valid_i` |
| `in_ready_o` | `out_ready_i` |
| `busy_o` | `in_valid_i` |
| `early_out_valid_o` | constant 0 |
| `tag_o`, `mask_o`, `aux_o` | `tag_i`, `mask_i`, `aux_i` |
| `result_o`, `status_o`, `extension_bit_o` | decoded from the operation, as below |
| `class_mask_o` | classification of operand A, for **every** `op_i` value |
| `is_class_o` | 1 exactly when `op_i` = 9 |

`clk_i`, `rst_ni`, `flush_i` and `reg_ena_i` have no effect on any output. Reset forces no output values. Data outputs are not gated by `in_valid_i`, `out_ready_i`, flush or reset. There are no stalls or internal storage of transactions.

## Port encodings and function

### Operand classes

For an operand that is boxed (its `is_boxed_i` bit is 1):

| Class | Exponent | Mantissa |
|---|---|---|
| Zero | all 0 | 0 |
| Subnormal | all 0 | nonzero |
| Normal | neither all 0 nor all 1 | any |
| Infinity | all 1 | 0 |
| Signalling NaN | all 1 | nonzero, bit 22 = 0 |
| Quiet NaN | all 1 | bit 22 = 1 |

An operand that is **not** boxed is a quiet (never signalling) NaN, whatever its bits are.

Two constants are used below:
- **CNAN** = 0x7FC00000 (canonical NaN).
- **FILL** = 0x80800001 (the value for unused encodings; it must be matched exactly).

### Ordering relations (on raw 32-bit values)

- **EQ** is true if A and B are bit-identical, or both are boxed zeros (either sign).
- **LTraw** = (A < B as unsigned 32-bit) XOR (A[31] OR B[31]).

LTraw can be 1 for identical negative values, so the uses below matter. It orders -0 below +0.

### `op_i` = 6: sign injection

`status_o` = 0.

| `rnd_mode_i` | `result_o` |
|---|---|
| 000 (SGNJ) | {sB, magA} |
| 001 (SGNJN) | {NOT sB, magA} |
| 010 (SGNJX) | {sA XOR sB, magA} |
| 011 (pass-through) | A unchanged, with no boxing check |
| 100–111 | FILL |

- sA and sB are bit 31 of the operand if that operand is boxed, else 0.
- magA is A[30:0] if A is boxed, else CNAN[30:0].

`extension_bit_o` = `result_o[31]` if `op_mod_i` = 1, else 1. With FILL it is therefore 1 either way.

### `op_i` = 7: minimum/maximum

`extension_bit_o` = 1. `status_o` is NV only, set if either operand is a signalling NaN. `op_mod_i` is ignored.

`result_o`, in priority order:
1. Both operands NaN: CNAN.
2. Only A NaN: B. Only B NaN: A. Both of these apply for any `rnd_mode_i`.
3. `rnd_mode_i` = 000 (MIN): A if LTraw, else B.
4. `rnd_mode_i` = 001 (MAX): B if LTraw, else A.
5. Any other `rnd_mode_i`: FILL.

### `op_i` = 8: comparison

`extension_bit_o` = 0. A boolean result is 0 or 1, zero-extended to 32 bits. Only NV can be set in `status_o`.

**If either operand is a signalling NaN** (this has priority, for all `rnd_mode_i`): NV = 1. `result_o` is 1 only if `rnd_mode_i` = 010 and `op_mod_i` = 1, else 0.

Otherwise:

| `rnd_mode_i` | Any NaN operand | No NaN operand |
|---|---|---|
| 000 (LE) | result 0, NV = 1 (`op_mod_i` does not invert) | (LTraw OR EQ) XOR `op_mod_i`, NV = 0 |
| 001 (LT) | result 0, NV = 1 (no inversion) | (LTraw AND NOT EQ) XOR `op_mod_i`, NV = 0 |
| 010 (EQ) | result = `op_mod_i`, NV = 0 | EQ XOR `op_mod_i`, NV = 0 |
| 011–111 | FILL, NV = 0 | FILL, NV = 0 |

### `op_i` = 9: classify

`result_o` = FILL, `status_o` = 0, `extension_bit_o` = 0. The answer is on `class_mask_o`.

### All other `op_i` values (0–5, 10–15)

`result_o` = FILL, `status_o` = 5'b11111, `extension_bit_o` = 1.

### `class_mask_o` (one-hot, from A)

| Class of A | Negative (A[31] = 1) | Positive |
|---|---|---|
| Infinity | 0x001 | 0x080 |
| Normal | 0x002 | 0x040 |
| Subnormal | 0x004 | 0x020 |
| Zero | 0x008 | 0x010 |

A signalling NaN gives 0x100. A quiet NaN, including any unboxed A, gives 0x200. The sign is ignored for NaNs.

## Corner cases

- MIN(+0, -0) in either order gives -0, and MAX gives +0.
- For +0 and -0, EQ and LE are true and LT is false (before `op_mod_i` inversion).
- When MIN/MAX returns the non-NaN operand, its bits are passed unchanged.
- `in_valid_i` may be high on consecutive cycles. Each cycle is independent.

## Where it is used

`design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`) instantiates one unit per active lane:
- `operands_i` is the lane's slice of the operands, and `is_boxed_i` is the slice's boxing flags.
- `rnd_mode_i`, `op_i`, `op_mod_i`, `tag_i`, `flush_i` and `reg_ena_i` come from the slice's corresponding signals.
- `mask_i` is that lane's SIMD mask bit, and `aux_i` is the vectorial-operation flag.
- `in_valid_i` is the lane's qualified input valid.
- `out_ready_i` is the slice's output ready, passed to lane 0 always and to other lanes only for vector results.

The slice uses `extension_bit_o` for result extension, and `class_mask_o` and `is_class_o` to build classification results.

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
