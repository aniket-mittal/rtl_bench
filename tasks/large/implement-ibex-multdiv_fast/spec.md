# Implement `ibex_multdiv_fast` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_multdiv_fast`, removed. `ibex_multdiv_fast.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_multdiv_fast` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`).

Graded at parameter values: `RV32M = 2` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_multdiv_fast` is the multi-cycle RV32M multiply/divide unit of the Ibex execute stage. Multiplication accumulates 16×16 partial products. Division is radix-2 restoring long division that borrows the external ALU adder. Partial results are kept in an external two-word, 34-bit-per-word intermediate register, read on `imd_val_q_i` and written through `imd_val_d_o`/`imd_val_we_o`.

## Parameters

`RV32M` (integer) selects the multiplier flavour. Only `RV32M = 2` (fast multiplier, 3 or 4 steps) is graded and described here.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous active-low reset |
| Control | `mult_en_i`, `div_en_i` | Let a multiply or divide progress |
| Selects | `mult_sel_i`, `div_sel_i` | `div_sel_i` steers output muxes; `mult_sel_i` has no effect |
| Operation | `operator_i`, `signed_mode_i`, `op_a_i`, `op_b_i` | Opcode, signedness, operands (a = multiplicand/dividend, b = multiplier/divisor) |
| ALU | `alu_operand_a_o`, `alu_operand_b_o`, `alu_adder_ext_i`, `alu_adder_i`, `equal_to_zero_i` | Adder operands out; adder results and zero flag in |
| Timing | `data_ind_timing_i` | Disables the divide-by-zero shortcut |
| Intermediate | `imd_val_q_i`, `imd_val_d_o`, `imd_val_we_o` | Word 0 is bits [67:34], word 1 is bits [33:0]; `we[0]`/`we[1]` write word 0/1 |
| Result | `multdiv_ready_id_i`, `multdiv_result_o`, `valid_o` | Consumer ready, result, completion flag |

## Port encodings

`operator_i`: 0 = MULL (low product), 1 = MULH (high product), 2 = DIV, 3 = REM.
`signed_mode_i[0]`: a is signed. `signed_mode_i[1]`: b is signed.

Below, W0 = `imd_val_q_i[67:34]` (34 bits) and W1 = `imd_val_q_i[31:0]`. `imd_val_q_i[33:32]` is ignored. `sa` = `signed_mode_i[0]` & `op_a_i[31]`; `sb` = `signed_mode_i[1]` & `op_b_i[31]`. AL/AH and BL/BH are the low/high 16-bit halves of the operands.

## Behaviour and timing contract

### Sequencing and handshake

Multiply and divide each have their own, fully independent position (step number) within an operation. Both start at step 0.

- A multiply **advances** at a rising edge if `mult_en_i`=1, unless it is in a final step with `multdiv_ready_id_i`=0.
- A divide advances likewise with `div_en_i`.
- After an advancing final step, the next step is 0, so operations can run back to back.
- Without advancing, the position and all remembered history are unchanged. Dropping an enable only pauses; there is no flush or kill.
- All inputs are used live in each step; operands and opcode are not latched at the start.

All outputs are combinational in the current inputs, the two positions, and the divide history described below. Output values follow the current positions **whether or not** any enable or select is asserted.

### Common outputs

- `valid_o` = 1 exactly when the multiply is in a final step or the divide is in its final step (OR of both). It is independent of enables, selects and ready.
- `imd_val_we_o[1]` = the divide-enable condition: `div_en_i`, forced 0 when the divide is in its final step and ready=0.
- `imd_val_we_o[0]` = `imd_val_we_o[1]` OR (`mult_en_i`, forced 0 when the multiply is in a final step and ready=0).
- `imd_val_d_o[67:34]` = the divide word if `div_sel_i`=1, else the multiply word (both defined below).
- `multdiv_result_o` = W0[31:0] if `div_sel_i`=1, else bits [31:0] of the multiply word (combinational).
- `imd_val_d_o[33:32]` = 0. `imd_val_d_o[31:0]` = W1, except in divide step 2, where it is `sb` ? `alu_adder_i` : `op_b_i`.

### Multiply word

In each step P is the low 34 bits of (x × y + addend). x and y are 16-bit halves extended to 17-bit signed values: zero-extended unless a sign is listed, in which case that sign is the 17th bit.

| Step | x (sign) | y (sign) | 34-bit addend | Multiply word | Final? |
|---|---|---|---|---|---|
| 0 | AL | BL | 0 | P | no |
| 1 | AL | BH (`sb`) | zero-extended W0[31:16] | `operator_i`=0: {2'b00, P[15:0], W0[15:0]}; else P | no |
| 2, `operator_i`=0 | AH (`sa`) | BL | zero-extended W0[31:16] | {2'b00, P[15:0], W0[15:0]} | yes |
| 2, `operator_i`≠0 | AH (`sa`) | BL | W0 | P | no (go to 3) |
| 3 (any operator) | AH (`sa`) | BH (`sb`) | W0[33:16], upper 16 bits filled with (`signed_mode_i`≠0 & W0[33]) | P | yes |

So with a correctly connected intermediate register, MULL is valid in the 3rd cycle and MULH in the 4th (2 and 3 cycles after the first).

### Divide

`alu_operand_a_o` is 33'h000000001 except in steps 3–34, where it is {W0[31:0], 1'b1}. `alu_operand_b_o` is {~V, 1'b1}, with V given below.

| Step | V | Divide word (34 bits) |
|---|---|---|
| 0 | `op_b_i` | `operator_i`=2: all ones; else {2'b00, `op_a_i`} |
| 1 | `op_a_i` | W0 |
| 2 | `op_b_i` | {33'b0, bit 31 of the dividend magnitude} |
| 3–33 | W1 | {1'b0, new remainder[31:0], dividend magnitude bit (33 − step)} |
| 34 | W1 | `operator_i`=2: {2'b00, quotient}; else {2'b00, new remainder} |
| 35 | W0[31:0] | negate ? {2'b00, `alu_adder_i`} : W0 |
| 36 (final) | `op_b_i` | W0 |

- **Step order:** 0, 1, …, 36. Exception: if the advancing step 0 sees `equal_to_zero_i`=1 and `data_ind_timing_i`=0 (any operator), the next step is 36. Normally `valid_o` rises in the 37th cycle (36 after the first); with the shortcut, in the 2nd.
- **Dividend magnitude:** the value of (`sa` ? `alu_adder_i` : `op_a_i`) at the advancing step 1 of this operation. In step 2 it is the stored value, not the live input.
- **Compare decision** (steps 3–34, current cycle): if W0[31] = W1[31], it is NOT `alu_adder_ext_i[32]`; otherwise it is W0[31]. New remainder = decision ? `alu_adder_ext_i[32:1]` : W0[31:0].
- **Quotient** (in step 34): bit 0 is the current decision. Bit j, for j = 31…1, is the decision at the advancing step (34 − j) of this operation.
- **Negate** (step 35): if `operator_i`=2, (`sa` XOR `sb`) AND NOT zflag; otherwise `sa`. Here zflag means the value of `equal_to_zero_i` at the most recent advancing divide step 0 that had `operator_i`=2. That may be from an earlier operation; it is 0 if none since reset. Step-0 cycles with other operators do not change it.

### Reset

`rst_ni`=0 asynchronously returns both positions to step 0 and clears all divide history. Outputs are not forced: they show step-0 behaviour for the current inputs. Therefore `valid_o`=0, and the write enables follow `div_en_i` and `mult_en_i` as above.

## Corner cases

- `operator_i` 2 or 3 during a multiply behaves like MULH. 0 or 1 during a divide behaves like REM (only the value 2 selects quotient behaviour).
- Changing `operator_i` while a multiply waits in step 2 changes `valid_o` immediately. If it then advances with a nonzero operator, it goes to step 3.
- Both enables may be high; both positions advance independently, and `div_sel_i` alone picks the word 0 data.
- A finished operation stalled by ready=0 keeps `valid_o`=1 even if its enable drops.
- With real arithmetic, divide by zero gives quotient all ones and remainder = dividend, with or without the shortcut. Signed overflow (−2³¹ / −1) wraps naturally.
- The module must not assume any relation among `alu_adder_i`, `alu_adder_ext_i`, `equal_to_zero_i` and its own ALU operands. `alu_adder_ext_i[33]` and `[0]` are unused.

## Where it is used

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`). Enables, selects, operator, signed mode, operands, `data_ind_timing_i` and `multdiv_ready_id_i` come from the execute block's inputs (driven by decode/ID). `alu_adder_ext_i`, `alu_adder_i` and `equal_to_zero_i` come from the ALU's extended adder result, adder result and equality result. The ALU adds the two operands this module supplies. `imd_val_q_i` comes from the intermediate-value registers outside the execute block. `valid_o` contributes to `ex_valid_o`.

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
