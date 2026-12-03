# Implement `cv32e40p_int_controller` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_int_controller`, removed. `cv32e40p_int_controller.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_int_controller` is used.

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`).

Graded at parameter values: `PULP_SECURE = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Specification: `cv32e40p_int_controller`

## Purpose

This is the interrupt controller of the cv32e40p core. It:

- samples the 32 level-triggered interrupt lines and the interrupt "secure" bit into registers,
- exposes the sampled pending interrupts as the MIP CSR value,
- qualifies them with the per-interrupt enables (MIE) and the global interrupt enable,
- raises an interrupt request to the core controller, with the ID of the highest-priority qualified interrupt,
- produces an unregistered wake-up indication that does not depend on a running clock.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `PULP_SECURE` | Selects how the global interrupt enable is formed (secure/user-mode support when nonzero). Default 0. | 0 |

## Ports

**Clock and reset**
- `clk`: clock. State updates on the rising edge.
- `rst_n`: asynchronous, active-low reset.

**External interrupt inputs**
- `irq_i`: level-triggered interrupt lines, one per interrupt ID (bit n is ID n).
- `irq_sec_i`: secure attribute accompanying the interrupt.

**To the core controller**
- `irq_req_ctrl_o`: request to take an interrupt.
- `irq_id_ctrl_o`: ID of the selected interrupt.
- `irq_sec_ctrl_o`: registered copy of `irq_sec_i`.
- `irq_wu_ctrl_o`: wake-up request.

**To/from the CS registers**
- `mie_bypass_i`: MIE CSR value (bypassed), one enable bit per interrupt ID.
- `mip_o`: MIP CSR value (registered pending interrupts).
- `m_ie_i`: global interrupt enable for machine mode.
- `u_ie_i`: global interrupt enable for user mode.
- `current_priv_lvl_i`: current privilege level (0 = user, 3 = machine).

## Behaviour

### Registers

There are two pieces of state. Using the original names (`irq_q`, 32 bits, and `irq_sec_q`, 1 bit) is recommended, as it helps register matching in the equivalence check.

| Register | Reset value | Update on each rising `clk` edge while `rst_n` is high |
|---|---|---|
| `irq_q` (32 bits) | all zeros | `irq_i` AND the interrupt mask `0xFFFF0888` |
| `irq_sec_q` (1 bit) | 0 | `irq_sec_i` |

- The mask keeps only bits 31:16, 11 (machine external), 7 (machine timer) and 3 (machine software). All other bits of `irq_q` are always loaded with 0.
- Reset is asynchronous: both registers clear as soon as `rst_n` goes low, and they stay cleared while it is low.
- There are no enables or other conditions. Both registers reload every cycle, so nothing is sticky. A pending bit disappears one edge after its input line drops.

### Outputs

Define the **locally qualified vector** `qual` = `irq_q` AND `mie_bypass_i` (bitwise, 32 bits). It uses the registered interrupts and the current, unregistered `mie_bypass_i`.

| Output | Type | Function |
|---|---|---|
| `mip_o` | register output | equals `irq_q`. It is not qualified by `mie_bypass_i` or by any global enable. |
| `irq_sec_ctrl_o` | register output | equals `irq_sec_q`. |
| `irq_wu_ctrl_o` | combinational | OR-reduction of (`irq_i` AND `mie_bypass_i`) over all 32 bits. It uses the raw `irq_i`, **without** the interrupt mask. It does not depend on any global enable, the registers or `rst_n`. |
| `irq_req_ctrl_o` | combinational | (OR-reduction of `qual`) AND (global enable). |
| `irq_id_ctrl_o` | combinational | priority encoding of `qual`, described below. |

### Global enable

- With `PULP_SECURE` = 0 (graded), the global enable is simply `m_ie_i`. `u_ie_i` and `current_priv_lvl_i` have no effect on any output. `irq_sec_i` affects only `irq_sec_ctrl_o`, through its register.
- For nonzero `PULP_SECURE`, the global enable is true if either of these holds:
  - `current_priv_lvl_i` is 0 and (`u_ie_i` or the **unregistered** `irq_sec_i`) is set;
  - `current_priv_lvl_i` is 3 and `m_ie_i` is set.
  
  Privilege values 1 and 2 give a disabled result.

### Interrupt ID priority

`irq_id_ctrl_o` is the bit index of the first set bit of `qual` in the following order, highest priority first:

1. Bits 31 down to 16, in descending order (31 is the highest of all).
2. Bits 15, 14, 13, 12, in that order.
3. Bit 11, then bit 3, then bit 7.
4. Bits 10, 2, 6, in that order.
5. Bits 9, 1, 5, in that order.
6. Bits 8, 0, 4, in that order.

If no bit of `qual` is set, `irq_id_ctrl_o` = 7.

The bits outside the mask (15:12, 10:8, 6:4, 2:0) can never be set in `qual` in normal operation. Implement the full order anyway, so that the combinational function matches the original for every register value (relevant to formal equivalence).

`irq_id_ctrl_o` does not depend on `m_ie_i` or any other global enable. It reflects `qual` even when `irq_req_ctrl_o` is 0.

## Timing

- **`irq_i` to `mip_o`, `irq_req_ctrl_o` and `irq_id_ctrl_o`:** one clock cycle of latency, through `irq_q`.
- **`irq_sec_i` to `irq_sec_ctrl_o`:** one clock cycle.
- **`mie_bypass_i` to `irq_req_ctrl_o`, `irq_id_ctrl_o` and `irq_wu_ctrl_o`:** same cycle, combinational.
- **`m_ie_i` to `irq_req_ctrl_o`:** same cycle, combinational.
- **`irq_i` to `irq_wu_ctrl_o`:** same cycle, combinational.
- There is no handshake or acknowledge input. The module never clears a pending interrupt on its own, and the request persists as long as the sampled line and the enables remain set.

## Corner cases

- **During reset:**
  - `mip_o` = 0, `irq_sec_ctrl_o` = 0, `irq_req_ctrl_o` = 0 and `irq_id_ctrl_o` = 7.
  - `irq_wu_ctrl_o` still follows `irq_i` AND `mie_bypass_i`.
- **First cycle after reset release:** the registers remain zero until the first rising edge with `rst_n` high.
- **Masked-off lines** (for example `irq_i` bit 0 with `mie_bypass_i` bit 0 set): they assert `irq_wu_ctrl_o`, but never appear in `mip_o`, never cause a request and never affect the ID.
- **Machine interrupts 11, 3 and 7:** all rank below any of 31:16. Among themselves the order is 11 > 3 > 7, which is not numeric order.
- **ID 7 is ambiguous:** it is output both for a qualified timer interrupt and when nothing is qualified. `irq_req_ctrl_o` and `qual` distinguish the two.
- **Changing `mie_bypass_i`:** it can raise or drop the request, or change the ID, immediately, with no clock edge.

## Submodules

None. The module instantiates no other design modules. The interrupt mask is the package constant IRQ_MASK = `0xFFFF0888`. The converted design declares such constants as local parameters inside the module, so define it locally or use the literal value.

## Where it is used

It is instantiated once, as `int_controller_i`, in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`), with `PULP_SECURE` passed through from the ID stage.

| Port(s) | Connected to in the ID stage |
|---|---|
| `clk`, `rst_n` | ID stage `clk`, `rst_n` |
| `irq_i`, `irq_sec_i` | ID stage inputs of the same names |
| `mie_bypass_i`, `current_priv_lvl_i` | ID stage inputs of the same names |
| `m_ie_i` | ID stage `m_irq_enable_i` |
| `u_ie_i` | ID stage `u_irq_enable_i` |
| `mip_o` | ID stage `mip_o` |
| `irq_req_ctrl_o`, `irq_sec_ctrl_o`, `irq_id_ctrl_o`, `irq_wu_ctrl_o` | internal nets `irq_req_ctrl`, `irq_sec_ctrl`, `irq_id_ctrl`, `irq_wu_ctrl`, intended for the core controller in the ID stage |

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
