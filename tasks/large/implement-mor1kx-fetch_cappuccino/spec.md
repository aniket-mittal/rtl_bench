# Implement `mor1kx_fetch_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_fetch_cappuccino`, removed. `mor1kx_fetch_cappuccino.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_fetch_cappuccino` is used and which submodules you can instantiate (`mor1kx_icache`, `mor1kx_immu`).

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_fetch_cappuccino` is the instruction fetch stage of the mor1kx "cappuccino" pipeline. It:

- generates the fetch PC and handles redirects (debug restart, exception/rfe, branch mispredict, decode branch);
- fetches instructions over the instruction bus (and optionally through an instruction cache and IMMU);
- hands the instruction, its PC, register-file read addresses and fetch exceptions to decode;
- inserts NOPs (`nop_ack`) when the pipeline must move without a real fetch.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| OPTION_OPERAND_WIDTH | data/address width | 32 |
| OPTION_RESET_PC | PC after reset | 256 |
| OPTION_RF_ADDR_WIDTH | register address width | 5 |
| FEATURE_INSTRUCTIONCACHE | `"NONE"` means no I-cache; anything else instantiates it | "NONE" |
| OPTION_ICACHE_BLOCK_WIDTH | log2 of cache line bytes (5 or 4) | 5 |
| OPTION_ICACHE_SET_WIDTH | log2 of number of sets | 9 |
| OPTION_ICACHE_WAYS | associativity | 2 |
| OPTION_ICACHE_LIMIT_WIDTH | only addresses below 2^this are cacheable | 32 |
| FEATURE_IMMU | `"NONE"` means no IMMU | "NONE" |
| FEATURE_IMMU_HW_TLB_RELOAD | passed to the IMMU | "NONE" |
| OPTION_IMMU_SET_WIDTH | passed to the IMMU | 6 |
| OPTION_IMMU_WAYS | passed to the IMMU | 1 |

## Ports

**Clock and reset:** `clk`; `rst` (active-high reset).

**SPR bus:**
- `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i`: SPR access, used only by the I-cache and IMMU.
- `spr_bus_dat_ic_o`, `spr_bus_ack_ic_o`: I-cache read data and acknowledge.
- `spr_bus_dat_immu_o`, `spr_bus_ack_immu_o`: IMMU read data and acknowledge.

**Mode and cache:** `ic_enable` (cache enable), `immu_enable_i` (translation enable), `supervisor_mode_i` (used by the IMMU), `ic_hit_o` (cache hit).

**Instruction bus:**
- Inputs: `ibus_err_i` (error), `ibus_ack_i` (acknowledge), `ibus_dat_i` (read data).
- Outputs: `ibus_req_o` (request), `ibus_adr_o` (address), `ibus_burst_o` (burst in progress, for cache refill).

**Pipeline control:** `padv_i` (advance fetch), `padv_ctrl_i` (control-stage advance, used only for IMMU SPR access), `pipeline_flush_i`, `doing_rfe_i` (rfe being performed).

**Redirects:**
- `du_restart_i` / `du_restart_pc_i`: debug-unit restart.
- `ctrl_branch_exception_i` / `ctrl_branch_except_pc_i`: exception or rfe redirect.
- `decode_branch_i` / `decode_branch_target_i`: branch or jump from decode.
- `decode_op_brcond_i`: decode holds a conditional branch.
- `branch_mispredict_i` / `execute_mispredict_target_i`: mispredict and correct target.

**To decode:**
- `pc_decode_o`, `decode_insn_o`, `fetch_valid_o`: PC, instruction, valid.
- `fetch_rfa_adr_o`, `fetch_rfb_adr_o`, `fetch_rf_adr_valid_o`: early register-file read addresses and their strobe.
- `decode_except_ibus_err_o`, `decode_except_itlb_miss_o`, `decode_except_ipagefault_o`: fetch exceptions.
- `fetch_exception_taken_o`: pulse saying the exception redirect has been consumed.

## Behaviour

### Reset style and definitions

"Async-reset register" below means a register clocked on `posedge clk` with the sensitivity list extended by the `OR_ASYNC_RST` macro from `mor1kx-defines.v`, with `rst` as the highest-priority condition. Use that macro.

NOP means the 32-bit word formed by `OR1K_OPCODE_NOP` (6 bits) followed by 26 zeros (numerically 0x14000000).

### Tie-offs in the graded configuration (no cache, no IMMU)

| Internal signal | Value |
|---|---|
| I-cache: access, refill, refill request, refill done, invalidate, ack, data | all 0 |
| IMMU: cache inhibit, busy, TLB miss, pagefault, reload request, reload busy, reload pagefault | all 0 |
| IMMU physical address, TLB reload address | declared but **undriven** |

Output consequences:
- `ic_hit_o`, `spr_bus_dat_ic_o`, `spr_bus_ack_ic_o` and `ibus_burst_o` are constant 0.
- `spr_bus_dat_immu_o` and `spr_bus_ack_immu_o` are **left undriven** (no assignment at all; do not tie them to 0).

The rules below are written in general form. Keeping that structure (including registers that can never be set in this configuration) is recommended for the formal check.

### Internal combinational terms

- **ibus_access** (the bus path, not the cache, supplies the instruction) = ((!ic_access | tlb_reload_busy | ic_invalidate) & !ic_refill) | (state is neither IDLE nor IC_REFILL) | ibus_ack. Here ibus_ack is the internal registered ack. In the graded configuration this is always 1.
- **imem_ack** = ibus_access ? ibus_ack : ic_ack.
- **bus_access_done** = (imem_ack | imem_err | nop_ack) & !immu_busy & !tlb_reload_busy.
- **exc_edge** = `ctrl_branch_exception_i` & !ctrl_branch_exception_r (the previous-cycle value).
- **mispredict_stall** = fetching_mispredicted_branch | (`branch_mispredict_i` & fetching_brcond).
- **except_itlb_miss** = tlb_miss & `immu_enable_i` & bus_access_done & !mispredict_stall & !`doing_rfe_i`.
- **except_ipagefault** = (pagefault & `immu_enable_i` & bus_access_done & !mispredict_stall & !`doing_rfe_i`) | tlb_reload_pagefault.
- Both of these are 0 in the graded configuration.
- **addr_valid** is the OR of:
  - bus_access_done & `padv_i` & !(except_itlb_miss | except_ipagefault);
  - `decode_except_itlb_miss_o` & `ctrl_branch_exception_i`;
  - `decode_except_ipagefault_o` & `ctrl_branch_exception_i`;
  - `doing_rfe_i`.
- **flushing** = `pipeline_flush_i` | exc_edge | flush.
- **imem_dat** = NOP if (nop_ack | except_itlb_miss | except_ipagefault); otherwise ibus_dat (registered) if ibus_access, else ic_dat.

### Next-PC selection (pc_addr, combinational, first match wins)

1. `rst`: OPTION_RESET_PC.
2. `du_restart_i`: `du_restart_pc_i`.
3. `ctrl_branch_exception_i` & !`fetch_exception_taken_o`: `ctrl_branch_except_pc_i`.
4. `branch_mispredict_i` | fetching_mispredicted_branch: `execute_mispredict_target_i`. This is not qualified by fetching_brcond.
5. `decode_branch_i`: `decode_branch_target_i`.
6. Otherwise: pc_fetch + 4 (wraps modulo 2^32).

### Combinational outputs

| Output | Value |
|---|---|
| `fetch_rfa_adr_o` | imem_dat[20:16] (`OR1K_RA_SELECT`) |
| `fetch_rfb_adr_o` | imem_dat[15:11] (`OR1K_RB_SELECT`) |
| `fetch_rf_adr_valid_o` | bus_access_done & `padv_i` |
| `ibus_req_o` | registered ibus_req |
| `ibus_adr_o` | registered ibus_adr |
| `ibus_burst_o` | !ibus_access & ic_refill & !ic_refill_done |

### Async-reset registers

Conditions are in priority order after `rst`. If none matches, the register holds unless stated otherwise.

| Register | Reset value | Updates |
|---|---|---|
| pc_fetch | OPTION_RESET_PC | if addr_valid or `du_restart_i`: load pc_addr |
| flush | 0 | (bus_access_done & `padv_i`) or `du_restart_i`: 0; else `pipeline_flush_i`: 1 |
| fetching_brcond | 0 | `pipeline_flush_i`: 0; else `decode_op_brcond_i` & addr_valid: 1; else (bus_access_done & `padv_i`) or `du_restart_i`: 0 |
| fetching_mispredicted_branch | 0 | `pipeline_flush_i`: 0; else (bus_access_done & `padv_i`) or `du_restart_i`: 0; else fetching_brcond & `branch_mispredict_i` & `padv_i`: 1 |
| ctrl_branch_exception_r | 0 | every cycle: `ctrl_branch_exception_i` |
| imem_err | 0 | every cycle: `ibus_err_i`, regardless of bus state |
| `fetch_exception_taken_o` | 0 | every cycle: !(current value) & `ctrl_branch_exception_i` & bus_access_done & `padv_i` |
| `fetch_valid_o` | 0 | every cycle: 0 if `pipeline_flush_i`; else (bus_access_done & `padv_i` & !mispredict_stall & !immu_busy & !tlb_reload_busy) OR (!`padv_i` & `fetch_valid_o`) |
| `decode_insn_o` | NOP | imem_err or flushing: NOP; else bus_access_done & `padv_i` & !mispredict_stall: imem_dat |
| `decode_except_ibus_err_o` | 0 | `du_restart_i`: 0; else imem_err: 1; else if currently 1 and `ctrl_branch_exception_i`: 0 |
| `decode_except_itlb_miss_o` | 0 | `du_restart_i`: 0; else tlb_reload_busy: 0; else except_itlb_miss: 1; else if currently 1 and `ctrl_branch_exception_i`: 0 |
| `decode_except_ipagefault_o` | 0 | `du_restart_i`: 0; else except_ipagefault: 1; else if currently 1 and `ctrl_branch_exception_i`: 0 |
| nop_ack | 0 | every cycle: the expression below |

nop_ack next value = `padv_i` & !bus_access_done & !(ibus_req & ibus_access) & (A | B | C | D | E), where:
- A = `immu_enable_i` & (tlb_miss | pagefault) & !tlb_reload_busy
- B = exc_edge & !tlb_reload_busy
- C = exception_while_tlb_reload & !tlb_reload_busy
- D = tlb_reload_pagefault
- E = mispredict_stall

### `pc_decode_o` (no reset)

It is clocked on `posedge clk` only. It loads pc_fetch when bus_access_done & `padv_i` & !mispredict_stall, and otherwise holds. This applies even while `rst` is high.

### Bus state machine (synchronous only, no async reset)

Its registers are the state, ibus_req, ibus_adr, ibus_dat, ibus_ack, exception_while_tlb_reload and tlb_reload_ack (plus tlb_reload_data). The states are IDLE, READ, TLB_RELOAD and IC_REFILL, held in a 3-bit register.

Every clock, ibus_ack, exception_while_tlb_reload and tlb_reload_ack default to 0. All other registers hold unless assigned. After the state actions, if `rst` is high, ibus_req is forced to 0 and the state to IDLE. **Nothing else is overridden by reset.** So during a reset edge:
- if the current state is READ, ibus_ack and ibus_dat still capture the bus inputs;
- if the current state is IDLE, ibus_adr may still load;
- ibus_ack, ibus_dat and ibus_adr have no reset value.

**IDLE:** ibus_req becomes 0 unless set below.

- If `padv_i` & ibus_access & !ibus_ack & !imem_err & !nop_ack, take the first matching case:
  1. tlb_reload_req: ibus_adr = TLB reload address, ibus_req = 1, go to TLB_RELOAD.
  2. `immu_enable_i`: ibus_adr = IMMU physical address (loaded in any case). Only if !tlb_miss & !pagefault & !immu_busy, also set ibus_req = 1 and go to READ. In the graded configuration the request is therefore always issued, and the address is the undriven physical-address net. Reproduce this by loading that undriven net, not pc_fetch or zero.
  3. !`ctrl_branch_exception_i` | `doing_rfe_i`: ibus_adr = pc_fetch (the current register value, not pc_addr), ibus_req = 1, go to READ.
  4. Otherwise stay in IDLE with no request.
- Else (the outer condition is false), if ic_refill_req: ibus_adr = ic_addr_match, ibus_req = 1, go to IC_REFILL.

**READ:**
- ibus_ack captures `ibus_ack_i` and ibus_dat captures `ibus_dat_i`, every cycle in this state.
- If `ibus_ack_i` or `ibus_err_i`: ibus_req = 0 and go to IDLE.
- Otherwise ibus_req and ibus_adr hold.

**IC_REFILL:**
- ibus_req = 1.
- On `ibus_ack_i`, ibus_adr advances to the next word within the line, wrapping. With block width 5, bits [31:5] are kept and bits [4:0] become (bits [4:0] + 4) mod 32. Otherwise bits [31:4] are kept and bits [3:0] become (bits [3:0] + 4) mod 16.
- On `ibus_ack_i` & ic_refill_done: ibus_req = 0, go to IDLE.
- On `ibus_err_i`: ibus_req = 0, go to IDLE.

**TLB_RELOAD:**
- exception_while_tlb_reload = 1 if `ctrl_branch_exception_i`.
- ibus_adr = TLB reload address.
- tlb_reload_data = `ibus_dat_i`.
- tlb_reload_ack = `ibus_ack_i` & tlb_reload_req.
- If !tlb_reload_req, go to IDLE.
- ibus_req = tlb_reload_req, but 0 if `ibus_ack_i` or the current tlb_reload_ack is set.

**Any other state encoding:** go to IDLE.

## Timing

- **Fetch:** from IDLE with the start condition met, `ibus_req_o` and `ibus_adr_o` are valid in the next cycle. When `ibus_ack_i` is seen in READ, the following cycle has the request low, ibus_ack = 1 and data in ibus_dat. In that cycle `fetch_rf_adr_valid_o` follows `padv_i`. If `padv_i` is high (and there is no mispredict stall), `decode_insn_o`, `pc_decode_o` and `fetch_valid_o` update at the next edge. A new request cannot start in the ack cycle.
- ibus_ack lasts one cycle. If `padv_i` is low in that cycle, the completion is not consumed.
- **Bus error:** `ibus_err_i` sets imem_err one cycle later. That counts as access done. One cycle after that, `decode_except_ibus_err_o` = 1 and `decode_insn_o` = NOP. No new request starts while imem_err is high.
- **Stall:** while `padv_i` is low, `fetch_valid_o` stays high if it already was, unless `pipeline_flush_i` is high.
- **Flush:** `pipeline_flush_i` clears `fetch_valid_o` next cycle and forces `decode_insn_o` to NOP. The latched flush keeps forcing NOP until an access completes with `padv_i` high, or a debug restart occurs. In the completing cycle the old flush value still applies, so NOP is loaded.
- **Exception redirect:** the rising edge of `ctrl_branch_exception_i` forces NOP and may generate a nop_ack so the pipeline can move. `fetch_exception_taken_o` is a one-cycle pulse and can never be high in two consecutive cycles. While it is high, pc_addr ignores the exception target.

## Corner cases

- `du_restart_i` loads pc_fetch even when `padv_i` is low, and clears the three exception flags, flush and both branch-tracking flags (the latter subject to the priorities in the table).
- `doing_rfe_i` alone makes addr_valid true, so pc_fetch loads pc_addr every such cycle.
- `fetch_valid_o` can be set on an imem_err completion even though the instruction loaded is NOP.
- `pc_decode_o` is not affected by flushing or imem_err.
- In the graded configuration the following have no effect: `ic_enable`, `supervisor_mode_i`, `padv_ctrl_i` and all SPR inputs. `immu_enable_i` affects only the IDLE address choice (case 2 versus cases 3/4). With it set, a request starts even during `ctrl_branch_exception_i`.

## Submodules (only for non-"NONE" features)

Shared address signals:
- **ic_addr** = (addr_valid | `du_restart_i`) ? pc_addr : pc_fetch.
- **ic_addr_match** = `immu_enable_i` ? immu_phys_addr : pc_fetch.

### `mor1kx_icache` (generate block `icache_gen`, instance `mor1kx_icache`)

Pass the four OPTION_ICACHE_* parameters.

| Submodule port | Connection |
|---|---|
| `clk`, `rst` | same |
| `ic_imem_err_i` | imem_err |
| `ic_access_i` | ic_access |
| `cpu_adr_i` | ic_addr |
| `cpu_adr_match_i` | ic_addr_match |
| `cpu_req_i` | ic_req |
| `wradr_i`, `wrdat_i`, `we_i` | ibus_adr, `ibus_dat_i`, `ibus_ack_i` |
| `refill_o`, `refill_req_o`, `refill_done_o`, `invalidate_o` | the matching ic_ signals |
| `cpu_ack_o`, `cpu_dat_o` | ic_ack, ic_dat |
| `cache_hit_o` | `ic_hit_o` |
| `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | the SPR inputs |
| `spr_bus_dat_o`, `spr_bus_ack_o` | `spr_bus_dat_ic_o`, `spr_bus_ack_ic_o` |

Glue logic:
- ic_enable_r is an async-reset register (reset 0). It becomes 1 when `ic_enable` & !ibus_req, becomes 0 when !`ic_enable` & !ic_refill, and otherwise holds.
- ic_enabled = `ic_enable` & ic_enable_r.
- ic_access = ic_enabled & !(immu_cache_inhibit & `immu_enable_i`). If LIMIT_WIDTH < OPERAND_WIDTH, it also requires ic_addr_match[OPERAND_WIDTH-1:LIMIT_WIDTH] == 0. LIMIT_WIDTH > OPERAND_WIDTH is an elaboration error (print a message and finish).
- refill_allowed = ((!((tlb_miss | pagefault) & `immu_enable_i`) & !`ctrl_branch_exception_i` & !`pipeline_flush_i` & !mispredict_stall) | `doing_rfe_i`) & !tlb_reload_busy & !immu_busy.
- ic_req = `padv_i` & ic_access & refill_allowed & none of: the ibus error flag output, the ITLB miss flag output, except_itlb_miss, the pagefault flag output, except_ipagefault.

### `mor1kx_immu` (generate block `immu_gen`, instance `mor1kx_immu`)

Pass FEATURE_IMMU_HW_TLB_RELOAD, OPTION_OPERAND_WIDTH, OPTION_IMMU_SET_WIDTH and OPTION_IMMU_WAYS.

| Submodule port | Connection |
|---|---|
| `clk`, `rst`, `supervisor_mode_i` | same |
| `enable_i` | `immu_enable_i` & !`pipeline_flush_i` & !mispredict_stall |
| `virt_addr_i`, `virt_addr_match_i` | ic_addr, pc_fetch |
| `busy_o`, `phys_addr_o`, `cache_inhibit_o`, `tlb_miss_o`, `pagefault_o` | the matching internal signals |
| `tlb_reload_req_o`, `tlb_reload_addr_o`, `tlb_reload_pagefault_o`, `tlb_reload_busy_o` | the matching internal signals |
| `tlb_reload_ack_i`, `tlb_reload_data_i` | tlb_reload_ack, tlb_reload_data |
| `tlb_reload_pagefault_clear_i` | `decode_except_ipagefault_o` & `ctrl_branch_exception_i` |
| `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_dat_i` | the SPR inputs |
| `spr_bus_stb_i` | `spr_bus_stb_i` & (!`padv_ctrl_i` \| `spr_bus_we_i`) |
| `spr_bus_dat_o`, `spr_bus_ack_o` | `spr_bus_dat_immu_o`, `spr_bus_ack_immu_o` |

## Where it is used

`design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`) instantiates it, passing all parameters above except OPTION_RF_ADDR_WIDTH.

| Port | Driven by / connected to in the CPU |
|---|---|
| `padv_i`, `padv_ctrl_i` | `padv_fetch_o`, `padv_ctrl_o` |
| `decode_branch_i`, `decode_branch_target_i` | `decode_branch_o`, `decode_branch_target_o` |
| `ctrl_branch_exception_i`, `ctrl_branch_except_pc_i` | `ctrl_branch_exception_o`, `ctrl_branch_except_pc_o` |
| `doing_rfe_i`, `pipeline_flush_i` | `doing_rfe_o`, `pipeline_flush_o` |
| `du_restart_i`, `du_restart_pc_i` | `du_restart_o`, `du_restart_pc_o` |
| `decode_op_brcond_i`, `branch_mispredict_i`, `execute_mispredict_target_i` | `decode_op_brcond_o`, `branch_mispredict_o`, `execute_mispredict_target_o` |
| `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | `spr_bus_addr_o[15:0]`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` |
| `ic_enable`, `immu_enable_i`, `supervisor_mode_i` | the ICE, IME and SM bits of `spr_sr_o` |
| `pc_decode_o`, `decode_insn_o` | `pc_fetch_to_decode`, `insn_fetch_to_decode` |
| SPR data and ack outputs | `spr_bus_dat_ic_i`, `spr_bus_ack_ic_i`, `spr_bus_dat_immu_i`, `spr_bus_ack_immu_i` |

The remaining ports, including the instruction bus signals, connect to same-named CPU signals.

---

## Files

Edit: `mor1kx_fetch_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_fetch_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `ic_enable` | in | 1 |  |
| `immu_enable_i` | in | 1 |  |
| `supervisor_mode_i` | in | 1 |  |
| `ibus_err_i` | in | 1 |  |
| `ibus_ack_i` | in | 1 |  |
| `ibus_dat_i` | in | 32 |  |
| `padv_i` | in | 1 |  |
| `padv_ctrl_i` | in | 1 |  |
| `decode_branch_i` | in | 1 |  |
| `decode_branch_target_i` | in | 32 |  |
| `ctrl_branch_exception_i` | in | 1 |  |
| `ctrl_branch_except_pc_i` | in | 32 |  |
| `du_restart_i` | in | 1 |  |
| `du_restart_pc_i` | in | 32 |  |
| `decode_op_brcond_i` | in | 1 |  |
| `branch_mispredict_i` | in | 1 |  |
| `execute_mispredict_target_i` | in | 32 |  |
| `pipeline_flush_i` | in | 1 |  |
| `doing_rfe_i` | in | 1 |  |
| `spr_bus_dat_ic_o` | out | 32 | |
| `spr_bus_ack_ic_o` | out | 1 | |
| `spr_bus_dat_immu_o` | out | 32 | |
| `spr_bus_ack_immu_o` | out | 1 | |
| `ic_hit_o` | out | 1 | |
| `ibus_req_o` | out | 1 | |
| `ibus_adr_o` | out | 32 | |
| `ibus_burst_o` | out | 1 | |
| `pc_decode_o` | out | 32 | |
| `decode_insn_o` | out | 32 | |
| `fetch_valid_o` | out | 1 | |
| `fetch_rfa_adr_o` | out | 5 | |
| `fetch_rfb_adr_o` | out | 5 | |
| `fetch_rf_adr_valid_o` | out | 1 | |
| `decode_except_ibus_err_o` | out | 1 | |
| `decode_except_itlb_miss_o` | out | 1 | |
| `decode_except_ipagefault_o` | out | 1 | |
| `fetch_exception_taken_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_fetch_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
