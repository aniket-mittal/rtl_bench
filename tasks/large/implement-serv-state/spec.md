# Implement `serv_state` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_state`, removed. `serv_state.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_state` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `RESET_STRATEGY = "MINI"`, `WITH_CSR = 1'b1`, `ALIGN = 1'b0`, `MDU = 1'b0`, `W = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_state` is the sequencer of the bit-serial SERV RISC-V core. It:

- keeps the bit counter that steps through the 32 bit positions of an operation;
- distinguishes the first stage ("init") from the second (run/trap) stage of two-stage instructions;
- generates the instruction-bus and data-bus cycle requests, register-file read and write requests, and the MDU valid signal;
- produces counter decode strobes and enables for the datapath;
- tracks branch/jump taken and misalignment traps.

All logic is on the rising edge of `i_clk`. Reset `i_rst` is synchronous and active high, except that it also gates `o_ibus_cyc` combinationally.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `RESET_STRATEGY` | If not `"NONE"`, `i_rst` clears the counter, the init-done flag and `o_ctrl_jump`. | `"MINI"` |
| `WITH_CSR` | Enables trap support (`o_ctrl_trap`, pending-trap detection, misalign-trap register). | 1 |
| `ALIGN` | When 1, misaligned jump/branch targets never cause a trap. | 0 |
| `MDU` | Enables the multiply/divide extension handshake. | 0 |
| `W` | Datapath width, 1 or 4. It selects the counter implementation. | 1 |

## Ports

**Clock and reset:** `i_clk`, `i_rst`.

**State and datapath**
- `i_new_irq`: an interrupt is being taken.
- `i_alu_cmp`: ALU comparison result.
- `o_init`: the first stage of a two-stage operation is selected.
- `o_cnt_en`: the bit counter is running.
- `o_cnt0to3`, `o_cnt12to31`, `o_cnt0`, `o_cnt1`, `o_cnt2`, `o_cnt3`, `o_cnt7`, `o_cnt11`, `o_cnt12`: bit-position decodes.
- `o_cnt_done`: last bit position.
- `o_bufreg_en`: shift enable for the buffer register.
- `o_ctrl_pc_en`: PC update enable.
- `o_ctrl_jump`: a branch or jump is taken (registered).
- `o_ctrl_trap`: a trap is being handled.
- `i_ctrl_misalign`: the jump target is misaligned.
- `i_sh_done`: the shift count is exhausted.
- `o_mem_bytecnt` (2 bits): current byte index.
- `i_mem_misalign`: the data address is misaligned.

**Decoded instruction control**
- `i_bne_or_bge`: invert the compare result.
- `i_cond_branch`: the branch is conditional.
- `i_dbus_en`: memory operation.
- `i_two_stage_op`: the instruction needs an init stage.
- `i_branch_op`: branch or jump.
- `i_shift_op`: shift.
- `i_sh_right`: right shift.
- `i_alu_rd_sel1`: bit 1 of the ALU rd select.
- `i_rd_alu_en`: rd is written from the ALU.
- `i_e_op`: ecall/ebreak-type instruction.
- `i_rd_op`: the instruction writes rd.

**MDU / extension:** `i_mdu_op`, `o_mdu_valid`, `i_mdu_ready`.

**Buses:** `o_dbus_cyc` / `i_dbus_ack` (data bus), `o_ibus_cyc` / `i_ibus_ack` (instruction bus).

**Register file:** `o_rf_rreq` (read request), `o_rf_wreq` (write request), `i_rf_ready` (RF ready; starts the counter), `o_rf_rd_en` (rd write enable).

## Behaviour

### Registers

| Suggested name | Width | Role |
|---|---|---|
| `o_cnt` | 3, declared as bits [4:2] | upper part of the bit counter |
| `cnt_lsb` | 4 | ring/shift register for the lower part (W = 1) |
| `init_done` | 1 | the init stage has completed |
| `o_ctrl_jump` | 1 | the output port itself |
| `ibus_cyc` | 1 | instruction fetch pending |
| `misalign_trap_sync_r` | 1 | latched misalignment trap (only when `WITH_CSR`) |

Using these names helps the formal equivalence matching.

### Counter (W = 1)

At each clock edge:
- `o_cnt` increments by `cnt_lsb[3]`, using the pre-edge value, and wraps from 7 to 0.
- `cnt_lsb` shifts left by one. The new bit 0 is `(cnt_lsb[3] AND NOT o_cnt_done) OR i_rf_ready`.
- If `i_rst` is high and `RESET_STRATEGY` is not `"NONE"`, both are cleared instead. Reset has priority.

`o_cnt_en` is the OR of all four bits of `cnt_lsb`.

In normal use a single 1 is injected by `i_rf_ready` and circulates, giving 32 enabled cycles. `i_rf_ready` can arrive at any time, including while the counter is running or in the `o_cnt_done` cycle. `cnt_lsb` can therefore hold any 4-bit pattern, and must be implemented literally as a shift register, not as a binary counter that assumes one-hot. With several bits set, several strobes can be active over time, and `o_cnt` advances each time a 1 leaves bit 3. If `i_rf_ready` is high in the `o_cnt_done` cycle, a new 1 still enters bit 0.

### Counter (W = 4, not graded)

- A single enable flip-flop is set when `i_rf_ready` is high; otherwise it is cleared when `o_cnt_done` is high; otherwise it holds.
- `o_cnt` increments by the pre-edge enable.
- Reset (when `RESET_STRATEGY` is not `"NONE"`) clears both with priority.
- `o_cnt_en` equals the enable.
- In all decodes below, every bit of `cnt_lsb` is treated as constant 1.

### Counter decodes (combinational)

Here C is the value of `o_cnt` (0 to 7) and R is `cnt_lsb`. None of these is additionally gated by `o_cnt_en` or `i_rst`.

| Output | Function |
|---|---|
| `o_mem_bytecnt` | upper two bits of C, i.e. `o_cnt[4:3]` |
| `o_cnt0to3` | C = 0 (also true while idle) |
| `o_cnt12to31` | C ≥ 3 |
| `o_cnt0`, `o_cnt1`, `o_cnt2`, `o_cnt3` | C = 0 and R[0], R[1], R[2], R[3] respectively |
| `o_cnt7` | C = 1 and R[3] |
| `o_cnt11` | C = 2 and R[3] |
| `o_cnt12` | C = 3 and R[0] |
| `o_cnt_done` | C = 7 and R[3] |

### Internal combinational terms

- **take_branch** = `i_branch_op` AND (NOT `i_cond_branch` OR (`i_alu_cmp` XOR `i_bne_or_bge`)).
- **last_init** = `o_cnt_done` AND `o_init`.
- **trap_pending** = `WITH_CSR` AND ((take_branch AND `i_ctrl_misalign` AND NOT `ALIGN`) OR (`i_dbus_en` AND `i_mem_misalign`)).
- **waiting** = NOT `o_cnt_en` AND `init_done`.

### Combinational outputs

- `o_init` = `i_two_stage_op` AND NOT `i_new_irq` AND NOT `init_done`.
- `o_ctrl_pc_en` = `o_cnt_en` AND NOT `o_init`.
- `o_ctrl_trap` = `WITH_CSR` AND (`i_e_op` OR `i_new_irq` OR `misalign_trap_sync_r`). The register term is constant 0 without CSR.
- `o_rf_rd_en` = `i_rd_op` AND NOT `o_init`.
- `o_rf_rreq` = `i_ibus_ack` OR (trap_pending AND last_init).
- `o_rf_wreq` is the OR of:
  - `i_shift_op` AND NOT `i_sh_right` AND last_init;
  - `i_shift_op` AND `i_sh_right` AND `i_sh_done` AND (last_init OR waiting);
  - `i_dbus_ack`, unconditionally;
  - `MDU` AND `i_mdu_ready`;
  - `i_branch_op` AND last_init AND NOT trap_pending;
  - `i_rd_alu_en` AND `i_alu_rd_sel1` AND last_init. This term is not blocked by trap_pending.
- `o_dbus_cyc` = waiting AND `i_dbus_en` AND NOT `i_mem_misalign`.
- `o_mdu_valid` = `MDU` AND waiting AND `i_mdu_op`. It is constant 0 when graded.
- `o_bufreg_en` is the OR of:
  - `o_cnt_en` AND (`o_init` OR ((`o_ctrl_trap` OR `i_branch_op`) AND `i_two_stage_op`));
  - `i_shift_op` AND `init_done` AND (`i_sh_right` OR `i_sh_done`). This term is not gated by `o_cnt_en`.
- `o_ibus_cyc` = `ibus_cyc` AND NOT `i_rst`.

### Sequential updates

**`init_done` and `o_ctrl_jump`**
- When `o_cnt_done` is high: `init_done` takes `o_init AND NOT init_done` (equivalent to `o_init`), and `o_ctrl_jump` takes `o_init AND take_branch`.
- Otherwise both hold.
- If `i_rst` is high and `RESET_STRATEGY` is not `"NONE"`, both become 0, overriding the above.

**`ibus_cyc`**
- It updates only when `i_ibus_ack`, `o_cnt_done` or `i_rst` is high; otherwise it holds.
- The new value is `o_ctrl_pc_en OR i_rst`.
- This applies for every `RESET_STRATEGY`. Reset sets it to 1.
- Consequently, an ack while `o_ctrl_pc_en` is high leaves it at 1.

**`misalign_trap_sync_r`** (only when `WITH_CSR`)
- It updates only when `i_ibus_ack`, `o_cnt_done` or `i_rst` is high.
- If `i_ibus_ack` or `i_rst` is high, it becomes 0. This has priority.
- Otherwise (`o_cnt_done` alone) it becomes `(trap_pending AND o_init) OR its current value`, so it is sticky until the next ack or reset.
- Its reset does not depend on `RESET_STRATEGY`.

## Timing and sequences

- **Fetch:** reset sets `ibus_cyc`, so `o_ibus_cyc` rises in the first cycle after `i_rst` falls. `i_ibus_ack` raises `o_rf_rreq` in the same cycle. `o_ibus_cyc` drops on the next cycle (when `o_ctrl_pc_en` is low).
- **Counter start:** in the cycle after `i_rf_ready`, `o_cnt_en` is high with R = 0001 and C = 0 (from idle). A pass lasts 32 cycles, and `o_cnt_done` is high in the 32nd. The next cycle is idle with C = 0, unless `i_rf_ready` re-injected a bit.
- **One-stage instruction:** `o_init` is 0 and there is a single pass with `o_ctrl_pc_en` high. At `o_cnt_done`, `ibus_cyc` is set for the next fetch.
- **Two-stage instruction:** the first pass has `o_init` high. At its `o_cnt_done`, `init_done` and `o_ctrl_jump` are captured. The module then waits (or immediately raises `o_rf_wreq` / `o_rf_rreq`) until `i_rf_ready` starts the second pass. In the second pass `o_init` is 0. At its end, `init_done` and `o_ctrl_jump` clear and a fetch is requested.
- **Misaligned trap:** at last_init with trap_pending, `o_rf_rreq` pulses. From the next cycle `o_ctrl_trap` is high and stays high through the second pass until the next `i_ibus_ack` (or reset). The `o_cnt_done` of the second pass keeps it set.

## Corner cases

- `i_new_irq` forces `o_init` low immediately and, with CSR, forces `o_ctrl_trap` high.
- `o_init` and the outputs derived from it follow their inputs combinationally, even mid-pass.
- trap_pending is evaluated from the live inputs and is only used together with `o_cnt_done` and `o_init`.
- During reset only `o_ibus_cyc` is forced low. All other outputs are still computed from current state and inputs; for example, `o_rf_rreq` still follows `i_ibus_ack`.
- With `RESET_STRATEGY = "NONE"`, the counter, `init_done` and `o_ctrl_jump` ignore `i_rst`.

## Submodules

None. The module is self-contained.

## Where it is used

It is instantiated once, as `state`, in `design/serv_top.v` (module `serv_top`). `RESET_STRATEGY`, `WITH_CSR`, `MDU`, `ALIGN` and `W` are passed through from the top.

| Port(s) | Net in `serv_top` |
|---|---|
| `i_clk`, `i_rst` | `clk`, `i_rst` |
| `i_new_irq`, `i_alu_cmp` | `new_irq`, `alu_cmp` |
| `o_init`, `o_cnt_en` | `init`, `cnt_en` |
| `o_cnt0to3`, `o_cnt12to31`, `o_cnt0`–`o_cnt3`, `o_cnt7`, `o_cnt11`, `o_cnt12`, `o_cnt_done` | same names without the `o_` prefix |
| `o_bufreg_en`, `o_ctrl_pc_en` | `bufreg_en`, `ctrl_pc_en` |
| `o_ctrl_jump`, `o_ctrl_trap` | `jump`, `trap` |
| `i_ctrl_misalign` | `lsb[1]` |
| `i_sh_done`, `o_mem_bytecnt`, `i_mem_misalign` | `sh_done`, `mem_bytecnt`, `mem_misalign` |
| `i_bne_or_bge`, `i_cond_branch`, `i_dbus_en`, `i_two_stage_op`, `i_branch_op`, `i_shift_op`, `i_sh_right`, `i_rd_alu_en`, `i_e_op`, `i_rd_op`, `i_mdu_op` | same names without the `i_` prefix |
| `i_alu_rd_sel1` | `alu_rd_sel[1]` |
| `o_mdu_valid`, `i_mdu_ready` | `o_mdu_valid`, `i_ext_ready` |
| `o_dbus_cyc`, `i_dbus_ack` | `o_dbus_cyc`, `i_dbus_ack` |
| `o_ibus_cyc`, `i_ibus_ack` | `wb_ibus_cyc`, `wb_ibus_ack` |
| `o_rf_rreq`, `o_rf_wreq`, `i_rf_ready`, `o_rf_rd_en` | `o_rf_rreq`, `o_rf_wreq`, `i_rf_ready`, `rd_en` |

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
