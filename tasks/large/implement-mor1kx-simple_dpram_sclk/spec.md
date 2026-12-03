# Implement `mor1kx_simple_dpram_sclk` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_simple_dpram_sclk`, removed. `mor1kx_simple_dpram_sclk.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_simple_dpram_sclk` is used.

It is instantiated in `design/mor1kx_dcache.v` (module `mor1kx_dcache`), `design/mor1kx_icache.v` (module `mor1kx_icache`), `design/mor1kx_rf_cappuccino.v` (module `mor1kx_rf_cappuccino`).

Graded at parameter values: `ADDR_WIDTH = 5`, `DATA_WIDTH = 32`, `CLEAR_ON_INIT = 0`, `ENABLE_BYPASS = 0` (the defaults in the header). The module only has to be correct at these values.

## Specification: `mor1kx_simple_dpram_sclk`

## Purpose

A generic simple dual-port synchronous RAM with a single clock. It has one write port and one read port, with independent addresses and enables. The read is synchronous (registered), with one cycle of latency. An optional bypass (write-through) path returns newly written data when the same address is read and written in the same cycle. The design uses it for cache data RAMs, cache tag RAMs and register-file copies.

## Parameters

| Name | Default | Graded value | Meaning |
|---|---|---|---|
| `ADDR_WIDTH` | 5 | 5 | Address width. The memory holds 2^`ADDR_WIDTH` words (32 when graded). |
| `DATA_WIDTH` | 32 | 32 | Word width in bits. |
| `CLEAR_ON_INIT` | 0 | 0 | If nonzero, every memory word is initialised to all zeros at time zero (an initial-time initialisation, not a reset). If zero, the contents are left uninitialised. |
| `ENABLE_BYPASS` | 0 | 0 | If nonzero, adds the same-address read/write bypass described below. If zero, there is no bypass logic. |

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock | `clk` | in | Single clock. All state updates on its rising edge. |
| Read | `raddr` | in | Read word address. |
| Read | `re` | in | Read enable, active high. |
| Read | `dout` | out | Read data. |
| Write | `waddr` | in | Write word address. |
| Write | `we` | in | Write enable, active high. |
| Write | `din` | in | Write data, always a full word. There are no byte enables. |

There is **no reset port**. Any reset in the surrounding test environment has no connection to this module.

## Behaviour

### State (all configurations)

| State | Size | Reset value | Update at rising `clk` |
|---|---|---|---|
| Memory array (suggested name `mem`) | 2^`ADDR_WIDTH` words of `DATA_WIDTH` bits | None. Zero at time zero only if `CLEAR_ON_INIT` is nonzero. | If `we` is 1, the word at `waddr` takes `din`. All other words hold. |
| Read data register (suggested name `rdata`) | `DATA_WIDTH` bits | None. Not initialised, even when `CLEAR_ON_INIT` is nonzero. | If `re` is 1, it takes the word at `raddr` **as it was before this clock edge**. If `re` is 0, it holds. |

- The write and read operations are independent. Neither enable gates or takes priority over the other.
- When `we` and `re` are both 1 and `waddr` equals `raddr`, `rdata` captures the **old** word (read-first), and the memory takes `din`.

### Output with `ENABLE_BYPASS` = 0 (the graded configuration)

`dout` equals `rdata` at all times. It is a registered output, with no combinational path from any input to `dout`. There is no forwarding of `din` in any case.

### Output with `ENABLE_BYPASS` nonzero (used elsewhere in the design)

Two additional registers exist, neither with a reset or initial value.

| Register | Width | Update at rising `clk` |
|---|---|---|
| `din_r` | `DATA_WIDTH` | If `re` is 1, it takes `din`, regardless of `we` or the addresses. Otherwise it holds. |
| `bypass` | 1 | If `re`, `we` and (`waddr` == `raddr`) are all true, it becomes 1. Otherwise, if `re` is 1, it becomes 0. Otherwise (`re` = 0) it holds. |

`dout` is `din_r` when `bypass` is 1, and `rdata` otherwise. This selection is combinational, from registers only.

The result is that a colliding read and write returns the new data on the next cycle. `rdata` and the memory behave exactly as in the non-bypass case.

These two registers and the selection should exist only when `ENABLE_BYPASS` is nonzero (use a conditional generate). With `ENABLE_BYPASS` = 0 they should add no state.

## Timing

- **Read:** `re` and `raddr` are sampled at edge N, and the data appears on `dout` after edge N. It stays there until the next edge at which `re` is 1.
- **Write:** `we`, `waddr` and `din` are sampled at edge N. A read of that address sampled at edge N+1 or later returns the new data, until it is overwritten.
- **Collision at edge N:** without bypass, `dout` shows the old word after edge N. With bypass, it shows the `din` value from edge N.
- There are no handshakes, wait states or busy conditions. A read and a write can both be accepted every cycle.

## Corner cases

- With `re` = 0, `dout` does not change, even if the address last read is written. This holds in both configurations.
- Changing `raddr` while `re` = 0 has no effect.
- Writing to the address last read does not change `dout` until another read is enabled.
- With `we` = 0, the values of `waddr` and `din` do not affect the memory. In bypass mode `din_r` still captures `din` whenever `re` = 1, but it is not visible unless `bypass` is set.
- All addresses from 0 to 2^`ADDR_WIDTH` − 1 are valid ordinary storage. Address 0 is not special (there is no hardwired zero register).
- Before a word has been written (with `CLEAR_ON_INIT` = 0), or before the first enabled read, the corresponding values are undefined. Do not add any reset or initialisation to the graded configuration.
- For formal equivalence, keep the structure minimal: one memory array and one read register in the graded configuration. Using the suggested names may help state matching. No formal properties or assertions are required.

## Submodules

None. The module is a leaf and should be written behaviourally so that it can be inferred as block RAM.

## Where it is used

### `design/mor1kx_dcache.v` (module `mor1kx_dcache`)

| Instance | Parameters | Port driving |
|---|---|---|
| `way_data_ram` (one per cache way) | `ADDR_WIDTH` = `WAY_WIDTH`−2, `DATA_WIDTH` = `OPTION_OPERAND_WIDTH`, `ENABLE_BYPASS` = 1 | `re` tied to 1. `raddr` and `waddr` are the low `WAY_WIDTH`−2 bits of the per-way `way_raddr[i]` and `way_waddr[i]`. `we` = `way_we[i]`, `din` = `way_din[i][31:0]`, `dout` drives `way_dout[i]`. |
| `tag_ram` | `ADDR_WIDTH` = `OPTION_DCACHE_SET_WIDTH`, `DATA_WIDTH` = `TAGMEM_WIDTH`, `ENABLE_BYPASS` = (`OPTION_DCACHE_SNOOP` != "NONE") | `re` tied to 1. `raddr` = `tag_rindex`, `waddr` = `tag_windex`, `we` = `tag_we`, `din` = `tag_din`, `dout` drives `tag_dout`. |
| Additional tag RAM, present only when `OPTION_DCACHE_SNOOP` != "NONE" | `ADDR_WIDTH` = `OPTION_DCACHE_SET_WIDTH`, `DATA_WIDTH` = `TAGMEM_WIDTH`, `ENABLE_BYPASS` = 1 | Used for snooping. See the source file for its port connections. |

### `design/mor1kx_icache.v` (module `mor1kx_icache`)

- **`way_data_ram`, one per way:** `ADDR_WIDTH` = `WAY_WIDTH`−2, `DATA_WIDTH` = `OPTION_OPERAND_WIDTH`, `ENABLE_BYPASS` = 0. `re` is tied to 1. The low `WAY_WIDTH`−2 bits of `way_raddr[i]` and `way_waddr[i]` drive the addresses. `we` = `way_we[i]`, `din` = `way_din[i][31:0]`, and `dout` drives `way_dout[i]`.
- **Tag RAM:** a further instance follows, with `dout` driving `tag_dout`, `raddr` = `tag_rindex` and `re` tied to 1. See the source file for the remaining connections and parameters.

### `design/mor1kx_rf_cappuccino.v` (module `mor1kx_rf_cappuccino`)

All instances use `ADDR_WIDTH` = `RF_ADDR_WIDTH`, `DATA_WIDTH` = `OPTION_OPERAND_WIDTH`, `CLEAR_ON_INIT` = `OPTION_RF_CLEAR_ON_INIT` and `ENABLE_BYPASS` = 0. All share the write port: `waddr` = `rf_wradr`, `we` = `rf_wren`, `din` = `rf_wrdat`.

| Instance | `raddr` | `re` | `dout` |
|---|---|---|---|
| `rfa` (operand A) | `rfa_rdad` | `rfa_rden` | `rfa_ram_o` |
| `rfb` (operand B) | `rfb_rdad` | `rfb_rden` | `rfb_ram_o` |
| `rfspr` (SPR-bus access to the GPRs) | low `RF_ADDR_WIDTH` bits of `spr_bus_addr_i` | 1 | `spr_gpr_dat_o` |

`rfspr` exists only if the debug unit or fast contexts are enabled, or `OPTION_RF_NUM_SHADOW_GPR` > 0. Otherwise `spr_gpr_dat_o` is tied to 0.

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
