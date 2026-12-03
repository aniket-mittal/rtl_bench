# Implement `mor1kx_immu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_immu`, removed. `mor1kx_immu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_immu` is used and which submodules you can instantiate (`mor1kx_true_dpram_sclk`).

It is instantiated in `design/mor1kx_fetch_cappuccino.v` (module `mor1kx_fetch_cappuccino`).

Graded at parameter values: `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_OPERAND_WIDTH = 32`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_immu` is the instruction MMU of the mor1kx CPU. It translates the fetch virtual address into a physical address using a TLB held in on-chip RAM. It supports 8 KiB pages and 16 MiB "huge" pages. It reports TLB misses, execute-permission faults and the cache-inhibit attribute, and gives the SPR bus read and write access to the TLB entries.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| FEATURE_IMMU_HW_TLB_RELOAD | "NONE" | Selects hardware page-table walking ("ENABLED") or none. Only "NONE" is graded, so the walker is not specified here. |
| OPTION_OPERAND_WIDTH | 32 | Data and address width, and TLB word width. |
| OPTION_IMMU_SET_WIDTH | 6 | Log2 of the number of TLB sets (64). |
| OPTION_IMMU_WAYS | 1 | Number of ways. The way-index width is 1 bit when there are fewer than 2 ways, otherwise 2 bits. |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | clk, rst | Rising-edge clock and active-high reset. |
| Control | enable_i, busy_o | MMU enable, and a stall request raised around SPR accesses to the TLB. |
| Lookup | virt_addr_i | Address used to index the TLB RAMs, which have synchronous reads. |
| | virt_addr_match_i | Address compared with the RAM outputs and used for the page offset. In normal use it is the address presented on virt_addr_i one cycle earlier. |
| Results | phys_addr_o, cache_inhibit_o, tlb_miss_o, pagefault_o | Translation results. |
| Privilege | supervisor_mode_i | Selects supervisor or user execute permission. |
| Hardware reload | tlb_reload_req_o, tlb_reload_ack_i, tlb_reload_addr_o, tlb_reload_data_i, tlb_reload_pagefault_o, tlb_reload_pagefault_clear_i, tlb_reload_busy_o | Page-walker interface, inactive in the graded configuration. |
| SPR bus | spr_bus_addr_i, spr_bus_we_i, spr_bus_stb_i, spr_bus_dat_i, spr_bus_dat_o, spr_bus_ack_o | Access to the special-purpose registers. |

## TLB storage and submodules

Reuse `mor1kx_true_dpram_sclk`, a dual-port RAM in the read-only files. Its parameters are ADDR_WIDTH (set to OPTION_IMMU_SET_WIDTH) and DATA_WIDTH (set to OPTION_OPERAND_WIDTH). Take its read timing and read-during-write behaviour from its source.

Each way has two instances, one for **match** words and one for **translate** words. For formal matching, it helps to put them in a generate loop labelled `itlb`, with instance names `itlb_match_regs` and `itlb_translate_regs`. Both RAM clocks of each instance connect to clk.

| Connection | Match RAM | Translate RAM |
|---|---|---|
| Port A role | normal-page lookup and SPR access | normal-page lookup and SPR access |
| Port A address | SPR address bits 5:0 during a match transaction start (defined below), otherwise virt_addr_i bits 18:13 | The same rule, using the translate transaction start |
| Port A write data | spr_bus_dat_i when a match transaction start coincides with spr_bus_we_i, otherwise the match reload-data register | The same rule for translate, falling back to the translate reload-data register |
| Port A write enable | per way, see "Write enables" | per way, see "Write enables" |
| Port B address | virt_addr_i bits 29:24 | virt_addr_i bits 29:24 |
| Port B write data | match reload-data register | translate reload-data register |
| Port B write enable | match reload-write flag AND reload-huge flag | translate reload-write flag AND reload-huge flag |

In general, the set-index fields are OPTION_IMMU_SET_WIDTH bits wide, starting at bit 0 of the SPR address, bit 13 of the virtual address (port A) and bit 24 (port B).

### Word formats

| Word | Fields used |
|---|---|
| Match | bits 31:13 virtual page number (31:24 for a huge page); bit 1 huge-page flag; bit 0 valid |
| Translate | bits 31:13 physical page number (31:24 for a huge page); bit 7 user execute enable; bit 6 supervisor execute enable; bit 1 cache inhibit |

## SPR interface

### Decode

The IMMU group is selected when address bits 15:11 equal 2. A TLB access requires all of the following: strobe high, group selected, and at least one of address bits 10 and 9 set. Address bit 7 then picks the target: 0 for the **match select**, 1 for the **translate select**. Write enable does not affect either select.

The two-bit full way index is formed from address bit 10 (upper) and bit 8 (lower). It is truncated to the way-index width. With one way, the index is therefore address bit 8 alone.

### Registers

| State | Reset value | Next value at each clock |
|---|---|---|
| ack flag | 0 | 1 if strobe is high and the group is selected (any address within group 2), otherwise 0 |
| delayed ack | none | the ack flag |
| held read data | none | loads the live read data only when the ack flag is 1 and the delayed ack is 0; otherwise holds |
| delayed match select | 0 | the match select |
| delayed translate select | 0 | the translate select |
| delayed IMMUCR select | 0 | the IMMUCR select, which is constantly 0 here |
| delayed way index | 0 | the current way index |
| delayed match start | none | the current match transaction start |
| delayed translate start | none | the current translate transaction start |
| IMMUCR | none | cleared to 0 on every clock, regardless of rst or SPR writes |

The registers with a reset value use the clock plus the `OR_ASYNC_RST` macro from `mor1kx-defines.v` in their sensitivity, with rst taking priority. The others are clocked on clk only and ignore rst.

### Transaction start and busy

- A **match transaction start** is true when the match select is high and its delayed copy is low. The translate start is defined the same way. These are combinational, so each marks the first cycle of a select.
- busy_o is high when enable_i is high and any of these is true: match start, translate start, delayed match start, delayed translate start.

### Write enables

For each way j, compare j, truncated to the way-index width, with the current way index.

| Condition | Match port A write enable | Translate port A write enable |
|---|---|---|
| j matches the way index | match start AND spr_bus_we_i | translate start AND spr_bus_we_i |
| j does not match | match reload-write flag AND NOT reload-huge flag | translate reload-write flag AND NOT reload-huge flag |

The reload flags are zero in this configuration. With one way, an SPR write therefore happens only when address bit 8 is 0. SPR writes do not depend on enable_i.

### Acknowledge and read data

- spr_bus_ack_o is high when the ack flag is set, strobe is currently high and the group is currently selected.
- The live read data is chosen in this priority order:
  1. If the delayed match select is set: the match RAM port A output of the way given by the delayed way index.
  2. Else if the delayed translate select is set: the translate RAM port A output of that way.
  3. Else if the delayed IMMUCR select is set: IMMUCR.
  4. Else zero.
- spr_bus_dat_o shows the live read data while the ack flag is 1 and the delayed ack is 0. At all other times it shows the held read data. It is not gated by strobe or address.
- With one way, a delayed way index of 1 is out of range. Keep the per-way outputs as an array of OPTION_IMMU_WAYS entries and index it directly with the delayed way index, adding no clamp or default, so this case behaves as in the original.

## Translation (combinational)

For each way:

- **Huge entry**: bits 1 and 0 of the match RAM **port B** output are both 1.
- **Normal hit**: bits 31:13 of the match port A output equal bits 31:13 of virt_addr_match_i, and bit 0 of that output is 1.
- **Huge hit**: bits 31:24 of the match port B output equal bits 31:24 of virt_addr_match_i, and bit 0 of that output is 1.

A way produces an effective hit in one of two cases. If it is a huge entry, it needs a huge hit. If it is not, it needs a normal hit. A huge entry that misses suppresses any normal hit in that way. If several ways hit, the highest-numbered way wins.

| Result | Huge effective hit | Normal effective hit | No hit |
|---|---|---|---|
| phys_addr_o upper part | bits 31:24 from translate port B output | bits 31:13 from translate port A output | bits 31:24 are zero |
| phys_addr_o lower part | bits 23:0 of virt_addr_match_i | bits 12:0 of virt_addr_match_i | bits 23:0 of virt_addr_match_i |
| supervisor execute permission | translate port B bit 6 | translate port A bit 6 | 0 |
| user execute permission | translate port B bit 7 | translate port A bit 7 | 0 |
| cache_inhibit_o | translate port B bit 1 | translate port A bit 1 | 0 |

- tlb_miss_o is high when there is no effective hit, busy_o is low and the reload-pagefault flag is clear.
- pagefault_o is high when the permission selected by supervisor_mode_i (supervisor if 1, user if 0) is 0, busy_o is low and tlb_reload_busy_o is low. It is therefore also high on an ordinary miss.
- enable_i affects these results only through busy_o. A busy cycle does not force phys_addr_o or cache_inhibit_o to any special value.

## Hardware reload signals in the "NONE" configuration

- tlb_reload_busy_o and tlb_reload_pagefault_o are constant 0.
- tlb_reload_req_o and tlb_reload_addr_o are registered outputs, loaded with zero on every clock edge.
- The internal reload-huge flag, reload-pagefault flag, both reload-write flags and both reload-data words are likewise registers loaded with zero on every clock.
- None of these depends on rst.
- tlb_reload_ack_i, tlb_reload_data_i and tlb_reload_pagefault_clear_i have no effect.

## Timing and corner cases

- **Lookup**: the RAM outputs reflect the index sampled at the previous clock edge. Comparison, offset insertion and permission selection use the current inputs.
- **SPR access, first cycle**: the transaction start is true, port A of the targeted RAM takes the SPR index, any write is issued, and busy_o rises if enabled.
- **SPR access, second cycle**: with the request held, the ack is given and read data comes directly from the RAM. Port A returns to the virtual index. busy_o remains high through the delayed start.
- **Later cycles**: while the request is held, the ack stays high, read data comes from the holding register and no further write occurs.
- **New transaction**: a select must fall for at least one sampled cycle before it can start again. Changing the index or data while it stays high does not restart it. Switching between match and translate targets does start a new transaction on the newly selected one.
- **Group 2 without a TLB select** (address bits 10:9 both zero, including the IMMUCR address): the access is acknowledged, causes no busy or write, and reads zero in its first ack cycle.
- **Reset**: while rst holds the delayed selects at zero, an active select keeps counting as a transaction start. It can therefore raise busy_o and write the RAM.
- **Port independence**: port A's SPR redirection does not change the port B index.

## Where it is used

`design/mor1kx_fetch_cappuccino.v` (module `mor1kx_fetch_cappuccino`) instantiates the module when the instruction MMU is included, passing through all four parameters.

| Port | Connected to in the parent |
|---|---|
| clk, rst, supervisor_mode_i | the parent signals of the same names |
| enable_i | immu_enable |
| virt_addr_i | virt_addr |
| virt_addr_match_i | pc_fetch |
| tlb_reload_ack_i, tlb_reload_data_i | tlb_reload_ack, tlb_reload_data |
| tlb_reload_pagefault_clear_i | except_ipagefault_clear |
| spr_bus_addr_i | low 16 bits of the parent SPR address |
| spr_bus_we_i, spr_bus_dat_i | the parent SPR write enable and write data |
| spr_bus_stb_i | immu_spr_bus_stb |
| busy_o, phys_addr_o, cache_inhibit_o | immu_busy, immu_phys_addr, immu_cache_inhibit |
| tlb_miss_o, pagefault_o | tlb_miss, pagefault |
| tlb_reload_req_o, tlb_reload_addr_o | tlb_reload_req, tlb_reload_addr |
| tlb_reload_pagefault_o, tlb_reload_busy_o | tlb_reload_pagefault, tlb_reload_busy |
| spr_bus_dat_o, spr_bus_ack_o | spr_bus_dat_immu_o, spr_bus_ack_immu_o |

When the MMU is not included, the parent ties immu_busy, immu_cache_inhibit, tlb_miss and pagefault to zero.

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
