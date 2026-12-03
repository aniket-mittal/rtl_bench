# Implement `mor1kx_dmmu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_dmmu`, removed. `mor1kx_dmmu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_dmmu` is used and which submodules you can instantiate (`mor1kx_true_dpram_sclk`).

It is instantiated in `design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`).

Graded at parameter values: `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_OPERAND_WIDTH = 32`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_dmmu` is the data MMU of the mor1kx load/store unit. It holds a direct-mapped data TLB in two synchronous RAMs, one of "match" words and one of "translate" words. It:

- translates a virtual data address to a physical address,
- reports TLB miss, page fault and cache-inhibit, and
- gives the SPR bus read and write access to the TLB entries.

It also has an optional hardware page-table reload engine, which is **disabled in the graded configuration**.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FEATURE_DMMU_HW_TLB_RELOAD` | `"ENABLED"` selects hardware TLB reload and huge-page support. Any other value disables both. | `"NONE"` |
| `OPTION_OPERAND_WIDTH` | Data, address and TLB word width | 32 |
| `OPTION_DMMU_SET_WIDTH` | log2 of the number of TLB sets (TLB RAM address width) | 6 (64 sets) |
| `OPTION_DMMU_WAYS` | Number of TLB ways | 1 |

Everything below describes the graded configuration. The behaviour with `"ENABLED"` is not graded and is not specified here.

A local constant for the way-index width is 1 when `OPTION_DMMU_WAYS` < 2, otherwise 2. It is therefore **1** here.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Clock; active-high reset |
| Lookup | `enable_i` | DMMU enable. It has no effect on any behaviour in this configuration. |
| | `virt_addr_i` | Virtual address used to index the TLB RAMs (the lookup address, one cycle ahead) |
| | `virt_addr_match_i` | Virtual address compared with the RAM output and used for the page offset (the current cycle's address) |
| | `phys_addr_o` | Translated address |
| | `cache_inhibit_o` | Cache-inhibit attribute of the hit entry |
| Access type | `op_store_i`, `op_load_i`, `supervisor_mode_i` | Current access and privilege level |
| Status | `tlb_miss_o`, `pagefault_o` | Miss and permission fault |
| HW reload | `tlb_reload_req_o`, `tlb_reload_addr_o` | Page-table fetch request and address (idle here) |
| | `tlb_reload_busy_o`, `tlb_reload_pagefault_o` | Reload status (idle here) |
| | `tlb_reload_ack_i`, `tlb_reload_data_i`, `tlb_reload_pagefault_clear_i` | Reload responses and fault clear (ignored here) |
| SPR bus | `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | SPR request |
| | `spr_bus_dat_o`, `spr_bus_ack_o` | SPR read data and acknowledge |

## TLB word formats

**Match word:**
- Bits [31:13] are the virtual page number (8 KiB pages).
- Bit [0] is valid.
- All other bits are stored and readable over SPR but do not affect lookup.

**Translate word:**

| Bits | Meaning |
|---|---|
| [31:13] | Physical page number |
| [9] | Supervisor write enable (SWE) |
| [8] | Supervisor read enable (SRE) |
| [7] | User write enable (UWE) |
| [6] | User read enable (URE) |
| [1] | Cache inhibit |

Other bits are only stored and read back.

## SPR decode (combinational)

| Signal | Condition |
|---|---|
| group select | `spr_bus_addr_i[15:11]` == 1 |
| match-RAM select | `spr_bus_stb_i`, and group select, and `spr_bus_addr_i[10:9]` != 0, and `spr_bus_addr_i[7]` == 0 |
| translate-RAM select | the same, but with `spr_bus_addr_i[7]` == 1 |
| way index | `spr_bus_addr_i[8]` (1 bit; bit 10 does not take part in way selection with 1 way) |
| set index | `spr_bus_addr_i[5:0]` |

Bit 6 and, apart from the nonzero test, bits [10:9] are ignored. For example, addresses with bits [10:9] = 01, 10 or 11 all alias to the same RAM entry.

A **DMMUCR select** exists structurally but is constant 0 in this configuration. There is no readable or writable DMMUCR: an access to its address (group 1, bits [10:0] = 0) is acknowledged, writes nothing and reads 0.

### RAM port A (SPR access and normal lookup)

- **Match RAM address:** the set index when match-RAM select is true, otherwise `virt_addr_i[18:13]` (in general `virt_addr_i[13+OPTION_DMMU_SET_WIDTH-1:13]`).
- **Translate RAM address:** the same rule, using translate-RAM select. The two address muxes are independent, so while one RAM serves SPR, the other still follows `virt_addr_i`. The select does not depend on `spr_bus_we_i` or the way index.
- **Write enable (way 0):** the corresponding RAM select AND `spr_bus_we_i`, and only when the way index is 0. When the way index is 1, nothing is written (see the reload registers below).
- **Write data:** `spr_bus_dat_i`.

RAM writes are not blocked by `rst`. An SPR write during reset still updates the RAM.

## Lookup outputs (combinational)

Let M and T be the current port-A read data of the match and translate RAMs.

**hit** = (M[31:13] == `virt_addr_match_i[31:13]`) AND M[0].

| Output / internal permission | hit | no hit |
|---|---|---|
| `tlb_miss_o` | 0 | 1 |
| `phys_addr_o` | {T[31:13], `virt_addr_match_i[12:0]`} | {8'h00, `virt_addr_match_i[23:0]`} |
| URE, UWE, SRE, SWE | T[6], T[7], T[8], T[9] | all 0 |
| `cache_inhibit_o` | T[1] | 0 |

Note the no-hit physical address: the top 8 bits are zero and bits [23:0] pass through. It is not the full virtual address.

Huge pages are never matched in this configuration.

**`pagefault_o`:**
- If `supervisor_mode_i`: (`op_store_i` AND NOT SWE) OR (`op_load_i` AND NOT SRE).
- Otherwise: (`op_store_i` AND NOT UWE) OR (`op_load_i` AND NOT URE).

It is not gated by `enable_i` or `tlb_miss_o`. So on a miss, any load or store raises `pagefault_o`. With neither op it is 0. With both ops set, the two terms are ORed.

The lookup uses whatever M and T currently hold, even if that read was an SPR access (SPR set index, or write data).

## Reload outputs and registers

- `tlb_reload_busy_o` is constant 0, and `tlb_reload_pagefault_o` is constant 0.
- `tlb_reload_req_o` and `tlb_reload_addr_o` are registers loaded with 0 on every rising `clk` edge, unconditionally (no dependence on `rst` and no asynchronous reset).

The original also has these internal registers, each loaded with 0 on every rising `clk` edge in the same unconditional way. Keep them, with these names, to help equivalence checking:

| Register | Role |
|---|---|
| `tlb_reload_pagefault` | `tlb_miss_o` starts as the inverse of this bit and is forced to 0 on a hit. It is effectively "miss = not hit". |
| `tlb_reload_huge` | Used only for the port-B write enables |
| `dtlb_match_reload_we`, `dtlb_trans_reload_we` | Reload write strobes |
| `dtlb_match_reload_din`, `dtlb_trans_reload_din` (32 bits) | Reload write data |

How the strobes connect:
- Each port-A write enable is first the matching reload strobe (0 or 1). It is then **overridden** by (RAM select AND `spr_bus_we_i`) when the way index equals the way number.
- Each port-A write data is the reload data if that RAM's reload strobe is set, otherwise `spr_bus_dat_i`.

A register `dmmucr` (32 bits) is likewise loaded with 0 on every rising `clk` edge.

## SPR sequential logic and read data

The following registers use `posedge clk` plus the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v` in the sensitivity list. All reset to 0 when `rst` is high.

| Register | Next value when not in reset |
|---|---|
| `spr_bus_ack` | `spr_bus_stb_i` AND group select |
| `dtlb_match_spr_cs_r` | match-RAM select |
| `dtlb_trans_spr_cs_r` | translate-RAM select |
| `dmmucr_spr_cs_r` | DMMUCR select (always 0) |
| `spr_way_idx_r` (1 bit) | way index (`spr_bus_addr_i[8]`), loaded every cycle |

**`spr_bus_ack_o`** (combinational) = `spr_bus_ack` AND current `spr_bus_stb_i` AND current group select.

**`spr_bus_dat_o`** (combinational), in priority order:
1. If `dtlb_match_spr_cs_r`: match RAM port-A read data of way `spr_way_idx_r`.
2. Else if `dtlb_trans_spr_cs_r`: translate RAM port-A read data of way `spr_way_idx_r`.
3. Else if `dmmucr_spr_cs_r`: `dmmucr`.
4. Else 0.

It is not gated by the current `spr_bus_stb_i` or address.

With 1 way, `spr_way_idx_r` = 1 indexes out of range. To reproduce the original, declare the RAM outputs as an unpacked array of `OPTION_DMMU_WAYS` words and index it directly with `spr_way_idx_r`. Do not clamp the index or force the result to 0.

## Timing

- **Lookup:** `virt_addr_i` is sampled at a clock edge. In the following cycle, the outputs compare that entry with the then-current `virt_addr_match_i`. Changes to `virt_addr_match_i`, the op signals or `supervisor_mode_i` act combinationally.
- **SPR access:** a request in cycle N gives `spr_bus_ack_o` and read data in cycle N+1. The ack appears only if strobe and a group-1 address are still present in N+1. While they are held, the ack stays high.
- **SPR write:** the RAM is written at the edge ending each cycle in which the write enable is true. The ack plays no part in this.
- **Reset:** it clears only the SPR registers in the table above (and, through the unconditional zero loads, nothing depends on it elsewhere). RAM contents and RAM read registers are not reset.

## Submodules

Reuse `mor1kx_true_dpram_sclk` from the design, with `ADDR_WIDTH` = `OPTION_DMMU_SET_WIDTH` and `DATA_WIDTH` = `OPTION_OPERAND_WIDTH`. It is a true dual-port synchronous RAM with registered read data; check its file for the exact read-during-write behaviour.

Instantiate two per way, inside a generate loop labelled `dtlb` over the ways, with instance names `dtlb_match_regs` and `dtlb_translate_regs`. Both `clk_a` and `clk_b` connect to `clk`.

| Pin | `dtlb_match_regs` | `dtlb_translate_regs` |
|---|---|---|
| `addr_a` | match RAM address | translate RAM address |
| `we_a` | match port-A write enable for this way | translate port-A write enable for this way |
| `din_a` | match port-A write data | translate port-A write data |
| `dout_a` | M | T |
| `addr_b` | `virt_addr_i[29:24]` (`[24+OPTION_DMMU_SET_WIDTH-1:24]`) | same |
| `we_b` | `dtlb_match_reload_we` AND `tlb_reload_huge` | `dtlb_trans_reload_we` AND `tlb_reload_huge` |
| `din_b` | `dtlb_match_reload_din` | `dtlb_trans_reload_din` |
| `dout_b` | huge-page read data, unused here | same |

## Where it is used

It is instantiated as `mor1kx_dmmu` in `design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`), inside a generate branch. The other branch ties the DMMU outputs to 0. All four parameters are passed through.

| Port | Connected to in the LSU |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `enable_i` | `dmmu_enable` |
| `virt_addr_i` | `virt_addr` |
| `virt_addr_match_i` | `ctrl_lsu_adr_i` |
| `op_store_i`, `op_load_i` | `ctrl_op_lsu_store_i`, `ctrl_op_lsu_load_i` |
| `supervisor_mode_i` | `supervisor_mode_i` |
| `tlb_reload_ack_i`, `tlb_reload_data_i`, `tlb_reload_pagefault_clear_i` | `tlb_reload_ack`, `tlb_reload_data`, `tlb_reload_pagefault_clear` |
| `spr_bus_addr_i` | `spr_bus_addr_i[15:0]` |
| `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | `spr_bus_we_i`, `dmmu_spr_bus_stb`, `spr_bus_dat_i` |
| `phys_addr_o`, `cache_inhibit_o` | `dmmu_phys_addr`, `dmmu_cache_inhibit` |
| `tlb_miss_o`, `pagefault_o` | `tlb_miss`, `pagefault` |
| `tlb_reload_req_o`, `tlb_reload_busy_o`, `tlb_reload_addr_o`, `tlb_reload_pagefault_o` | `tlb_reload_req`, `tlb_reload_busy`, `tlb_reload_addr`, `tlb_reload_pagefault` |
| `spr_bus_dat_o`, `spr_bus_ack_o` | `spr_bus_dat_dmmu_o`, `spr_bus_ack_dmmu_o` |

The grading testbench randomizes all inputs independently. Do not rely on any LSU-level guarantee, such as one-hot load/store or `virt_addr_match_i` being a delayed copy of `virt_addr_i`.

---

## Files

Edit: `mor1kx_dmmu.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_dmmu`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `enable_i` | in | 1 |  |
| `virt_addr_i` | in | 32 |  |
| `virt_addr_match_i` | in | 32 |  |
| `op_store_i` | in | 1 |  |
| `op_load_i` | in | 1 |  |
| `supervisor_mode_i` | in | 1 |  |
| `tlb_reload_ack_i` | in | 1 |  |
| `tlb_reload_data_i` | in | 32 |  |
| `tlb_reload_pagefault_clear_i` | in | 1 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `phys_addr_o` | out | 32 | |
| `cache_inhibit_o` | out | 1 | |
| `tlb_miss_o` | out | 1 | |
| `pagefault_o` | out | 1 | |
| `tlb_reload_req_o` | out | 1 | |
| `tlb_reload_busy_o` | out | 1 | |
| `tlb_reload_addr_o` | out | 32 | |
| `tlb_reload_pagefault_o` | out | 1 | |
| `spr_bus_dat_o` | out | 32 | |
| `spr_bus_ack_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_dmmu.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
