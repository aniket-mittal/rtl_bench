# Implement `fpnew_opgroup_fmt_slice_B0DD3` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_opgroup_fmt_slice_B0DD3`, removed. `fpnew_opgroup_fmt_slice_B0DD3.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_opgroup_fmt_slice_B0DD3` is used. You may instantiate modules from `design/`.

It is instantiated in `design/fpnew_opgroup_block_28857.v` (module `fpnew_opgroup_block_28857`).

Graded at parameter values: `OpGroup = 2'b10`, `FpFormat = 3'b100`, `Width = 64`, `EnableVectors = 1'b1`, `NumPipeRegs = 0`, `PipeConfig = 2'b00`, `ExtRegEna = 1'b0`, `TrueSIMDClass = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

This is the non-computational floating-point slice for one format. At the graded parameters it performs sign injection, minimum/maximum, comparison and classification on bfloat16 (FP16ALT) data, either on one scalar element or on four packed SIMD elements.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| OpGroup | 2'b10 | Non-computational group; two operands |
| FpFormat | 3'b100 | FP16ALT: 1 sign, 8 exponent, 7 mantissa bits (16 bits) |
| Width | 64 | Datapath width |
| EnableVectors | 1 | Gives four 16-bit elements and allows vector operation |
| NumPipeRegs | 0 | No registers; zero latency |
| PipeConfig | 0 | No effect with zero registers |
| ExtRegEna | 0 | External register enables unused |
| TrueSIMDClass | 0 | Vector classification uses one byte per element |

## Ports

- **Clock and control:** `clk_i`, `rst_ni` (active-low reset), `flush_i`, `reg_ena_i`.
- **Request:**
  - `operands_i`: bits [63:0] are operand A and [127:64] are operand B. Element k (0..3) occupies bits [16k+15:16k] of each.
  - `is_boxed_i`: bit 0 applies to every element of A, bit 1 to every element of B.
  - `op_i`, `op_mod_i`, `rnd_mode_i`: operation selection.
  - `vectorial_op_i`: 1 selects vector operation.
  - `simd_mask_i`: per-element status-flag enable.
  - `tag_i`: request tag.
- **Handshake:** `in_valid_i`, `in_ready_o`, `out_valid_o`, `out_ready_i`.
- **Response:** `result_o`; `status_o` as {NV, DZ, OF, UF, NX} with NV in bit 4; `extension_bit_o`; `tag_o`.
- **Indicators:** `busy_o`, `early_out_valid_o`.

## Behaviour and timing contract

All outputs are combinational, with zero latency. `clk_i`, `rst_ni`, `flush_i` and `reg_ena_i` have no observable effect, including during reset. Back-to-back requests are independent.

| Output | Value |
|---|---|
| `in_ready_o` | `out_ready_i` |
| `out_valid_o` | `in_valid_i` |
| `busy_o` | `in_valid_i` |
| `early_out_valid_o` | constant 0 |
| `tag_o` | `tag_i` |
| `extension_bit_o` | Set by element 0's operation (table below), regardless of `in_valid_i` and `simd_mask_i` |

Element 0 is **active** when `in_valid_i` = 1. Elements 1–3 are active when `in_valid_i` and `vectorial_op_i` are both 1.

**`result_o` when `op_i` ≠ 9:** each active element's 16-bit field carries its operation result. Each inactive element's field is 16 copies of `extension_bit_o`. So with `in_valid_i` = 0, all 64 bits equal `extension_bit_o`. `simd_mask_i` does not affect `result_o`.

**`result_o` when `op_i` = 9 (classify):** this does not depend on `in_valid_i` or `simd_mask_i`.
- With `vectorial_op_i` = 0, bits [9:0] are the 10-bit class mask of element 0 of A, and bits [63:10] are 0.
- With `vectorial_op_i` = 1, byte k (bits [8k+7:8k], k = 0..3) is the class byte of element k of A, and bits [63:32] are 0.

**`status_o`:** the bitwise OR of the flags of all elements that are both active and have `simd_mask_i[k]` = 1. It is 0 if there are none.

## Encodings and functions

### Operand classes

For each element, with E = exponent and M = mantissa:
- An operand whose `is_boxed_i` bit is 0 is a quiet NaN, whatever its bits.
- A boxed operand is zero (E=0, M=0), subnormal (E=0, M≠0), normal (0<E<255), infinity (E=255, M=0) or NaN (E=255, M≠0).
- A boxed NaN is signalling if M[6] = 0, otherwise quiet.

**Equal** means the 16 bits are identical, or both operands are (boxed) zeros. **A-smaller** is (A < B as unsigned 16-bit integers) XOR (signA OR signB), using the raw bits. "Less than" is A-smaller AND not equal. "Less or equal" is A-smaller OR equal.

The **canonical NaN** is 16'h7FC0. The **undefined value** is 16'h8081.

### Operations

| `op_i` | `rnd_mode_i` | Element result | `extension_bit_o` (from element 0) |
|---|---|---|---|
| 6 sign inject | 0, 1, 2 | A with its sign replaced (see below) | `op_mod_i`=0: 1; `op_mod_i`=1: result bit 15 |
| 6 | 3 | A's raw bits, even if unboxed | same rule |
| 6 | 4–7 | 16'h8081 | same rule (so 1) |
| 7 min/max | 0 = min, 1 = max | see below | 1 |
| 8 compare | any | 16'h0000 or 16'h0001, or 16'h8081; see below | 0 |
| 9 classify | any | see classification | 0 |
| all others (0–5, 10–15) | any | 16'h8081, flags 5'b11111 | 1 |

`op_mod_i` matters only for sign injection and compare.

**Sign injection** (flags 0). Let sa and sb be the sign bits of A and B, each treated as 0 if that operand is unboxed. The new sign is sb (mode 0), NOT sb (mode 1) or sa XOR sb (mode 2). The lower 15 bits come from A. If A is unboxed, they come from the canonical NaN instead.

**Min/max.** NV = 1 if either operand is a signalling NaN; all other flags are 0. The result is chosen with this priority:
1. Both operands NaN: canonical NaN, for any mode.
2. Exactly one NaN: the other operand, for any mode.
3. Mode 0: A if A-smaller, else B.
4. Mode 1: B if A-smaller, else A.
5. Modes 2–7: 16'h8081.

**Compare.** Only NV can be set.
- If either operand is a signalling NaN, NV = 1 for every mode. The result is `op_mod_i` (0 or 1) in mode 2, and 0 in all other modes, including 3–7.
- Otherwise:

| Mode | Test | With a (quiet) NaN operand | Without NaN |
|---|---|---|---|
| 0 | LE | result 0, NV=1 | (less or equal) XOR `op_mod_i` |
| 1 | LT | result 0, NV=1 | (less than) XOR `op_mod_i` |
| 2 | EQ | result `op_mod_i`, NV=0 | equal XOR `op_mod_i` |
| 3–7 | undefined | 16'h8081, NV=0 | 16'h8081, NV=0 |

**Classification** (operand A only, flags 0). The 10-bit mask is one-hot:

| Bit | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| Class | −inf | −normal | −subnormal | −zero | +zero | +subnormal | +normal | +inf | signalling NaN | quiet NaN |

The vector class byte is, from bit 0 to bit 7: infinity, normal, subnormal, zero, signalling NaN, quiet NaN, not-negative, negative. "Negative" is 1 only for the four non-NaN negative classes. Bit 6 is its inverse, so NaNs have bit 6 = 1.

## Corner cases

- Unsupported `op_i` with active, mask-enabled elements gives `status_o` = 5'h1F. Each active element's field is 16'h8081, and inactive fields are 16'hFFFF.
- A scalar compare, or a scalar sign injection with `op_mod_i`=1 and a positive result, leaves elements 1–3 all zeros. Scalar min/max leaves them all ones.
- In vector sign injection with `op_mod_i`=1, inactive fields (all of them when `in_valid_i`=0) still follow element 0's result sign.

## Where it is used

It is instantiated in `design/fpnew_opgroup_block_28857.v` (module `fpnew_opgroup_block_28857`), once for each format that has its own parallel slice. There:
- Operands, rounding mode, opcode, modifier, vector flag, tag, flush, clock and reset come from the block's inputs.
- `is_boxed_i` is that format's portion of the block's boxing bits.
- `simd_mask_i` is a per-format slice of the block's SIMD mask.
- `in_valid_i` is the block's request valid qualified for this format.
- `out_ready_i` comes from the block's output selection among formats.
- `reg_ena_i` is connected to an unused placeholder signal.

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
