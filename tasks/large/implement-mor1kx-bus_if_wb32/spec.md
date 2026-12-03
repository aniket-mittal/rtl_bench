# Implement `mor1kx_bus_if_wb32` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_bus_if_wb32`, removed. `mor1kx_bus_if_wb32.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_bus_if_wb32` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx.v` (module `mor1kx`).

Graded at parameter values: `BUS_IF_TYPE = "CLASSIC"`, `BURST_LENGTH = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_bus_if_wb32` bridges the mor1kx CPU's simple request/acknowledge bus to a 32-bit Wishbone master port. In classic mode it performs only single, non-burst Wishbone cycles. Almost every signal passes straight through. The one piece of history-dependent behaviour is that the strobe is forced low for the cycle following a termination (ack or error) or reset.

## Parameters

| Parameter | Meaning |
|---|---|
| `BUS_IF_TYPE` | Selects the bus protocol flavour. Graded value: `"CLASSIC"`. The design also defines `"B3_READ_BURSTING"` and `"B3_REGISTERED_FEEDBACK"`; any other string means classic. The burst flavours are not graded. |
| `BURST_LENGTH` | Burst length in words, relevant only to the burst flavours. Graded value: 1. It has no effect in classic mode. |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `rst` | Rising-edge clock; active-high reset |
| CPU request | `cpu_req_i`, `cpu_adr_i`, `cpu_dat_i`, `cpu_bsel_i`, `cpu_we_i` | Access request, byte address, write data, byte enables, write flag |
| CPU burst hint | `cpu_burst_i` | Burst request; unused in classic mode |
| CPU response | `cpu_ack_o`, `cpu_err_o`, `cpu_dat_o` | Completion, bus error, read data |
| Wishbone master outputs | `wbm_cyc_o`, `wbm_stb_o`, `wbm_adr_o`, `wbm_dat_o`, `wbm_sel_o`, `wbm_we_o`, `wbm_cti_o`, `wbm_bte_o` | Standard Wishbone B3 master signals |
| Wishbone inputs | `wbm_ack_i`, `wbm_err_i`, `wbm_dat_i`, `wbm_rty_i` | Slave termination, error, read data, retry (unused) |

## Behaviour and timing contract

### Combinational pass-throughs

These have zero latency and hold in every cycle, including during reset and when no request is active. None of them is gated, masked or held.

| Output | Value |
|---|---|
| `wbm_adr_o` | `cpu_adr_i` (all 32 bits, low two bits not cleared) |
| `wbm_dat_o` | `cpu_dat_i` |
| `wbm_sel_o` | `cpu_bsel_i` |
| `wbm_we_o` | `cpu_we_i` |
| `wbm_cyc_o` | `cpu_req_i` |
| `cpu_ack_o` | `wbm_ack_i` |
| `cpu_err_o` | `wbm_err_i` |
| `cpu_dat_o` | `wbm_dat_i` (not zeroed on error, write or idle) |
| `wbm_cti_o` | constant `3'b000` |
| `wbm_bte_o` | constant `2'b00` |

### `wbm_stb_o`

`wbm_stb_o` equals `cpu_req_i`, except that it is forced to 0 when blocked. It depends combinationally on the current `cpu_req_i`.

It is blocked during the whole interval after a rising edge of `clk` at which `rst`, `wbm_ack_i` or `wbm_err_i` was 1, up to the next rising edge. Each rising edge re-evaluates this condition from the values at that edge:

- A termination affects `wbm_stb_o` one cycle later. It does not affect it in the same cycle: during the ack or error cycle itself, `wbm_stb_o` may still be 1.
- Consecutive cycles with ack or error keep the strobe blocked in each following cycle.
- After one edge with `rst`, `wbm_ack_i` and `wbm_err_i` all 0, the block is released.

### Reset

Reset style must follow the project's `OR_ASYNC_RST` macro from `mor1kx-defines.v`, used in the usual way in the clocked event control alongside `posedge clk`.

- If the macro makes reset asynchronous, `wbm_stb_o` also goes to 0 immediately when `rst` rises, without waiting for a clock edge. It stays 0 while `rst` is 1, and after release until the first rising edge at which `rst` is 0. That edge then applies the ack/error rule above.
- If the macro is empty, reset acts only at rising edges, as described above.

In both cases, the cycle following the last edge that sampled `rst` = 1 has `wbm_stb_o` = 0.

Reset affects no other output. In particular, `wbm_cyc_o`, `cpu_ack_o` and `cpu_err_o` keep following their inputs during reset.

## Port encodings

- `wbm_cti_o` = `000` means a Wishbone classic cycle. The other CTI codes (`010` incrementing, `111` end of burst) are never driven in classic mode.
- `wbm_bte_o` = `00` means linear. It is always this value here.
- `cpu_we_i` = 1 is a write and 0 is a read.
- Each bit of `cpu_bsel_i` enables one byte lane. All 16 values pass through unchanged.

## Corner cases

- `wbm_ack_i` or `wbm_err_i` with `cpu_req_i` = 0, or while the strobe is blocked, is still forwarded to the CPU outputs and still blocks the strobe in the next cycle.
- Simultaneous `wbm_ack_i` and `wbm_err_i`: both are forwarded, with no priority between them.
- `wbm_rty_i` has no effect on any output or on later behaviour.
- `cpu_burst_i` has no effect.
- `wbm_cyc_o` stays high across back-to-back requests while `cpu_req_i` stays high, even in cycles where `wbm_stb_o` is blocked.
- Dropping `cpu_req_i` drops `wbm_cyc_o` and `wbm_stb_o` in the same cycle. No request is remembered.
- A new request with no blocking event at the preceding edge strobes in the same cycle.

## Where it is used

`design/mor1kx.v` (module `mor1kx`) instantiates it as the instruction-bus bridge `ibus_bridge`:

- `BUS_IF_TYPE` comes from `IBUS_WB_TYPE`.
- `BURST_LENGTH` is derived from the instruction cache configuration (4, 8 or 1).
- `cpu_adr_i`, `cpu_req_i` and `cpu_burst_i` come from `ibus_adr_o`, `ibus_req_o` and `ibus_burst_o`.
- `cpu_dat_i` is zero, `cpu_we_i` is 0 and `cpu_bsel_i` is `4'b1111`.
- The `wbm_*_i` inputs come from the external `iwbm_*_i` pins.

The same file also has a corresponding data-bus bridge instance, fed by the CPU's data-bus signals and the external `dwbm_*` pins. The block must therefore handle writes and arbitrary byte selects.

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
