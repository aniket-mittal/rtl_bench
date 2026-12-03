# Implement `ibex_multdiv_slow` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_multdiv_slow`, removed. `ibex_multdiv_slow.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_multdiv_slow` is used.

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `ibex_multdiv_slow` specification

### Purpose

This is the iterative ("slow") RV32M multiply/divide unit of Ibex. It does shift-and-add multiplication (MULL, MULH) and restoring long division (DIV, REM), one bit per cycle. It has no wide adder of its own: it drives operands to the ALU adder and reads back the sum. Its 33-bit accumulator and 32-bit numerator are not stored locally. They live in an external intermediate-value register pair, reached through the `imd_val_*` ports.

### Parameters

None.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous active-low reset. |
| Control | `mult_en_i`, `div_en_i` | Dynamic enables; gate state updates. `div_en_i` also selects the result mux. |
| | `mult_sel_i`, `div_sel_i` | Static decoder selects; gate the next-state/next-value logic. |
| | `operator_i` | 0 = MULL, 1 = MULH, 2 = DIV, 3 = REM. |
| | `signed_mode_i` | Bit 0: operand A is signed. Bit 1: operand B is signed. |
| | `data_ind_timing_i` | 1 disables all early-exit shortcuts. |
| | `multdiv_ready_id_i` | The consumer accepts the result. |
| Operands | `op_a_i`, `op_b_i` | Multiplicand/dividend and multiplier/divisor. |
| ALU | `alu_adder_ext_i` | Extended adder result (34 bits). |
| | `alu_adder_i` | 32-bit adder result. |
| | `equal_to_zero_i` | ALU comparison flag, used as "divisor is zero". |
| | `alu_operand_a_o`, `alu_operand_b_o` | Adder operands. |
| Intermediate registers | `imd_val_q_i`, `imd_val_d_o`, `imd_val_we_o` | Two 34-bit external registers, flattened. Element 0 is the upper half, bits [67:34]. Element 1 is the lower half, bits [33:0]. |
| Result | `multdiv_result_o`, `valid_o` | Result and result-valid flag. |

All inputs are used live. Nothing is latched from `operator_i`, `signed_mode_i`, `op_a_i`, `op_b_i` or `data_ind_timing_i`, and any of them may change in any cycle. The module must not assume any relationship between the ALU inputs and its own ALU operands.

### State

Local registers, all asynchronously reset to 0. Keeping these names, widths and state encodings is recommended so that the formal equivalence check can match state.

| Register | Width | Role |
|---|---|---|
| `md_state_q` | 3 | FSM state (encodings below). |
| `multdiv_count_q` | 5 | Iteration counter. |
| `op_a_shift_q` | 33 | Shifted multiplicand, or the quotient during division. |
| `op_b_shift_q` | 33 | Shifted multiplier, or the absolute divisor. |
| `div_by_zero_q` | 1 | Divide-by-zero flag. |

States: 0 IDLE, 1 ABS_A, 2 ABS_B, 3 COMP, 4 LAST, 5 CHANGE_SIGN, 6 FINISH. Encoding 7 is unused.

External values:
- `accum_q` (33 bits) = `imd_val_q_i[66:34]`.
- `num_q` (32 bits) = `imd_val_q_i[31:0]`.
- Bits 67, 33 and 32 of `imd_val_q_i` are ignored.

### Derived combinational values

- `sign_a` = `op_a_i[31]` AND `signed_mode_i[0]`.
- `sign_b` = `op_b_i[31]` AND `signed_mode_i[1]`.
- `ext_a` = {`sign_a`, `op_a_i`} (33 bits). `ext_b` = {`sign_b`, `op_b_i`} (33 bits).
- `res_l` = `alu_adder_ext_i[32:0]`. `res_h` = `alu_adder_ext_i[33:1]`.
- `ge`: if `accum_q[31]` equals `op_b_shift_q[31]`, then `ge` = NOT `res_h[31]`. Otherwise `ge` = `accum_q[31]`.
- `next_rem` (32 bits) = `ge` ? `res_h[31:0]` : `accum_q[31:0]`.
- `next_quot` (33 bits) = `ge` ? (`op_a_shift_q` OR (33'd1 << `multdiv_count_q`)) : `op_a_shift_q`.

### ALU operand outputs (combinational)

These depend on `operator_i` and `md_state_q`. They do **not** depend on any enable or select signal.

Let `p` = `op_b_shift_q[0]`. Define two 33-bit partial products:
- `pp`: bit 32 = NOT(`op_a_shift_q[32]` AND `p`); bits [31:0] = `op_a_shift_q[31:0]` AND {32 copies of `p`}.
- `pp_last`: the bitwise inverse of `pp`. That is, bit 32 = `op_a_shift_q[32]` AND `p`; bits [31:0] = NOT(`op_a_shift_q[31:0]` AND replicated `p`).

| `operator_i` | state | `alu_operand_a_o` | `alu_operand_b_o` |
|---|---|---|---|
| 0 | any | `accum_q` | `pp` |
| 1 | 4 | `accum_q` | `pp_last` |
| 1 | others | `accum_q` | `pp` |
| 2, 3 | 0 | 33'h1 | {~`op_b_i`, 1'b1} |
| 2, 3 | 1 | 33'h1 | {~`op_a_i`, 1'b1} |
| 2, 3 | 2 | 33'h1 | {~`op_b_i`, 1'b1} |
| 2, 3 | 5 | 33'h1 | {~`accum_q[31:0]`, 1'b1} |
| 2, 3 | 3, 4, 6, 7 | {`accum_q[31:0]`, 1'b1} | {~`op_b_shift_q[31:0]`, 1'b1} |

### Next-value logic (combinational)

The defaults are:
- Every local register's next value equals its current value.
- `accum_d` = `accum_q`.
- `num_d` = `num_q`.
- `hold` = 0.

The table below applies **only when `mult_sel_i` OR `div_sel_i` is 1**. Otherwise the defaults stand. The behaviour is chosen by state and the current `operator_i`. The selects and enables do not have to agree with the operator.

**State 0 (IDLE).** The next count is 31 for every operator.

| op | Actions | Next state |
|---|---|---|
| 0 | `op_a_shift` ← `ext_a` << 1 (truncated to 33 bits). `accum_d` = {NOT(`sign_a` AND `op_b_i[0]`), `op_a_i` AND rep32(`op_b_i[0]`)}. `op_b_shift` ← `ext_b` >> 1 (logical, zero fill). | 4 if `data_ind_timing_i`=0 and (`ext_b` >> 1) = 0; else 3 |
| 1 | `op_a_shift` ← `ext_a`. `accum_d` = {1'b1, NOT(`sign_a` AND `op_b_i[0]`), `op_a_i[31:1]` AND rep31(`op_b_i[0]`)}. `op_b_shift` ← `ext_b` >> 1. | 3 |
| 2 | `accum_d` = all 33 bits ones. `div_by_zero` ← `equal_to_zero_i`. | 6 if `data_ind_timing_i`=0 and `equal_to_zero_i`=1; else 1 |
| 3 | `accum_d` = `ext_a`. `div_by_zero` is unchanged. | same rule as op 2 |

**State 1 (ABS_A), any operator.**
- `op_a_shift` ← 0.
- `num_d` = `sign_a` ? `alu_adder_i` : `op_a_i`.
- Next state 2.

**State 2 (ABS_B), any operator.**
- `accum_d` = {32'b0, `num_q[31]`}.
- `op_b_shift` ← {1'b0, `sign_b` ? `alu_adder_i` : `op_b_i`}.
- Next state 3.

**State 3 (COMP).** The next count is `multdiv_count_q` − 1, modulo 32, for every operator. "Count done" below means the *current* count equals 1. A current count of 0 wraps to 31 and does not count as done.

| op | Actions | Next state |
|---|---|---|
| 0 | `accum_d` = `res_l`. `op_a_shift` ← `op_a_shift_q` << 1. `op_b_shift` ← `op_b_shift_q` >> 1. | 4 if count done, or if `data_ind_timing_i`=0 and the *new* shifted `op_b` value is 0; else 3 |
| 1 | `accum_d` = `res_h`. `op_b_shift` ← `op_b_shift_q` >> 1. `op_a_shift` is held. | 4 if count done; else 3 |
| 2, 3 | `accum_d` = {`next_rem`, `num_q[n]`}, where `n` is the *decremented* count. `op_a_shift` ← `next_quot` (which uses the current count). `op_b_shift` is held. | 4 if count done; else 3 |

**State 4 (LAST).** The count and shift registers are held.

| op | `accum_d` | Next state | `hold` |
|---|---|---|---|
| 0, 1 | `res_l` | 0 | NOT `multdiv_ready_id_i` |
| 2 | `next_quot` | 5 | 0 |
| 3 | {1'b0, `next_rem`} | 5 | 0 |

**State 5 (CHANGE_SIGN).** The next state is 6.
- op 2: if (`sign_a` XOR `sign_b`) AND NOT `div_by_zero_q`, then `accum_d` = {1'b0, `alu_adder_i`}; else it is `accum_q`.
- op 3: if `sign_a`, then `accum_d` = {1'b0, `alu_adder_i`}; else it is `accum_q`.
- op 0 and 1: `accum_d` = `accum_q`.

**State 6 (FINISH), any operator.** The next state is 0 and `hold` = NOT `multdiv_ready_id_i`.

**State 7.** The next state is 0 and everything else keeps its default.

### Register update

At the rising edge, all five local registers load their next values only if (`mult_en_i` OR `div_en_i`) AND NOT `hold`. Call this term `en`. Otherwise they all hold. Reset overrides this asynchronously.

### Other outputs (all combinational)

| Output | Value |
|---|---|
| `imd_val_d_o[67:34]` | {1'b0, `accum_d`} |
| `imd_val_d_o[33:0]` | {2'b00, `num_d`} |
| `imd_val_we_o[0]` | NOT `hold`. It is **not** gated by enables or selects, so it is 1 when idle. |
| `imd_val_we_o[1]` | `en`. It is 1 in any state when an enable is high and `hold` is 0, even if no select is high. |
| `valid_o` | 1 if state = 6, or if state = 4 and `operator_i` is 0 or 1. It is independent of enables, selects and ready. |
| `multdiv_result_o` | `div_en_i` ? `accum_q[31:0]` : `alu_adder_ext_i[31:0]`. The choice depends only on `div_en_i`, not on `operator_i`. |

### Timing and handshake

These latencies assume steady inputs, selects and enables high, and ready high. They count cycles from the IDLE cycle through the `valid_o` cycle, inclusive.

| Operation | Cycles |
|---|---|
| MULL with `data_ind_timing_i`=1 | 33 (0, then 31 cycles of 3, then 4) |
| MULL with early exit | 2 to 33; it ends once the remaining multiplier bits are zero |
| MULH | always 33 |
| DIV/REM | 37 (0, 1, 2, 31 cycles of 3, then 4, 5, 6) |
| DIV/REM by zero with `data_ind_timing_i`=0 | 2 (0, 6) |

- A multiply result is presented in state 4 directly from the adder. A divide result is read in state 6 from `accum_q`.
- If ready is low in a completing cycle (state 4 for multiply, or state 6) while a select is high, then `hold`=1. Both write enables are 0, the state is retained and `valid_o` stays high. When ready rises, the FSM returns to IDLE on the next edge, provided an enable is high.
- If both selects are low, `hold`=0 and the state does not change, because the next values equal the current ones. `valid_o` still reflects the state.
- If the enables are low but a select is high, the local registers freeze. The combinational outputs, including `imd_val_d_o`, still show the computed next values, and `imd_val_we_o[0]` still follows NOT `hold`.

### Corner cases

- Changing `operator_i` mid-operation immediately changes the operand muxes, the next-value behaviour and `valid_o`. For example, switching to a multiply operator in state 4 makes `valid_o` high. State 1 or 2 can be traversed with any operator.
- `div_by_zero_q` is written only by a DIV (op 2) in IDLE with a select and `en` active. REM leaves the previous value.
- With `data_ind_timing_i`=1, divide-by-zero runs the full sequence. The `div_by_zero_q` flag suppresses quotient negation.

### Submodules

None.

### Use in the design

`design/ibex_ex_block.v` (`ibex_ex_block`) instantiates this module as `multdiv_i`, in the generate branch for the slow multiplier option (the other branch uses `ibex_multdiv_fast`). The connections are:

| Module port | Connected to |
|---|---|
| `clk_i`, `rst_ni`, `mult_en_i`, `div_en_i`, `mult_sel_i`, `div_sel_i`, `data_ind_timing_i`, `imd_val_q_i`, `multdiv_ready_id_i` | the same-named ex-block signals |
| `operator_i`, `signed_mode_i`, `op_a_i`, `op_b_i` | `multdiv_operator_i`, `multdiv_signed_mode_i`, `multdiv_operand_a_i`, `multdiv_operand_b_i` |
| `alu_adder_ext_i` | `alu_adder_result_ext` |
| `alu_adder_i` | `alu_adder_result_ex_o` |
| `equal_to_zero_i` | `alu_is_equal_result` |
| `alu_operand_a_o`, `alu_operand_b_o` | `multdiv_alu_operand_a`, `multdiv_alu_operand_b` (to the ALU) |
| `imd_val_d_o`, `imd_val_we_o` | `multdiv_imd_val_d`, `multdiv_imd_val_we` |
| `valid_o` | `multdiv_valid`, which becomes `ex_valid_o` when multdiv is selected |
| `multdiv_result_o` | `multdiv_result` |

---

## Files

Edit: `ibex_multdiv_slow.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_multdiv_slow`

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

    iverilog -g2012 -s tb -o sim public_tb.v ibex_multdiv_slow.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
