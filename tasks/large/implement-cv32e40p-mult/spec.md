# Implement `cv32e40p_mult` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_mult`, removed. `cv32e40p_mult.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_mult` is used.

It is instantiated in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_mult` is the multiplier unit of the CV32E40P execute stage. It provides:

- 32×32 multiply-accumulate and multiply-subtract (low 32 bits).
- 16×16 sub-word multiply-accumulate with an optional rounding constant and right shift.
- A multi-cycle "multiply high" (upper word of 32×32), sequenced by a small FSM that reuses the 16×16 datapath.
- SIMD dot products on four bytes or two halfwords, including a complex-number (real or imaginary part) variant.

All arithmetic outputs are combinational. The only state is the multiply-high FSM and a 1-bit carry register.

## Parameters

None.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock. |
| | `rst_n` | Asynchronous, active-low reset. |
| Control | `enable_i` | Multiplier enable. It only matters for starting a multiply-high. |
| | `operator_i` | Operation select (table below). |
| Scalar datapath | `op_a_i`, `op_b_i` | Multiplicands. |
| | `op_c_i` | Addend / accumulator. During multiply-high it carries the partial result from outside. |
| | `short_subword_i` | Selects the high (1) or low (0) half of both operands in 16-bit operations. |
| | `short_signed_i` | Bit 0: operand A is signed. Bit 1: operand B is signed. |
| | `imm_i` | Right-shift amount for 16-bit operations; also sets the rounding constant. |
| Dot product | `dot_op_a_i`, `dot_op_b_i` | Packed SIMD operands. |
| | `dot_op_c_i` | Accumulator, or the pass-through half in complex mode. |
| | `dot_signed_i` | **Bit 1: A elements are signed. Bit 0: B elements are signed.** This order is the reverse of `short_signed_i`. |
| | `is_clpx_i` | Complex mode. It only affects the 16-bit dot product. |
| | `clpx_shift_i` | Extra right shift (0–3) in complex mode. |
| | `clpx_img_i` | 1: compute the imaginary part. 0: compute the real part. |
| Outputs | `result_o` | Result (combinational). |
| | `multicycle_o` | High in the middle steps of multiply-high. |
| | `mulh_active_o` | High whenever the FSM is not idle. |
| | `ready_o` | Unit ready (combinational). |
| Handshake | `ex_ready_i` | The execute stage can advance. |

## Behaviour

### Operator encodings and result selection

`result_o` is selected purely by `operator_i`. It does not depend on `enable_i`.

| `operator_i` | Name | `result_o` |
|---|---|---|
| 0 (000) | MAC32 | integer result |
| 1 (001) | MSU32 | integer result |
| 2 (010) | I | short result |
| 3 (011) | IR | short result (with rounding) |
| 4 (100) | DOT8 | byte dot product |
| 5 (101) | DOT16 | halfword dot product / complex |
| 6 (110) | H (multiply-high) | short result |
| 7 (111) | unused | 0 |

### Integer result (mod 2^32)

- MAC32: `op_c_i + op_a_i * op_b_i`
- MSU32: `op_c_i − op_a_i * op_b_i`

### Short (16×16) datapath

**Effective controls.** These depend on `mulh_active_o`, i.e. on the FSM state, and **not** on `operator_i`.

| Control | FSM idle | FSM not idle |
|---|---|---|
| shift amount `sh` (5 bits) | `imm_i` | per state |
| subword select `sub[1:0]` | both bits = `short_subword_i` | per state |
| signedness `sg[1:0]` | `short_signed_i` | per state |
| arithmetic-shift flag `ar` | `short_signed_i[0]` | per state |

**Operands.**

- A is `op_a_i[31:16]` if `sub[0]`, else `op_a_i[15:0]`. It is extended to 17 bits with bit 16 = `sg[0]` AND bit 15 of the selected half.
- B is formed the same way from `op_b_i`, using `sub[1]` and `sg[1]`.
- M is the signed 17×17 product, 34 bits.

**Addend C (34 bits).**

- FSM idle: `op_c_i` sign-extended from bit 31.
- FSM not idle: the 33-bit value {carry register, `op_c_i`}, sign-extended to 34 bits, so bits 33 and 32 both equal the carry.

**Rounding constant R.**

- When `operator_i` = 3: R = 2^(`imm_i` − 1) for `imm_i` ≥ 1, and R = 0 for `imm_i` = 0. For `imm_i` = 31, R = 0x40000000.
- For every other operator, R = 0.
- R depends only on `operator_i` and `imm_i`, even when the FSM is not idle (where the shift amount is not `imm_i`).

**Sum.** `mac` = (C + M + R) mod 2^34.

**Shift.** Build a 34-bit value V:

- V[31:0] = `mac[31:0]`.
- FSM idle: V[33] = V[32] = `ar` AND `mac[31]`.
- FSM not idle: V[33] = `ar` AND `mac[33]`, and V[32] = `ar` AND `mac[32]`.

The short result is the low 32 bits of V arithmetically shifted right by `sh`, treating V as signed 34-bit.

Note that when idle, only `short_signed_i[0]` controls sign filling. For example, `short_signed_i` = 2'b10 gives zero fill above bit 31.

### Byte dot product (DOT8)

For each of the four byte lanes k:

- Take byte k of `dot_op_a_i`, signed if `dot_signed_i[1]`, otherwise unsigned.
- Take byte k of `dot_op_b_i`, signed if `dot_signed_i[0]`, otherwise unsigned.
- Multiply the two.

The result is the sum of the four products plus `dot_op_c_i`, mod 2^32. `is_clpx_i` has no effect.

### Halfword dot product (DOT16)

**Operands.**

- A0 and A1 are the low and high halves of `dot_op_a_i`, each extended to 17 bits using `dot_signed_i[1]`.
- B0 and B1 are the low and high halves of `dot_op_b_i`, each extended to 17 bits using `dot_signed_i[0]`.

**Pairing.**

- If `is_clpx_i` AND `clpx_img_i`, the B halves are swapped: X = B1, Y = B0.
- Otherwise X = B0, Y = B1.

**Second A operand.** A1' is the bitwise inversion of all 17 bits of the extended A1 if `is_clpx_i` AND NOT `clpx_img_i`. As a signed 17-bit number this is −A1 − 1, including in the unsigned case. Otherwise A1' = A1.

**Accumulator K (32 bits).**

| `is_clpx_i` | `clpx_img_i` | K |
|---|---|---|
| 0 | any | `dot_op_c_i` |
| 1 | 0 | Y sign-extended from its 17 bits to 32 (this completes the negation of A1·B1) |
| 1 | 1 | 0 |

**Sum.** S = (A0·X + A1'·Y + K) mod 2^32, with signed 17×17 products.

**Output.**

- `is_clpx_i` = 0: `result_o` = S.
- `is_clpx_i` = 1: T is a 16-bit value. Take the 17-bit field `S[31:15]` as signed (sign bit `S[31]`), shift it arithmetically right by `clpx_shift_i`, and keep the low 16 bits. Thus shift 0 gives `S[30:15]`, and shift 1 gives `S[31:16]`.
  - `clpx_img_i` = 1: `result_o` = {T, `dot_op_c_i[15:0]`}.
  - `clpx_img_i` = 0: `result_o` = {`dot_op_c_i[31:16]`, T}.

### Multiply-high FSM

The states are IDLE, STEP0, STEP1, STEP2 and FINISH. Reset puts the FSM in IDLE. "save" and "clear" below control the carry register.

| State | `mulh_active_o` | `multicycle_o` | `ready_o` | `sh` | `sub` | `sg` | `ar` | save / clear | Next state |
|---|---|---|---|---|---|---|---|---|---|
| IDLE | 0 | 0 | 0 if `enable_i` and `operator_i` = 6, else 1 | idle column above | | | | no / no | STEP0 if `enable_i` and `operator_i` = 6, else IDLE |
| STEP0 (AL·BL) | 1 | 1 | 0 | 16 | 00 | 00 | 0 | no / no | STEP1 |
| STEP1 (AL·BH) | 1 | 1 | 0 | 0 | 10 | {`short_signed_i[1]`, 0} | 1 | yes / no | STEP2 |
| STEP2 (AH·BL) | 1 | 1 | 0 | 16 | 01 | {0, `short_signed_i[0]`} | 1 | yes / yes | FINISH |
| FINISH (AH·BH) | 1 | 0 | 1 | 0 | 11 | `short_signed_i` | 0 | no / no | IDLE if `ex_ready_i`, else FINISH |

Any spare state-register code, which is unreachable from reset, should behave as follows: hold its state, with `mulh_active_o` = 1, `multicycle_o` = 0, `ready_o` = 0, `sh` = 0, `sub` = 00, `sg` = 00, `ar` = 0, and no save or clear.

Once started, the sequence ignores `enable_i` and `operator_i`. STEP0 to STEP2 also ignore `ex_ready_i`. All operand and `short_signed_i` values are used live in each cycle; nothing is latched.

### Carry register (1 bit, reset value 0)

At each rising clock edge, in priority order:

1. If the current state has "save": load (NOT clear) AND `mac[32]`. So STEP1 loads `mac[32]`, and STEP2 loads 0. This happens regardless of `ex_ready_i`.
2. Else if `ex_ready_i`: load 0.
3. Else: hold.

The register only affects the datapath while the FSM is not idle. This includes STEP0 and FINISH.

## Timing

- Every operation except multiply-high is zero-latency combinational, with `ready_o` = 1 while the FSM is idle.
- Multiply-high:
  - Cycle 0 (IDLE with the start condition): `ready_o` = 0.
  - Cycles 1–3: STEP0 to STEP2.
  - Cycle 4: FINISH, with `ready_o` = 1 and the final upper word on `result_o`, provided `operator_i` still selects the short result.
- FINISH persists until a cycle with `ex_ready_i` = 1; the FSM is IDLE in the following cycle. If the start condition still holds there, a new sequence begins immediately.
- The module holds no partial product. The surrounding pipeline must return each step's `result_o` on `op_c_i` in the next cycle.

## Corner cases

- While `rst_n` is low, the FSM is IDLE and the carry is 0, asynchronously. The combinational outputs still follow the inputs, so `ready_o` = 0 if `enable_i` and `operator_i` = 6.
- If `operator_i` changes mid-sequence, `result_o` follows the new operator. For operators 2, 3 and 6 it uses the FSM-overridden short controls, and operator 3 also adds R. The integer and dot results are unaffected by the FSM.
- In IDLE with `operator_i` = 6, `result_o` is the ordinary short result using the input controls.
- Unsigned DOT16 products can exceed the signed 32-bit range. They simply wrap mod 2^32 before the complex-mode field extraction.

## Submodules

None. All logic, including the multipliers, is internal.

## Where it is used

It is instantiated once, as `mult_i`, in `design/cv32e40p_ex_stage.v` (module `cv32e40p_ex_stage`).

| Port | Connection |
|---|---|
| `clk`, `rst_n` | stage clock and reset |
| `enable_i` | `mult_en_i` |
| `operator_i` | `mult_operator_i` |
| `short_subword_i` | `mult_sel_subword_i` |
| `short_signed_i` | `mult_signed_mode_i` |
| `op_a_i`, `op_b_i`, `op_c_i` | `mult_operand_a_i`, `mult_operand_b_i`, `mult_operand_c_i` |
| `imm_i` | `mult_imm_i` |
| `dot_op_a_i`, `dot_op_b_i`, `dot_op_c_i` | `mult_dot_op_a_i`, `mult_dot_op_b_i`, `mult_dot_op_c_i` |
| `dot_signed_i` | `mult_dot_signed_i` |
| `is_clpx_i`, `clpx_shift_i`, `clpx_img_i` | `mult_is_clpx_i`, `mult_clpx_shift_i`, `mult_clpx_img_i` |
| `ex_ready_i` | the stage's own `ex_ready_o` |
| `result_o` | `mult_result` |
| `multicycle_o` | stage output `mult_multicycle_o` |
| `mulh_active_o` | `mulh_active` |
| `ready_o` | `mult_ready` |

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
