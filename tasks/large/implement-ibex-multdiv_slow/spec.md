# Implement `ibex_multdiv_slow` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_multdiv_slow`, removed. `ibex_multdiv_slow.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_multdiv_slow` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_multdiv_slow` is the iterative RV32M multiply/divide unit of Ibex. It computes MUL, MULH*, DIV* and REM* over many cycles. It has no wide adder of its own: it drives operands to the main ALU adder and uses the returned sum in the same cycle. Working values are kept in external registers reached through `imd_val_*`.

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous active-low reset |
| Control | `mult_en_i`, `div_en_i` | Dynamic enables |
| | `mult_sel_i`, `div_sel_i` | Static decoder selects |
| | `operator_i`, `signed_mode_i`, `data_ind_timing_i` | Operation, operand signedness, constant-time mode |
| Operands | `op_a_i`, `op_b_i` | Multiplicand/dividend, multiplier/divisor |
| ALU | `alu_operand_a_o`, `alu_operand_b_o` | Adder operands |
| | `alu_adder_ext_i`, `alu_adder_i`, `equal_to_zero_i` | 34-bit sum, 32-bit sum, ALU zero/equal flag |
| External storage | `imd_val_q_i`, `imd_val_d_o`, `imd_val_we_o` | Two 34-bit words (word 0 in bits [33:0] of this description's *low* half is defined below), next values, write enables |
| Completion | `valid_o`, `multdiv_ready_id_i`, `multdiv_result_o` | Result valid, consumer ready, result |

In the 68-bit buses, the **accumulator word** is bits [67:34] and the **dividend word** is bits [33:0]. `imd_val_we_o[0]` is the accumulator word's enable. `imd_val_we_o[1]` is the dividend word's enable. Below, ACC means `imd_val_q_i[66:34]` (33 bits) and DVD means `imd_val_q_i[31:0]`. Bits 67, 33 and 32 of `imd_val_q_i` are ignored.

## Port encodings

| `operator_i` | Operation |
|---|---|
| 0 | MULL (low product) |
| 1 | MULH (high product) |
| 2 | DIV (quotient) |
| 3 | REM (remainder) |

`signed_mode_i[0]` makes `op_a_i` signed, and `signed_mode_i[1]` makes `op_b_i` signed. Define sa = `op_a_i[31]` & `signed_mode_i[0]` and sb = `op_b_i[31]` & `signed_mode_i[1]`. The 33-bit extended operands are EA = {sa, `op_a_i`} and EB = {sb, `op_b_i`}.

## Behaviour and timing contract

### Advancing and stalling

"Selected" means `mult_sel_i | div_sel_i`. "Enabled" means `mult_en_i | div_en_i`. The two selects, and the two enables, are interchangeable except where `multdiv_result_o` uses `div_en_i`.

A **stall** is a cycle that is selected, has `multdiv_ready_id_i`=0, and is either a Done cycle, or a Final cycle with `operator_i` 0 or 1.

The operation **advances** at a rising edge only if it is selected, enabled and not stalled. Otherwise its position and all history below are retained. Dropping select or enable pauses the operation; it does not abort it. Only reset aborts.

### Operation timeline

Each cycle has one position. All decisions use the inputs of the current cycle, including `operator_i`, which may differ from the value at the start. The position changes only on advancing edges. After reset it is Start.

- **Start:**
  - With operator 0, the next cycle is Final if `data_ind_timing_i`=0 and EB[32:1]=0. Otherwise it is an Iteration.
  - With operator 1, the next cycle is an Iteration.
  - With operator 2 or 3, the next cycle is Done if `data_ind_timing_i`=0 and `equal_to_zero_i`=1. Otherwise it is Prep-A.
- **Prep-A**, then **Prep-B**, then Iteration, one advance each, for any operator.
- **Iteration:** at most 31 per operation. The 31st is always followed by Final. With operator 0 and `data_ind_timing_i`=0, Final also follows as soon as the multiplier/divisor term (below), shifted right by one, is zero.
- **Final:** with operator 0 or 1, the next cycle is Start. With operator 2 or 3, it is Sign.
- **Sign**, then **Done**, for any operator.
- **Done:** the next cycle is Start.

Unstalled full latency, counting the Start cycle as cycle 0:
- A multiply reaches Final in cycle 32, or as early as cycle 1 for MULL early exit.
- A divide has Final in cycle 34 and Done in cycle 36.
- A zero divisor without constant timing reaches Done in cycle 1.

A new operation can start in the cycle immediately after completion.

### Values that depend on history

Both are 33 bits, 0 after reset, persist across operations, and change only on advancing edges, as listed.

**Multiplicand/quotient term (MQ):**
- Start with operator 0 gives 2·EA mod 2^33. Start with operator 1 gives EA.
- Prep-A gives 0.
- Iteration with operator 0 doubles it mod 2^33.
- Iteration with operator 2 or 3 ORs in GE·2^p.
- All other advances leave it unchanged.

**Multiplier/divisor term (MD):**
- Start with operator 0 or 1 gives EB logically shifted right by 1.
- Prep-B gives {0, sb ? `alu_adder_i` : `op_b_i`}.
- Iteration with operator 0 or 1 shifts it logically right by 1.
- All other advances leave it unchanged.

p = 31 minus the number of Iteration advances since the latest Start advance.

GE is the divide comparison. If `imd_val_q_i[65]` equals MD[31], GE = NOT `alu_adder_ext_i[32]`; otherwise GE = `imd_val_q_i[65]`. The new remainder NR is GE ? `alu_adder_ext_i[32:1]` : ACC[31:0].

ZD is the value of `equal_to_zero_i` at the latest Start advance with operator 2 (REM starts do not affect it). It is 0 after reset.

### ALU operands (combinational, independent of select, enable and ready)

For operators 0 and 1, `alu_operand_a_o` = ACC. Let T = MQ[31:0] AND (MD[0] replicated 32 times), and t = MQ[32] & MD[0]. Then `alu_operand_b_o` = {~t, T}. The exception is operator 1 in a Final cycle, which gives {t, ~T}. This applies in every position, including Start (using retained terms).

For operators 2 and 3:

| Position | `alu_operand_a_o` | `alu_operand_b_o` |
|---|---|---|
| Start | 33'd1 | {~`op_b_i`, 1} |
| Prep-A | 33'd1 | {~`op_a_i`, 1} |
| Prep-B | 33'd1 | {~`op_b_i`, 1} |
| Iteration, Final, Done | {ACC[31:0], 1} | {~MD[31:0], 1} |
| Sign | 33'd1 | {~ACC[31:0], 1} |

### `imd_val_d_o` (combinational)

Bit 67 and bits [33:32] are always 0.

Bits [31:0] equal DVD, except in a selected Prep-A cycle, where they are sa ? `alu_adder_i` : `op_a_i`.

Bits [66:34] equal ACC when not selected. When selected:

| Position | Operator 0 | Operator 1 | Operator 2 | Operator 3 |
|---|---|---|---|---|
| Start | {~(sa & `op_b_i[0]`), `op_a_i` AND `op_b_i[0]`} | {1, ~(sa & `op_b_i[0]`), `op_a_i[31:1]` AND `op_b_i[0]`} | all ones | EA |
| Prep-A | ACC | ACC | ACC | ACC |
| Prep-B | {32'b0, DVD[31]} | same | same | same |
| Iteration | `alu_adder_ext_i[32:0]` | `alu_adder_ext_i[33:1]` | {NR, DVD[p−1]} | {NR, DVD[p−1]} |
| Final | `alu_adder_ext_i[32:0]` | `alu_adder_ext_i[32:0]` | MQ OR GE·2^p | {0, NR} |
| Sign | ACC | ACC | (sa≠sb and ZD=0) ? {0,`alu_adder_i`} : ACC | sa ? {0,`alu_adder_i`} : ACC |
| Done | ACC | ACC | ACC | ACC |

("AND `op_b_i[0]`" means every bit is ANDed with that bit.)

### Other outputs (combinational)

- `imd_val_we_o[0]` = NOT stall. It is therefore 1 even when idle, unselected or disabled.
- `imd_val_we_o[1]` = enabled AND NOT stall. It does not require select.
- `valid_o` = 1 in any Done cycle, and in a Final cycle with `operator_i` 0 or 1. It does not depend on select, enable or ready.
- `multdiv_result_o` = `div_en_i` ? `imd_val_q_i[65:34]` : `alu_adder_ext_i[31:0]`.

## Corner cases

- Reset immediately forces Start and clears MQ, MD, ZD. So `valid_o`=0, while the other outputs remain the Start-position functions of the inputs. External storage is not cleared by this module.
- `valid_o` with ready high but enable low does not advance, so the position persists.
- Sign handling and ZD use the Sign-cycle operands and signedness, with ZD from the Start advance.
- Operator changes mid-operation follow the tables above literally. For example, switching to operator 2 or 3 during a multiply's Iteration goes through Final to Sign.
- The module relies on the supplied adder values. It never adds or checks them itself.

## Where it is used

`design/ibex_ex_block.v` (module `ibex_ex_block`) instantiates it when the slow multiplier option of `RV32M` is chosen.
- Enables, selects, operator, signed mode, operands, `data_ind_timing_i`, `multdiv_ready_id_i` and `imd_val_q_i` come from the execute block's inputs (driven by the decode stage).
- `alu_adder_ext_i`, `alu_adder_i` and `equal_to_zero_i` come from the ALU's extended adder result, adder result and equality result. The ALU adder takes this module's operands.
- `valid_o` feeds the execute-valid logic.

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
