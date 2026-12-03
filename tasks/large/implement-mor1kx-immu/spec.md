# Implement `mor1kx_immu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_immu`, removed. `mor1kx_immu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_immu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_fetch_cappuccino.v` (module `mor1kx_fetch_cappuccino`).

Graded at parameter values: `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_OPERAND_WIDTH = 32`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_immu` is the instruction MMU of the fetch stage. It translates a fetch address using software-loaded TLB entries (8 KiB pages and 16 MiB "huge" pages), reports misses, execute-permission faults and cache inhibit, and gives the SPR bus access to the TLB words.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FEATURE_IMMU_HW_TLB_RELOAD` | Hardware page-table reload | "NONE" (disabled) |
| `OPTION_OPERAND_WIDTH` | Address and data width | 32 |
| `OPTION_IMMU_SET_WIDTH` | log2 of the entries per table | 6 (64 entries) |
| `OPTION_IMMU_WAYS` | Associativity | 1 |

## Ports

- **Clock and reset:** `clk` (rising edge) and `rst` (active high).
- **Lookup:** `virt_addr_i` is the address presented for table reading ahead of the edge. `virt_addr_match_i` is the address compared and translated in the current cycle. `enable_i` only gates `busy_o`. `supervisor_mode_i` selects which permission applies.
- **Results:** `phys_addr_o`, `cache_inhibit_o`, `tlb_miss_o`, `pagefault_o`, `busy_o`.
- **Reload:** all `tlb_reload_*` ports.
- **SPR:** all `spr_bus_*` ports.

## Port encodings

An SPR request exists when `spr_bus_stb_i` = 1 and `spr_bus_addr_i[15:11]` = 2.

| `spr_bus_addr_i` bits (within a request) | Meaning |
|---|---|
| [10:9] = 00 | No table word: writes ignored, reads return 0 (including IMMUCR) |
| [10:9] ≠ 00, [7] = 0 | Match table |
| [10:9] ≠ 00, [7] = 1 | Translate table |
| [8] | Way number. Only way 0 exists; [8] = 1 names a nonexistent way, even when [10] = 0 |
| [5:0] | Entry index |
| [6] | Ignored |

- **Match word:** [31:13] virtual tag (huge entries compare only [31:24]), [1] huge flag, [0] valid.
- **Translate word:** [31:13] physical page (huge entries use [31:24]), [7] user execute, [6] supervisor execute, [1] cache inhibit.
- All 32 bits are stored and read back.

## Behaviour and timing contract

### Reset-cleared history

SPR history marked "reset-cleared" follows the design's `` `OR_ASYNC_RST `` convention from `mor1kx-defines.v`. A request in a cycle with `rst` = 1 never counts as history at the following edge. If the macro makes reset asynchronous, earlier history is also treated as absent throughout any cycle with `rst` = 1. Otherwise, it is still visible in the first reset cycle.

### Table accesses and `busy_o`

A **new match access** occurs in a cycle that selects the match table, unless the previous cycle's reset-cleared history also selected the match table. A **new translate access** is defined independently in the same way. Holding a selection gives only one access, even if index, way, data or write enable change. Switching tables with the strobe held starts a new access.

`busy_o` = `enable_i` AND (a new access of either kind occurs in this cycle OR one occurred in the previous cycle). The previous-cycle term is not cleared by a later reset. `busy_o` is combinational in the current inputs.

A table is **written** at the edge ending a new access to it if `spr_bus_we_i` = 1 and address bit [8] = 0. The stored value is that cycle's `spr_bus_dat_i`. `rst` does not block writes. Table contents are never reset and are unknown until written.

### Words used for translation

These are sampled at each edge and used during the following cycle:

- **Small-page match and translate words (Ms, Ts):** for each table separately, the index is `spr_bus_addr_i[5:0]` if that table has a new access in the sampling cycle (read or write, either way number). Otherwise it is `virt_addr_i[18:13]`. If that table is written at this edge, the word is the new data.
- **Huge-page match and translate words (Mh, Th):** the index is always `virt_addr_i[29:24]`. A write to the same entry at this edge is not yet visible; the old word is returned.

### Translation outputs

These are combinational in the current `virt_addr_match_i`, `supervisor_mode_i` and `enable_i` (through `busy_o`), using the sampled words.

- An entry is **huge** when Mh[1] = Mh[0] = 1.
- A **huge hit** requires huge and Mh[31:24] = `virt_addr_match_i[31:24]`.
- A **small hit** requires not huge, Ms[0] = 1 and Ms[31:13] = `virt_addr_match_i[31:13]`. A huge entry suppresses small hits even when its own tag mismatches.

| Case | `phys_addr_o` | Permissions and cache inhibit from |
|---|---|---|
| Huge hit | Th[31:24], then `virt_addr_match_i[23:0]` | Th |
| Small hit | Ts[31:13], then `virt_addr_match_i[12:0]` | Ts |
| Miss | 8 zero bits, then `virt_addr_match_i[23:0]` | all zero |

- `cache_inhibit_o` is bit [1] of the selected word, or 0 on a miss.
- `tlb_miss_o` = no hit AND not `busy_o`.
- `pagefault_o` = NOT(bit [6] if `supervisor_mode_i` = 1, else bit [7]) AND not `busy_o`. So a non-busy miss also raises `pagefault_o`.
- `phys_addr_o` and `cache_inhibit_o` are not gated by `busy_o`, `enable_i` or `rst`.

### Reload outputs

`tlb_reload_busy_o` and `tlb_reload_pagefault_o` are constant 0. `tlb_reload_req_o` and `tlb_reload_addr_o` are 0 after every clock edge. All reload inputs are ignored.

### SPR acknowledge and read data

Let P(n) be true when cycle n−1 held a request in reset-cleared history. `spr_bus_ack_o` = P(n) AND a request is present now. It therefore rises one cycle after the request starts, stays high while the request is held, and drops combinationally when the request goes away. Reset clears P as described above.

A **first response cycle** is one where P(n) is true and P(n−1) was false. This does not depend on the current strobe. In that cycle, `spr_bus_dat_o` is determined by the address in cycle n−1:

| Cycle n−1 address | `spr_bus_dat_o` |
|---|---|
| [10:9] = 00 | 0 |
| Table selected, [8] = 0 | Ms (match) or Ts (translate) as seen in cycle n. This is the entry at that address's [5:0], or the written data for a write |
| Table selected, [8] = 1 | **Unknown: all 32 bits X** |

The [8] = 1 value is what Verilog returns when reading element 1 of a one-element array of 32-bit words. It is **not** way 0's word, zero or the previously held value, and it is not replaced by `spr_bus_dat_i` on writes. The reference defines no binary number here, so a four-state comparison expects X. A two-state flow gets a tool-dependent out-of-range result, which should be excluded from comparison if it cannot be matched.

In every other cycle, `spr_bus_dat_o` holds the value it had in the most recent first response cycle, regardless of strobe or address. This includes holding the unknown value from a [8] = 1 access, until another first response cycle replaces it. Later table writes do not change the held value. Reset does not clear it, and it is unknown before the first response.

## Corner cases

- Back-to-back requests with no idle cycle share one acknowledge run, so there is no new first response and read data stays held, even if a table switch causes a new access, write and `busy_o`.
- With asynchronous reset, a table selection held during `rst` = 1 is a new access in every such cycle, including repeated writes if enabled.
- With `enable_i` = 0, SPR accesses and translation still operate; only `busy_o` is forced low.

## Where it is used

`design/mor1kx_fetch_cappuccino.v` (module `mor1kx_fetch_cappuccino`) instantiates it. There, `enable_i` is `immu_enable`, `virt_addr_i` is `virt_addr`, `virt_addr_match_i` is `pc_fetch`, and `spr_bus_stb_i` is `immu_spr_bus_stb`. `tlb_reload_pagefault_clear_i` is `except_ipagefault_clear`, and the reload acknowledge and data are `tlb_reload_ack` and `tlb_reload_data`. `supervisor_mode_i` and the remaining SPR signals come from the like-named fetch-module signals.

---

## Files

Edit: `mor1kx_immu.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_immu`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `enable_i` | in | 1 |  |
| `virt_addr_i` | in | 32 |  |
| `virt_addr_match_i` | in | 32 |  |
| `supervisor_mode_i` | in | 1 |  |
| `tlb_reload_ack_i` | in | 1 |  |
| `tlb_reload_data_i` | in | 32 |  |
| `tlb_reload_pagefault_clear_i` | in | 1 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `busy_o` | out | 1 | |
| `phys_addr_o` | out | 32 | |
| `cache_inhibit_o` | out | 1 | |
| `tlb_miss_o` | out | 1 | |
| `pagefault_o` | out | 1 | |
| `tlb_reload_req_o` | out | 1 | |
| `tlb_reload_addr_o` | out | 32 | |
| `tlb_reload_pagefault_o` | out | 1 | |
| `tlb_reload_busy_o` | out | 1 | |
| `spr_bus_dat_o` | out | 32 | |
| `spr_bus_ack_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_immu.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
