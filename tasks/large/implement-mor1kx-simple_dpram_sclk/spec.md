# Implement `mor1kx_simple_dpram_sclk` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_simple_dpram_sclk`, removed. `mor1kx_simple_dpram_sclk.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_simple_dpram_sclk` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_dcache.v` (module `mor1kx_dcache`), `design/mor1kx_icache.v` (module `mor1kx_icache`), `design/mor1kx_rf_cappuccino.v` (module `mor1kx_rf_cappuccino`).

Graded at parameter values: `ADDR_WIDTH = 5`, `DATA_WIDTH = 32`, `CLEAR_ON_INIT = 0`, `ENABLE_BYPASS = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_simple_dpram_sclk` is a single-clock, simple dual-port RAM with one write port and one independent read port with a registered (synchronous) read. The design uses it for cache data and tag storage and for register-file copies. It behaves as a memory of 2^ADDR_WIDTH words, each DATA_WIDTH bits wide.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `ADDR_WIDTH` | Address width. Depth is 2^ADDR_WIDTH words. | 5 (32 words) |
| `DATA_WIDTH` | Word width. | 32 |
| `CLEAR_ON_INIT` | Nonzero: every memory word is zero at the start of simulation (power-up initialisation, not a reset). Zero: initial contents are undefined. It does not define an initial value for `dout`. | 0 |
| `ENABLE_BYPASS` | Selects what a read returns when it collides with a write to the same address. Zero: old data. Nonzero: new data (write-through). | 0 |

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock | `clk` | in | All activity occurs on its rising edge. |
| Read | `raddr` | in | Read address. |
| Read | `re` | in | Read enable, active high. |
| Write | `waddr` | in | Write address. |
| Write | `we` | in | Write enable, active high. |
| Write | `din` | in | Write data. |
| Read | `dout` | out | Read data. |

There is no reset port, and there are no handshake, stall or byte-enable signals.

## Behaviour and timing contract

**Write.** At a rising edge of `clk` where `we` is 1, the whole word at address `waddr` becomes the value of `din`. When `we` is 0, no memory word changes. A written word keeps its value until that address is written again.

**Read.** At a rising edge where `re` is 1, a read of address `raddr` is performed. Its result appears on `dout` after that edge (one cycle of latency) and stays there until the next edge where `re` is 1.

**Output timing.** `dout` changes only as a result of a rising edge with `re` equal to 1. There is no combinational path from any input to `dout`. Changes on `raddr`, `waddr`, `din` or `we` between edges have no immediate effect.

**Hold.** At an edge where `re` is 0, `dout` keeps its previous value. This applies even if `we` is 1 and `waddr` equals the address last read, or equals the current `raddr`. A later write never updates previously read data on `dout`; a new read is required.

**Read value, no collision.** If, at the read edge, `we` is 0 or `waddr` differs from `raddr`, `dout` takes the contents of address `raddr` as established by all writes at earlier edges.

**Read value, collision** (`re` = 1, `we` = 1 and `waddr` = `raddr` at the same edge). The write always takes effect in memory.
- With `ENABLE_BYPASS` = 0 (the graded configuration), `dout` takes the **old** contents of that address, from before this edge's write. A read at any later edge returns the new data.
- With `ENABLE_BYPASS` nonzero, `dout` takes the value `din` had at that edge. It holds this value while `re` stays 0, regardless of later changes on `din` or later writes. The next read edge is evaluated afresh by these same rules.

**Throughput.** A read and a write can both be accepted on every cycle, back to back, with no restrictions. A read at the edge immediately after a write to the same address returns the newly written data in either configuration.

**Reset and initial state.** Nothing resets `dout` or the memory contents. `dout` has no defined value before the first edge with `re` = 1.

## Port encodings

`re` and `we` are plain active-high enables. All address values from 0 to 2^ADDR_WIDTH − 1 are legal. Data is stored and returned bit for bit, with no arithmetic or interpretation. Address 0 is an ordinary writable location, with no hard-wired zero.

## Corner cases

- Reading a never-written address with `CLEAR_ON_INIT` = 0 gives undefined data. With `CLEAR_ON_INIT` nonzero it gives zero.
- A read and a write to different addresses at the same edge are fully independent.
- Consecutive writes to one address: the most recent one wins.
- With `re` held at 1 and `raddr` constant, `dout` re-reads every cycle. A write to that address therefore shows on `dout` one edge later with bypass disabled, or right after the write edge with bypass enabled.
- With both enables at 0, nothing observable changes.

## Where it is used

| File (module) | Use | Inputs and configuration |
|---|---|---|
| `design/mor1kx_dcache.v` (`mor1kx_dcache`) | Per-way data RAMs | `raddr` and `waddr` are the way's read and write word addresses, `we` is the way write enable, `din` is the way write data, `re` is tied to 1. Bypass enabled. |
| same | Tag RAM | `raddr` = `tag_rindex`, `waddr` = `tag_windex`, `we` = `tag_we`, `din` = `tag_din`, `re` = 1. Bypass is enabled when snooping is configured. |
| same | Additional snoop tag RAM (present when snooping is configured) | Bypass enabled. |
| `design/mor1kx_icache.v` (`mor1kx_icache`) | Per-way data RAMs | Way read and write addresses, way write enable and way write data; `re` = 1. Bypass disabled. |
| same | Tag RAM | Read at the tag read index, with `re` = 1. |
| `design/mor1kx_rf_cappuccino.v` (`mor1kx_rf_cappuccino`) | Register-file copies for operands A and B | Each has its own read address and read enable. Both share the register-file write address, write enable and write data. Bypass disabled; clear-on-init follows `OPTION_RF_CLEAR_ON_INIT`. |
| same | SPR-bus read copy (present with the debug unit, fast contexts or shadow GPRs) | `raddr` comes from the low bits of `spr_bus_addr_i`, `re` = 1, and the write port is shared as above. Bypass disabled. |

---

## Files

Edit: `mor1kx_simple_dpram_sclk.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_simple_dpram_sclk`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `raddr` | in | 5 |  |
| `re` | in | 1 |  |
| `waddr` | in | 5 |  |
| `we` | in | 1 |  |
| `din` | in | 32 |  |
| `dout` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_simple_dpram_sclk.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
