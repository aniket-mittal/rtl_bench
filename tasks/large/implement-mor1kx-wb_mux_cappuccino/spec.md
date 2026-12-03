# Implement `mor1kx_wb_mux_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_wb_mux_cappuccino`, removed. `mor1kx_wb_mux_cappuccino.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_wb_mux_cappuccino` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_wb_mux_cappuccino` is the writeback result selector of the Cappuccino pipeline. It chooses which result is presented to the register file: the ALU result, the load result, the SPR read data (`mfspr`) or the multiplier result. Non-multiply results appear one clock after they are presented. A multiply result is passed through from `mul_result_i` during the cycle after the multiply was indicated.

## Parameters

| Name | Meaning |
|---|---|
| `OPTION_OPERAND_WIDTH` | Width of all data inputs and of `rf_result_o`. Default 32, and graded at 32. |

## Ports

**Clock and reset**
- `clk`: clock. All sampling is on the rising edge.
- `rst`: reset input. It has **no effect** on this module's behaviour.

**Data inputs**
- `alu_result_i`: ALU result (the default source).
- `lsu_result_i`: load data from the load/store unit.
- `mul_result_i`: multiplier result. It is consumed one cycle after its `op_mul_i` indication.
- `spr_i`: data read by an `mfspr` instruction.

**Operation qualifiers (active high, one bit each)**
- `op_mul_i`: the operation is a multiply.
- `op_lsu_load_i`: the operation is a load.
- `op_mfspr_i`: the operation is a move-from-SPR.

**Output**
- `rf_result_o`: result to be written to the register file.

## Behaviour and timing contract

Define "the last edge" as the most recent rising edge of `clk`, and "sampled" as the value an input had at that edge.

`rf_result_o` is determined as follows, in priority order:

| Priority | Condition (sampled at the last edge) | `rf_result_o` during the following cycle |
|---|---|---|
| 1 | `op_mul_i` = 1 | the **current** value of `mul_result_i` (combinational; it follows any change within the cycle) |
| 2 | else `op_mfspr_i` = 1 | the **sampled** value of `spr_i` |
| 3 | else `op_lsu_load_i` = 1 | the **sampled** value of `lsu_result_i` |
| 4 | else | the **sampled** value of `alu_result_i` |

Timing consequences:
- **Non-multiply results** have a latency of one clock edge. The output holds the sampled data until the next rising edge, regardless of later input changes.
- **Multiply results** use the qualifier from the previous edge but the data from the present cycle. The value `mul_result_i` had at the edge where `op_mul_i` was sampled is irrelevant to the following cycle's output.
- **No combinational paths** exist from `alu_result_i`, `lsu_result_i`, `spr_i`, `op_mul_i`, `op_lsu_load_i`, `op_mfspr_i` or `rst` to `rf_result_o`. The only combinational input-to-output path is from `mul_result_i`, and only while the sampled `op_mul_i` is 1.
- **No handshake, enable, stall, flush or kill** exists. Every rising edge samples the inputs afresh, and the output is re-determined after every edge.
- **No "idle" value** exists. With all three qualifiers low, the output is the sampled ALU result. It is never forced to zero.

### Reset

`rst` does not clear, hold or override anything. During reset, the table above applies unchanged, including multiply selection and normal sampling on every edge. There is no defined reset value for `rf_result_o`. Before the first rising edge its value is unspecified. After any edge it is fully determined by the table, whether or not `rst` is asserted.

## Port encodings

There are no multi-bit opcodes or formats. All eight combinations of the three qualifiers are legal at the ports and are resolved by the priority above: `op_mul_i` > `op_mfspr_i` > `op_lsu_load_i` > ALU default.

Data is passed through bit for bit at full width. No arithmetic, extension, truncation or rounding is performed.

## Corner cases

- **`op_mul_i` together with `op_mfspr_i` and/or `op_lsu_load_i`:** the multiply wins, and the next cycle shows the live `mul_result_i`.
- **`op_mfspr_i` together with `op_lsu_load_i`:** `spr_i` wins.
- **Back-to-back multiplies:** in each following cycle, the output tracks `mul_result_i` as it is in that cycle.
- **Multiply followed by non-multiply:** during the cycle in which the non-multiply qualifiers are first presented, the output still shows the live `mul_result_i`. After the next edge it shows the newly sampled non-multiply source.
- **Non-multiply followed by multiply:** while `op_mul_i` is first high, before the edge, the output still shows the earlier sampled result.
- **Reset asserted at the same edge as any qualifier:** the qualifier and data are honoured normally.

## Where it is used

It is instantiated in `design/mor1kx_cpu_cappuccino.v`, module `mor1kx_cpu_cappuccino`, with the parent's `OPTION_OPERAND_WIDTH`. `clk` and `rst` are the CPU clock and reset.

| Module port | Connected parent signal |
|---|---|
| `alu_result_i` | `ctrl_alu_result_o` |
| `lsu_result_i` | `lsu_result_o` |
| `mul_result_i` | `mul_result_o` |
| `spr_i` | `mfspr_dat_o` |
| `op_mul_i` | `ctrl_op_mul_o` |
| `op_lsu_load_i` | `ctrl_op_lsu_load_o` |
| `op_mfspr_i` | `ctrl_op_mfspr_o` |
| `rf_result_o` | `rf_result_o`, which feeds `result_i` of `mor1kx_rf_cappuccino` |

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
