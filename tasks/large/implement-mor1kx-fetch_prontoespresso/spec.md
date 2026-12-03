# Implement `mor1kx_fetch_prontoespresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_fetch_prontoespresso`, removed. `mor1kx_fetch_prontoespresso.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_fetch_prontoespresso` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RESET_PC = 256`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `FEATURE_QUICK_BRANCH_DETECTION = "NONE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_fetch_prontoespresso` is the instruction fetch unit of the Pronto Espresso mor1kx pipeline. It drives the instruction bus address and request, passes returned words to decode, issues early register-file read addresses, follows direct jumps and taken branches early, accepts redirects (branch, exception, debug restart), reports bus errors, and enters a sleep indication on jump-to-self.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| OPTION_OPERAND_WIDTH | Address and data width (32) |
| OPTION_RF_ADDR_WIDTH | Register-file address width (5) |
| OPTION_RESET_PC | Fetch address after reset (256) |
| FEATURE_INSTRUCTIONCACHE | "NONE": no internal instruction buffering; only this case is graded |
| OPTION_ICACHE_BLOCK_WIDTH | Buffer sizing; no effect when graded (5) |
| FEATURE_QUICK_BRANCH_DETECTION | Unused ("NONE") |

## Ports

- **Clock/reset:** `clk` (rising edge). `rst` is active high and asynchronous.
- **Instruction bus:** `ibus_adr_o` is the current fetch address and `ibus_req_o` the request. `ibus_burst_o` is the burst flag. `ibus_ack_i` marks `ibus_dat_i` as a valid instruction. `ibus_err_i` is a bus error.
- **Decode side:** `decode_insn_o` is the instruction to decode. `fetched_pc_o` is its address bookkeeping. `fetch_ready_o` tells pipeline control that fetch can advance. `decode_except_ibus_err_o` is the bus error exception.
- **Register file:** `fetch_rfa_adr_o`, `fetch_rfb_adr_o`, `fetch_rf_re_o`.
- **Control:** `padv_i` (advance), `execute_waiting_i`, `ctrl_insn_done_i` (retire), `du_stall_i` (debug stall), `stepping_i` (single step).
- **Redirects:** `branch_occur_i` and `fetch_take_exception_branch_i` use target `branch_dest_i`. `du_restart_i` uses `du_restart_pc_i`. `pc_fetch_next_o` is the proposed next address.
- **Flags:** `flag_i`, `flag_set_i`, `flag_clear_i`.
- **Status:** `fetch_sleep_o`, `fetch_quick_branch_o`.
- **SPR/cache:** `ic_enable`, `spr_bus_*`.

## Port encodings

Instruction fields: opcode = bits [31:26], rA = [20:16], rB = [15:11], jump offset N = [25:0].

Instruction classes are meaningful only in a cycle with `ibus_ack_i`=1. Without ack, no word belongs to any class.

| Opcode | Instruction | Redirecting word? | Direct word? | Blocks RF read? |
|---|---|---|---|---|
| 0x00, 0x01 | l.j, l.jal | yes | yes | yes |
| 0x03 | l.bnf | if taken | if taken | always |
| 0x04 | l.bf | if taken | if taken | always |
| 0x08, 0x09 | sys/trap/sync group, l.rfe | yes | no | yes |
| 0x11, 0x12 | l.jr, l.jalr | yes | no | no |
| all others, including unused | | no | no | no |

- l.bf is taken when `flag_set_i` OR (`flag_i` AND NOT `flag_clear_i`).
- l.bnf is taken when `flag_clear_i` OR (NOT `flag_i` AND NOT `flag_set_i`).
- With set and clear both 1, both are taken.

The NOP word is 0x14000000.

## Behaviour and timing contract

"Cycle n" means the inputs and outputs before rising edge n. "Next" values appear after that edge. `ibus_err_i` does not change instruction classification.

### Constants
`ibus_burst_o`=0, `fetch_quick_branch_o`=0, `spr_bus_ack_ic_o`=1, `spr_bus_dat_ic_o`=0, including during reset. `ic_enable` and all `spr_bus_*` inputs have no effect.

### Combinational outputs
- `pc_fetch_next_o`: for a direct word, `ibus_adr_o` + (N sign-extended from 26 bits, times 4). Otherwise `ibus_adr_o` + 4. Both are modulo 2^32.
- `fetch_rfa_adr_o` / `fetch_rfb_adr_o`: `ibus_dat_i` rA / rB when `ibus_ack_i`=1, else 0.
- `fetch_rf_re_o`: `ibus_ack_i` AND (`padv_i` OR `stepping_i`) AND the word does not block the RF read.

### History conditions used below
- **Jump follow-up cycle.** Cycle n qualifies if cycle n−1 had a redirecting word with `padv_i`=1 and `fetch_sleep_o`=0, and cycle n−1 was not itself a jump follow-up cycle. So continuously qualifying inputs give alternate cycles.
- **Early-redirect follow-up cycle.** Cycle n qualifies if cycle n−1 had a direct word with `padv_i`=1 and `fetch_sleep_o`=0. There is no alternation.
- Neither follow-up applies if `rst` was 1 in cycle n−1 or n.
- **Fetch-enabled cycle.** This is a yes/no property of each cycle. It is yes if `rst` is 1 in this or the previous cycle. Otherwise cycle n is not enabled if any of these held in cycle n−1:
  - `ibus_err_i`, `execute_waiting_i`, `fetch_sleep_o`, or a redirecting word;
  - n−1 was not enabled and `du_stall_i`=1;
  - n−1 was enabled, and `stepping_i` AND `ibus_ack_i`;
  - n−1 was an advance-drop cycle.
  
  In all other cases it is enabled. In particular, `du_stall_i` alone does not disable an already enabled run.
- **Advance-drop cycle m.** All of these hold: m is fetch-enabled, `padv_i`=0 in m, `padv_i`=1 in m−1, and NOT ((`branch_occur_i` OR `fetch_take_exception_branch_i`) AND `fetch_ready_o`) in m−1. The m−1 values are taken as on the ports, even if m−1 was in reset.

### ibus_req_o
It is 1 if the cycle is fetch-enabled, `fetch_take_exception_branch_i`=0 and `execute_waiting_i`=0.

It is also forced to 1, regardless of those inputs, starting the cycle after an advance-drop cycle that had `ibus_ack_i`=0 and `rst`=0. It stays forced through the first later cycle with `ibus_ack_i`=1, inclusive. `ibus_err_i` does not end it. `rst` cancels it immediately.

### fetch_ready_o
`ibus_ack_i` OR `ibus_err_i` OR (this is a jump follow-up cycle).

### ibus_adr_o and fetched_pc_o (registered)
Reset sets both to OPTION_RESET_PC. At each edge, only the first matching rule applies:

| Priority | Condition | Next `ibus_adr_o` | `fetched_pc_o` |
|---|---|---|---|
| 1 | `branch_occur_i`, not an early-redirect follow-up cycle | `branch_dest_i` | holds |
| 2 | `fetch_take_exception_branch_i` AND NOT `du_stall_i` | `branch_dest_i` | holds |
| 3 | `ibus_ack_i` AND (`padv_i` OR `stepping_i`) | `pc_fetch_next_o` | takes current `ibus_adr_o` |
| 4 | `du_restart_i` | `du_restart_pc_i` | holds |
| 5 | `fetch_take_exception_branch_i` AND `du_stall_i` | `du_restart_pc_i` | holds |
| — | otherwise | holds | holds |

### decode_insn_o (registered; reset value NOP)
First match wins:
1. `fetch_sleep_o` or `du_stall_i`: NOP.
2. Load `ibus_dat_i` if all of these hold:
   - `ibus_ack_i`, and (`padv_i` OR `stepping_i`);
   - not an advance-drop cycle;
   - `fetch_take_exception_branch_i`=0;
   - NOT (`branch_occur_i` AND `padv_i` AND not an early-redirect follow-up cycle).
3. NOP if any of: `branch_occur_i` AND `padv_i`; `fetch_take_exception_branch_i`; an early-redirect follow-up cycle; `ctrl_insn_done_i` AND NOT `ibus_ack_i`.
4. Otherwise hold.

### decode_except_ibus_err_o (registered; reset 0)
First match wins:
1. Next value 0 if `du_stall_i`, or if `branch_occur_i` AND (`padv_i` OR `fetch_take_exception_branch_i`).
2. Else, in a fetch-enabled cycle, it takes `ibus_err_i`.
3. Else it holds.

### fetch_sleep_o (registered; reset 0)
1. `fetch_take_exception_branch_i` or `du_stall_i` clears it.
2. Else it is set by a direct word with N = 0 (target equals `ibus_adr_o`) while `stepping_i`=0. `padv_i` is not required.
3. Else it holds.

## Corner cases

- Reset acts immediately on all registered outputs. Combinational outputs keep following inputs during reset. For example, `ibus_req_o` = NOT `fetch_take_exception_branch_i` AND NOT `execute_waiting_i`.
- Sleep does not itself freeze `ibus_adr_o` or `fetched_pc_o`.
- `ibus_err_i` together with `ibus_ack_i` still advances the address and may load `decode_insn_o`.
- Address bits [1:0] of redirect targets are kept as supplied.
- `stepping_i` can load a word with `padv_i`=0, except in an advance-drop cycle. The address still advances in that cycle.

## Where it is used

It is instantiated in `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`). Its inputs there are:

| Input | Driver |
|---|---|
| `padv_i` | `padv_fetch_o` |
| `branch_occur_i`, `branch_dest_i` | `ctrl_branch_occur_o`, `ctrl_branch_target_o` |
| `ctrl_insn_done_i` | `ctrl_insn_done_o` |
| `du_restart_i`, `du_restart_pc_i` | `du_restart_o`, `du_restart_pc_o` |
| `fetch_take_exception_branch_i` | `fetch_take_exception_branch_o` |
| `execute_waiting_i`, `stepping_i` | `execute_waiting_o`, `stepping_o` |
| `flag_i`, `flag_set_i`, `flag_clear_i` | `flag_o`, `flag_set_o`, `flag_clear_o` |
| `ic_enable` | the instruction-cache-enable bit of `spr_sr_o` |
| `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | the CPU's `spr_bus_*_o` signals |
| `ibus_ack_i`, `ibus_err_i`, `ibus_dat_i` | the CPU's instruction bus inputs |

`decode_insn_o` drives `insn_fetch_to_decode`. The SPR data and acknowledge outputs return on `spr_bus_dat_ic_i` and `spr_bus_ack_ic_i`.

---

## Files

Edit: `mor1kx_fetch_prontoespresso.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_fetch_prontoespresso`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `ibus_err_i` | in | 1 |  |
| `ibus_ack_i` | in | 1 |  |
| `ibus_dat_i` | in | 32 |  |
| `ic_enable` | in | 1 |  |
| `padv_i` | in | 1 |  |
| `branch_occur_i` | in | 1 |  |
| `branch_dest_i` | in | 32 |  |
| `ctrl_insn_done_i` | in | 1 |  |
| `du_restart_i` | in | 1 |  |
| `du_restart_pc_i` | in | 32 |  |
| `fetch_take_exception_branch_i` | in | 1 |  |
| `execute_waiting_i` | in | 1 |  |
| `du_stall_i` | in | 1 |  |
| `stepping_i` | in | 1 |  |
| `flag_i` | in | 1 |  |
| `flag_clear_i` | in | 1 |  |
| `flag_set_i` | in | 1 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `ibus_adr_o` | out | 32 | |
| `ibus_req_o` | out | 1 | |
| `ibus_burst_o` | out | 1 | |
| `decode_insn_o` | out | 32 | |
| `fetched_pc_o` | out | 32 | |
| `fetch_ready_o` | out | 1 | |
| `fetch_rfa_adr_o` | out | 5 | |
| `fetch_rfb_adr_o` | out | 5 | |
| `fetch_rf_re_o` | out | 1 | |
| `pc_fetch_next_o` | out | 32 | |
| `decode_except_ibus_err_o` | out | 1 | |
| `fetch_sleep_o` | out | 1 | |
| `fetch_quick_branch_o` | out | 1 | |
| `spr_bus_dat_ic_o` | out | 32 | |
| `spr_bus_ack_ic_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_fetch_prontoespresso.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
