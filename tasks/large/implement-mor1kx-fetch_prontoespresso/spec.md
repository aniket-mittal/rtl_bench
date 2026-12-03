# Implement `mor1kx_fetch_prontoespresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_fetch_prontoespresso`, removed. `mor1kx_fetch_prontoespresso.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_fetch_prontoespresso` is used.

It is instantiated in `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RESET_PC = 256`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `FEATURE_QUICK_BRANCH_DETECTION = "NONE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_fetch_prontoespresso` is the instruction fetch stage of the "prontoespresso" mor1kx pipeline. It:

- keeps the fetch PC and drives a simple, non-burst instruction bus;
- registers the fetched instruction into the decode stage;
- issues early register-file read addresses;
- predecodes jumps and branches so that PC-relative targets are taken immediately;
- handles redirects from control (branches, exceptions) and the debug unit;
- enters a "sleep" state on a taken jump-to-self;
- reports instruction bus errors.

It optionally contains a "mini cache", which is **not present** in the graded configuration.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| OPTION_OPERAND_WIDTH | 32 | Width of addresses, PCs and SPR data |
| OPTION_RF_ADDR_WIDTH | 5 | Register-file address width |
| OPTION_RESET_PC | 256 | Reset value of the PC registers |
| FEATURE_INSTRUCTIONCACHE | "NONE" | Mini cache exists only if "ENABLED" |
| OPTION_ICACHE_BLOCK_WIDTH | 5 | Mini cache size (log2 of words); unused here |
| FEATURE_QUICK_BRANCH_DETECTION | "NONE" | Not used by the module at all |

Only the no-mini-cache configuration needs to be implemented. In it, a "mini cache hit" is permanently false, the incoming instruction is always `ibus_dat_i`, and "instruction ready" is exactly `ibus_ack_i`.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Rising-edge clock; active-high reset |
| Instruction bus | `ibus_adr_o`, `ibus_req_o`, `ibus_burst_o` | Fetch address, request, burst (never used) |
| | `ibus_ack_i`, `ibus_err_i`, `ibus_dat_i` | Data valid, bus error, instruction word |
| | `ic_enable` | Instruction cache enable; unused |
| Pipeline control | `padv_i` | Advance the fetch stage |
| | `execute_waiting_i` | Execute stage is stalling |
| | `ctrl_insn_done_i` | Control stage retired an instruction |
| | `fetch_ready_o` | Fetch stage is ready |
| Redirects | `branch_occur_i`, `branch_dest_i` | Branch indication and target (the target is also used for exceptions) |
| | `fetch_take_exception_branch_i` | Take an exception redirect |
| Debug | `du_stall_i`, `stepping_i` | CPU stalled; single-stepping |
| | `du_restart_i`, `du_restart_pc_i` | Debug restart and its PC |
| Flags | `flag_i`, `flag_set_i`, `flag_clear_i` | Current flag, and pending set and clear |
| To decode/RF | `decode_insn_o` | Registered instruction to decode |
| | `fetched_pc_o` | PC of the instruction last accepted |
| | `pc_fetch_next_o` | Next fetch PC (combinational) |
| | `fetch_rfa_adr_o`, `fetch_rfb_adr_o`, `fetch_rf_re_o` | Register-file read addresses and read enable |
| | `decode_except_ibus_err_o` | Registered instruction bus error exception |
| | `fetch_sleep_o` | Sleeping on a jump-to-self |
| | `fetch_quick_branch_o` | Zero-delay branch target (mini cache only) |
| SPR | `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | Used only by the mini cache; unused here |
| | `spr_bus_dat_ic_o`, `spr_bus_ack_ic_o` | SPR read data and acknowledge |

## Behaviour

### State

"Macro reset" means the register uses `rst` as its reset, with the sensitivity list `posedge clk` followed by the project macro `OR_ASYNC_RST` from `mor1kx-defines.v` (use the macro; do not hard-code the reset style).

| Register | Reset | Notes |
|---|---|---|
| `pc` (32) | OPTION_RESET_PC | macro reset |
| `fetched_pc` (32) | OPTION_RESET_PC | macro reset |
| `decode_insn_o` (32) | 0x14000000 (the NOP value used here: opcode 0x05, all other bits 0) | macro reset |
| `fetch_req` | **1** | macro reset |
| `jump_insn_in_decode` | 0 | macro reset |
| `took_early_calc_pc` | 0 | macro reset |
| `decode_except_ibus_err_o` | 0 | macro reset |
| `sleep` | 0 | macro reset |
| `complete_current_req` | 0 | macro reset |
| `took_early_pc_onto_cache_hit` | 0 | macro reset; see "Vestigial state" |
| `waited_with_early_pc_onto_cache_hit` | 0 | macro reset; see "Vestigial state" |
| `padv_r` | none | plain clocked, no reset |
| `took_branch` | none | plain clocked, no reset |

### Predecode (combinational)

The opcode is `ibus_dat_i[31:26]`. It defines three internal signals: `early` (target computed here), `will_branch` and `no_rf_read`. All three are 0 when `ibus_ack_i` is 0. When `ibus_ack_i` is 1:

| Opcode | Instruction | `early` | `will_branch` | `no_rf_read` |
|---|---|---|---|---|
| 0x00, 0x01 | l.j, l.jal | 1 | 1 | 1 |
| 0x11, 0x12 | l.jr, l.jalr | 0 | 1 | 0 |
| 0x03 | l.bnf | T_bnf | T_bnf | 1 |
| 0x04 | l.bf | T_bf | T_bf | 1 |
| 0x08, 0x09 | sys/trap/sync group, l.rfe | 0 | 1 | 1 |
| all others | | 0 | 0 | 0 |

- T_bnf = NOT(`flag_i` OR `flag_set_i`) OR `flag_clear_i`
- T_bf = (`flag_i` AND NOT `flag_clear_i`) OR `flag_set_i`

These formulas apply even when set and clear are both asserted. Decoding uses only the 6-bit opcode; no sub-fields are checked.

### Derived signals

- **Early target:** `pc` + {4 copies of `ibus_dat_i[25]`, `ibus_dat_i[25:0]`, 2'b00}, modulo 2^32.
- **`will_sleep`:** `early` AND (early target equals `pc`), which means `early` with `ibus_dat_i[25:0]` equal to 0.
- **`padv_deasserted`:** `padv_r` AND NOT `padv_i` AND `fetch_req` AND NOT `took_branch`.
- **`hold`:** equal to `waited_with_early_pc_onto_cache_hit` (always 0 after reset).

### Combinational outputs

| Output | Value |
|---|---|
| `ibus_adr_o` | `pc` |
| `ibus_req_o` | (`fetch_req` AND NOT `fetch_take_exception_branch_i` AND NOT `execute_waiting_i`) OR `complete_current_req` |
| `ibus_burst_o` | 0 |
| `pc_fetch_next_o` | early target if `early`, else `pc` + 4 |
| `fetched_pc_o` | `fetched_pc` |
| `fetch_ready_o` | `ibus_ack_i` OR `jump_insn_in_decode` OR `ibus_err_i` |
| `fetch_rfa_adr_o` | `ibus_dat_i[20:16]` if `ibus_ack_i`, else 0 |
| `fetch_rfb_adr_o` | `ibus_dat_i[15:11]` if `ibus_ack_i`, else 0 |
| `fetch_rf_re_o` | `ibus_ack_i` AND (`padv_i` OR `stepping_i`) AND NOT (`no_rf_read` OR `hold`) |
| `fetch_sleep_o` | `sleep` |
| `fetch_quick_branch_o` | 0 |
| `spr_bus_ack_ic_o` | constant 1, regardless of strobe |
| `spr_bus_dat_ic_o` | constant 0 |

`decode_insn_o` and `decode_except_ibus_err_o` are registered outputs.

### Sequential updates

In each list below, the first matching condition after reset wins. If none matches, the register holds. All right-hand sides use pre-edge values.

**`pc` and `fetched_pc`** (one shared priority chain)

1. `branch_occur_i` AND NOT `took_early_calc_pc`: `pc` ← `branch_dest_i`.
2. `fetch_take_exception_branch_i` AND NOT `du_stall_i`: `pc` ← `branch_dest_i`.
3. `ibus_ack_i` AND (`padv_i` OR `stepping_i`) AND NOT `hold`: `pc` ← `pc_fetch_next_o`, and `fetched_pc` ← old `pc`.
4. `du_restart_i`: `pc` ← `du_restart_pc_i`.
5. `fetch_take_exception_branch_i` AND `du_stall_i`: `pc` ← `du_restart_pc_i`.

`fetched_pc` changes only in case 3.

**`decode_insn_o`**

1. `sleep` OR `du_stall_i`: NOP.
2. Accept: `ibus_ack_i` AND (`padv_i` OR `stepping_i`) AND NOT `padv_deasserted` AND NOT `hold` AND NOT ((`branch_occur_i` AND `padv_i` AND NOT `took_early_calc_pc`) OR `fetch_take_exception_branch_i`): load `ibus_dat_i`.
3. `branch_occur_i` AND `padv_i`: NOP.
4. `fetch_take_exception_branch_i`: NOP.
5. `took_early_calc_pc`: NOP.
6. `ctrl_insn_done_i` AND NOT `ibus_ack_i`: NOP.

NOP is 0x14000000. Note that the accept condition includes `padv_deasserted`, but the `pc` update does not.

**`fetch_req`** becomes 0 if any of the following holds, and otherwise becomes 1 (it never simply holds):

- `fetch_req` AND `stepping_i` AND `ibus_ack_i`
- NOT `fetch_req` AND `du_stall_i`
- `ibus_err_i`
- `sleep`
- `will_branch`
- `execute_waiting_i`
- `padv_deasserted`

**`jump_insn_in_decode`** (assigned every cycle): NOT `sleep` AND NOT `jump_insn_in_decode` AND `will_branch` AND `ibus_ack_i` AND `padv_i`.

**`took_early_calc_pc`** (assigned every cycle): NOT `sleep` AND `will_branch` AND `early` AND `padv_i`.

**`decode_except_ibus_err_o`**

1. ((`padv_i` OR `fetch_take_exception_branch_i`) AND `branch_occur_i`) OR `du_stall_i`: 0.
2. `fetch_req`: load `ibus_err_i`.

**`sleep`**

1. `fetch_take_exception_branch_i` OR `du_stall_i`: 0.
2. `will_sleep` AND NOT `stepping_i`: 1.

**`complete_current_req`**

1. `fetch_req` AND `padv_deasserted` AND NOT `ibus_ack_i`: 1.
2. `ibus_ack_i` AND `complete_current_req`: 0.

**`padv_r`** ← `padv_i` every clock edge, including during reset.

**`took_branch`** ← (`branch_occur_i` OR `fetch_take_exception_branch_i`) AND `fetch_ready_o`, every clock edge, including during reset.

### Vestigial state

These two registers belong to the mini cache logic. With no mini cache they stay 0 after reset. Implement them under these names to keep the formal equivalence check straightforward.

- **`took_early_pc_onto_cache_hit`:**
  1. If `padv_i`, load (`took_early_calc_pc` AND hit AND NOT `fetch_take_exception_branch_i`), where hit is the constant 0.
  2. Otherwise, if `ctrl_insn_done_i`, load 0.
- **`waited_with_early_pc_onto_cache_hit`:**
  1. If `took_branch_r` OR `padv_i`, load `took_early_pc_onto_cache_hit` AND NOT `fetch_ready_o`.
  2. Otherwise, if `ctrl_insn_done_i`, load 0.

Here `took_branch_r` is a one-cycle delayed copy of `took_branch`, clocked without reset.

The original also has a two-bit history of `took_early_calc_pc` and a "new instruction wasn't ready" flag. Neither can affect any output in this configuration, so they may be omitted.

## Timing

- **Fetch:** `ibus_adr_o` is `pc`. In a cycle with `ibus_ack_i`, the RF addresses are valid combinationally. If the instruction is accepted, `decode_insn_o`, `fetched_pc_o` and the new `pc` appear in the next cycle. Back-to-back acks can accept one instruction per cycle.
- **Branch or jump arriving** (ack with `will_branch`): `fetch_req` is 0 in the next cycle. If `padv_i` was high, `jump_insn_in_decode` makes `fetch_ready_o` high for that next cycle. If `early` was also set, `took_early_calc_pc` is high for that cycle, so a coincident `branch_occur_i` does not reload `pc`.
- **Execute stall:** `execute_waiting_i` drops `ibus_req_o` combinationally (unless `complete_current_req` is set) and clears `fetch_req` at the next edge.
- **`padv_i` falling during a request:** if no ack arrives in that cycle, `complete_current_req` keeps `ibus_req_o` high from the next cycle until the cycle containing the ack, inclusive. This overrides both exception and execute-wait gating.
- **Sleep:** it is set the cycle after a qualifying jump-to-self. While asleep, decode receives NOPs and `fetch_req` clears. Sleep ends only through an exception redirect, `du_stall_i` or reset.

## Corner cases

- The logic acts on `ibus_ack_i` whether or not `ibus_req_o` is asserted.
- `ibus_ack_i` and `ibus_err_i` may be high together. The instruction is still predecoded and can be accepted, while `fetch_req` clears.
- `pc` can advance on an ack under `du_stall_i` (with `padv_i` or `stepping_i`), even though decode gets a NOP.
- `stepping_i` acts like `padv_i` for PC advance, instruction acceptance and `fetch_rf_re_o`. It does not do so for `jump_insn_in_decode` or `took_early_calc_pc`.
- While `du_stall_i` is held, `fetch_req` stays 0 once it is 0, provided the stall persists. If it is 1 when the stall starts, it clears only if one of the other clearing conditions applies. A 0 value cannot return to 1 during the stall.
- An exception with `du_stall_i` loads `du_restart_pc_i` only if no higher-priority `pc` case matches. In particular, `branch_occur_i` without `took_early_calc_pc` still wins and loads `branch_dest_i`.
- `complete_current_req` is not cleared by errors, exceptions, stall or sleep; only by ack or reset.

## Submodules

None.

## Where it is used

The module is instantiated once, in `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`), with the instance name `mor1kx_fetch_prontoespresso`. All parameters except FEATURE_QUICK_BRANCH_DETECTION are passed through from the CPU.

| Port | Connected to in the CPU |
|---|---|
| `padv_i` | `padv_fetch_o` |
| `branch_occur_i`, `branch_dest_i` | `ctrl_branch_occur_o`, `ctrl_branch_target_o` |
| `ctrl_insn_done_i` | `ctrl_insn_done_o` |
| `du_restart_i`, `du_restart_pc_i` | `du_restart_o`, `du_restart_pc_o` |
| `fetch_take_exception_branch_i` | `fetch_take_exception_branch_o` |
| `execute_waiting_i`, `stepping_i` | `execute_waiting_o`, `stepping_o` |
| `flag_i`, `flag_set_i`, `flag_clear_i` | `flag_o`, `flag_set_o`, `flag_clear_o` |
| `ic_enable` | the ICE bit of `spr_sr_o` |
| `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | `spr_bus_addr_o[15:0]`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` |
| `decode_insn_o` | `insn_fetch_to_decode` |
| `spr_bus_dat_ic_o`, `spr_bus_ack_ic_o` | `spr_bus_dat_ic_i`, `spr_bus_ack_ic_i` |
| `clk`, `rst`, the `ibus_*` ports and the remaining outputs | CPU signals of the same name |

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
