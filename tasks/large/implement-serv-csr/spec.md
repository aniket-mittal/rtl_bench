# Implement `serv_csr` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_csr`, removed. `serv_csr.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_csr` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `RESET_STRATEGY = "MINI"`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_csr` implements the few machine-mode CSR bits that SERV, a bit-serial RISC-V core, keeps in flip-flops. The other CSR storage lives in the register file and arrives on `i_rf_csr_out`. The module:

- holds `mstatus.MIE`, a hidden `mstatus.MPIE`, `mie.MTIE`, and `mcause` (bit 31 and bits 3:0);
- forms the serial CSR read data;
- computes the serial CSR write data (write, set, clear or unchanged);
- detects a new timer interrupt;
- records the trap cause, and updates the interrupt-enable stack on trap and `mret`.

CSRs are processed serially over 32 count steps, LSB first, W bits per step. The `i_cnt*` strobes identify the current bit position.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `RESET_STRATEGY` | If it is anything other than the string "NONE", `i_rst` resets the registers listed under Reset. If "NONE", `i_rst` has no effect. | "MINI" |
| `W` | Serial datapath width in bits. | 1 |
| `B` | MSB index of the data ports, equal to W−1. | 0 |

Only W = 1 is graded, so all data ports are single bits. (The original also has a W = 4 variant, which you need not implement.)

## Ports

**Clock and reset**
- `i_clk`: clock. All state updates on the rising edge.
- `i_rst`: synchronous, active-high reset.

**State and sequencing**
- `i_trig_irq`: sample strobe for timer interrupt detection.
- `i_en`: serial counter enable.
- `i_cnt0to3`: high while processing bits 0–3.
- `i_cnt3`, `i_cnt7`, `i_cnt11`, `i_cnt12`: high at that bit position.
- `i_cnt_done`: high at the last bit position (bit 31).
- `i_mem_op`: in a trap, marks the cause as a memory (misaligned load/store) exception.
- `i_mtip`: machine timer interrupt pending.
- `i_trap`: a trap is being taken.
- `o_new_irq`: registered flag for a newly detected timer interrupt.

**Control**
- `i_e_op`: the instruction is ecall or ebreak.
- `i_ebreak`: distinguishes ebreak from ecall.
- `i_mem_cmd`: memory direction, 1 for store.
- `i_mstatus_en`, `i_mie_en`, `i_mcause_en`: the CSR access targets mstatus, mie or mcause.
- `i_csr_source`: selects the CSR write operation.
- `i_mret`: an mret instruction.
- `i_csr_d_sel`: selects the write operand (1 = immediate, 0 = rs1).

**Data**
- `i_rf_csr_out`: serial read data from CSRs stored in the register file.
- `o_csr_in`: serial new CSR value.
- `i_csr_imm`: serial immediate operand.
- `i_rs1`: serial rs1 operand.
- `o_q`: serial CSR read value.

## Behaviour

### State

All registers are one bit unless noted. Keeping these names helps equivalence matching.

| Register | Content | Reset by `i_rst` |
|---|---|---|
| `mstatus_mie` | mstatus bit 3 | no |
| `mstatus_mpie` | saved MIE (not software readable or writable) | no |
| `mie_mtie` | mie bit 7 | yes, to 0 |
| `mcause31` | mcause bit 31 | no |
| `mcause3_0` (4 bits) | mcause bits 3:0 | no |
| `timer_irq_r` | previous sampled timer interrupt level | no |
| `o_new_irq` | output register | yes, to 0 |

There are no initial values.

### Combinational logic

These outputs depend on current inputs and current register values, with zero latency.

**Write operand** `d`: `i_csr_imm` if `i_csr_d_sel` is 1, otherwise `i_rs1`.

**mstatus serial read bit** (`mstatus_rd`): (`mstatus_mie` AND `i_cnt3`) OR `i_cnt11` OR `i_cnt12`. Bits 11 and 12 (MPP) therefore always read as 1.

**mcause serial read bit** (`mcause_rd`), in priority order:
1. If `i_cnt0to3` is 1: `mcause3_0[0]`.
2. Else if `i_cnt_done` is 1: `mcause31`.
3. Else: 0.

**Read value** `o_q`: the bitwise OR of three terms:
- `i_rf_csr_out`, always included and not gated;
- `mstatus_rd`, gated by `i_mstatus_en` AND `i_en`;
- `mcause_rd`, gated by `i_mcause_en` AND `i_en`.

`mie_mtie` is never part of `o_q` through internal logic.

**Write value** `o_csr_in`:

| `i_csr_source` | `o_csr_in` |
|---|---|
| 0 (CSR, unchanged) | `o_q` |
| 1 (EXT, write) | `d` |
| 2 (SET) | `o_q` OR `d` |
| 3 (CLR) | `o_q` AND NOT `d` |

All four encodings are defined. "csr_in" below means this value.

### Sequential logic

All right-hand sides use register values from before the clock edge, including `o_new_irq`.

**Timer interrupt detection**
- Let `timer_irq` = `i_mtip` AND `mstatus_mie` AND `mie_mtie`.
- Only when `i_trig_irq` is 1:
  - `timer_irq_r` takes `timer_irq`.
  - `o_new_irq` takes `timer_irq` AND NOT `timer_irq_r`.
- Otherwise both hold. `o_new_irq` is therefore a level that persists until the next sample or reset.

**`mie_mtie`**
- When `i_mie_en` AND `i_cnt7`, it takes csr_in. `i_en` is not part of this condition.

**`mstatus_mie`**
- It updates when any of these is true:
  - `i_trap` AND `i_cnt_done`;
  - `i_mstatus_en` AND `i_cnt3` AND `i_en`;
  - `i_mret` (no other qualifier).
- New value:
  - 0 if `i_trap` is 1, whichever condition enabled the update;
  - else `mstatus_mpie` if `i_mret` is 1;
  - else csr_in.

**`mstatus_mpie`**
- When `i_trap` AND `i_cnt_done`, it takes the old `mstatus_mie`. Otherwise it holds.

**`mcause3_0`**
- All four bits update together when either of these is true:
  - `i_mcause_en` AND `i_en` AND `i_cnt0to3`;
  - `i_trap` AND `i_cnt_done`.
- During a CSR access this is a right shift that takes csr_in in at the top. The trap-cause terms are ORed in **regardless of `i_trap`**; only the shift/write terms are masked by `i_trap`.

| Bit | New value (OR of the terms) |
|---|---|
| 3 | (`i_e_op` AND NOT `i_ebreak`); (NOT `i_trap` AND csr_in) |
| 2 | `o_new_irq`; `i_mem_op`; (NOT `i_trap` AND old bit 3) |
| 1 | `o_new_irq`; `i_e_op`; (`i_mem_op` AND `i_mem_cmd`); (NOT `i_trap` AND old bit 2) |
| 0 | `o_new_irq`; `i_e_op`; (NOT `i_trap` AND old bit 1) |

In normal operation, a trap gives these codes: timer interrupt 7, ecall 11, ebreak 3, load misaligned 4, store misaligned 6, jump misaligned 0.

**`mcause31`**
- It updates when (`i_mcause_en` AND `i_cnt_done`) OR `i_trap`. Neither `i_en` nor, for the trap case, `i_cnt_done` is required.
- New value: `o_new_irq` if `i_trap` is 1, else csr_in.

### Reset

When `i_rst` is 1 at a clock edge (and `RESET_STRATEGY` is not "NONE"), `o_new_irq` and `mie_mtie` become 0. This overrides any simultaneous update of those two.

All other registers, including `timer_irq_r`, ignore `i_rst` and keep following their normal update rules during reset. Logic that reads `o_new_irq` or `mie_mtie` during a reset cycle sees their pre-edge values.

## Timing

- `o_q` and `o_csr_in` are purely combinational.
- `o_new_irq` is registered. It changes in the cycle after an `i_trig_irq` or `i_rst` edge.
- Register writes become visible on `o_q` and `o_csr_in` in the following cycle.
- A CSR access to mcause bits 0–3 rotates the old bits out on `o_q` (bit 0 first) while the new bits shift in at bit 3. After four enabled steps the nibble is replaced.
- There are no handshakes or explicit state machines.

## Corner cases

Inputs are graded fully randomly, so strobes need not be one-hot or consistent with each other.

- The `i_cnt11` and `i_cnt12` ones appear on `o_q` only if `i_mstatus_en` AND `i_en`.
- With several CSR enables active, their read contributions are simply ORed.
- `i_cnt0to3` takes priority over `i_cnt_done` in the mcause read.
- `i_trap` together with `i_mret` clears `mstatus_mie`.
- `i_trap` without `i_cnt_done` does not by itself update `mstatus_mie`, `mstatus_mpie` or `mcause3_0`, but it does update `mcause31`. If another condition enables `mstatus_mie` or `mcause3_0` while `i_trap` is 1, the `i_trap` masking above applies.
- If `i_trig_irq` coincides with a trap or CSR write, every update uses the old values.

## Submodules

None. All logic is local to `serv_csr`.

## Where it is used

It is instantiated as `csr` in `design/serv_top.v` (module `serv_top`), inside the generate branch that includes CSR support. `RESET_STRATEGY` and `W` are passed down, and `B` is left at its default. In the alternative branch without CSRs, `csr_in`, `csr_rd` and `new_irq` are tied to 0.

| Port | Connected to in `serv_top` |
|---|---|
| `i_clk`, `i_rst` | `clk`, `i_rst` |
| `i_trig_irq` | `wb_ibus_ack` (instruction fetch acknowledge) |
| `i_en` | `cnt_en` |
| `i_cnt0to3`, `i_cnt3`, `i_cnt7`, `i_cnt11`, `i_cnt12`, `i_cnt_done` | `cnt0to3`, `cnt3`, `cnt7`, `cnt11`, `cnt12`, `cnt_done` |
| `i_mem_op` | NOT `mtval_pc` |
| `i_mtip` | `i_timer_irq` |
| `i_trap` | `trap` |
| `o_new_irq` | `new_irq` |
| `i_e_op`, `i_ebreak` | `e_op`, `ebreak` |
| `i_mem_cmd` | `o_dbus_we` |
| `i_mstatus_en`, `i_mie_en`, `i_mcause_en` | `csr_mstatus_en`, `csr_mie_en`, `csr_mcause_en` |
| `i_csr_source`, `i_mret`, `i_csr_d_sel` | `csr_source`, `mret`, `csr_d_sel` |
| `i_rf_csr_out` | `rf_csr_out` |
| `o_csr_in` | `csr_in` |
| `i_csr_imm`, `i_rs1` | `csr_imm`, `rs1` |
| `o_q` | `csr_rd` |

---

## Files

Edit: `serv_csr.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_csr`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_trig_irq` | in | 1 |  |
| `i_en` | in | 1 |  |
| `i_cnt0to3` | in | 1 |  |
| `i_cnt3` | in | 1 |  |
| `i_cnt7` | in | 1 |  |
| `i_cnt11` | in | 1 |  |
| `i_cnt12` | in | 1 |  |
| `i_cnt_done` | in | 1 |  |
| `i_mem_op` | in | 1 |  |
| `i_mtip` | in | 1 |  |
| `i_trap` | in | 1 |  |
| `i_e_op` | in | 1 |  |
| `i_ebreak` | in | 1 |  |
| `i_mem_cmd` | in | 1 |  |
| `i_mstatus_en` | in | 1 |  |
| `i_mie_en` | in | 1 |  |
| `i_mcause_en` | in | 1 |  |
| `i_csr_source` | in | 2 |  |
| `i_mret` | in | 1 |  |
| `i_csr_d_sel` | in | 1 |  |
| `i_rf_csr_out` | in | 1 |  |
| `i_csr_imm` | in | 1 |  |
| `i_rs1` | in | 1 |  |
| `o_new_irq` | out | 1 | |
| `o_csr_in` | out | 1 | |
| `o_q` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_csr.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
