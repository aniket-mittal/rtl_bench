# Implement `mor1kx_fetch_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_fetch_espresso`, removed. `mor1kx_fetch_espresso.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_fetch_espresso` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RESET_PC = 256` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_fetch_espresso` is the instruction fetch unit of the espresso mor1kx CPU. It requests 32-bit instructions on a simple instruction bus, supplies the fetch address, passes instructions to decode, presents early register-file read addresses, reports fetch availability to pipeline control, and handles branches, exceptions, debug restart/stall, single-stepping and bus errors.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Address/PC width | 32 |
| `OPTION_RF_ADDR_WIDTH` | Register-file address width | 5 |
| `OPTION_RESET_PC` | Fetch address after reset | 256 |

## Ports

- **Clock/reset:** `clk` (rising edge), `rst` (active high; use the design's standard `` `OR_ASYNC_RST `` reset convention).
- **Instruction bus:** `ibus_req_o` (request), `ibus_adr_o` (address), `ibus_burst_o`, `ibus_ack_i` (data valid), `ibus_err_i` (bus error), `ibus_dat_i` (instruction word).
- **Pipeline control:** `padv_i` (advance fetch), `execute_waiting_i` (execute is busy), `branch_occur_i` and `branch_dest_i` (branch and target), `fetch_take_exception_branch_i` (redirect for exception), `stepping_i` (single-step).
- **Debug:** `du_stall_i` (CPU stalled), `du_restart_i` and `du_restart_pc_i` (restart at address).
- **Outputs to decode/control:** `decode_insn_o`, `decode_except_ibus_err_o`, `next_fetch_done_o`, `fetch_advancing_o`, `fetch_rfa_adr_o`, `fetch_rfb_adr_o`, `pc_fetch_o`, `pc_fetch_next_o`.

## Behaviour and timing contract

Cycle n ends at a rising edge. All inputs and outputs below are cycle n values unless marked (n−1) or (n−2). "Next" means the value visible after the edge ending cycle n. Inputs are never qualified by `ibus_req_o` unless stated: acks and errors act even when no request is shown.

### Port conditions used below

- **Taken** = `branch_occur_i` AND `padv_i`.
- **Completion** = (`ibus_ack_i` OR `ibus_err_i`) AND NOT Taken.
- **Completion-ended(n)** = Completion(n−1) AND NOT Completion(n).
- **Completion-began-last-cycle(n)** = Completion(n−1) AND NOT Completion(n−2).
- For all history terms, cycles with `rst` asserted (and anything before them) count as Completion = 0, `branch_occur_i` = 0 and `fetch_advancing_o` = 0.
- **Accepted word(n):** `ibus_dat_i` from the most recent earlier cycle, since reset, in which `ibus_ack_i` was 1, Taken was false, and (`execute_waiting_i` was 0 OR Available was false in that cycle). If there is no such cycle, it is 0x14000000. `ibus_err_i` and `fetch_take_exception_branch_i` do not affect acceptance.
- **Available(n):** consider the most recent earlier cycle, since reset, having `fetch_take_exception_branch_i`, or `padv_i`, or (`ibus_ack_i` AND `execute_waiting_i`). Available is false if there is none. Otherwise, judged in that cycle in this priority: if `fetch_take_exception_branch_i`, false; else if `padv_i`, it equals `ibus_ack_i` AND NOT `branch_occur_i`; else true.
- **Link-hold(n)** = Completion(n) AND the Accepted word(n) is a jump-and-link (see encodings).
- **Error-pending(n):** some earlier cycle since reset had `ibus_err_i`=1 with `fetch_take_exception_branch_i`=0, and neither that cycle nor any later earlier cycle had `fetch_take_exception_branch_i`=1 after it.

### Combinational and constant outputs

- `ibus_burst_o` is always 0.
- `pc_fetch_o` equals `ibus_adr_o` (the fetch address). `pc_fetch_next_o` = `ibus_adr_o` + 4, modulo 2^32. Both change only when the fetch address changes.
- `fetch_rfa_adr_o` = bits [20:16] of Accepted word(n); `fetch_rfb_adr_o` = bits [15:11]. They are therefore visible one cycle after acceptance. Both are 0 after reset.
- `next_fetch_done_o` = (Completion(n−1) OR Available(n)) AND NOT (`fetch_advancing_o`(n−1) AND `branch_occur_i`(n−1)). It is 0 in reset.
- `fetch_advancing_o` = (`padv_i` OR `fetch_take_exception_branch_i` OR `stepping_i`) AND `next_fetch_done_o`. This is combinational in the current inputs.

### `ibus_adr_o` (reset: `OPTION_RESET_PC`)

The next value is chosen in this priority:

1. If `du_restart_i`: `du_restart_pc_i`.
2. Else if `fetch_take_exception_branch_i`: `branch_dest_i`.
3. Else an update happens if either:
   - (a) (Taken, or `ibus_ack_i` AND NOT `ibus_err_i`) AND (NOT `execute_waiting_i` OR NOT Available) AND NOT Link-hold; or
   - (b) `branch_occur_i`(n) AND NOT `branch_occur_i`(n−1) AND Completion-ended(n). This applies regardless of `execute_waiting_i`.
   
   When updating, the value is `branch_dest_i` if Taken, otherwise the current address + 4. So (b) without `padv_i` increments and does not jump.
4. Else hold.

### `ibus_req_o` (reset: 1)

Next value, first matching rule:

1. `fetch_take_exception_branch_i` or `du_restart_i`: 1.
2. `padv_i`: NOT `branch_occur_i` AND NOT `du_stall_i`.
3. `du_stall_i`: current `ibus_req_o` AND NOT Completion.
4. `ibus_req_o`=0, and `execute_waiting_i`, Error-pending, Link-hold and `stepping_i` are all false: 1.
5. Completion AND (`execute_waiting_i` OR `ibus_err_i` OR `stepping_i`): 0.
6. Otherwise hold.

### `decode_insn_o` (reset: 0x14000000)

Next value, first matching rule:

1. `fetch_take_exception_branch_i`, or (`du_stall_i` AND NOT `execute_waiting_i`): 0x14000000.
2. Any of the following loads Accepted word(n), which is the word as seen before this edge, never the `ibus_dat_i` being accepted at this edge:
   - `padv_i` AND (Completion(n−1) OR Completion(n) OR Available(n)) AND NOT `branch_occur_i`(n−1);
   - Taken AND Completion-began-last-cycle(n);
   - Completion-ended(n) AND `stepping_i`.
3. Otherwise hold.

### `decode_except_ibus_err_o` (reset: 0)

Next value, first matching rule:

1. ((`padv_i` OR `fetch_take_exception_branch_i`) AND `branch_occur_i`) OR `du_stall_i`: 0.
2. Current `ibus_req_o`=1: `ibus_err_i`.
3. Otherwise hold.

## Port encodings

| Item | Value |
|---|---|
| Opcode field | bits [31:26] |
| rA field | bits [20:16] |
| rB field | bits [15:11] |
| Jump-and-link opcodes | l.jal = 6'h01, l.jalr = 6'h12 (only these) |
| NOP word emitted | opcode 6'h05, other bits 0 (0x14000000) |

Use the macros in `mor1kx-defines.v`. No other opcodes, including other jumps and branches, get special treatment. All other bits pass through unchanged.

## Corner cases

- `ibus_ack_i` and `ibus_err_i` together: this is a Completion. The word is accepted (if the acceptance conditions hold), rule 3(a) of the address does not apply, and Error-pending is set unless there is a simultaneous exception redirect.
- Taken suppresses Completion and acceptance in that cycle, but `ibus_err_i` still sets Error-pending and can still matter to `decode_except_ibus_err_o` under its own priority.
- `du_restart_i` beats an exception redirect for the address. It does not itself affect `decode_insn_o`, Available or Error-pending.
- Randomized inputs may assert any combination; no protocol is assumed.

## Where it is used

`design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`) instantiates it. The control unit's signals drive these inputs:

| Input | Driver |
|---|---|
| `padv_i` | `padv_fetch_o` |
| `branch_occur_i` | `ctrl_branch_occur_o` |
| `branch_dest_i` | `ctrl_branch_target_o` |
| `du_restart_i` | `du_restart_o` |
| `du_restart_pc_i` | `du_restart_pc_o` |
| `fetch_take_exception_branch_i` | `fetch_take_exception_branch_o` |
| `execute_waiting_i` | `execute_waiting_o` |
| `stepping_i` | `stepping_o` |

`du_stall_i` and the `ibus_*` inputs come from the CPU's same-named ports. `decode_insn_o` connects as `insn_fetch_to_decode` to `mor1kx_decode`.

---

## Files

Edit: `mor1kx_fetch_espresso.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_fetch_espresso`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `ibus_err_i` | in | 1 |  |
| `ibus_ack_i` | in | 1 |  |
| `ibus_dat_i` | in | 32 |  |
| `padv_i` | in | 1 |  |
| `branch_occur_i` | in | 1 |  |
| `branch_dest_i` | in | 32 |  |
| `du_restart_i` | in | 1 |  |
| `du_restart_pc_i` | in | 32 |  |
| `fetch_take_exception_branch_i` | in | 1 |  |
| `execute_waiting_i` | in | 1 |  |
| `du_stall_i` | in | 1 |  |
| `stepping_i` | in | 1 |  |
| `ibus_adr_o` | out | 32 | |
| `ibus_req_o` | out | 1 | |
| `ibus_burst_o` | out | 1 | |
| `decode_insn_o` | out | 32 | |
| `next_fetch_done_o` | out | 1 | |
| `fetch_rfa_adr_o` | out | 5 | |
| `fetch_rfb_adr_o` | out | 5 | |
| `pc_fetch_o` | out | 32 | |
| `pc_fetch_next_o` | out | 32 | |
| `decode_except_ibus_err_o` | out | 1 | |
| `fetch_advancing_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_fetch_espresso.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
