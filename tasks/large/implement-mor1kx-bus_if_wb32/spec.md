# Implement `mor1kx_bus_if_wb32` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_bus_if_wb32`, removed. `mor1kx_bus_if_wb32.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_bus_if_wb32` is used.

It is instantiated in `design/mor1kx.v` (module `mor1kx`).

Graded at parameter values: `BUS_IF_TYPE = "CLASSIC"`, `BURST_LENGTH = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_bus_if_wb32` is a bridge between a mor1kx CPU-side bus (instruction or data port: request, address, data, byte selects, write enable, burst hint) and a 32-bit Wishbone master port. In the graded configuration it performs only classic, single-cycle Wishbone accesses. Signals pass straight through, except that the strobe is forced low for the cycle following each termination (and following reset), so that consecutive accesses are separated.

## Parameters

| Parameter | Default | Graded value | Meaning |
|---|---|---|---|
| `BUS_IF_TYPE` | "CLASSIC" | "CLASSIC" | Selects the bus protocol. The strings "B3_READ_BURSTING" and "B3_REGISTERED_FEEDBACK" select burst-capable variants in the original. Any other value selects the classic behaviour. |
| `BURST_LENGTH` | 1 | 1 | Burst length for the burst variants. It has **no effect** in classic mode. |

Only the classic behaviour described below is graded.

## Ports

**Clock and reset**
- `clk`: clock; state updates on the rising edge.
- `rst`: reset, active high.

**CPU side**
- `cpu_req_i`: access request.
- `cpu_adr_i`: access address.
- `cpu_dat_i`: write data.
- `cpu_bsel_i`: byte selects.
- `cpu_we_i`: write enable.
- `cpu_burst_i`: burst hint. Unused in classic mode.
- `cpu_ack_o`: access acknowledged.
- `cpu_err_o`: access terminated with an error.
- `cpu_dat_o`: read data.

**Wishbone master side**
- Outputs: `wbm_adr_o` (address), `wbm_dat_o` (write data), `wbm_sel_o` (byte selects), `wbm_we_o` (write enable), `wbm_cyc_o` (cycle valid), `wbm_stb_o` (strobe), `wbm_cti_o` (cycle type identifier), `wbm_bte_o` (burst type extension).
- Inputs: `wbm_ack_i` (acknowledge), `wbm_err_i` (error), `wbm_dat_i` (read data), `wbm_rty_i` (retry, unused).

## Behaviour

### State

There is exactly one register, a single bit called `cycle_end` here.

| Condition | Value of `cycle_end` |
|---|---|
| `rst` asserted (highest priority) | 1 |
| otherwise, at each rising clock edge | `wbm_ack_i` OR `wbm_err_i`, as sampled at that edge |

- It is updated on every non-reset edge, with no enable and no hold condition. It is therefore 1 for a given cycle only if reset applied, or if ack or err was high at the preceding edge.
- The update does **not** depend on `cpu_req_i`, `wbm_stb_o`, `wbm_cyc_o` or `wbm_rty_i`. An ack or err that arrives while nothing is requested still sets it.
- Reset style must follow the design's convention: include `mor1kx-defines.v` (already in the header) and place its `OR_ASYNC_RST` macro in the sensitivity list after the rising clock edge, with `rst` tested first inside the block. Whether reset is asynchronous or synchronous is then determined by that macro. Do not hard-code either style.
- To help formal equivalence matching, name the register `cycle_end` and place it in a generate block labelled `classic`, selected by the `BUS_IF_TYPE` choice.

### Outputs

All outputs are combinational. Only `wbm_stb_o` depends on the register.

| Output | Function |
|---|---|
| `cpu_err_o` | `wbm_err_i` |
| `cpu_ack_o` | `wbm_ack_i` |
| `cpu_dat_o` | `wbm_dat_i`, all 32 bits, not masked on error |
| `wbm_adr_o` | `cpu_adr_i`, all 32 bits, low two bits unchanged |
| `wbm_dat_o` | `cpu_dat_i` |
| `wbm_sel_o` | `cpu_bsel_i`, any pattern including 0 |
| `wbm_we_o` | `cpu_we_i`, not gated by the request |
| `wbm_cyc_o` | `cpu_req_i` |
| `wbm_stb_o` | `cpu_req_i` AND NOT `cycle_end` |
| `wbm_cti_o` | constant 0 (3'b000, classic cycle) |
| `wbm_bte_o` | constant 0 (2'b00) |

## Timing

- Request, address, data and select signals reach the Wishbone side with zero latency. Ack, error and read data return to the CPU with zero latency.
- When `cpu_req_i` rises while `cycle_end` is 0, `wbm_stb_o` rises in the same cycle.
- In a cycle where `wbm_ack_i` or `wbm_err_i` is high, `wbm_stb_o` is not affected by that input in the same cycle. In the next cycle it is low, even if `cpu_req_i` stays high, while `wbm_cyc_o` stays high with `cpu_req_i`.
- If ack and err are both low at that next edge, the strobe can be high again in the cycle after it. A continuous request with a promptly responding slave therefore has a one-cycle strobe gap between accesses.
- After reset is released, `cycle_end` remains 1 until the first rising edge with `rst` low. At that edge it takes the value of `wbm_ack_i` OR `wbm_err_i`.

## Corner cases

- If ack or err is held high for several consecutive cycles, `wbm_stb_o` stays low from the second of those cycles through the first cycle after they drop. `cpu_ack_o` and `cpu_err_o` keep mirroring the inputs throughout.
- `cpu_ack_o` and `cpu_err_o` are never gated: not by request, strobe, `cycle_end` or reset. Both can be high at once.
- During reset, `wbm_cyc_o` still follows `cpu_req_i`, and all other pass-through outputs keep working. `wbm_stb_o` is low whenever `cycle_end` holds its reset value of 1. With a synchronous reset this takes effect only after a clock edge.
- `wbm_rty_i` and `cpu_burst_i` affect nothing.
- Dropping `cpu_req_i` immediately drops both `wbm_cyc_o` and `wbm_stb_o`. No access is remembered.

## Submodules

None.

## Where it is used

`design/mor1kx.v` (module `mor1kx`) instantiates it as the instruction-bus bridge `ibus_bridge`:

| Module port | Connection |
|---|---|
| `clk`, `rst` | core `clk`, `rst` |
| `cpu_adr_i` | `ibus_adr_o` |
| `cpu_dat_i` | all zeros (width `OPTION_OPERAND_WIDTH`) |
| `cpu_req_i` | `ibus_req_o` |
| `cpu_bsel_i` | 4'b1111 |
| `cpu_we_i` | 0 |
| `cpu_burst_i` | `ibus_burst_o` |
| `cpu_err_o`, `cpu_ack_o` | `ibus_err_i`, `ibus_ack_i` |
| `cpu_dat_o` | `ibus_dat_i`, instruction-width bits |
| all `wbm_*` ports | the corresponding `iwbm_*` signals of the core |

In this instance `BUS_IF_TYPE` is set from `IBUS_WB_TYPE`. `BURST_LENGTH` is 4 or 8 when the instruction cache is enabled (`FEATURE_INSTRUCTIONCACHE` not "NONE") and `OPTION_ICACHE_BLOCK_WIDTH` is 4 or 5 respectively, and 1 otherwise. The same file also contains a further template for this module following the instruction-bus one; consult it for the data-side connections. These instance settings do not change the graded configuration above.

---

## Files

Edit: `mor1kx_bus_if_wb32.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_bus_if_wb32`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `cpu_adr_i` | in | 32 |  |
| `cpu_dat_i` | in | 32 |  |
| `cpu_req_i` | in | 1 |  |
| `cpu_bsel_i` | in | 4 |  |
| `cpu_we_i` | in | 1 |  |
| `cpu_burst_i` | in | 1 |  |
| `wbm_err_i` | in | 1 |  |
| `wbm_ack_i` | in | 1 |  |
| `wbm_dat_i` | in | 32 |  |
| `wbm_rty_i` | in | 1 |  |
| `cpu_err_o` | out | 1 | |
| `cpu_ack_o` | out | 1 | |
| `cpu_dat_o` | out | 32 | |
| `wbm_adr_o` | out | 32 | |
| `wbm_stb_o` | out | 1 | |
| `wbm_cyc_o` | out | 1 | |
| `wbm_sel_o` | out | 4 | |
| `wbm_we_o` | out | 1 | |
| `wbm_cti_o` | out | 3 | |
| `wbm_bte_o` | out | 2 | |
| `wbm_dat_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_bus_if_wb32.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
