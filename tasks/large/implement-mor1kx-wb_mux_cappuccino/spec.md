# Implement `mor1kx_wb_mux_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_wb_mux_cappuccino`, removed. `mor1kx_wb_mux_cappuccino.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_wb_mux_cappuccino` is used.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_wb_mux_cappuccino` is the write-back stage result multiplexer of the cappuccino mor1kx pipeline. It selects which execution-unit result becomes the value written to the register file. The ALU, load/store and SPR-read results are captured into a register at the clock edge. The multiplier result is passed through combinationally in the following cycle, because the multiplier delivers its result one cycle later (in write-back).

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Width of all data buses | 32 |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `rst` | Rising-edge clock. `rst` is present in the interface but has **no effect** on this module. |
| Data inputs | `alu_result_i` | ALU result (default source) |
| | `lsu_result_i` | Load data from the load/store unit |
| | `mul_result_i` | Multiplier result, used combinationally (not registered here) |
| | `spr_i` | Data read by a move-from-SPR instruction |
| Operation selects | `op_mfspr_i` | Current instruction is a move-from-SPR |
| | `op_lsu_load_i` | Current instruction is a load |
| | `op_mul_i` | Current instruction is a multiply |
| Output | `rf_result_o` | Result to be written to the register file |

## Behaviour

### State

There are two registers. Both update on **every** rising edge of `clk`. There is no enable, no stall condition and no reset (neither synchronous nor asynchronous).

1. **Captured result** (`OPTION_OPERAND_WIDTH` bits). Its next value is chosen by strict priority:

   | Priority | Condition | Next value |
   |---|---|---|
   | 1 | `op_mfspr_i` = 1 | `spr_i` |
   | 2 | otherwise, `op_lsu_load_i` = 1 | `lsu_result_i` |
   | 3 | otherwise | `alu_result_i` |

   `op_mul_i` does not affect this register. It still captures according to the table when `op_mul_i` is 1.

2. **Delayed multiply flag** (1 bit). Its next value is `op_mul_i`, unconditionally.

### Output

`rf_result_o` is combinational:

- If the delayed multiply flag is 1, `rf_result_o` equals the **current-cycle** `mul_result_i`.
- Otherwise, `rf_result_o` equals the captured result register.

All values are passed through at full width, with no extension or modification.

## Timing

- **Non-multiply operations:** the selects and data sampled at clock edge N appear on `rf_result_o` during the cycle after edge N. The latency is one cycle.
- **Multiply:** `op_mul_i` sampled at edge N makes `rf_result_o` follow `mul_result_i` combinationally throughout the cycle after edge N. If `mul_result_i` changes within that cycle, the output changes with it. The value of `mul_result_i` before edge N is irrelevant.
- The output holds nothing beyond one cycle. Each edge overwrites both registers.
- There is no handshake.

## Corner cases

- **Multiple selects asserted together** (illegal in the real pipeline, but it occurs in random testing):
  - If `op_mul_i` was 1 at the last edge, the multiply path wins at the output, regardless of `op_mfspr_i` and `op_lsu_load_i` at that edge.
  - Among the others, `op_mfspr_i` beats `op_lsu_load_i`.
- **No select asserted:** the ALU result is captured.
- **Reset:** asserting `rst` neither clears nor freezes anything. Both registers keep updating from the inputs during reset, and the output behaves exactly as when `rst` = 0. Do not add a reset branch, as it would cause mismatches.
- **Power-up:** neither register has a defined initial value, and no initial values should be added. Both become defined after the first clock edge.
- Only `op_mul_i` is delayed for output selection. The current-cycle values of `op_mul_i`, `op_lsu_load_i` and `op_mfspr_i` never affect `rf_result_o` combinationally.

## Submodules

None. The module is self-contained. It includes `mor1kx-defines.v` through the header but needs no definitions from it.

Any formal-verification-only assertions are not required.

## Where it is used

It is instantiated once in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), with `OPTION_OPERAND_WIDTH` passed through from the CPU.

| Port | Driven by / connected to |
|---|---|
| `clk`, `rst` | CPU clock and reset |
| `alu_result_i` | `ctrl_alu_result_o` (ALU result registered into the control stage) |
| `lsu_result_i` | `lsu_result_o` (load/store unit) |
| `mul_result_i` | `mul_result_o` (execute-stage ALU/multiplier output) |
| `spr_i` | `mfspr_dat_o` (control unit SPR read data) |
| `op_mul_i` | `ctrl_op_mul_o` |
| `op_lsu_load_i` | `ctrl_op_lsu_load_o` |
| `op_mfspr_i` | `ctrl_op_mfspr_o` |
| `rf_result_o` | `rf_result_o`, which feeds the `result_i` input of `mor1kx_rf_cappuccino` (register-file write data) |

---

## Files

Edit: `mor1kx_wb_mux_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_wb_mux_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `alu_result_i` | in | 32 |  |
| `lsu_result_i` | in | 32 |  |
| `mul_result_i` | in | 32 |  |
| `spr_i` | in | 32 |  |
| `op_mul_i` | in | 1 |  |
| `op_lsu_load_i` | in | 1 |  |
| `op_mfspr_i` | in | 1 |  |
| `rf_result_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_wb_mux_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
