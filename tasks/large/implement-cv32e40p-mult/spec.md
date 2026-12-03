# Implement `cv32e40p_mult` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_mult`, removed. `cv32e40p_mult.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_mult` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_mult` is the multiply unit of the CV32E40P execute stage. It provides:

- 32×32 multiply-accumulate and multiply-subtract (low 32 bits)
- 16×16 halfword multiply/MAC with shift and optional rounding
- a multi-cycle "multiply high" operation
- 8-bit and 16-bit dot products, including a complex-number variant

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst_n` | Rising-edge clock; asynchronous, active-low reset |
| Control | `enable_i`, `operator_i` | Request qualifier (matters only for starting multiply-high); operation select |
| Scalar | `op_a_i`, `op_b_i`, `op_c_i`, `imm_i` | Operands, accumulator, shift amount |
| Halfword control | `short_subword_i`, `short_signed_i` | Halfword select (both operands); `[0]` means A is signed, `[1]` means B is signed |
| Dot product | `dot_op_a_i`, `dot_op_b_i`, `dot_op_c_i`, `dot_signed_i` | Vector operands and accumulator; `dot_signed_i[1]` means A elements are signed, `dot_signed_i[0]` means B elements are signed |
| Complex | `is_clpx_i`, `clpx_shift_i`, `clpx_img_i` | Complex mode, extra shift, imaginary (1) or real (0) part |
| Outputs | `result_o` | Result |
| | `multicycle_o`, `mulh_active_o`, `ready_o` | Multiply-high progress and readiness |
| Handshake | `ex_ready_i` | Execute stage accepts the completed result |

## Behaviour and timing contract

`result_o` is combinational from the current inputs, with zero latency. It also depends on the position within a multiply-high sequence (below). No operands are captured: every cycle uses the values currently on the ports. `result_o` is **not** gated by `enable_i`.

### Multiply-high sequence

**Outside a sequence:** `mulh_active_o`=0 and `multicycle_o`=0. `ready_o` is 0 if `enable_i`=1 and `operator_i`=6 (combinationally), otherwise 1.

A sequence starts at a rising edge (with `rst_n`=1) that ends an outside cycle having `enable_i`=1 and `operator_i`=6. That request cycle is itself still an "outside" cycle. The following cycles are:

| Cycle | `mulh_active_o` | `multicycle_o` | `ready_o` | Duration |
|---|---|---|---|---|
| H1 | 1 | 1 | 0 | exactly one clock |
| H2 | 1 | 1 | 0 | exactly one clock |
| H3 | 1 | 1 | 0 | exactly one clock |
| H4 | 1 | 0 | 1 | until a rising edge with `ex_ready_i`=1 |

- H1→H2→H3→H4 advance on every clock, regardless of `enable_i`, `operator_i`, `ex_ready_i` or any other input. There is no abort or flush other than reset.
- After the edge that leaves H4, there is always at least one outside cycle. If `enable_i`=1 and `operator_i`=6 in that cycle, `ready_o`=0 and a new sequence starts at its closing edge.

### Reset

`rst_n`=0 immediately (asynchronously) cancels any sequence and discards any carry history. While reset is held, no sequence starts, and all outputs behave as in an outside cycle. So `mulh_active_o`=0, `multicycle_o`=0, while `ready_o` and `result_o` remain the combinational functions described here.

## Port encodings and functions

`result_o` is selected by the **current** `operator_i`, even during a multiply-high sequence:

| `operator_i` | Operation | `result_o` |
|---|---|---|
| 0 | MAC32 | (`op_c_i` + `op_a_i`·`op_b_i`) mod 2^32 |
| 1 | MSU32 | (`op_c_i` − `op_a_i`·`op_b_i`) mod 2^32 |
| 2 | MUL_I | halfword function |
| 3 | MUL_IR | halfword function with rounding |
| 4 | DOT8 | 8-bit dot product |
| 5 | DOT16 | 16-bit dot product or complex |
| 6 | MUL_H | halfword function |
| 7 | unused | 0 |

### Halfword function (operators 2, 3, 6)

Let A and B be the selected 16-bit halves of `op_a_i` and `op_b_i`, each sign- or zero-extended according to its signedness flag. Let R = 2^(`imm_i`−1) if `operator_i`=3 and `imm_i`>0, else R = 0. Let M = C + A·B + R, computed as a signed sum in 34 bits.

**Outside a sequence:**
- Halves: both are the upper half if `short_subword_i`=1, else the lower half.
- Signedness: A uses `short_signed_i[0]`, B uses `short_signed_i[1]`.
- C is `op_c_i` sign-extended.
- `result_o` is M[31:0] shifted right by `imm_i`. The shift is arithmetic (sign bit M[31]) if `short_signed_i[0]`=1, else logical.

**During a sequence**, `short_subword_i` is ignored and `imm_i` affects only R:

| Cycle | A half, signed? | B half, signed? | C | `result_o` |
|---|---|---|---|---|
| H1 | low, unsigned | low, unsigned | `op_c_i` zero-extended | M[31:16], zero-extended to 32 bits |
| H2 | low, unsigned | high, `short_signed_i[1]` | `op_c_i` zero-extended | M[31:0] |
| H3 | high, `short_signed_i[0]` | low, unsigned | see below | M[33:16], sign-extended from M[33] to 32 bits |
| H4 | high, `short_signed_i[0]` | high, `short_signed_i[1]` | `op_c_i` zero-extended | M[31:0] |

In H3, C is the 33-bit two's-complement number whose bits [31:0] are the current `op_c_i` and whose bit 32 (sign) equals bit 32 of M as evaluated during the immediately preceding H2 cycle. That H2 value uses H2's inputs, including R if `operator_i` was 3 then. `ex_ready_i` does not affect this.

When operands are held, `operator_i`=6, and each cycle's `op_c_i` is the previous cycle's `result_o` (0 in H1), H4 yields bits [63:32] of the 64-bit product. `short_signed_i`=0 gives unsigned×unsigned, 1 gives signed A × unsigned B, and 3 gives signed×signed.

### DOT8

`result_o` = (`dot_op_c_i` + Σ over the four byte lanes of a_i·b_i) mod 2^32. Each byte is extended according to `dot_signed_i`.

### DOT16

a0/a1 and b0/b1 are the low/high halves of `dot_op_a_i`/`dot_op_b_i`, extended according to `dot_signed_i`.

- `is_clpx_i`=0: `result_o` = (`dot_op_c_i` + a0·b0 + a1·b1) mod 2^32. `clpx_img_i` and `clpx_shift_i` are ignored.
- `is_clpx_i`=1: S is taken mod 2^32, and `dot_op_c_i` is not added into it.
  - `clpx_img_i`=0: S = a0·b0 − a1·b1.
  - `clpx_img_i`=1: S = a0·b1 + a1·b0.
  - X is the low 16 bits of (signed 17-bit value S[31:15], arithmetically shifted right by `clpx_shift_i`, 0–3).
  - Real (`clpx_img_i`=0): `result_o` = {`dot_op_c_i[31:16]`, X}.
  - Imaginary (`clpx_img_i`=1): `result_o` = {X, `dot_op_c_i[15:0]`}.

## Corner cases

- `is_clpx_i` affects only operator 5.
- `enable_i`=0 never starts a sequence, but results are still driven.
- `ex_ready_i` has no effect on outputs outside H4's exit. A request cycle starts a sequence even if `ex_ready_i`=0.
- During H1–H4, operators 0, 1, 4, 5 and 7 give their normal results. Operator 2 uses the sequence table with R = 0.
- All additions wrap; there is no saturation or overflow flag.

## Where it is used

It is instantiated as `mult_i` in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`). `enable_i`, `operator_i`, the operands and the mode inputs come from the stage's corresponding `mult_*_i` ports, which are driven by the decode stage. `ex_ready_i` is the stage's own `ex_ready_o`. `result_o`, `ready_o`, `multicycle_o` and `mulh_active_o` connect to the stage's internal result and readiness logic and its outputs. In the core, `multicycle_o` lets intermediate results be fed back as `op_c_i`.

---

## Files

Edit: `cv32e40p_mult.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_mult`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `enable_i` | in | 1 |  |
| `operator_i` | in | 3 |  |
| `short_subword_i` | in | 1 |  |
| `short_signed_i` | in | 2 |  |
| `op_a_i` | in | 32 |  |
| `op_b_i` | in | 32 |  |
| `op_c_i` | in | 32 |  |
| `imm_i` | in | 5 |  |
| `dot_signed_i` | in | 2 |  |
| `dot_op_a_i` | in | 32 |  |
| `dot_op_b_i` | in | 32 |  |
| `dot_op_c_i` | in | 32 |  |
| `is_clpx_i` | in | 1 |  |
| `clpx_shift_i` | in | 2 |  |
| `clpx_img_i` | in | 1 |  |
| `ex_ready_i` | in | 1 |  |
| `result_o` | out | 32 | |
| `multicycle_o` | out | 1 | |
| `mulh_active_o` | out | 1 | |
| `ready_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_mult.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
