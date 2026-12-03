# Implement `ibex_multdiv_fast` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_multdiv_fast`, removed. `ibex_multdiv_fast.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_multdiv_fast` is used.

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`).

Graded at parameter values: `RV32M = 2` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_multdiv_fast` is the multiply/divide unit of the Ibex execute stage. It implements:

- **Multiplication** with a single 17×17-bit signed multiply-accumulate, iterated over 16-bit operand halves. MUL (low word) takes 3 cycles and MULH (high word) takes 4.
- **Division and remainder** by bit-serial restoring long division on operand magnitudes. It borrows the ALU adder for all subtractions and negations.

Intermediate values live in a two-entry, 34-bit register file outside the module (`imd_val_q_i`, `imd_val_d_o`, `imd_val_we_o`).

## Parameters

- `RV32M` selects the multiplier implementation. It is graded only at **2** (the "fast" multiplier described here). The value 3 selects a single-cycle variant in the original, which you do not need to implement.

## Ports

### Clock and reset
- `clk_i`: clock; state updates on the rising edge.
- `rst_ni`: asynchronous, active-low reset.

### Control
- `mult_en_i`, `div_en_i`: dynamic enables that allow the multiplier or divider state to advance.
- `mult_sel_i`: static decoder select. **Unused.**
- `div_sel_i`: static select for the data muxes. 1 selects the divider data and 0 the multiplier data.
- `operator_i`: 0 = MULL, 1 = MULH, 2 = DIV, 3 = REM.
- `signed_mode_i`: bit 0 means operand A is signed; bit 1 means operand B is signed.
- `data_ind_timing_i`: when 1, disables the divide-by-zero early exit.
- `multdiv_ready_id_i`: the ID stage is ready to accept the result.

### Data
- `op_a_i`, `op_b_i`: operands (A is the multiplicand or dividend, B the multiplier or divisor). They are not latched. They are read live in whichever cycle uses them.

### ALU adder interface
- `alu_operand_a_o`, `alu_operand_b_o`: operands sent to the ALU adder.
- `alu_adder_ext_i`: extended adder result. Only bits [32:1] are used here; bits 33 and 0 are ignored.
- `alu_adder_i`: 32-bit adder result, used for negations.
- `equal_to_zero_i`: ALU flag, used to detect a zero divisor.

The adder inputs are independent inputs of this module. Never recompute them internally, and never assume any consistency between `alu_adder_i`, `alu_adder_ext_i`, `equal_to_zero_i` and the operands.

### Intermediate value registers
`imd_val_q_i` and `imd_val_d_o` are flattened arrays of two 34-bit words:

| Word | Bits in the 68-bit vector | Write enable | Use |
|---|---|---|---|
| R0 | [67:34] | `imd_val_we_o[0]` | multiplier accumulator, or divider remainder/result |
| R1 | [33:0] | `imd_val_we_o[1]` | divisor magnitude (only the low 32 bits are used) |

Note that word 0 is in the **upper** half of the data vectors, while its write enable is **bit 0**. Below, R0 and R1 mean the current values read from `imd_val_q_i`. R1[33:32] (vector bits [33:32]) is ignored.

### Results
- `multdiv_result_o`: 32-bit result.
- `valid_o`: result valid.

## Behaviour

The multiplier and divider are two independent FSMs. **Both sets of combinational logic are always active**, whatever the values of the enables and selects. Their next state and registers are committed only under their own internal enable.

### Top-level outputs (all combinational)

| Output | Value |
|---|---|
| `imd_val_d_o[67:34]` | `div_sel_i` ? `rem_d` (divider, 34 bits) : `mac_d` (multiplier, 34 bits) |
| `imd_val_d_o[33:0]` | {2'b00, `den_d` (32 bits)}, always, independent of `div_sel_i` |
| `imd_val_we_o[0]` | `mult_en_int` OR `div_en_int` |
| `imd_val_we_o[1]` | `div_en_int` |
| `multdiv_result_o` | `div_sel_i` ? R0[31:0] (registered value) : `mac_d`[31:0] (current combinational value) |
| `valid_o` | `mult_valid` OR `div_valid` |

The internal enables are:
- `mult_en_int` = `mult_en_i` AND NOT `mult_hold`
- `div_en_int` = `div_en_i` AND NOT `div_hold`

`mult_valid` and `div_valid` depend on FSM state (and, for the multiplier, `operator_i`). They are **not** gated by the enables or selects. For example, `valid_o` stays high while a FSM sits in a finishing state even if its enable is 0.

### Multiplier

**Register:** a 2-bit state with four states, in sequence ALBL, ALBH, AHBL, AHBH (suggested name `mult_state_q`). It resets to ALBL and loads its next state only when `mult_en_int` = 1.

**MAC.** `mac` is the low 34 bits of (A17 × B17 + accum), where:
- A17 = {`sign_a`, 16-bit half of `op_a_i`} and B17 = {`sign_b`, 16-bit half of `op_b_i`}, both interpreted as 17-bit two's complement.
- `accum` is a 34-bit value, and the arithmetic is two's complement.

Define SA = `signed_mode_i[0]` AND `op_a_i[31]`, and SB = `signed_mode_i[1]` AND `op_b_i[31]`. "L" means bits [15:0] and "H" means bits [31:16].

In the table, "low-word pack" means `mac_d` = {2'b00, `mac`[15:0], R0[15:0]}.

| State | Condition | A half / `sign_a` | B half / `sign_b` | `accum` | `mac_d` | `mult_valid` | `mult_hold` | Next |
|---|---|---|---|---|---|---|---|---|
| ALBL | any | L / 0 | L / 0 | 0 | `mac` | 0 | 0 | ALBH |
| ALBH | `operator_i` = 0 | L / 0 | H / SB | {18'b0, R0[31:16]} | low-word pack | 0 | 0 | AHBL |
| ALBH | `operator_i` ≠ 0 | L / 0 | H / SB | {18'b0, R0[31:16]} | `mac` | 0 | 0 | AHBL |
| AHBL | `operator_i` = 0 | H / SA | L / 0 | {18'b0, R0[31:16]} | low-word pack | 1 | NOT `multdiv_ready_id_i` | ALBL |
| AHBL | `operator_i` ≠ 0 | H / SA | L / 0 | R0 (all 34 bits) | `mac` | 0 | 0 | AHBH |
| AHBH | any `operator_i` | H / SA | H / SB | see below | `mac` | 1 | NOT `multdiv_ready_id_i` | ALBL |

In AHBH:
- `accum`[17:0] = R0[33:16].
- `accum`[33:18] = 16 copies of (R0[33] AND (`signed_mode_i` ≠ 0)).

Operator values 1, 2 and 3 all count as "≠ 0".

### Divider

**Registers.** All reset to 0 (the state resets to IDLE). **All of them** load their next values only when `div_en_int` = 1.

| Register (suggested name) | Width | Contents |
|---|---|---|
| `md_state_q` | 3 | states in sequence: IDLE, ABS_A, ABS_B, COMP, LAST, CHANGE_SIGN, FINISH (IDLE is the reset state) |
| `div_counter_q` | 5 | iteration counter |
| `op_numerator_q` | 32 | dividend magnitude |
| `op_quotient_q` | 32 | quotient being built |
| `div_by_zero_q` | 1 | divide-by-zero flag |

**Helper terms:**
- DSA = `op_a_i[31]` AND `signed_mode_i[0]`; DSB = `op_b_i[31]` AND `signed_mode_i[1]`.
- `ge` (remainder ≥ divisor):
  - if R0[31] = R1[31], `ge` = NOT `alu_adder_ext_i[32]`;
  - otherwise `ge` = R0[31].
- `next_rem` (32 bits) = `ge` ? `alu_adder_ext_i[32:1]` : R0[31:0].
- `next_quot` (32 bits) = `ge` ? (`op_quotient_q` OR (1 << `div_counter_q`)) : `op_quotient_q`.
- Quotient negation applies when (DSA XOR DSB) AND NOT `div_by_zero_q`.
- Remainder negation applies when DSA.

**Defaults** (they apply in every state unless overridden below):

| Signal | Default |
|---|---|
| next state | hold |
| next counter | `div_counter_q` − 1 (wraps modulo 32) |
| `rem_d` | R0 (all 34 bits) |
| next quotient, next numerator, next div-by-zero flag | hold |
| `den_d` | R1[31:0] |
| `alu_operand_a_o` | 33'h0_0000_0001 |
| `alu_operand_b_o` | {NOT `op_b_i`, 1'b1} |
| `div_valid`, `div_hold` | 0 |

**Per state:**

- **IDLE**
  - Next counter is 31.
  - Next state is FINISH if `data_ind_timing_i` = 0 AND `equal_to_zero_i` = 1; otherwise ABS_A.
  - If `operator_i` = 2: `rem_d` = all 34 bits ones, and the next div-by-zero flag is `equal_to_zero_i`.
  - Otherwise (0, 1 or 3): `rem_d` = {2'b00, `op_a_i`}, and the flag holds.
  - ALU operands are the defaults (this computes 0 − B).
- **ABS_A**
  - Next quotient is 0.
  - Next numerator is DSA ? `alu_adder_i` : `op_a_i`.
  - Next counter is 31, and next state is ABS_B.
  - `alu_operand_a_o` is the default; `alu_operand_b_o` = {NOT `op_a_i`, 1'b1}.
- **ABS_B**
  - `rem_d` = {33'b0, `op_numerator_q`[31]}.
  - `den_d` = DSB ? `alu_adder_i` : `op_b_i`.
  - Next counter is 31, and next state is COMP.
  - ALU operands are the defaults.
- **COMP**
  - Let n = (`div_counter_q` − 1) mod 32.
  - `rem_d` = {1'b0, `next_rem`[31:0], `op_numerator_q`[n]}.
  - Next quotient is `next_quot`, and the counter decrements.
  - Next state is LAST if `div_counter_q` = 1; otherwise COMP.
  - `alu_operand_a_o` = {R0[31:0], 1'b1}; `alu_operand_b_o` = {NOT R1[31:0], 1'b1}.
- **LAST**
  - `rem_d` = (`operator_i` = 2) ? {2'b00, `next_quot`} : {2'b00, `next_rem`}.
  - The quotient register holds.
  - ALU operands are as in COMP.
  - Next state is CHANGE_SIGN.
- **CHANGE_SIGN**
  - The negate condition is the quotient rule if `operator_i` = 2, and the remainder rule for any other operator.
  - `rem_d` = negate ? {2'b00, `alu_adder_i`} : R0 (all 34 bits).
  - `alu_operand_a_o` is the default; `alu_operand_b_o` = {NOT R0[31:0], 1'b1}.
  - Next state is FINISH.
- **FINISH**
  - `div_valid` = 1.
  - `div_hold` = NOT `multdiv_ready_id_i`.
  - Next state is IDLE.
  - Everything else is the default.
- **Unused state encoding:** all defaults, with next state IDLE.

## Timing

With the relevant enable held high, inputs stable and ready = 1:

| Operation | Cycle sequence | Total cycles |
|---|---|---|
| MUL | ALBL, ALBH, AHBL (`valid_o` in the third) | 3 |
| MULH | ALBL, ALBH, AHBL, AHBH (`valid_o` in the fourth) | 4 |
| DIV/REM | IDLE, ABS_A, ABS_B, 31 × COMP (counter 31 down to 1), LAST (counter 0), CHANGE_SIGN, FINISH | 37 |
| DIV/REM early zero-divisor exit | IDLE, FINISH | 2 |

- The multiply result appears combinationally on `multdiv_result_o` in the valid cycle.
- The divide result is read from R0, which was written at the end of CHANGE_SIGN (or IDLE on early exit), and is presented during FINISH.
- **Back-pressure:** in a finishing cycle with ready = 0, the internal enable of that FSM is 0. The state and registers freeze, its write enables drop, and `valid_o` stays high. When ready = 1 and the enable is high, the FSM returns to its first state on the next edge.
- Dropping an enable mid-operation freezes that FSM. It does not abort or restart it.

## Corner cases

- Reset is asynchronous and clears only the internal FSMs and registers. Outputs remain combinational functions of the inputs and the reset state during reset. For example, `imd_val_we_o` can be high while in reset.
- `operator_i`, `signed_mode_i`, the operands and the selects may change mid-operation. Every decision uses the current-cycle values.
- Multiply ops with `div_en_i`, or divide ops with `mult_en_i`, are not filtered. Each FSM applies the operator rules above literally. For instance, the divider treats operators 0, 1 and 3 like REM.
- Both enables may be high at once. Both FSMs then advance, and `div_sel_i` alone picks the R0 write data.
- In COMP, if `div_counter_q` is not 1, the FSM stays in COMP and the counter wraps naturally.
- On an early zero-divisor exit, the result in R0 is all ones for DIV, or `op_a_i` for the other operators. With `data_ind_timing_i` = 1 the full sequence runs, and the stored flag suppresses quotient negation.
- The div-by-zero flag is written only from IDLE with `operator_i` = 2 (and `div_en_int` = 1). Otherwise it keeps its old value.

## Submodules

None. The multiplier is an inline arithmetic expression, and the divider uses the external ALU adder.

## Where it is used

It is instantiated as `multdiv_i` in `design/ibex_ex_block.v` (module `ibex_ex_block`), with `RV32M` passed through.

| Ports | Connection in `ibex_ex_block` |
|---|---|
| `clk_i`, `rst_ni`, `mult_en_i`, `div_en_i`, `mult_sel_i`, `div_sel_i`, `data_ind_timing_i`, `multdiv_ready_id_i`, `imd_val_q_i` | the block's signals of the same names |
| `operator_i`, `signed_mode_i`, `op_a_i`, `op_b_i` | `multdiv_operator_i`, `multdiv_signed_mode_i`, `multdiv_operand_a_i`, `multdiv_operand_b_i` |
| `alu_operand_a_o`, `alu_operand_b_o` | `multdiv_alu_operand_a`, `multdiv_alu_operand_b`, fed to the ALU |
| `alu_adder_ext_i`, `alu_adder_i`, `equal_to_zero_i` | `alu_adder_result_ext`, `alu_adder_result_ex_o`, `alu_is_equal_result` from the ALU |
| `imd_val_d_o`, `imd_val_we_o` | `multdiv_imd_val_d`, `multdiv_imd_val_we` |
| `multdiv_result_o`, `valid_o` | `multdiv_result`, `multdiv_valid` (the latter drives `ex_valid_o` when `multdiv_sel` is set) |

---

## Files

Edit: `ibex_multdiv_fast.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_multdiv_fast`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `mult_en_i` | in | 1 |  |
| `div_en_i` | in | 1 |  |
| `mult_sel_i` | in | 1 |  |
| `div_sel_i` | in | 1 |  |
| `operator_i` | in | 2 |  |
| `signed_mode_i` | in | 2 |  |
| `op_a_i` | in | 32 |  |
| `op_b_i` | in | 32 |  |
| `alu_adder_ext_i` | in | 34 |  |
| `alu_adder_i` | in | 32 |  |
| `equal_to_zero_i` | in | 1 |  |
| `data_ind_timing_i` | in | 1 |  |
| `imd_val_q_i` | in | 68 |  |
| `multdiv_ready_id_i` | in | 1 |  |
| `alu_operand_a_o` | out | 33 | |
| `alu_operand_b_o` | out | 33 | |
| `imd_val_d_o` | out | 68 | |
| `imd_val_we_o` | out | 2 | |
| `multdiv_result_o` | out | 32 | |
| `valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_multdiv_fast.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
