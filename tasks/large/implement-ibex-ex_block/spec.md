# Implement `ibex_ex_block` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_ex_block`, removed. `ibex_ex_block.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_ex_block` is used and which submodules you can instantiate (`ibex_alu`, `ibex_multdiv_fast`, `ibex_multdiv_slow`).

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `RV32M = 1`, `RV32B = 1`, `BranchTargetALU = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_ex_block` is the execute stage datapath of the Ibex core. It contains:

- the integer/bit-manipulation ALU,
- the iterative multiplier/divider, which borrows the ALU's adder,
- a separate branch-target adder.

It multiplexes the ALU and multiplier/divider results, shares an external two-entry intermediate-value register between them, and reports when the current operation's result is valid.

The module is structural glue around two existing submodules plus a few multiplexers and one adder. It declares **no registers of its own**.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `RV32M` | Multiplier/divider implementation: 0 = none, 1 = slow iterative (`ibex_multdiv_slow`), 2 = fast, 3 = single-cycle (2 and 3 use `ibex_multdiv_fast`, which receives `RV32M`) | 1 |
| `RV32B` | Bit-manipulation extension level, passed unchanged to the ALU (0 = none, 1 = balanced, higher values = larger sets) | 1 |
| `BranchTargetALU` | 1: a dedicated adder produces `branch_target_o`. 0: `branch_target_o` is the main ALU adder result | 1 |

## Ports

**Clock and reset**
- `clk_i`: clock.
- `rst_ni`: asynchronous, active-low reset. Both are used only by the multiplier/divider.

**ALU**
- `alu_operator_i`: ALU operation code (the `ibex_pkg` ALU enum, as a plain number).
- `alu_operand_a_i`, `alu_operand_b_i`: ALU operands.
- `alu_instr_first_cycle_i`: high in the first cycle of an instruction. Used by multi-cycle ALU operations.

**Branch target adder**
- `bt_a_operand_i`, `bt_b_operand_i`: the two addends of the branch/jump target.

**Multiplier/divider**
- `multdiv_operator_i`: 0 = MULL, 1 = MULH, 2 = DIV, 3 = REM.
- `mult_en_i`, `div_en_i`: dynamic enables that control the multdiv FSM.
- `mult_sel_i`, `div_sel_i`: static decoder selects that steer the data multiplexers.
- `multdiv_signed_mode_i`: operand signedness (bit 0 for operand a, bit 1 for operand b).
- `multdiv_operand_a_i`, `multdiv_operand_b_i`: multdiv operands.
- `multdiv_ready_id_i`: the ID stage can accept the multdiv result.
- `data_ind_timing_i`: requests data-independent (constant) timing.

**Intermediate-value register** (storage is external, in the ID stage)
- `imd_val_we_o`: per-entry write enables.
- `imd_val_d_o`: write data, two 34-bit entries. **Entry 0 is bits [67:34] and entry 1 is bits [33:0]**. `imd_val_we_o[0]` belongs to entry 0, and `imd_val_we_o[1]` to entry 1.
- `imd_val_q_i`: current register contents, with the same packing.

**Results**
- `alu_adder_result_ex_o`: raw ALU adder result (used by the LSU as the address).
- `result_ex_o`: selected execution result.
- `branch_target_o`: branch/jump target address.
- `branch_decision_o`: ALU comparison outcome.
- `ex_valid_o`: the execution result is valid or final this cycle.

## Behaviour

### Unit select

An internal signal `multdiv_sel` equals `mult_sel_i OR div_sel_i` when `RV32M` is nonzero, and is constant 0 when `RV32M` is 0.

`mult_en_i` and `div_en_i` do **not** contribute to `multdiv_sel`. Every input combination is legal at this level, including both selects high, or enables high with selects low. The enables and selects are passed to the submodules exactly as received, with no gating or prioritisation here.

### Outputs

All of these are combinational in the current inputs and the submodule state. This module adds no output registers.

| Output | `multdiv_sel` = 1 | `multdiv_sel` = 0 |
|---|---|---|
| `result_ex_o` | multdiv result | ALU result |
| `imd_val_we_o` | multdiv write enables (2 bits) | ALU write enables (2 bits) |
| `imd_val_d_o[67:34]` | multdiv write data bits [67:34] | two zero bits, then ALU write data bits [63:32] |
| `imd_val_d_o[33:0]` | multdiv write data bits [33:0] | two zero bits, then ALU write data bits [31:0] |
| `ex_valid_o` | multdiv `valid_o` | 1 only if both ALU write-enable bits are 0 |

These outputs do not depend on this selection:

- `alu_adder_result_ex_o` is always the ALU's `adder_result_o`. When `multdiv_sel` is 1, the ALU itself switches its adder inputs to the multdiv-supplied operands.
- `branch_decision_o` is always the ALU's `comparison_result_o`.
- `branch_target_o`, with `BranchTargetALU` = 1, is (`bt_a_operand_i` + `bt_b_operand_i`) modulo 2^32. The carry is discarded. It is purely combinational and independent of all other inputs, including reset. With `BranchTargetALU` = 0, it equals `alu_adder_result_ex_o`, and the `bt_*` inputs are unused.

### Intermediate-value read path to the ALU

The ALU takes a 64-bit read value, made of two 32-bit entries:

- ALU read bits [63:32] = `imd_val_q_i[65:34]` (low 32 bits of entry 0).
- ALU read bits [31:0] = `imd_val_q_i[31:0]` (low 32 bits of entry 1).

Bits [67:66] and [33:32] are dropped for the ALU. The multiplier/divider receives the full 68-bit `imd_val_q_i` unchanged. The ALU sees the read value regardless of `multdiv_sel`.

## Timing

- Single-cycle ALU operations assert no intermediate write enable, so `ex_valid_o` is 1 in the same cycle.
- Multi-cycle ALU operations assert a write enable in a non-final cycle, so `ex_valid_o` is 0 in that cycle. The external register captures the data at the clock edge, and `alu_instr_first_cycle_i` tells the ALU which phase it is in.
- Multiply/divide latency and the handshake with `multdiv_ready_id_i` are determined entirely by the multdiv submodule. `ex_valid_o` follows its `valid_o` combinationally while `multdiv_sel` is 1.
- The submodule keeps its own FSM and counter state, driven by its enables and selects, even in cycles where its outputs are not selected. It must therefore be connected directly and unconditionally.

## Corner cases

- With `multdiv_sel` = 0, `ex_valid_o` ignores the multdiv `valid_o`. With `multdiv_sel` = 1, it ignores the ALU write enables.
- With `multdiv_sel` = 0, bits [67:66] and [33:32] of `imd_val_d_o` are always 0.
- Reset does not force any of this module's multiplexers or adders. During reset, outputs still follow the inputs and the (reset) submodule state.
- Illegal or unused ALU operator codes need no special handling here. Whatever `ibex_alu` produces is passed through.
- The ALU and multdiv exchange signals combinationally in both directions (operands to the ALU, adder results back). Connect them directly, with no added registers.

## Submodules

Reuse both from the read-only design. Do not reimplement them. For the formal equivalence check, it is advisable to keep the original instance naming: `alu_i` for the ALU, and `multdiv_i` inside a generate block named `gen_multdiv_slow` for the slow multdiv. Select the multdiv variant by generate on `RV32M`.

Internal nets needed:

| Net | Width |
|---|---|
| multdiv-to-ALU operands (two) | 33 each |
| extended adder result | 34 |
| ALU result, multdiv result | 32 each |
| comparison, is-equal, multdiv valid | 1 each |
| ALU imd read and write data | 64 each |
| ALU imd write enables | 2 |
| multdiv imd write data | 68 |
| multdiv imd write enables | 2 |

### `ibex_alu` (parameter `RV32B` = this module's `RV32B`)

| ALU port | Connect to |
|---|---|
| `operator_i` | `alu_operator_i` |
| `operand_a_i`, `operand_b_i` | `alu_operand_a_i`, `alu_operand_b_i` |
| `instr_first_cycle_i` | `alu_instr_first_cycle_i` |
| `imd_val_q_i` | 64-bit read value described above |
| `imd_val_we_o`, `imd_val_d_o` | ALU write enables and 64-bit write data |
| `multdiv_operand_a_i`, `multdiv_operand_b_i` | multdiv's `alu_operand_a_o`, `alu_operand_b_o` |
| `multdiv_sel_i` | `multdiv_sel` |
| `adder_result_o` | `alu_adder_result_ex_o` |
| `adder_result_ext_o` | 34-bit extended adder net |
| `result_o` | ALU result |
| `comparison_result_o` | drives `branch_decision_o` |
| `is_equal_result_o` | is-equal net |

### `ibex_multdiv_slow` (used when `RV32M` = 1; no parameter override)

`ibex_multdiv_fast`, used when `RV32M` is 2 or 3 with parameter `RV32M` passed through, has the same connections.

| Multdiv port | Connect to |
|---|---|
| `clk_i`, `rst_ni` | `clk_i`, `rst_ni` |
| `mult_en_i`, `div_en_i`, `mult_sel_i`, `div_sel_i` | the same-named inputs |
| `operator_i` | `multdiv_operator_i` |
| `signed_mode_i` | `multdiv_signed_mode_i` |
| `op_a_i`, `op_b_i` | `multdiv_operand_a_i`, `multdiv_operand_b_i` |
| `alu_adder_ext_i` | ALU `adder_result_ext_o` |
| `alu_adder_i` | `alu_adder_result_ex_o` |
| `equal_to_zero_i` | ALU `is_equal_result_o` |
| `data_ind_timing_i` | `data_ind_timing_i` |
| `multdiv_ready_id_i` | `multdiv_ready_id_i` |
| `imd_val_q_i` | `imd_val_q_i` (all 68 bits) |
| `imd_val_d_o`, `imd_val_we_o` | multdiv write data and enables |
| `alu_operand_a_o`, `alu_operand_b_o` | ALU multdiv operand inputs |
| `valid_o` | multdiv valid |
| `multdiv_result_o` | multdiv result |

## Where it is used

`design/ibex_core.v`, module `ibex_core`, instantiates it as `ex_block_i`, passing `RV32M`, `RV32B` and `BranchTargetALU` through.

| Ports | Connected to in `ibex_core` |
|---|---|
| `clk_i`, `rst_ni` | core `clk_i`, `rst_ni` |
| `alu_operator_i`, `alu_operand_a_i`, `alu_operand_b_i` | `alu_operator_ex`, `alu_operand_a_ex`, `alu_operand_b_ex` |
| `alu_instr_first_cycle_i` | `instr_first_cycle_id` |
| `bt_a_operand_i`, `bt_b_operand_i` | `bt_a_operand`, `bt_b_operand` |
| `multdiv_operator_i`, `multdiv_signed_mode_i` | `multdiv_operator_ex`, `multdiv_signed_mode_ex` |
| `multdiv_operand_a_i`, `multdiv_operand_b_i` | `multdiv_operand_a_ex`, `multdiv_operand_b_ex` |
| `mult_en_i`, `div_en_i`, `mult_sel_i`, `div_sel_i` | `mult_en_ex`, `div_en_ex`, `mult_sel_ex`, `div_sel_ex` |
| `multdiv_ready_id_i`, `data_ind_timing_i` | `multdiv_ready_id`, `data_ind_timing` |
| `imd_val_we_o`, `imd_val_d_o`, `imd_val_q_i` | `imd_val_we_ex`, `imd_val_d_ex`, `imd_val_q_ex` |
| `alu_adder_result_ex_o` | `alu_adder_result_ex` (also feeds the load/store unit's `adder_result_ex_i`) |
| `result_ex_o`, `branch_target_o` | `result_ex`, `branch_target_ex` |
| `branch_decision_o`, `ex_valid_o` | `branch_decision`, `ex_valid` |

---

## Files

Edit: `ibex_ex_block.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_ex_block`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `alu_operator_i` | in | 7 |  |
| `alu_operand_a_i` | in | 32 |  |
| `alu_operand_b_i` | in | 32 |  |
| `alu_instr_first_cycle_i` | in | 1 |  |
| `bt_a_operand_i` | in | 32 |  |
| `bt_b_operand_i` | in | 32 |  |
| `multdiv_operator_i` | in | 2 |  |
| `mult_en_i` | in | 1 |  |
| `div_en_i` | in | 1 |  |
| `mult_sel_i` | in | 1 |  |
| `div_sel_i` | in | 1 |  |
| `multdiv_signed_mode_i` | in | 2 |  |
| `multdiv_operand_a_i` | in | 32 |  |
| `multdiv_operand_b_i` | in | 32 |  |
| `multdiv_ready_id_i` | in | 1 |  |
| `data_ind_timing_i` | in | 1 |  |
| `imd_val_q_i` | in | 68 |  |
| `imd_val_we_o` | out | 2 | |
| `imd_val_d_o` | out | 68 | |
| `alu_adder_result_ex_o` | out | 32 | |
| `result_ex_o` | out | 32 | |
| `branch_target_o` | out | 32 | |
| `branch_decision_o` | out | 1 | |
| `ex_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_ex_block.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
