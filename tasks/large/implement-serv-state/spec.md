# Implement `serv_state` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_state`, removed. `serv_state.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_state` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `RESET_STRATEGY = "MINI"`, `WITH_CSR = 1'b1`, `ALIGN = 1'b0`, `MDU = 1'b0`, `W = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_state` is the sequencer of the bit-serial SERV RISC-V core. It times the 32-cycle serial passes over a word and flags bit positions within them. It also distinguishes the first ("init") pass of two-pass instructions, requests instruction and data bus cycles and register-file reads and writes, and signals jumps and traps.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `RESET_STRATEGY` | Any value other than "NONE" means `i_rst` initializes the sequencing history below | "MINI" |
| `WITH_CSR` | Enables trap support, including misalignment traps | 1 |
| `ALIGN` | When 0, a taken jump or branch to a misaligned target traps | 0 |
| `MDU` | Enables the external multiply/divide handshake | 0 |
| `W` | Datapath width in bits; 1 means 32 enabled cycles per pass | 1 |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `i_clk`, `i_rst` | Rising-edge clock; synchronous, active-high reset |
| Events | `i_new_irq`, `i_alu_cmp`, `i_sh_done` | Pending interrupt; ALU comparison result; shifter finished |
| Alignment | `i_ctrl_misalign`, `i_mem_misalign` | Misaligned jump target; misaligned data address |
| Decode | `i_bne_or_bge`, `i_cond_branch`, `i_branch_op` | Invert comparison; branch is conditional; jump or branch |
| Decode | `i_dbus_en`, `i_two_stage_op`, `i_shift_op`, `i_sh_right` | Memory access; needs init pass; shift; right shift |
| Decode | `i_alu_rd_sel1`, `i_rd_alu_en`, `i_e_op`, `i_rd_op` | Set-less-than result selected; rd comes from ALU; ecall/ebreak; instruction writes rd |
| MDU | `i_mdu_op`, `o_mdu_valid`, `i_mdu_ready` | Multiply/divide handshake |
| Bus | `o_ibus_cyc`/`i_ibus_ack`, `o_dbus_cyc`/`i_dbus_ack` | Instruction and data bus request/acknowledge |
| RF | `o_rf_rreq`, `o_rf_wreq`, `i_rf_ready`, `o_rf_rd_en` | Read request, write request, RF ready (starts a pass), rd write enable |
| Pass timing | `o_cnt_en`, `o_cnt0to3`, `o_cnt12to31`, `o_cnt0`, `o_cnt1`, `o_cnt2`, `o_cnt3`, `o_cnt7`, `o_cnt11`, `o_cnt12`, `o_cnt_done`, `o_mem_bytecnt` | Bit-position indications |
| Control | `o_init`, `o_bufreg_en`, `o_ctrl_pc_en`, `o_ctrl_jump`, `o_ctrl_trap` | Init pass; address/shift buffer enable; PC update enable; jump; trap |

## Behaviour and timing contract

All outputs are combinational functions of current inputs and/or past port history, except as noted. `o_ctrl_jump` changes only after a clock edge. History always restarts at a rising edge with `i_rst`=1, and reset overrides any simultaneous event.

### Pass timing

Bit positions come in nibbles, with a slot s = 0..3 inside the nibble and a nibble index n = 0..7.

**Slot activity.** `i_rf_ready`=1 in a non-reset cycle starts an activity that occupies slot 0 in the next cycle, then slots 1, 2, 3 in successive cycles, then wraps to slot 0, and so on. It ends after a slot-3 cycle in which `o_cnt_done`=1 (it does not wrap). Nothing else stalls or ends it, and reset removes all activity.

`i_rf_ready` may arrive while activity is already running. Each pulse adds activity as above, so several slots can be active simultaneously. Activities that fall on the same slot in the same cycle merge into one. A pulse during a slot-3 `o_cnt_done` cycle still produces slot 0 next cycle.

**Nibble index.** n equals the number, modulo 8, of earlier cycles since reset in which slot 3 was active. It advances after each such cycle, including the one with `o_cnt_done`, and otherwise holds.

| Output | Value in the current cycle |
|---|---|
| `o_cnt_en` | any slot active |
| `o_cnt0`, `o_cnt1`, `o_cnt2`, `o_cnt3` | n=0 and slot 0, 1, 2, 3 active, respectively |
| `o_cnt7` | n=1 and slot 3 active |
| `o_cnt11` | n=2 and slot 3 active |
| `o_cnt12` | n=3 and slot 0 active |
| `o_cnt_done` | n=7 and slot 3 active |
| `o_cnt0to3` | n=0, **even when idle** |
| `o_cnt12to31` | n≥3, **even when idle** |
| `o_mem_bytecnt` | floor(n/2), even when idle |

So a single pulse from idle after reset gives exactly 32 consecutive `o_cnt_en` cycles, starting one cycle later, for bits 4n+s = 0..31.

### Definitions used below

- *taken* = `i_branch_op` and (not `i_cond_branch`, or (`i_alu_cmp` xor `i_bne_or_bge`)).
- *fault* = (*taken* and `i_ctrl_misalign`) or (`i_dbus_en` and `i_mem_misalign`).
- *lastinit* = `o_cnt_done` and `o_init`.
- *initdone* (history): true iff `o_init` was 1 in the most recent earlier cycle that had `o_cnt_done`=1, with no reset since that cycle (inclusive). It is false if there is no such cycle.
- *mtrap* (history): true iff some earlier cycle had *lastinit* and *fault*, and no cycle from that one through the previous cycle had `i_ibus_ack` or `i_rst`. Later `o_cnt_done` cycles alone do not clear it.

### Outputs

| Output | Value |
|---|---|
| `o_init` | `i_two_stage_op` and not `i_new_irq` and not *initdone* (may be 1 while idle) |
| `o_ctrl_pc_en` | `o_cnt_en` and not `o_init` |
| `o_ctrl_trap` | `i_e_op` or `i_new_irq` or *mtrap* |
| `o_ctrl_jump` | Registered: equals (`o_init` and *taken*) from the most recent earlier `o_cnt_done` cycle; 0 after reset |
| `o_rf_rd_en` | `i_rd_op` and not `o_init` |
| `o_rf_rreq` | `i_ibus_ack`, or (*lastinit* and *fault*) |
| `o_dbus_cyc` | `i_dbus_en` and *initdone* and not `o_cnt_en` and not `i_mem_misalign` |
| `o_mdu_valid` | constant 0 when `MDU`=0. In general: `MDU` and `i_mdu_op` and *initdone* and not `o_cnt_en` |

`o_rf_wreq` is the OR of:
- `i_dbus_ack` (unconditionally);
- `MDU` and `i_mdu_ready`;
- `i_shift_op` and not `i_sh_right` and *lastinit*;
- `i_shift_op` and `i_sh_right` and `i_sh_done` and (*lastinit*, or (*initdone* and not `o_cnt_en`));
- `i_branch_op` and *lastinit* and not *fault*;
- `i_rd_alu_en` and `i_alu_rd_sel1` and *lastinit*.

`o_bufreg_en` is the OR of:
- `o_cnt_en` and (`o_init`, or (`i_two_stage_op` and (`o_ctrl_trap` or `i_branch_op`)));
- `i_shift_op` and *initdone* and (`i_sh_right` or `i_sh_done`), regardless of `o_cnt_en`.

### Instruction bus request

`o_ibus_cyc` is 0 whenever `i_rst`=1 (combinationally). Otherwise, look at the most recent earlier cycle in which `i_rst`, `i_ibus_ack` or `o_cnt_done` was 1:
- If `i_rst` was 1 in it, `o_ibus_cyc` is 1. A fetch is therefore requested immediately on reset release.
- Otherwise `o_ibus_cyc` equals the value `o_ctrl_pc_en` had in that cycle. So finishing a non-init pass raises it, an acknowledge outside a PC-update cycle drops it, and an acknowledge during a PC-update cycle leaves or makes it 1.

## Corner cases

- During reset, combinational outputs still follow the formulas. Only `o_ibus_cyc` is forced low immediately. History-based values clear after the first reset edge.
- After a reset edge: `o_cnt_en`=0, n=0 (so `o_cnt0to3`=1, `o_cnt12to31`=0, `o_mem_bytecnt`=0), `o_ctrl_jump`=0, and *initdone* and *mtrap* are false.
- Inputs may be inconsistent or change mid-pass. Every formula uses the current-cycle values; decode inputs are never captured.
- If `i_ibus_ack` coincides with *lastinit* and *fault*, *mtrap* is cleared, not set. `o_rf_rreq` is 1.
- *fault* affects *mtrap* and `o_rf_rreq` only through *lastinit*.
- `i_new_irq` forces `o_init`=0 immediately, which affects every dependent output and history relation.
- With `MDU`=0, `i_mdu_op` and `i_mdu_ready` have no effect.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it once, passing through all five parameters. Inputs are connected as follows:

| Input | Driver net in `serv_top` |
|---|---|
| `i_clk`, `i_rst` | `clk`, `i_rst` |
| `i_new_irq`, `i_alu_cmp`, `i_sh_done`, `i_mem_misalign` | `new_irq`, `alu_cmp`, `sh_done`, `mem_misalign` |
| `i_ctrl_misalign` | `lsb[1]` (bit 1 of the computed target address) |
| `i_bne_or_bge`, `i_cond_branch`, `i_dbus_en`, `i_two_stage_op`, `i_branch_op`, `i_shift_op`, `i_sh_right`, `i_rd_alu_en`, `i_e_op`, `i_rd_op`, `i_mdu_op` | Decode nets of the same name without `i_` |
| `i_alu_rd_sel1` | `alu_rd_sel[1]` |
| `i_mdu_ready` | `i_ext_ready` |
| `i_dbus_ack`, `i_ibus_ack` | `i_dbus_ack`, `wb_ibus_ack` |
| `i_rf_ready` | `i_rf_ready` |

---

## Files

Edit: `serv_state.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_top.v`.

## Interface of `serv_state`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_new_irq` | in | 1 |  |
| `i_alu_cmp` | in | 1 |  |
| `i_ctrl_misalign` | in | 1 |  |
| `i_sh_done` | in | 1 |  |
| `i_mem_misalign` | in | 1 |  |
| `i_bne_or_bge` | in | 1 |  |
| `i_cond_branch` | in | 1 |  |
| `i_dbus_en` | in | 1 |  |
| `i_two_stage_op` | in | 1 |  |
| `i_branch_op` | in | 1 |  |
| `i_shift_op` | in | 1 |  |
| `i_sh_right` | in | 1 |  |
| `i_alu_rd_sel1` | in | 1 |  |
| `i_rd_alu_en` | in | 1 |  |
| `i_e_op` | in | 1 |  |
| `i_rd_op` | in | 1 |  |
| `i_mdu_op` | in | 1 |  |
| `i_mdu_ready` | in | 1 |  |
| `i_dbus_ack` | in | 1 |  |
| `i_ibus_ack` | in | 1 |  |
| `i_rf_ready` | in | 1 |  |
| `o_init` | out | 1 | |
| `o_cnt_en` | out | 1 | |
| `o_cnt0to3` | out | 1 | |
| `o_cnt12to31` | out | 1 | |
| `o_cnt0` | out | 1 | |
| `o_cnt1` | out | 1 | |
| `o_cnt2` | out | 1 | |
| `o_cnt3` | out | 1 | |
| `o_cnt7` | out | 1 | |
| `o_cnt11` | out | 1 | |
| `o_cnt12` | out | 1 | |
| `o_cnt_done` | out | 1 | |
| `o_bufreg_en` | out | 1 | |
| `o_ctrl_pc_en` | out | 1 | |
| `o_ctrl_jump` | out | 1 | |
| `o_ctrl_trap` | out | 1 | |
| `o_mem_bytecnt` | out | 2 | |
| `o_mdu_valid` | out | 1 | |
| `o_dbus_cyc` | out | 1 | |
| `o_ibus_cyc` | out | 1 | |
| `o_rf_rreq` | out | 1 | |
| `o_rf_wreq` | out | 1 | |
| `o_rf_rd_en` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_state.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
