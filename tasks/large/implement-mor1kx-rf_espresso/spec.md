# Implement `mor1kx_rf_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_rf_espresso`, removed. `mor1kx_rf_espresso.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_rf_espresso` is used and which submodules you can instantiate (`mor1kx_simple_dpram_sclk`).

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## mor1kx_rf_espresso: specification

## Purpose

This is the general-purpose register file of the mor1kx "espresso" and "pronto espresso" CPU pipelines. It provides two synchronous read ports (A and B) and one write port. It also has a "last write" forwarding path: when the most recently written register number equals the register number latched for a read port, that port outputs the saved write data instead of the RAM output.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_RF_ADDR_WIDTH` | Width of register addresses. Storage depth is 2 to this power. | 5 |
| `OPTION_RF_WORDS` | Nominal register count. It has no effect on this module's logic. | 32 |
| `OPTION_OPERAND_WIDTH` | Width of register data | 32 |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk` | All state updates on its rising edge |
| | `rst` | Active-high reset |
| Write | `rf_we_i` | Write strobe |
| | `rfd_adr_i` | Destination register number, used as the write address |
| | `result_i` | Write data |
| Read | `rf_re_i` | Read strobe. It latches the read and destination addresses and reads both RAMs. |
| | `rfa_adr_i` | Port A register number |
| | `rfb_adr_i` | Port B register number |
| Outputs | `rfa_o` | Port A operand |
| | `rfb_o` | Port B operand |

## Submodules

Use two instances of `mor1kx_simple_dpram_sclk`, one per read port. **Name the instances `rfa` and `rfb`**, because the parent CPU modules refer to their internal memory arrays hierarchically.

Parameters for both instances:
- `ADDR_WIDTH` = `OPTION_RF_ADDR_WIDTH`
- `DATA_WIDTH` = `OPTION_OPERAND_WIDTH`
- `ENABLE_BYPASS` = 0

| RAM port | Instance `rfa` | Instance `rfb` |
|---|---|---|
| `clk` | `clk` | `clk` |
| `raddr` | `rfa_adr_i` | `rfb_adr_i` |
| `re` | port A read enable (below) | port B read enable (below) |
| `dout` | port A RAM data | port B RAM data |
| `waddr` | `rfd_adr_i` | `rfd_adr_i` |
| `we` | `rf_we_i` | `rf_we_i` |
| `din` | `result_i` | `result_i` |

Both RAMs receive identical writes, so their contents stay the same.

With bypass disabled, the expected RAM behaviour is as follows. The read data is registered and updates only on a clock edge where `re` is high. A simultaneous read and write of the same address returns the old contents. The RAM has no reset. (I could not open the RAM source while writing this, so confirm these points against the file.)

## Behaviour

### State in this module

| Register (suggested name) | Width | Reset value | Update when not in reset |
|---|---|---|---|
| `rfa_r` | address | 0 | Loads `rfa_adr_i` when `rf_re_i` is 1, otherwise holds |
| `rfb_r` | address | 0 | Loads `rfb_adr_i` when `rf_re_i` is 1, otherwise holds |
| `rfd_last` | address | 0 | Loads `rfd_adr_i` when `rf_we_i` is 1, otherwise holds |
| `result_last` | data | 0 | Loads `result_i` when `rf_we_i` is 1, otherwise holds |

Reset has priority over the load conditions. Every clocked block uses a sensitivity list of the rising edge of `clk` followed by the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v`, with `rst` tested first inside the block. This keeps the reset style (synchronous or asynchronous) consistent with the rest of the design.

The original also holds some state that never affects any output or RAM control:
- a latched copy of `rfd_adr_i`, loaded on `rf_re_i` and reset to 0 (named `rfd_r`);
- one sticky "using last" flag per read port (`rfa_o_using_last`, `rfb_o_using_last`), reset to 0. A clear flag loads "match AND NOT read enable", which is always 0 given the read enable below. A set flag clears when the read enable is 1.

These are unobservable and may be omitted.

### Combinational logic

- Match A is true when `rfd_last` equals `rfa_r`. Match B is true when `rfd_last` equals `rfb_r`. Both compare the full address width, using registered values only.
- `rfa_o` is `result_last` if match A, otherwise port A RAM data.
- `rfb_o` is `result_last` if match B, otherwise port B RAM data.
- The port A read enable is `rf_re_i` OR (match A AND NOT `rf_re_i`), which equals `rf_re_i` OR match A.
- The port B read enable is likewise `rf_re_i` OR match B.
- The RAM write enable is `rf_we_i`, unqualified.

There is no combinational path from any input to `rfa_o` or `rfb_o`, apart from the effect of `rst` on the registers if the reset is configured as asynchronous. The outputs are combinational selections between registered values.

## Timing

- **Read:** with `rf_re_i` high in cycle N, the new addresses and RAM data are visible in cycle N+1.
- **Write:** with `rf_we_i` high in cycle N, `result_last` and `rfd_last` hold the new values in N+1, and the RAM location is updated at the same edge.
- **Read and write of the same register in one cycle:** the RAM returns old data, but in N+1 the match is true, so the output shows the new `result_i`.
- **Later write to the register being held:** if `rf_we_i` writes the register number in `rfa_r` or `rfb_r` while `rf_re_i` is low, the output shows the new data from the next cycle through forwarding.
- **Forced re-read while matched:** every edge with a match reads that RAM even when `rf_re_i` is low. The read uses the **current input** `rfa_adr_i` or `rfb_adr_i`, not the latched address. The RAM output can therefore change to an unrelated register's contents while `rfa_r` or `rfb_r` is unchanged.
- **Match ending:** suppose a write to a different register changes `rfd_last` while `rf_re_i` is low. At that edge the old match is still true, so the RAM is read at the current read-address input, returning pre-write contents for that address. From the next cycle the output shows that RAM data. It equals the previously forwarded value only if the input address still points to the held register and the RAM already contained that value. Do not "correct" this by re-reading at the latched address or by adding extra holding logic.
- There is no handshake and no stall output.

## Corner cases

- Register 0 is not special. It can be written, read and forwarded like any other register.
- Immediately after reset, both matches are true (all addresses are 0), so both outputs are 0, whatever RAM location 0 contains. This lasts until a write or read changes the comparison.
- The forwarding condition does not depend on whether any write has occurred since reset.
- RAM writes and reads are **not** gated by `rst`. A write during reset updates the RAM, while `rfd_last` and `result_last` stay at 0. A read during reset (`rf_re_i` high or a match) still updates the RAM output register, while `rfa_r` and `rfb_r` stay at 0.
- The RAM contents and RAM output registers are never cleared by reset.
- Ports A and B are fully independent apart from the shared write port and `rf_re_i`. Both may forward at once.
- `rf_we_i` and `rf_re_i` may take any combination in any cycle.

## Where it is used

Both parents pass all three parameters through, name the instance `mor1kx_rf_espresso`, and connect `clk` and `rst` directly. `rfa_o` and `rfb_o` drive the CPU's operand nets of the same names.

| Module port | In `design/mor1kx_cpu_espresso.v` (`mor1kx_cpu_espresso`) | In `design/mor1kx_cpu_prontoespresso.v` (`mor1kx_cpu_prontoespresso`) |
|---|---|---|
| `rf_we_i` | `rf_we_o` | `rf_we_o` |
| `rf_re_i` | `fetch_advancing_o` | `fetch_rf_re_o` |
| `rfd_adr_i` | `decode_rfd_adr_o` | `decode_rfd_adr_o` |
| `rfa_adr_i` | `fetch_rfa_adr_o` | `fetch_rfa_adr_o` |
| `rfb_adr_i` | `fetch_rfb_adr_o` | `fetch_rfb_adr_o` |
| `result_i` | `rf_result_o` | `rf_result_o` |

Both parents also contain debug accessors. `get_gpr` returns `rf_result_o` while `rf_we_o` is high, and otherwise reads the `mem` array of instance `rfa`. The simulation-only task `set_gpr` writes the `mem` arrays of both `rfa` and `rfb`.

---

## Files

Edit: `mor1kx_rf_espresso.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_rf_espresso`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `rfd_adr_i` | in | 5 |  |
| `rfa_adr_i` | in | 5 |  |
| `rfb_adr_i` | in | 5 |  |
| `rf_we_i` | in | 1 |  |
| `rf_re_i` | in | 1 |  |
| `result_i` | in | 32 |  |
| `rfa_o` | out | 32 | |
| `rfb_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_rf_espresso.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
