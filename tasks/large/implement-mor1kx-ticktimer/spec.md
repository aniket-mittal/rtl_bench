# Implement `mor1kx_ticktimer` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_ticktimer`, removed. `mor1kx_ticktimer.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_ticktimer` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_ctrl_cappuccino.v` (module `mor1kx_ctrl_cappuccino`), `design/mor1kx_ctrl_espresso.v` (module `mor1kx_ctrl_espresso`), `design/mor1kx_ctrl_prontoespresso.v` (module `mor1kx_ctrl_prontoespresso`).

## Purpose

`mor1kx_ticktimer` is the OpenRISC 1000 tick timer. It provides two 32-bit software-visible registers, the Tick Timer Mode Register (TTMR) and the Tick Timer Count Register (TTCR). Both are accessed over the SPR bus and continuously exported as outputs. TTCR counts clock cycles according to a mode field in TTMR, and a pending-interrupt flag in TTMR is set when the count matches a programmed period.

## Parameters

None.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Rising-edge clock; active-high reset |
| Register view | `spr_ttmr_o` | Current TTMR value |
| | `spr_ttcr_o` | Current TTCR value |
| SPR bus in | `spr_access_i` | This unit is selected |
| | `spr_we_i` | The access is a write |
| | `spr_addr_i` | SPR address |
| | `spr_dat_i` | Write data |
| SPR bus out | `spr_bus_ack` | Access acknowledge |
| | `spr_dat_o` | Read data |

## Port encodings

### Address decode

Only the SPR offset field of `spr_addr_i` is compared, using the `SPR_OFFSET` macro on both `spr_addr_i` and the register address constants from the project defines (the low 11 bits, `spr_addr_i[10:0]`). The group bits above the offset are ignored.

| Register | Address constant | Nominal address | Offset |
|---|---|---|---|
| TTMR | `OR1K_SPR_TTMR_ADDR` | 0x5000 | 0 |
| TTCR | `OR1K_SPR_TTCR_ADDR` | 0x5001 | 1 |

A register is *addressed* when `spr_access_i` = 1 and the offset matches. It is *written* at a rising edge when it is addressed and `spr_we_i` = 1.

### TTMR fields (`spr_ttmr_o`)

| Bits | Field |
|---|---|
| 31:30 | Mode |
| 29 | Interrupt enable (IE) |
| 28 | Interrupt pending (IP) |
| 27:0 | Time period |

| Mode | Counting behaviour of TTCR |
|---|---|
| 00 | Disabled: holds |
| 01 | Restart: increments; on a match, goes to 0 |
| 10 | One-shot: increments; on a match, holds |
| 11 | Continuous: increments always, including on a match |

*Match* means `spr_ttcr_o[27:0]` == `spr_ttmr_o[27:0]`. TTCR bits 31:28 do not take part.

## Behaviour and timing contract

### Combinational outputs

- `spr_bus_ack` = `spr_access_i`, in the same cycle, for any address, for reads and writes alike. There are no wait states.
- `spr_dat_o` equals `spr_ttmr_o` when TTMR is addressed, `spr_ttcr_o` when TTCR is addressed, and 0 otherwise (not selected, or any other offset). It does not depend on `spr_we_i`. During a write cycle it shows the old value.

### Registered outputs

`spr_ttmr_o` and `spr_ttcr_o` change only through clock edges or reset. Every decision at an edge uses the values these outputs and the inputs had just before that edge.

**TTMR after an edge, in priority order:**
1. Under reset, it is 0.
2. If TTMR is written, it takes all 32 bits of `spr_dat_i`. Bit 28 is taken from the data, so software can set or clear IP. A simultaneous match does not override this.
3. Else, if there is a match and IE = 1, bit 28 becomes 1 and all other bits are unchanged. This is independent of mode, including mode 00.
4. Otherwise it is unchanged. IP is sticky: only a TTMR write or reset clears it.

**TTCR after an edge, in priority order:**
1. Under reset, it is 0.
2. If TTCR is written, it takes `spr_dat_i`, in any mode, overriding clear and increment.
3. Else it follows the mode table, using the current mode and match: clear to 0, hold, or add 1. The increment is over all 32 bits and wraps from 0xFFFFFFFF to 0.

Writes take effect on the outputs one cycle later. Back-to-back writes are each honoured. The match-driven IP set is also visible one cycle after the cycle in which the match is seen.

### Reset

Both registers reset to 0. Follow the project's reset convention for sequential logic (the `OR_ASYNC_RST` macro from `mor1kx-defines.v` in the sensitivity list, with `rst` tested first). `spr_bus_ack` and `spr_dat_o` are not gated by `rst`: they remain the combinational functions above.

## Corner cases

- After reset, TTCR and the period are both 0, so a match is true. Mode is 00 and IE is 0, so nothing changes.
- A TTMR write in the same cycle does not affect that edge's TTCR behaviour, which uses the old TTMR.
- A TTCR write in the same cycle as a match does not prevent IP from being set (if IE = 1 in the current TTMR).
- Mode 10 stopped on a match resumes counting once the match is no longer true (after a TTCR or period write), provided the mode is still 10.
- Mode 01 with period 0 and TTCR[27:0] = 0 keeps TTCR at 0.
- If TTCR starts above the period, it keeps counting until its low 28 bits next equal the period.
- `spr_we_i` with `spr_access_i` = 0, or with a non-matching offset, writes nothing. Counting and IP setting continue regardless.

## Where it is used

It is instantiated in `design/mor1kx_ctrl_cappuccino.v` (`mor1kx_ctrl_cappuccino`), `design/mor1kx_ctrl_espresso.v` (`mor1kx_ctrl_espresso`) and `design/mor1kx_ctrl_prontoespresso.v` (`mor1kx_ctrl_prontoespresso`), when the timer feature is enabled.

- `spr_we_i`, `spr_addr_i` and `spr_dat_i` come from the control unit's SPR write strobe, SPR address and write data, sourced from `mtspr` or the debug unit.
- `spr_access_i` is the tick-timer group select in cappuccino, and is tied to 1 in espresso and prontoespresso.
- The control unit uses `spr_ttmr_o[28]`, qualified by its own conditions, to raise the tick timer exception.

---

## Files

Edit: `mor1kx_ticktimer.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_ticktimer`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `spr_access_i` | in | 1 |  |
| `spr_we_i` | in | 1 |  |
| `spr_addr_i` | in | 16 |  |
| `spr_dat_i` | in | 32 |  |
| `spr_ttmr_o` | out | 32 | |
| `spr_ttcr_o` | out | 32 | |
| `spr_bus_ack` | out | 1 | |
| `spr_dat_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_ticktimer.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
