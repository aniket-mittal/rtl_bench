# Implement `mor1kx_dmmu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_dmmu`, removed. `mor1kx_dmmu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_dmmu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`).

Graded at parameter values: `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_OPERAND_WIDTH = 32`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_dmmu` is the data-side MMU of mor1kx. It holds software-managed data TLB match and translate entries, accessed over the SPR bus. It translates a data virtual address into a physical address, and reports TLB miss, protection fault and cache-inhibit.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FEATURE_DMMU_HW_TLB_RELOAD` | Hardware page-table walk and huge-page support | `"NONE"` (neither exists) |
| `OPTION_OPERAND_WIDTH` | Address and data width | 32 |
| `OPTION_DMMU_SET_WIDTH` | log2 of entries per way | 6 (64 entries) |
| `OPTION_DMMU_WAYS` | Number of ways | 1 |

## Ports

- **Clock and reset:** `clk` (rising edge) and `rst` (active high). Use the `mor1kx-defines.v` reset convention (`` `OR_ASYNC_RST ``) for the resettable behaviour below.
- **Lookup:** `virt_addr_i` is the address used to fetch TLB entries at a clock edge. `virt_addr_match_i` is the address compared and translated in the current cycle. `op_load_i`, `op_store_i` and `supervisor_mode_i` qualify the current access.
- **Results:** `phys_addr_o`, `cache_inhibit_o`, `tlb_miss_o`, `pagefault_o`.
- **`enable_i`:** MMU enable. In the graded configuration it affects **no output**.
- **Reload interface:** `tlb_reload_*`, used only with hardware reload.
- **SPR bus:** `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` in; `spr_bus_dat_o`, `spr_bus_ack_o` out.

## Port encodings

### SPR address

An address belongs to this block when `spr_bus_addr_i[15:11]` = 5'd1.

| Condition (with block selected and `spr_bus_stb_i`=1) | Meaning |
|---|---|
| bits [10:9] ≠ 0 and bit 7 = 0 | **Match-table access** |
| bits [10:9] ≠ 0 and bit 7 = 1 | **Translate-table access** |
| bits [10:9] = 0 (e.g. DMMUCR) | No table access; writes ignored, reads return 0 |

- Bits [5:0] are the entry index.
- Bit 6 is ignored.
- All three nonzero values of bits [10:9] alias the same tables.
- Bit 8 selects the way. Only way 0 exists, so a write happens only when bit 8 = 0 (and `spr_bus_we_i`=1). An access with bit 8 = 1 writes nothing, but otherwise counts as an access to that table (see below).

### Entry formats (32 bits, all bits stored and readable)

| Table | Bits used by lookup |
|---|---|
| Match | [31:13] virtual page number; [0] valid |
| Translate | [31:13] physical page number; [9] supervisor write enable; [8] supervisor read enable; [7] user write enable; [6] user read enable; [1] cache inhibit |

Pages are 8 KB.

## Behaviour and timing contract

### Table access at each rising edge

The match and translate tables are independent 64 × 32 memories with synchronous read (one-cycle latency). At every rising edge, each table separately fetches one word, which is what it presents during the following cycle:

- **Index:** `spr_bus_addr_i[5:0]` if there is an SPR access to *that* table in the cycle ending at the edge (read or write, either value of bit 8). Otherwise it is `virt_addr_i[18:13]`.
- **Write:** if that access is a write with bit 8 = 0, `spr_bus_dat_i` is stored at that index. The word presented next cycle is the **new** data (write-first).
- An SPR access to one table does not disturb the other table's fetch, which still uses `virt_addr_i[18:13]`.

Table accesses do not depend on `enable_i`, the load/store inputs or `rst`; writes occur even during reset. Table contents and fetched words are never cleared by reset.

### Lookup outputs (combinational)

These combine the two words fetched at the previous edge with the current inputs. A **hit** means the fetched match word has bit 0 = 1 and its bits [31:13] equal `virt_addr_match_i[31:13]`.

| Output | Hit | No hit |
|---|---|---|
| `tlb_miss_o` | 0 | 1 |
| `phys_addr_o` | {translate[31:13], `virt_addr_match_i[12:0]`} | {8'h00, `virt_addr_match_i[23:0]`} |
| `cache_inhibit_o` | translate[1] | 0 |
| permissions | translate[9:6] | all 0 |

`pagefault_o` is combinational:

- If `supervisor_mode_i`=1: (`op_store_i` and not SWE) or (`op_load_i` and not SRE).
- Otherwise: (`op_store_i` and not UWE) or (`op_load_i` and not URE).

So on a miss, `pagefault_o` = `op_load_i` | `op_store_i`. With neither op it is 0. With both ops, either violation raises it. None of these lookup outputs is gated by `enable_i`, SPR activity or `rst`.

### SPR responses

- `spr_bus_ack_o` is 1 when all of these hold:
  - the block was selected with `spr_bus_stb_i`=1 in the previous cycle;
  - `rst` did not clear that history;
  - the block is selected with `spr_bus_stb_i`=1 in the current cycle.
- The two addresses may differ. A continuous strobe keeps ack high from the second cycle on; a dropped strobe or deselected address removes ack combinationally.
- `spr_bus_dat_o` depends on the previous cycle's access, whether read or write, and is not gated by the current strobe or address:
  - after a match-table access, it is the match word fetched at that edge;
  - after a translate-table access, it is the translate word fetched at that edge;
  - otherwise it is 0.
- Reset clears both response histories, so ack = 0 and data = 0.
- If the previous access had bit 8 = 1 (nonexistent way), the read data is unspecified in the original (out-of-range way); driving 0 is suggested.

### Reload outputs

`tlb_reload_req_o`, `tlb_reload_addr_o`, `tlb_reload_busy_o` and `tlb_reload_pagefault_o` are always 0. `tlb_reload_ack_i`, `tlb_reload_data_i` and `tlb_reload_pagefault_clear_i` are ignored. There are no huge pages.

## Corner cases

- Changing `virt_addr_i` affects results only after an edge. Changing `virt_addr_match_i` affects them immediately.
- In the cycle after an SPR access to a table, lookup uses the word at the SPR index from that table, possibly paired with a word at the virtual index from the other table. Hit and translation are still evaluated as above.
- Only the tag comparison and valid bit determine a hit; the translate word has no valid bit.
- Back-to-back SPR writes and reads take effect every cycle, without waiting for ack.

## Where it is used

`design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`) instantiates it when the data MMU is present, and otherwise ties its outputs to 0. There:

- `virt_addr_i` is driven by `virt_addr`, and `virt_addr_match_i` by `ctrl_lsu_adr_i`.
- The load/store inputs come from `ctrl_op_lsu_load_i` and `ctrl_op_lsu_store_i`.
- `enable_i` is `dmmu_enable`, and `spr_bus_stb_i` is `dmmu_spr_bus_stb`.
- The SPR address is `spr_bus_addr_i[15:0]`.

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
