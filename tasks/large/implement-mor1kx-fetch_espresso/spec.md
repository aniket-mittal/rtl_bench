# Implement `mor1kx_fetch_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_fetch_espresso`, removed. `mor1kx_fetch_espresso.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_fetch_espresso` is used.

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RESET_PC = 256` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_fetch_espresso` is the instruction fetch stage of the "espresso" mor1kx CPU pipeline. It:

- keeps the fetch program counter and drives a simple instruction bus (request/acknowledge/error);
- holds one received instruction word in an instruction buffer and passes it to decode through a registered output;
- reads the register file source addresses early, from the buffered word;
- handles branches, exception entry, debug-unit restart and stall, single stepping and instruction bus errors.

It instantiates **no submodules**.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Width of addresses and PCs | 32 |
| `OPTION_RF_ADDR_WIDTH` | Width of register file address outputs | 5 |
| `OPTION_RESET_PC` | PC value after reset | 256 (0x00000100) |

## Ports

**Clock and reset**
- `clk`: rising-edge clock.
- `rst`: active-high reset. For every register, write the sensitivity list as `posedge clk` followed by the macro `` `OR_ASYNC_RST `` from `mor1kx-defines.v`, with `rst` tested first. This gives the same reset style (synchronous or asynchronous) as the rest of the design.

**Instruction bus**
- `ibus_adr_o`: fetch address.
- `ibus_req_o`: fetch request.
- `ibus_burst_o`: burst indication.
- `ibus_ack_i`: data valid.
- `ibus_err_i`: bus error.
- `ibus_dat_i`: instruction word.

**Pipeline control**
- `padv_i`: advance the fetch stage.
- `branch_occur_i`: a branch or jump is being indicated.
- `branch_dest_i`: branch or exception target.
- `fetch_take_exception_branch_i`: redirect to the exception vector given on `branch_dest_i`.
- `execute_waiting_i`: the execute stage is busy.
- `next_fetch_done_o`: a fetched instruction is available.
- `fetch_advancing_o`: the fetch stage is moving on this cycle.

**Debug**
- `du_restart_i`, `du_restart_pc_i`: restart fetching at a given PC.
- `du_stall_i`: CPU stalled by the debug unit.
- `stepping_i`: single-step mode, so only one instruction should be fetched.

**To decode, register file and control**
- `decode_insn_o`: registered instruction for decode.
- `decode_except_ibus_err_o`: registered instruction bus error flag.
- `fetch_rfa_adr_o`, `fetch_rfb_adr_o`: early register source addresses.
- `pc_fetch_o`: current fetch PC.
- `pc_fetch_next_o`: current fetch PC plus 4.

## Behaviour

### Encodings

Use the macros from `mor1kx-defines.v`. The numbers below are the standard OR1K values; the macros are authoritative.

| Item | Definition |
|---|---|
| Opcode field | `` `OR1K_OPCODE_SELECT ``, bits [31:26] |
| rA field | `` `OR1K_RA_SELECT ``, bits [20:16] |
| rB field | `` `OR1K_RB_SELECT ``, bits [15:11] |
| JAL opcode | `` `OR1K_OPCODE_JAL ``, 0x01 |
| JALR opcode | `` `OR1K_OPCODE_JALR ``, 0x12 |
| "NOP word" | `` `OR1K_OPCODE_NOP `` (0x05) in bits [31:26], bits [25:0] all zero (0x14000000) |

### State

| Register | Width | Reset value |
|---|---|---|
| PC | operand width | `OPTION_RESET_PC` |
| REQ (request flag) | 1 | **1** |
| `decode_insn_o` | 32 | NOP word |
| `decode_except_ibus_err_o` | 1 | 0 |
| BUF (instruction buffer) | 32 | NOP word |
| BUFV (next instruction buffered) | 1 | 0 |
| DONE_R | 1 | 0 |
| DONE_RISE_R | 1 | 0 |
| BR_R | 1 | 0 |
| ADV_BR | 1 | 0 |
| ERRWAIT (waiting for exception after bus error) | 1 | 0 |

### Derived combinational terms

All of these use current inputs and current (pre-edge) register values.

- `taking` = `branch_occur_i` AND `padv_i`.
- `done` = (`ibus_ack_i` OR `ibus_err_i`) AND NOT `taking`.
- `done_fall` = DONE_R AND NOT `done`.
- `br_rise` = `branch_occur_i` AND NOT BR_R.
- `awkward` = `br_rise` AND `done_fall`. This covers a bus stream ending just as a new branch is requested.
- `jal_hold` = (BUF opcode is JAL or JALR) AND `done`. All other opcodes, including other jumps and branches, do not count.

### Combinational outputs

| Output | Value |
|---|---|
| `ibus_adr_o` | PC |
| `ibus_req_o` | REQ |
| `ibus_burst_o` | constant 0 |
| `pc_fetch_o` | PC |
| `pc_fetch_next_o` | PC + 4, modulo 2^32. Low address bits are not masked. |
| `fetch_rfa_adr_o` | BUF rA field |
| `fetch_rfb_adr_o` | BUF rB field |
| `next_fetch_done_o` | (DONE_R OR BUFV) AND NOT ADV_BR |
| `fetch_advancing_o` | (`padv_i` OR `fetch_take_exception_branch_i` OR `stepping_i`) AND `next_fetch_done_o` |

The register address outputs come from BUF, not from `ibus_dat_i` or `decode_insn_o`.

### PC

PC loads when **any** of these is true, and otherwise holds:

1. `fetch_take_exception_branch_i`;
2. ((`done` AND NOT `ibus_err_i`) OR `taking`) AND (NOT `execute_waiting_i` OR NOT BUFV) AND NOT `jal_hold`;
3. `awkward`;
4. `du_restart_i`.

The loaded value is chosen independently of which condition fired, by this priority:

1. if `du_restart_i`: `du_restart_pc_i`;
2. else if `fetch_take_exception_branch_i` OR `taking`: `branch_dest_i`;
3. else: PC + 4.

So `awkward` without `padv_i` loads PC + 4, not the branch target. `awkward` loads even when `jal_hold`, `execute_waiting_i` or a bus error would block condition 2.

### REQ

First matching rule wins:

| Priority | Condition | Next REQ |
|---|---|---|
| 1 | `fetch_take_exception_branch_i` OR `du_restart_i` | 1 |
| 2 | `padv_i` | NOT `branch_occur_i` AND NOT `du_stall_i` |
| 3 | `du_stall_i` | REQ AND NOT `done` |
| 4 | REQ = 0, and none of `execute_waiting_i`, ERRWAIT, `jal_hold`, `stepping_i` | 1 |
| 5 | `done` AND (`execute_waiting_i` OR `ibus_err_i` OR `stepping_i`) | 0 |
| 6 | otherwise | hold |

When rule 4 does not match (for any reason, including REQ already being 1), rule 5 is still evaluated.

### BUF

BUF loads `ibus_dat_i` when `ibus_ack_i` AND (NOT `execute_waiting_i` OR NOT BUFV) AND NOT `taking`. Otherwise it holds.

- It depends on `ibus_ack_i` only. `ibus_err_i` alone never loads it, and ack together with err still loads it.
- The exception, restart, stall and REQ signals do not affect it.

### BUFV

First matching rule wins:

1. `fetch_take_exception_branch_i`: 0.
2. `padv_i`: `ibus_ack_i` AND NOT `branch_occur_i`.
3. `ibus_ack_i` AND `execute_waiting_i`: 1.
4. Otherwise hold.

`du_restart_i` and `du_stall_i` have no direct effect on BUFV.

### `decode_insn_o` (registered)

First matching rule wins:

1. `fetch_take_exception_branch_i` OR (`du_stall_i` AND NOT `execute_waiting_i`): NOP word.
2. Any of the following: load the **current (old)** BUF.
   - `padv_i` AND (DONE_R OR `done` OR BUFV) AND NOT BR_R;
   - `branch_occur_i` AND `padv_i` AND DONE_RISE_R (the delay slot case after a stall);
   - `done_fall` AND `stepping_i`.
3. Otherwise hold.

There is no bypass from `ibus_dat_i` to `decode_insn_o`.

### `decode_except_ibus_err_o` (registered)

First matching rule wins:

1. ((`padv_i` OR `fetch_take_exception_branch_i`) AND `branch_occur_i`) OR `du_stall_i`: 0.
2. REQ = 1 (current value): load `ibus_err_i`. This may set or clear the flag.
3. Otherwise hold.

An exception branch without `branch_occur_i` does not by itself clear the flag.

### ERRWAIT

First matching rule wins:

1. `fetch_take_exception_branch_i`: 0.
2. `ibus_err_i`: 1. This applies regardless of REQ, `ibus_ack_i` or `taking`.
3. Otherwise hold.

`du_restart_i` does not clear it.

### History registers

These update on every non-reset cycle with no enable:

| Register | Next value |
|---|---|
| DONE_R | `done` |
| BR_R | `branch_occur_i` (raw, not qualified by `padv_i`) |
| DONE_RISE_R | `done` AND NOT DONE_R (DONE_R before this edge) |
| ADV_BR | `fetch_advancing_o` AND `branch_occur_i` |

## Timing

- All register updates take effect after the clock edge. All rules above sample pre-edge values simultaneously.
- A bus response in cycle N (with `done` true) sets DONE_R, so `next_fetch_done_o` can be high in N+1. On `ibus_ack_i`, BUF holds the new word from N+1, and PC advances in N+1 if its load condition held.
- A word normally reaches `decode_insn_o` at a later qualifying edge than the one that put it into BUF. If `padv_i` and `done` coincide, decode receives the previous BUF content while BUF takes the new word.
- If `fetch_advancing_o` and `branch_occur_i` are both high in cycle N, `next_fetch_done_o` (and therefore `fetch_advancing_o`) is forced low in N+1. This discards a response from the old address.
- A taken branch (`taking`) in cycle N, without exception or restart, gives PC = `branch_dest_i` in N+1 only if PC condition 2 or 3 held. Condition 2 is blocked when both `execute_waiting_i` and BUFV are 1; `jal_hold` cannot block here because `done` is 0. REQ is 0 in N+1. REQ can return to 1 later through rule 2 or rule 4.
- After a bus error, REQ can still be re-raised by REQ rules 1 or 2. Only rule 4 is blocked by ERRWAIT.

## Corner cases

- Inputs are not assumed to follow a protocol. `ibus_ack_i` or `ibus_err_i` while REQ = 0 is processed exactly as above; REQ does not gate `done`, BUF, BUFV, PC or ERRWAIT.
- With ack and err both high: `done` follows the formula, PC condition 2 is blocked by err unless `taking`, BUF and BUFV treat it as an ack, and ERRWAIT sets.
- `du_restart_i` has top priority for the PC value, even over an exception branch. It does not affect BUF, BUFV or `decode_insn_o`.
- `du_stall_i` together with `execute_waiting_i` does not force the NOP, so the `decode_insn_o` load rules still apply. The bus error flag is still cleared.
- `jal_hold` uses the old BUF opcode, not the incoming word.

## Where it is used

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), with all three parameters passed through from the CPU.

| Port | Connected to in the CPU |
|---|---|
| `padv_i` | `padv_fetch_o` |
| `branch_occur_i` | `ctrl_branch_occur_o` |
| `branch_dest_i` | `ctrl_branch_target_o` |
| `du_restart_i`, `du_restart_pc_i` | `du_restart_o`, `du_restart_pc_o` |
| `fetch_take_exception_branch_i` | `fetch_take_exception_branch_o` |
| `execute_waiting_i` | `execute_waiting_o` |
| `stepping_i` | `stepping_o` |
| `du_stall_i`, `clk`, `rst` | CPU signals of the same name |
| `ibus_ack_i`, `ibus_err_i`, `ibus_dat_i` | CPU instruction bus inputs of the same name |
| `ibus_adr_o`, `ibus_req_o`, `ibus_burst_o` | CPU instruction bus outputs of the same name |
| `decode_insn_o` | `insn_fetch_to_decode`, which feeds `decode_insn_i` of `mor1kx_decode` |
| Other outputs | CPU nets of the same name |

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
