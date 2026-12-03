# Implement `serv_csr` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_csr`, removed. `serv_csr.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_csr` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `RESET_STRATEGY = "MINI"`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_csr` is the bit-serial CSR unit of the SERV RISC-V core (W = 1: one bit per cycle, LSB first). It:

- forms the CSR read bit and the CSR write bit,
- holds the few CSR bits not kept in the register file (global interrupt enable, timer interrupt enable, and the cause CSR's code and interrupt flag),
- handles interrupt-enable save and restore on trap and `mret`,
- detects new timer interrupts.

## Parameters

| Parameter | Meaning |
|---|---|
| `RESET_STRATEGY` | Any value other than "NONE" enables the reset behaviour below. Graded at "MINI". |
| `W` | Datapath width. Graded at 1. |
| `B` | `W-1`, the datapath MSB index. Graded at 0. |

## Ports

- **Clock and reset:** `i_clk` (rising edge); `i_rst` (synchronous, active high).
- **Bit timing:** `i_en` marks an active serial cycle. `i_cnt0to3`, `i_cnt3`, `i_cnt7`, `i_cnt11`, `i_cnt12` and `i_cnt_done` flag bit positions 0–3, 3, 7, 11, 12 and the last (31). Under random test they are independent and may overlap arbitrarily.
- **Interrupt and trap:** `i_trig_irq` is the interrupt sampling strobe; `i_mtip` is the timer interrupt pending level; `i_trap` means a trap is being taken; `o_new_irq` flags a newly detected timer interrupt.
- **Trap cause:** `i_e_op` (ecall/ebreak), `i_ebreak`, `i_mem_op` (memory-related cause), `i_mem_cmd` (1 = store).
- **CSR control:** `i_mstatus_en`, `i_mie_en` and `i_mcause_en` select the status, interrupt-enable and cause CSRs. `i_mret` signals `mret`. `i_csr_source` selects the write operation. `i_csr_d_sel` selects the operand.
- **Data:** `i_rf_csr_out` is the read bit of register-file-held CSRs; `i_rs1` and `i_csr_imm` are operand bits; `o_q` is the CSR read bit; `o_csr_in` is the CSR write bit.

## Port encodings

The operand is `i_csr_imm` when `i_csr_d_sel` = 1, otherwise `i_rs1`.

| `i_csr_source` | Operation | `o_csr_in` |
|---|---|---|
| 2'b00 | keep | `o_q` |
| 2'b01 | write | operand |
| 2'b10 | set | `o_q` OR operand |
| 2'b11 | clear | `o_q` AND NOT operand |

Exception codes after a trap (bits 3..0): timer interrupt 7, ecall 11, ebreak 3, load misaligned 4, store misaligned 6, jump misaligned 0.

## Behaviour and timing contract

### Read and write outputs (combinational, zero latency)

`o_q` is the bitwise OR of three contributions. Multiple selects simply OR together.

1. `i_rf_csr_out`, always, with no gating.
2. When `i_mstatus_en` and `i_en`: the status read bit. It is 1 if `i_cnt11` or `i_cnt12`, or if `i_cnt3` and the global interrupt enable is 1.
3. When `i_mcause_en` and `i_en`: the cause read bit. If `i_cnt0to3`, it is bit 0 of the current exception-code field (this takes priority over `i_cnt_done`). Otherwise, if `i_cnt_done`, it is the interrupt flag (cause bit 31). Otherwise it is 0.

`o_csr_in` follows the table above. Neither output is forced by `i_rst`.

### State visible through the ports

All updates occur at the rising edge. All right-hand sides use values from before that edge, including `o_new_irq` and `o_csr_in`. Anything not being updated holds its value.

**Timer interrupt enable.** On an edge with `i_mie_en` and `i_cnt7` (`i_en` is not required), it takes `o_csr_in`. Reset clears it, overriding a simultaneous write. It affects only interrupt detection and is not part of `o_q`.

**Global interrupt enable.** It updates on an edge where any of these holds:
- `i_trap` and `i_cnt_done`;
- `i_mstatus_en`, `i_cnt3` and `i_en`;
- `i_mret` (no other qualifier).

The new value is 0 if `i_trap` = 1. This applies even when the update was caused by `mret` or a write without `i_cnt_done`. Otherwise, if `i_mret`, it is the saved previous enable. Otherwise it is `o_csr_in`.

**Saved previous enable.** On an edge with `i_trap` and `i_cnt_done`, it takes the old global enable. Software cannot read or write it.

**Exception-code field (4 bits).** It updates on an edge where (`i_mcause_en` and `i_en` and `i_cnt0to3`) or (`i_trap` and `i_cnt_done`). All four bits change together:
- new bit 3 = (`i_e_op` & !`i_ebreak`) | (!`i_trap` & `o_csr_in`)
- new bit 2 = `o_new_irq` | `i_mem_op` | (!`i_trap` & old bit 3)
- new bit 1 = `o_new_irq` | `i_e_op` | (`i_mem_op` & `i_mem_cmd`) | (!`i_trap` & old bit 2)
- new bit 0 = `o_new_irq` | `i_e_op` | (!`i_trap` & old bit 1)

So a software access presents the code LSB first while taking in the write bits LSB first. The `o_new_irq`, `i_e_op` and `i_mem_op` terms still apply when `i_trap` = 0.

**Interrupt flag (cause bit 31).** It updates on an edge where `i_trap` (any cycle) or (`i_mcause_en` and `i_cnt_done`, with `i_en` not required). It takes `o_new_irq` if `i_trap`, otherwise `o_csr_in`.

### `o_new_irq` (registered)

The interrupt condition is `i_mtip` AND global enable AND timer enable. It is sampled only on edges where `i_trig_irq` = 1. After such an edge, `o_new_irq` is 1 exactly if the condition is true now and was false at the previous sampling edge. It is therefore a rising-edge detect across samples, one cycle of latency. It holds between sampling edges, possibly for many cycles.

## Corner cases

- Reset affects only `o_new_irq` (cleared to 0) and the timer interrupt enable (cleared to 0). Reset wins over sampling and writes.
- Reset does **not** clear the global enable, saved enable, exception code, interrupt flag, or the remembered previous interrupt sample. All of these continue to update normally while `i_rst` = 1. In particular, a sampling edge during reset still records the condition for the next comparison, even though `o_new_irq` is forced to 0.
- A change to an enable on the same edge as a sample does not affect that sample.
- On a trap with `i_cnt_done`, the global enable clears and the old value is saved on the same edge. Back-to-back traps therefore save 0 the second time.
- `i_mret` together with `i_trap` and `i_cnt_done` clears the global enable and saves its old value.
- There are no handshakes, stalls or flushes. `i_en` gates only the effects where it is listed above.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it when CSR support is enabled. Its inputs are driven as follows:

- `i_trig_irq` comes from the instruction bus acknowledge (`wb_ibus_ack`).
- `i_mtip` comes from the top-level `i_timer_irq`.
- `i_en` and the bit-position flags come from the core's state and counter logic.
- `i_mem_op` is the inverse of `mtval_pc`.
- `i_mem_cmd` is the data bus write enable (`o_dbus_we`).
- The CSR selects, source, operand select, `e_op`, `ebreak` and `mret` come from instruction decode.
- `i_rf_csr_out` comes from the register file interface, and `i_rs1` and `i_csr_imm` from the operand path.

In the other direction, `o_q` feeds the CSR read data, `o_csr_in` feeds the register file write path, and `o_new_irq` goes back to the core's state logic.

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
