# Implement `fpnew_opgroup_fmt_slice_B0DD3` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_opgroup_fmt_slice_B0DD3`, removed. `fpnew_opgroup_fmt_slice_B0DD3.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_opgroup_fmt_slice_B0DD3` is used and which submodules you can instantiate (`fpnew_fma_90763`, `fpnew_noncomp_C2090`).

It is instantiated in `design/fpnew_opgroup_block_28857.v` (module `fpnew_opgroup_block_28857`).

Graded at parameter values: `OpGroup = 2'b10`, `FpFormat = 3'b100`, `Width = 64`, `EnableVectors = 1'b1`, `NumPipeRegs = 0`, `PipeConfig = 2'b00`, `ExtRegEna = 1'b0`, `TrueSIMDClass = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`fpnew_opgroup_fmt_slice_B0DD3` is a SIMD "format slice" of the FPU. It handles one operation group for one floating-point format across a `Width`-bit datapath. It splits the operands into lanes, instantiates one operation unit per lane, and combines the lane outputs into one result, status and handshake.

At the graded values this is the non-computational group (`OpGroup = 2'd2`) for FP16ALT (`FpFormat = 3'd4`: 8 exponent bits, 7 mantissa bits, 16 bits total), with 4 lanes. The slice itself has **no registers or state machines**. All its own logic is combinational. Any clocked behaviour would come from the lane submodules.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `OpGroup` | 2'b10 | Operation group: 0 = ADDMUL (FMA lanes), 1 = DIVSQRT (no unit), 2 = NONCOMP (noncomp lanes), 3 = other |
| `FpFormat` | 3'b100 | FP format (4 = FP16ALT) |
| `Width` | 64 | Datapath width |
| `EnableVectors` | 1 | Enables vector lanes |
| `NumPipeRegs` | 0 | Pipeline stages, passed to lanes |
| `PipeConfig` | 2'b00 | Pipeline register placement, passed to lanes |
| `ExtRegEna` | 0 | If 1, lane results and status are not blanked when the lane output is invalid |
| `TrueSIMDClass` | 0 | If nonzero and lane width ≥ 10, vector classify uses full 10-bit blocks per lane (not used here) |

Derived values: `NUM_OPERANDS` = 2, lane format width = 16, `NUM_LANES` = 4, lane SIMD width = 16, `ExtRegEnaWidth` = 1.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Clock and active-low reset, passed to lanes |
| Operation input | `operands_i` | Two 64-bit operands; operand `i` occupies bits `[i*64 +: 64]` |
| | `is_boxed_i` | One NaN-boxing flag per operand |
| | `rnd_mode_i`, `op_i`, `op_mod_i` | Rounding mode / sub-operation select, opcode, opcode modifier |
| | `vectorial_op_i` | Operation is a vector (SIMD) operation |
| | `tag_i` | 1-bit tag carried with the operation |
| | `simd_mask_i` | Per-lane mask bit, used for status accumulation |
| Input handshake | `in_valid_i`, `in_ready_o` | Valid/ready |
| Control | `flush_i`, `reg_ena_i` | Pipeline flush; external register enable |
| Result | `result_o`, `status_o`, `extension_bit_o`, `tag_o` | Result, flags `{NV, DZ, OF, UF, NX}` (bit 4 down to bit 0), extension bit, tag |
| Output handshake | `out_valid_o`, `out_ready_i` | Valid/ready |
| Status | `busy_o`, `early_out_valid_o` | Work in flight; early output-valid indication |

## Submodules

Instantiate one `fpnew_noncomp_C2090` for each lane `L` = 0..3, with parameters `FpFormat`, `NumPipeRegs` and `PipeConfig` passed through. Reuse it from the read-only design; do not reimplement it.

| Submodule port | Connection |
|---|---|
| `clk_i`, `rst_ni`, `flush_i`, `reg_ena_i` | Slice ports of the same name (all lanes) |
| `operands_i` (32 bits) | `{operand1[L*16 +: 16], operand0[L*16 +: 16]}`, i.e. operand 0 in the low half. Operand 1 lane bits are `operands_i[64 + L*16 +: 16]`. |
| `is_boxed_i` | `is_boxed_i[1:0]`, the same for every lane |
| `rnd_mode_i`, `op_i`, `op_mod_i`, `tag_i` | Broadcast to all lanes |
| `mask_i` | `simd_mask_i[L]` |
| `aux_i` | `vec = vectorial_op_i & EnableVectors` |
| `in_valid_i` | Lane 0: `in_valid_i`. Lanes 1–3: `in_valid_i & vec` |
| `out_ready_i` | Lane 0: `out_ready_i`. Lanes 1–3: `out_ready_i & R_vec` |
| Outputs | `in_ready_o`, `result_o` (16 bits, `res[L]`), `status_o` (5 bits, `st[L]`), `extension_bit_o` (`ext[L]`), `class_mask_o` (10 bits, `cls[L]`), `is_class_o` (`isc[L]`), `tag_o`, `mask_o` (`msk[L]`), `aux_o` (`aux[L]`), `out_valid_o` (`ov[L]`), `busy_o`, `early_out_valid_o` |

Here `R_vec = aux[0]` (lane 0's returned vector flag), and `R_cls = isc[0]`.

Variants at other parameter values:
- For `OpGroup = 0`, the lanes are `fpnew_fma_90763` with the same connections but no class outputs. `isc` is then 0 and `cls` is the constant `10'b0000000001`.
- For `OpGroup = 1`, no unit is instantiated.
- With `EnableVectors = 0`, only lane 0 exists (and `NUM_LANES` is 1).

## Behaviour

### Per-lane gating

- Lane valid: `lv[0] = ov[0]`. For `L` ≥ 1, `lv[L] = ov[L] & R_vec`.
- Lane result: if `lv[L] | ExtRegEna`, it is `res[L]`. Otherwise it is 16 copies of `ext[0]`, lane 0's extension bit (not the lane's own). This applies to lane 0 too.
- Lane status: if `lv[L] | ExtRegEna`, it is `st[L]`. Otherwise it is 0.

### Simple outputs

| Output | Function |
|---|---|
| `in_ready_o` | Lane 0 `in_ready_o` only |
| `out_valid_o` | `lv[0]`, i.e. `ov[0]` |
| `extension_bit_o` | `ext[0]` |
| `tag_o` | Lane 0 `tag_o` |
| `busy_o` | OR of all four lanes' `busy_o`, not gated |
| `early_out_valid_o` | OR of all four lanes' `early_out_valid_o`, not gated |
| `status_o` | Bitwise OR over `L` of (lane status of `L`, as gated above, ANDed with 5 copies of `msk[L]`) |

`status_o` uses the mask returned by each lane (`mask_o`), not `simd_mask_i` directly. The mask affects only `status_o`, never the result.

### `result_o`

- **`R_cls = 0` (regular result):** the concatenation of the four lane results, with lane `L` at bits `[L*16 +: 16]`. No further extension is needed because the lanes fill all 64 bits.
- **`R_cls = 1` and `R_vec = 0` (scalar classify):** `cls[0]` zero-extended to 64 bits.
- **`R_cls = 1` and `R_vec = 1` (vector classify):** bits `[63:32]` are 0. Byte `L`, at bits `[L*8 +: 8]` for `L` = 0..3, is encoded from `cls[L]` as below.

The classify paths use the raw `cls[L]`. They are not gated by lane valid, mask or `ext`.

The 10-bit class values are one-hot:

| Value | Class |
|---|---|
| 0x001 | −inf |
| 0x002 | −normal |
| 0x004 | −subnormal |
| 0x008 | −zero |
| 0x010 | +zero |
| 0x020 | +subnormal |
| 0x040 | +normal |
| 0x080 | +inf |
| 0x100 | signalling NaN |
| 0x200 | quiet NaN |

All comparisons below are exact equality on the whole 10-bit value.

| Byte bit | Set when `cls[L]` equals |
|---|---|
| 7 | 0x001, 0x002, 0x004 or 0x008 (negative) |
| 6 | the inverse of bit 7 (so it is also set for NaNs and any other value) |
| 5 | 0x200 |
| 4 | 0x100 |
| 3 | 0x010 or 0x008 (zero) |
| 2 | 0x020 or 0x004 (subnormal) |
| 1 | 0x040 or 0x002 (normal) |
| 0 | 0x080 or 0x001 (infinity) |

A value that is not in the list (zero or multi-hot) gives byte 0x40.

For reference, when `TrueSIMDClass` is nonzero and the lane width is at least 10, each lane block of SIMD width instead holds `cls[L]` zero-extended. In the byte mode, any bits above the lane bytes are zero.

## Timing

The slice adds no latency and no state. Latency, handshake, flush, reset and `reg_ena_i` behaviour all come from the lane submodules. With `NumPipeRegs = 0` there are no pipeline stages, so outputs respond in the same cycle through the lanes. Connect clock, reset, flush and enable anyway, and take all handshake and busy values from the submodule outputs rather than recomputing them.

## Corner cases

- A scalar operation (`vectorial_op_i = 0`) gives upper lanes no input valid. Their `lv` is 0, so in a regular result bits `[63:16]` are all equal to `ext[0]` (NaN-boxing or extension). They contribute no status.
- When `out_valid_o` is 0, a regular result has all four lanes filled with `ext[0]` (since `ExtRegEna = 0`, and provided no upper lane is valid on its own), and lane 0 contributes no status. Upper-lane gating depends on each lane's `ov[L]` and `R_vec`, not on `ov[0]`.
- `result_o`, `extension_bit_o` and `tag_o` are not otherwise qualified by valid. Classify results appear whenever `R_cls` is 1.
- Illegal or unused `op_i` and `rnd_mode_i` encodings need no handling in the slice. They are passed to the lanes unchanged.
- `in_ready_o` ignores the readiness of lanes 1–3.

## Where it is used

`design/fpnew_opgroup_block_28857.v` (module `fpnew_opgroup_block_28857`) instantiates it as `i_fmt_slice`, once per format that gets a parallel slice.

| Slice port or parameter | Driven by or connected to |
|---|---|
| `OpGroup`, `FpFormat`, `Width`, `EnableVectors`, `PipeConfig`, `TrueSIMDClass` | Block values; `NumPipeRegs` comes from the per-format entry of `FmtPipeRegs`; `ExtRegEna` is left at its default |
| `clk_i`, `rst_ni`, `operands_i`, `rnd_mode_i`, `op_i`, `op_mod_i`, `vectorial_op_i`, `tag_i`, `flush_i` | Block inputs, passed directly |
| `is_boxed_i` | The `NUM_OPERANDS` bits belonging to this format |
| `simd_mask_i` | `mask_slice`, the block's mask reduced to this format's lanes |
| `in_valid_i` | The block's per-format qualified input valid |
| `in_ready_o`, `out_valid_o`, `busy_o`, `early_out_valid_o` | Per-format bits `fmt_in_ready`, `fmt_out_valid`, `fmt_busy`, `early_valid` |
| `out_ready_i` | `fmt_out_ready[fmt]`, from the block's output side |
| `result_o`, `status_o`, `extension_bit_o`, `tag_o` | This format's fields of `fmt_outputs` |
| `reg_ena_i` | An sv2v placeholder signal for an external enable that the block does not otherwise use |

---

## Files

Edit: `fpnew_opgroup_fmt_slice_B0DD3.v`. Only these files are graded.
Read-only (restored before grading): `design/ct_vfdsu_ctrl.v`, `design/ct_vfdsu_double.v`, `design/ct_vfdsu_ff1.v`, `design/ct_vfdsu_pack.v`, `design/ct_vfdsu_prepare.v`, `design/ct_vfdsu_round.v`, `design/ct_vfdsu_scalar_dp.v`, `design/ct_vfdsu_srt.v`, `design/ct_vfdsu_srt_radix16_bound_table.v`, `design/ct_vfdsu_srt_radix16_with_sqrt.v`, `design/ct_vfdsu_top.v`, `design/fmalza.v`, `design/fpnew_cast_multi_3E15B_08E4E.v`, `design/fpnew_classifier.v`, `design/fpnew_divsqrt_th_32_A4710_B4B7A.v`, `design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v`, `design/fpnew_fma_90763.v`, `design/fpnew_fma_multi_CA122_A2E8D.v`, `design/fpnew_noncomp_C2090.v`, `design/fpnew_opgroup_block_28857.v`, `design/fpnew_opgroup_multifmt_slice_B17D8.v`, `design/fpnew_rounding.v`, `design/fpnew_top.v`, `design/gated_clk_cell.v`, `design/lzc.v`, `design/pa_fdsu_ctrl.v`, `design/pa_fdsu_ff1.v`, `design/pa_fdsu_pack_single.v`, `design/pa_fdsu_prepare.v`, `design/pa_fdsu_round_single.v`, `design/pa_fdsu_special.v`, `design/pa_fdsu_srt_single.v`, `design/pa_fdsu_top.v`, `design/pa_fpu_dp.v`, `design/pa_fpu_frbus.v`, `design/pa_fpu_src_type.v`, `design/rr_arb_tree_D71DB_88D54.v`, `design/rr_arb_tree_FF0CA_81131.v`.

## Interface of `fpnew_opgroup_fmt_slice_B0DD3`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `operands_i` | in | 128 |  |
| `is_boxed_i` | in | 2 |  |
| `rnd_mode_i` | in | 3 |  |
| `op_i` | in | 4 |  |
| `op_mod_i` | in | 1 |  |
| `vectorial_op_i` | in | 1 |  |
| `tag_i` | in | 1 |  |
| `simd_mask_i` | in | 4 |  |
| `in_valid_i` | in | 1 |  |
| `flush_i` | in | 1 |  |
| `out_ready_i` | in | 1 |  |
| `reg_ena_i` | in | 1 |  |
| `in_ready_o` | out | 1 | |
| `result_o` | out | 64 | |
| `status_o` | out | 5 | |
| `extension_bit_o` | out | 1 | |
| `tag_o` | out | 1 | |
| `out_valid_o` | out | 1 | |
| `busy_o` | out | 1 | |
| `early_out_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v fpnew_opgroup_fmt_slice_B0DD3.v design/ct_vfdsu_ctrl.v design/ct_vfdsu_double.v design/ct_vfdsu_ff1.v design/ct_vfdsu_pack.v design/ct_vfdsu_prepare.v design/ct_vfdsu_round.v design/ct_vfdsu_scalar_dp.v design/ct_vfdsu_srt.v design/ct_vfdsu_srt_radix16_bound_table.v design/ct_vfdsu_srt_radix16_with_sqrt.v design/ct_vfdsu_top.v design/fmalza.v design/fpnew_cast_multi_3E15B_08E4E.v design/fpnew_classifier.v design/fpnew_divsqrt_th_32_A4710_B4B7A.v design/fpnew_divsqrt_th_64_multi_84E3C_38E6A.v design/fpnew_fma_90763.v design/fpnew_fma_multi_CA122_A2E8D.v design/fpnew_noncomp_C2090.v design/fpnew_opgroup_block_28857.v design/fpnew_opgroup_multifmt_slice_B17D8.v design/fpnew_rounding.v design/fpnew_top.v design/gated_clk_cell.v design/lzc.v design/pa_fdsu_ctrl.v design/pa_fdsu_ff1.v design/pa_fdsu_pack_single.v design/pa_fdsu_prepare.v design/pa_fdsu_round_single.v design/pa_fdsu_special.v design/pa_fdsu_srt_single.v design/pa_fdsu_top.v design/pa_fpu_dp.v design/pa_fpu_frbus.v design/pa_fpu_src_type.v design/rr_arb_tree_D71DB_88D54.v design/rr_arb_tree_FF0CA_81131.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
