# Implement `mor1kx_rf_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_rf_cappuccino`, removed. `mor1kx_rf_cappuccino.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_rf_cappuccino` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `FEATURE_FASTCONTEXTS = "NONE"`, `OPTION_RF_CLEAR_ON_INIT = 0`, `OPTION_RF_NUM_SHADOW_GPR = 0`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `FEATURE_DEBUGUNIT = "NONE"`, `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_rf_cappuccino` is the general-purpose register file of the Cappuccino pipeline. It stores the GPRs, supplies two source operands (A and B) to the decode and execute stages, and forwards in-flight results so that those operands reflect newer destination writes according to the rules below.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| OPTION_OPERAND_WIDTH | Data width | 32 |
| OPTION_RF_ADDR_WIDTH | GPR address width | 5 |
| OPTION_RF_WORDS | Number of GPRs (need not affect behaviour) | 32 |
| OPTION_RF_CLEAR_ON_INIT | Nonzero requests zero-initialised storage | 0 |
| OPTION_RF_NUM_SHADOW_GPR | Number of shadow register sets | 0 |
| FEATURE_FASTCONTEXTS | Fast context switching | "NONE" |
| FEATURE_DEBUGUNIT | Debug unit; with the two above, enables SPR access to GPRs | "NONE" |

## Ports

- `clk`, `rst`: clock (rising edge) and active-high reset.
- `padv_decode_i`: the pipeline advances from decode to execute.
- `padv_ctrl_i`: control-stage advance. It has no effect in the graded configuration.
- `decode_valid_i`: qualifies live forwarding data for the execute outputs.
- `pipeline_flush_i`: pipeline flush.
- `fetch_rf_adr_valid_i`, `fetch_rfa_adr_i`, `fetch_rfb_adr_i`: register read request.
- `decode_rfa_adr_i`, `decode_rfb_adr_i`: source registers of the instruction in decode.
- `execute_rfd_adr_i`/`execute_rf_wb_i`, `ctrl_rfd_adr_i`/`ctrl_rf_wb_i`, `wb_rfd_adr_i`/`wb_rf_wb_i`: destination register and "will write / writes" flag per stage.
- `ctrl_alu_result_i`, `result_i`: result data from the control stage and the writeback result.
- `spr_bus_*_i`, `spr_gpr_ack_o`, `spr_gpr_dat_o`: SPR bus access.
- `decode_rfa_o`, `decode_rfb_o`, `execute_rfa_o`, `execute_rfb_o`: operands.

## Behaviour and timing contract

A and B behave identically and independently. The text below describes A; substitute the B ports for B. "Edge" means a rising edge of `clk`, and port values "at an edge" are those sampled by it.

### SPR outputs

In the graded configuration, `spr_gpr_ack_o` is constantly 1 and `spr_gpr_dat_o` is constantly 0. All SPR inputs are ignored, including for writes.

### Register writes

At every edge with `wb_rf_wb_i`=1, GPR[`wb_rfd_adr_i`] takes `result_i`. This is independent of reset, flush, advance signals and `fetch_rf_adr_valid_i`. Register 0 is ordinary and writable. Reset does not clear registers.

### Fetched value

Let F be the most recent edge with `fetch_rf_adr_valid_i`=1. The fetched value is:
- `result_i` at F, if at F `wb_rf_wb_i`=1 and `wb_rfd_adr_i` equalled `fetch_rfa_adr_i`;
- otherwise the contents of GPR[`fetch_rfa_adr_i` at F] as of F.

It is held until the next such edge. Later writes do not change it.

### Remembered writeback

A *qualifying edge* is one after F with `fetch_rf_adr_valid_i`=0, `wb_rf_wb_i`=1 and `wb_rfd_adr_i` == `decode_rfa_adr_i` (all at that edge).

### `decode_rfa_o`

This output is combinational in the current inputs and history. The first matching rule wins:

1. If `ctrl_rf_wb_i` and `ctrl_rfd_adr_i` == `decode_rfa_adr_i`: `ctrl_alu_result_i`.
2. Else, if any qualifying edge has occurred since F: `result_i` as it was at the most recent qualifying edge. This persists until the next fetch-valid edge, even if `decode_rfa_adr_i` has since changed. It also beats a matching writeback in the current cycle.
3. Else, if `wb_rf_wb_i` and `wb_rfd_adr_i` == `decode_rfa_adr_i`: current `result_i`.
4. Else: the fetched value.

`execute_rf_wb_i` does not affect this output.

### `execute_rfa_o`

Let D be the most recent edge with `padv_decode_i`=1. The first matching rule wins. All address comparisons and flags below are sampled at D.

1. **Execute dependency.** It applies if all of these hold:
   - `execute_rf_wb_i`=1 and `execute_rfd_adr_i` == `decode_rfa_adr_i` at D;
   - `pipeline_flush_i`=0 at D and at every edge since D;
   - D is not the first `padv_decode_i` edge following a flush. That is, among earlier edges having `padv_decode_i` or `pipeline_flush_i` high, the latest one did not have `pipeline_flush_i`=1.

   The output is then `ctrl_alu_result_i` if `decode_valid_i`=1 now. Otherwise it is the value `ctrl_alu_result_i` had at the most recent edge with `decode_valid_i`=1.
2. **Control dependency.** It applies if `ctrl_rf_wb_i`=1 and `ctrl_rfd_adr_i` == `decode_rfa_adr_i` at D. Flush and reset do not cancel it. The output is `result_i` if `decode_valid_i`=1 now. Otherwise it is `result_i` from the most recent edge with `decode_valid_i`=1.
3. **Writeback dependency.** It applies if `wb_rf_wb_i`=1 and `wb_rfd_adr_i` == `decode_rfa_adr_i` at D, and `rst` has not cancelled it. The output is `result_i` as sampled at D.
4. Otherwise the output is the value `decode_rfa_o` had at D.

The execute outputs therefore change after an advance edge. Under rules 1 and 2 they can also follow current inputs combinationally.

### Reset

`rst` only cancels rule 3, for both A and B. A D edge with `rst`=1 does not establish it, and a reset after D removes it until a later qualifying D. The reset's synchronous or asynchronous timing must follow the `` `OR_ASYNC_RST `` convention in `mor1kx-defines.v`. If asynchronous, cancellation is immediate when `rst` rises.

No output is forced to a reset value. `rst` does not affect any other history or rule.

## Port encodings

There are no opcodes. Addresses are unsigned GPR numbers 0–31, and all 32 are valid. Write flags are active high. Data passes through unmodified, with no arithmetic.

## Corner cases

- Simultaneous flush and advance: execute dependency is off. Control and writeback dependencies and the rule 4 value are still sampled normally.
- Consecutive flushes, or idle cycles after a flush, still suppress execute dependency for the next advance only. The advance after that behaves normally, provided there is no new flush.
- A fetch-valid edge discards any remembered writeback, even if a writeback matches `decode_rfa_adr_i` on that same edge.
- Several stages may name the same register; the priorities above resolve this.
- Values depending on never-written registers or on history that has not yet occurred are unspecified.

## Where it is used

It is instantiated once in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`). Each input connects to the CPU's correspondingly named pipeline signal (`*_o` form):

- The advance, flush and SPR signals come from pipeline control.
- Fetch addresses and their valid come from fetch.
- Decode, execute, control and writeback addresses and flags come from the respective pipeline stages.
- `result_i` is `rf_result_o`, the writeback result.
- `ctrl_alu_result_i` is `ctrl_alu_result_o`.
- `spr_bus_addr_i` is `spr_bus_addr_o[15:0]`.

---

## Files

Edit: `mor1kx_rf_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_rf_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_decode_i` | in | 1 |  |
| `padv_ctrl_i` | in | 1 |  |
| `decode_valid_i` | in | 1 |  |
| `fetch_rf_adr_valid_i` | in | 1 |  |
| `fetch_rfa_adr_i` | in | 5 |  |
| `fetch_rfb_adr_i` | in | 5 |  |
| `decode_rfa_adr_i` | in | 5 |  |
| `decode_rfb_adr_i` | in | 5 |  |
| `execute_rfd_adr_i` | in | 5 |  |
| `ctrl_rfd_adr_i` | in | 5 |  |
| `wb_rfd_adr_i` | in | 5 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `execute_rf_wb_i` | in | 1 |  |
| `ctrl_rf_wb_i` | in | 1 |  |
| `wb_rf_wb_i` | in | 1 |  |
| `result_i` | in | 32 |  |
| `ctrl_alu_result_i` | in | 32 |  |
| `pipeline_flush_i` | in | 1 |  |
| `spr_gpr_ack_o` | out | 1 | |
| `spr_gpr_dat_o` | out | 32 | |
| `decode_rfa_o` | out | 32 | |
| `decode_rfb_o` | out | 32 | |
| `execute_rfa_o` | out | 32 | |
| `execute_rfb_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_rf_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
