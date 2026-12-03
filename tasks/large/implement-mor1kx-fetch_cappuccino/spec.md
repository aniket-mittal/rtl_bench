# Implement `mor1kx_fetch_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_fetch_cappuccino`, removed. `mor1kx_fetch_cappuccino.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_fetch_cappuccino` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RESET_PC = 256`, `OPTION_RF_ADDR_WIDTH = 5`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_fetch_cappuccino` is the instruction fetch unit of the Cappuccino pipeline. It sequences fetch addresses (sequential, branch, mispredict, exception, debug restart), reads one instruction at a time over the instruction bus, and hands the instruction, its PC and fetch exception flags to decode. It also supplies early register-file read addresses.

## Parameters

Graded values:

- `OPTION_OPERAND_WIDTH` = 32: address and data width.
- `OPTION_RESET_PC` = 256: first fetch address after reset.
- `OPTION_RF_ADDR_WIDTH` = 5: register address width.
- `FEATURE_INSTRUCTIONCACHE` = "NONE" and `FEATURE_IMMU` = "NONE": no cache and no MMU. Only this configuration is specified here.
- The remaining `OPTION_ICACHE_*`, `OPTION_IMMU_*` and `FEATURE_IMMU_HW_TLB_RELOAD` parameters have no effect.

## Ports

- **SPR:** `spr_bus_*`: cache and MMU register access. All inputs are ignored.
- **Mode:** `ic_enable`, `supervisor_mode_i` and `padv_ctrl_i` are ignored. `immu_enable_i` still matters (see `ibus_adr_o`).
- **Instruction bus:** `ibus_req_o`, `ibus_adr_o` and `ibus_burst_o` form the request. `ibus_ack_i`, `ibus_err_i` and `ibus_dat_i` form the response.
- **Pipeline:** `padv_i` advances fetch. `pipeline_flush_i` flushes. `doing_rfe_i` marks an rfe.
- **Redirects:** `du_restart_i`/`du_restart_pc_i`, `ctrl_branch_exception_i`/`ctrl_branch_except_pc_i`, `branch_mispredict_i`/`execute_mispredict_target_i`, `decode_branch_i`/`decode_branch_target_i`. `decode_op_brcond_i` flags a conditional branch in decode.
- **To decode:** `pc_decode_o`, `decode_insn_o`, `fetch_valid_o`, `fetch_rf*`, `decode_except_*`, `fetch_exception_taken_o`.

## Behaviour and timing contract

### Constant outputs

- `ibus_burst_o`, `ic_hit_o`, `spr_bus_dat_ic_o`, `spr_bus_ack_ic_o`, `decode_except_itlb_miss_o` and `decode_except_ipagefault_o` are always 0.
- `spr_bus_dat_immu_o` and `spr_bus_ack_immu_o` are left undriven (floating) in this configuration. Do not assign them.

### Reset style

Use the `` `OR_ASYNC_RST `` convention from `mor1kx-defines.v` for `fetch_valid_o`, `decode_insn_o`, `fetch_exception_taken_o`, `decode_except_ibus_err_o` and all history conditions below, except where noted. Reset erases that history. `ibus_req_o` is reset synchronously only. `ibus_adr_o`, `pc_decode_o` and the captured bus word and acknowledge have no reset.

### Completion cycles

A cycle is a **completion** if any of these hold:

1. **Data response:** at the preceding edge, `ibus_req_o`=1 and `ibus_ack_i`=1. This is not cancelled by `rst`.
2. **Error response:** `ibus_err_i`=1 at the preceding edge, whether or not a request was outstanding. Reset clears it.
3. **Filler response:** at the preceding edge, all of: `padv_i`=1, that cycle was not a completion, `ibus_req_o`=0, and either a *new exception* or a *mispredict hold* (defined below) was present. Reset clears it.

Call a completion with `padv_i`=1 an **accept**.

### History conditions

- **New exception:** `ctrl_branch_exception_i` is 1 now and was 0 at the preceding edge. After reset, the previous value counts as 0.
- **Branch window:** opens after an edge with `decode_op_brcond_i`=1 and (accept or `doing_rfe_i`). It stays open until a later edge with accept, `du_restart_i` or `pipeline_flush_i`. At the opening edge, `pipeline_flush_i` prevents opening, but a simultaneous accept or restart does not.
- **Mispredict pending:** begins after an edge with the branch window open, `branch_mispredict_i`=1 and `padv_i`=1, provided that edge has no accept, `du_restart_i` or `pipeline_flush_i`. It ends after any later edge with one of those three.
- **Mispredict hold:** mispredict pending, or (`branch_mispredict_i` and branch window open).
- **Flushing:** `pipeline_flush_i`, or new exception, or *flush pending*. Flush pending begins after an edge with `pipeline_flush_i`=1 and neither accept nor `du_restart_i`. It lasts through the next cycle that has an accept or `du_restart_i`.

### Fetch address

The current fetch address is `OPTION_RESET_PC` after reset. It changes only at edges with accept, `doing_rfe_i` or `du_restart_i`. The new value is chosen by this priority:

1. `du_restart_i`: `du_restart_pc_i`
2. `ctrl_branch_exception_i` and not `fetch_exception_taken_o`: `ctrl_branch_except_pc_i`
3. `branch_mispredict_i` or mispredict pending: `execute_mispredict_target_i`
4. `decode_branch_i`: `decode_branch_target_i`
5. otherwise: current address + 4, wrapping modulo 2^32

### Instruction bus

- Once `ibus_req_o` is 1, it and `ibus_adr_o` hold until an edge with `ibus_ack_i` or `ibus_err_i`. `ibus_req_o` is 0 in the following cycle. Flushes and redirects do not abort the request.
- A request launches at an edge where `ibus_req_o`=0, `padv_i`=1, the cycle is not a completion, and (`immu_enable_i` or not `ctrl_branch_exception_i` or `doing_rfe_i`). `ibus_req_o` is 1 from the next cycle.
- On launch with `immu_enable_i`=0, `ibus_adr_o` takes the current fetch address (the value before any change at that edge).
- On launch with `immu_enable_i`=1, `ibus_adr_o` becomes an undriven value (all `z`; there is no translation source).
- Otherwise `ibus_adr_o` holds.
- `rst` forces `ibus_req_o` to 0 after an edge, but `ibus_adr_o` still loads if the launch condition holds.

### Register-file outputs (combinational)

- `fetch_rf_adr_valid_o` = completion and `padv_i`. It can be 1 during reset after a data response.
- The *presented word* is NOP in a filler-response cycle. Otherwise it is the `ibus_dat_i` value from the most recent edge at which `ibus_req_o` was 1, with or without acknowledge.
- `fetch_rfa_adr_o` is bits [20:16] of the presented word. `fetch_rfb_adr_o` is bits [15:11].

### Registered decode outputs (visible after the edge)

- **`fetch_valid_o`:** reset 0. It becomes 0 if `pipeline_flush_i`. Otherwise it becomes 1 if (accept and no mispredict hold), or if (`padv_i`=0 and it is already 1). Otherwise 0. A new exception or flush pending alone does not suppress it.
- **`decode_insn_o`:** reset NOP. It becomes NOP at any edge in an error-response cycle or while flushing, regardless of `padv_i`. Otherwise, on accept without mispredict hold, it takes the presented word. Otherwise it holds.
- **`pc_decode_o`:** on any edge with accept and no mispredict hold (even if flushing or in reset), it takes the current fetch address from before that edge's update. Otherwise it holds.
- **`fetch_exception_taken_o`:** reset 0. It is 1 for the cycle after an edge with accept, `ctrl_branch_exception_i`=1 and the output currently 0. Hence it is never 1 in two consecutive cycles.
- **`decode_except_ibus_err_o`:** reset 0. Priority at each edge: `du_restart_i` clears it; else an error-response cycle sets it; else `ctrl_branch_exception_i` clears it; else it holds. This is two edges from `ibus_err_i` to the output.

## Port encodings

NOP is `` {`OR1K_OPCODE_NOP, 26'd0} ``. The register fields are `` `OR1K_RA_SELECT `` and `` `OR1K_RB_SELECT ``.

## Corner cases

- Simultaneous `ibus_ack_i` and `ibus_err_i` during a request produce one completion that is both a data and an error response. `decode_insn_o` becomes NOP.
- A stray `ibus_ack_i` without a request is ignored. A stray `ibus_err_i` is not.
- A completion with `padv_i`=0 lasts one cycle and does not advance the address or load `pc_decode_o`/`decode_insn_o` (flush or error NOP still applies).
- No request can launch during a completion cycle.

## Where it is used

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (`mor1kx_cpu_cappuccino`). The control unit drives `padv_i` (`padv_fetch_o`), `padv_ctrl_i`, flush, rfe, exception and debug restart signals, the SPR bus, and the SR bits ICE, IME and SM. Decode drives the branch and conditional-branch signals. The mispredict signals come from the CPU's `branch_mispredict_o` and `execute_mispredict_target_o`. The instruction bus comes from the CPU's external interface.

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
