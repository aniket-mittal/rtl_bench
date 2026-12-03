# Implement `fpnew_fma_90763` in cvfpu

This folder holds a large design, openhwgroup/cvfpu (https://github.com/openhwgroup/cvfpu), with the body of one module, `fpnew_fma_90763`, removed. `fpnew_fma_90763.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `fpnew_fma_90763` is used. You may instantiate modules from `design/`.

It is instantiated in `design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`).

Graded at parameter values: `FpFormat = 3'b000`, `NumPipeRegs = 0`, `PipeConfig = 2'b00` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose
`fpnew_fma_90763` is the fused multiply-add unit of one FPU SIMD lane. It performs FMADD/FMSUB/FNMSUB/FNMADD, ADD/SUB and MUL in IEEE-754 floating point with a single rounding, produces exception flags, and carries sideband data alongside the operation under a valid/ready handshake.

## Parameters
| Parameter | Meaning | Graded value |
|---|---|---|
| `FpFormat` | Floating-point format. 0 is binary32: `WIDTH`=32, 1 sign, 8 exponent (bias 127), 23 fraction bits | 3'b000 |
| `NumPipeRegs` | Number of pipeline register levels (latency) | 0 |
| `PipeConfig` | Placement of those levels | 2'b00 |

## Ports
- **Clock and control:** `clk_i`, `rst_ni` (active-low reset), `flush_i` (kill in-flight operations), `reg_ena_i` (external register-enable override).
- **Operation:** `operands_i` holds three operands: A = bits [31:0], B = [63:32], C = [95:64]. `is_boxed_i[0..2]` says whether A, B, C are properly NaN-boxed. `rnd_mode_i`, `op_i` and `op_mod_i` select rounding and operation.
- **Sideband:** `tag_i`, `mask_i`, `aux_i` and the corresponding `tag_o`, `mask_o`, `aux_o`.
- **Handshake:** `in_valid_i`/`in_ready_o`, `out_valid_o`/`out_ready_i`.
- **Results and status:** `result_o`, `status_o`, `extension_bit_o`, `busy_o`, `early_out_valid_o`.

## Behaviour and timing contract
In the graded configuration the latency is **zero cycles** and every output is a combinational function of the current inputs. Nothing depends on history.

| Output | Value in every cycle |
|---|---|
| `result_o`, `status_o` | Function of the current `operands_i`, `is_boxed_i`, `rnd_mode_i`, `op_i`, `op_mod_i` (below) |
| `tag_o`, `mask_o`, `aux_o` | `tag_i`, `mask_i`, `aux_i` |
| `out_valid_o` | `in_valid_i` |
| `in_ready_o` | `out_ready_i` |
| `busy_o` | `in_valid_i` |
| `extension_bit_o` | constant 1 |
| `early_out_valid_o` | constant 0 |

`clk_i`, `rst_ni`, `flush_i` and `reg_ena_i` have no effect on any output. Reset and flush neither clear nor gate anything. Results are computed and shown even when `in_valid_i`=0 or `out_ready_i`=0.

## Port encodings

### Operation
First, C's sign bit is inverted if `op_mod_i`=1. Then `op_i` applies:

| `op_i` | Function | Adjustment | `op_mod_i`=0 / 1 |
|---|---|---|---|
| 0 | A·B + C | none | FMADD / FMSUB |
| 1 | −(A·B) + C | invert A's sign | FNMSUB / FNMADD |
| 2, 15 | B + C | A is replaced by a boxed +1.0 | ADD / SUB |
| 3 | A·B | C is replaced by a boxed zero: +0 if `rnd_mode_i`=2, else −0 | `op_mod_i` has no effect |
| 4–14 | illegal | always `result_o`=32'h7FC00000, `status_o`=5'b10000 | |

Replaced operands ignore their original bits and `is_boxed_i` bit.

### Operand classes
- An operand with its `is_boxed_i` bit 0 is treated as a **quiet** NaN, whatever its bits are. It is not zero, infinity or signalling.
- A boxed operand follows IEEE-754. A NaN with fraction bit 22 = 0 is signalling. Subnormals are fully supported, with no flush-to-zero.

### Status
`status_o` = {NV, DZ, OF, UF, NX}, with bit 4 = NV. DZ is always 0.

### Special cases (legal ops, after adjustment, in priority order)
All of these have OF=UF=NX=0 and do not depend on the rounding mode.
1. One of A, B is infinity and the other is zero: result 32'h7FC00000, NV=1 (even if C is a quiet NaN).
2. Any of A, B, C is NaN: result 32'h7FC00000. NV=1 only if any of them is signalling.
3. A or B is infinity, C is infinity, and the product sign differs from C's sign: result 32'h7FC00000, NV=1.
4. A or B is infinity: infinity with sign sA⊕sB, NV=0.
5. C is infinity: infinity with C's sign, NV=0.

### Finite arithmetic
Compute V = A·B + C exactly (unbounded precision), using the adjusted signs. Then truncate |V| toward zero to the binary32 grid (subnormal spacing 2^-149 below 2^-126), giving a 31-bit exponent/fraction magnitude T. Let f be the discarded fraction of one unit in the last place, 0 ≤ f < 1.

If |V| ≥ 2^128, use T = 31'h7F7FFFFF and treat f as greater than one half.

The delivered magnitude is T or T+1 (a carry into the exponent is natural, possibly reaching infinity):

| `rnd_mode_i` | Add 1 when |
|---|---|
| 0 RNE | f > ½, or f = ½ and T[0]=1 |
| 1 RTZ | never |
| 2 RDN | f ≠ 0 and sign negative |
| 3 RUP | f ≠ 0 and sign positive |
| 4 RMM | f ≥ ½ |
| 5 ROD | f ≠ 0 and T[0]=0 |
| 6, 7 (reserved) | **always**, even when exact |

**Sign:** the sign of V if V ≠ 0. If V is exactly zero:
- If product sign (sA⊕sB) equals C's sign, use that sign.
- Otherwise the sign is 1 only when `rnd_mode_i`=2.

**Flags:** NV=0.
- OF=1 if |V| ≥ 2^128 or the delivered exponent field is 255.
- NX=1 if f ≠ 0 or OF=1.
- UF=1 only if NX=1 and the result is tiny after rounding. It is tiny if the delivered exponent field is 0. It is also tiny if T=31'h007FFFFF was incremented to 31'h00800000 and either:
  - f ≤ ½, or
  - the mode is 0 or 4 and f < ¾.

## Corner cases
- With reserved modes 6 or 7, an exact zero V yields magnitude 1 (smallest subnormal) with the zero-sign rule above, and NX=UF=0. An exact maximum finite value becomes infinity with OF=NX=1.
- On overflow, the rounding table gives infinity or ±max finite (RTZ and ROD always give max finite; RDN and RUP depend on sign). OF=NX=1 in either case.
- For MUL, a zero product keeps the sign sA⊕sB in modes 0–5. Special-case rules still apply to A and B.
- Exact subnormal results raise no flags.
- Back-to-back operations are independent.

## Where it is used
`design/fpnew_opgroup_fmt_slice_B0DD3.v` (module `fpnew_opgroup_fmt_slice_B0DD3`) instantiates it once per lane for the FMA operation group, passing down the three parameters. There:
- `operands_i` is the lane's `local_operands`, and `is_boxed_i` is the low operand bits of the slice's `is_boxed_i`.
- `rnd_mode_i`, `op_i`, `op_mod_i`, `tag_i`, `flush_i`, `reg_ena_i`, `clk_i` and `rst_ni` come from the slice's like-named signals.
- `mask_i` is `simd_mask_i[lane]`, and `aux_i` is `vectorial_op`.
- `in_valid_i` and `out_ready_i` are driven by the slice's per-lane `in_valid` and `out_ready`.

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
