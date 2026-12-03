# Implement `cv32e40p_int_controller` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_int_controller`, removed. `cv32e40p_int_controller.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_int_controller` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`).

Graded at parameter values: `PULP_SECURE = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_int_controller` is the core's interrupt front end. It takes 32 level-sensitive interrupt lines, presents the pending ones as the MIP CSR value, combines them with the interrupt enables to request an interrupt from the core controller, reports the ID of the highest-priority enabled pending interrupt, and provides a wake-up indication.

## Parameters

| Parameter | Meaning |
|---|---|
| `PULP_SECURE` (default 0) | Selects how the global interrupt enable is formed. Grading uses 0, where only `m_ie_i` is the global enable. |

## Ports

| Group | Port | Dir | Meaning |
|---|---|---|---|
| Clock/reset | `clk` | in | Rising-edge clock |
| | `rst_n` | in | Asynchronous, active-low reset |
| Interrupt sources | `irq_i` | in | Level-triggered interrupt lines; bit n is interrupt ID n |
| | `irq_sec_i` | in | Secure attribute accompanying the interrupts |
| CSR side | `mie_bypass_i` | in | Per-interrupt enable mask (MIE CSR value) |
| | `mip_o` | out | Pending interrupts (MIP CSR value) |
| | `m_ie_i` | in | Machine-mode global interrupt enable |
| | `u_ie_i` | in | User-mode global interrupt enable |
| | `current_priv_lvl_i` | in | Current privilege level |
| To controller | `irq_req_ctrl_o` | out | Interrupt request |
| | `irq_id_ctrl_o` | out | ID of the selected interrupt |
| | `irq_sec_ctrl_o` | out | Secure attribute, delayed |
| | `irq_wu_ctrl_o` | out | Wake-up indication |

## Behaviour and timing contract

There are no handshakes, acknowledges, stalls or flushes. Nothing is sticky: a pending indication lasts only as long as the sampled input level.

**`mip_o`** changes only on a rising `clk` edge or on reset. It equals `irq_i & 32'hFFFF0888` as sampled at the most recent rising edge, giving one cycle of latency. Only bits 3, 7, 11 and 16 to 31 can ever be 1; all others are always 0. The sampling happens every cycle, independent of any enable.

**`irq_sec_ctrl_o`** equals `irq_sec_i` as sampled at the most recent rising edge (one cycle of latency). It is independent of whether any interrupt is pending or enabled.

Define the *enabled pending set* as `mip_o & mie_bypass_i`. It uses the delayed pending value and the **current** `mie_bypass_i`.

**`irq_req_ctrl_o`** is 1 exactly when the enabled pending set is nonzero and the global enable is 1. At `PULP_SECURE` = 0 the global enable is the current `m_ie_i`; `u_ie_i`, `current_priv_lvl_i` and `irq_sec_i` have no effect on it. Changes on `mie_bypass_i` or `m_ie_i` act combinationally in the same cycle. Changes on `irq_i` act after the next rising edge.

For nonzero `PULP_SECURE`, the global enable is instead 1 when either:
- `current_priv_lvl_i` = 0 and (`u_ie_i` or the current, undelayed `irq_sec_i`) is 1, or
- `current_priv_lvl_i` = 3 and `m_ie_i` is 1.

**`irq_id_ctrl_o`** is a combinational priority selection over the enabled pending set (see below). It does **not** depend on the global enable, so it reports an ID even while `irq_req_ctrl_o` is 0.

**`irq_wu_ctrl_o`** is purely combinational: it is the OR-reduction of `irq_i & mie_bypass_i`, using the current, undelayed `irq_i`. The `32'hFFFF0888` mask is **not** applied, so any of the 32 bit positions can cause wake-up. It ignores all global enables, privilege level, clock and reset.

**Reset:** while `rst_n` is 0, taking effect immediately without a clock edge:

| Output | Value during reset |
|---|---|
| `mip_o` | 0 |
| `irq_sec_ctrl_o` | 0 |
| `irq_req_ctrl_o` | 0 |
| `irq_id_ctrl_o` | 7 |
| `irq_wu_ctrl_o` | Still the combinational function of `irq_i` and `mie_bypass_i` |

After reset is released, these zero values persist until the next rising edge samples the inputs.

## Port encodings

**Interrupt ID priority**, highest first. The output is the first ID whose bit is set in the enabled pending set.

| Priority | ID (`irq_id_ctrl_o`) | Source |
|---|---|---|
| Highest | 31, then 30, 29, … down to 16 | Custom/fast interrupts; higher number wins |
| Next | 11 | Machine external |
| Next | 3 | Machine software |
| Lowest | 7 | Machine timer |
| None set | 7 | Idle value; not a request |

Bit positions 0–2, 4–6, 8–10 and 12–15 are reserved. They never appear in `mip_o`, never raise `irq_req_ctrl_o` and are never selected as an ID, but they do count for `irq_wu_ctrl_o`.

**`current_priv_lvl_i`:** 0 is user and 3 is machine. Values 1 and 2 are unused. All four values are ignored at `PULP_SECURE` = 0.

## Corner cases

- Simultaneous interrupts are resolved strictly by the table: 11 beats 3, which beats 7, and any of 16–31 beats all three.
- A one-cycle pulse on `irq_i` that is sampled at an edge appears in `mip_o` for the following cycle only.
- `irq_wu_ctrl_o` may be 1 while `irq_req_ctrl_o` is 0, for example for a newly arrived interrupt, a reserved bit, or `m_ie_i` = 0.
- `irq_req_ctrl_o` may be 1 while `irq_wu_ctrl_o` is 0, when `irq_i` has just dropped but is still shown in `mip_o`.
- Clearing a bit of `mie_bypass_i` removes that interrupt from the request and ID selection in the same cycle, but leaves `mip_o` unchanged.

## Where it is used

It is instantiated once, in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`), with the stage's `PULP_SECURE` passed through.

| Instance input | Driven by (ID stage signal) |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `irq_i`, `irq_sec_i` | ID stage inputs `irq_i`, `irq_sec_i`, supplied from the core level |
| `mie_bypass_i` | ID stage input `mie_bypass_i`, the CSR-side MIE value |
| `m_ie_i`, `u_ie_i` | ID stage inputs `m_irq_enable_i`, `u_irq_enable_i`, the CSR interrupt enables |
| `current_priv_lvl_i` | ID stage input `current_priv_lvl_i` |

In the ID stage, `irq_req_ctrl_o`, `irq_sec_ctrl_o`, `irq_id_ctrl_o` and `irq_wu_ctrl_o` connect to the internal nets `irq_req_ctrl`, `irq_sec_ctrl`, `irq_id_ctrl` and `irq_wu_ctrl`, which serve the core controller. `mip_o` drives the ID stage's `mip_o` output toward the CSRs.

---

## Files

Edit: `cv32e40p_int_controller.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_int_controller`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `irq_i` | in | 32 |  |
| `irq_sec_i` | in | 1 |  |
| `mie_bypass_i` | in | 32 |  |
| `m_ie_i` | in | 1 |  |
| `u_ie_i` | in | 1 |  |
| `current_priv_lvl_i` | in | 2 |  |
| `irq_req_ctrl_o` | out | 1 | |
| `irq_sec_ctrl_o` | out | 1 | |
| `irq_id_ctrl_o` | out | 5 | |
| `irq_wu_ctrl_o` | out | 1 | |
| `mip_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_int_controller.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
