# Implement `mor1kx_pic` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_pic`, removed. `mor1kx_pic.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_pic` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_ctrl_cappuccino.v` (module `mor1kx_ctrl_cappuccino`), `design/mor1kx_ctrl_espresso.v` (module `mor1kx_ctrl_espresso`), `design/mor1kx_ctrl_prontoespresso.v` (module `mor1kx_ctrl_prontoespresso`).

Graded at parameter values: `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_pic` is the programmable interrupt controller of the mor1kx OpenRISC core. It holds the 32-bit interrupt mask register (PICMR), presents the interrupt status (PICSR) derived from 32 interrupt request lines, and gives software access to both through the special-purpose register (SPR) bus. The control unit uses the status to raise the external interrupt exception.

## Parameters

| Parameter | Meaning |
|---|---|
| `OPTION_PIC_TRIGGER` | Interrupt sensitivity. **Graded value: "LEVEL"**, where status follows the masked request lines directly. Other legal values are "EDGE" (status latches a 0-to-1 change of a masked request and is cleared by writing 1 to that PICSR bit) and "LATCHED_LEVEL" (status is sticky and software-writable). Any other string is a fatal configuration error in simulation. |
| `OPTION_PIC_NMI_WIDTH` | Number of low-order interrupt lines that are non-maskable: those PICMR bits always read 1, both after reset and after any write. **Graded value: 0**, so all 32 bits are maskable. |

The rest of this document describes "LEVEL" with NMI width 0.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk` | Rising-edge clock |
| | `rst` | Active-high reset |
| Interrupts | `irq_i` | Request lines; bit n is interrupt n, active high |
| SPR bus | `spr_access_i` | This unit is selected |
| | `spr_we_i` | The access is a write |
| | `spr_addr_i` | SPR address |
| | `spr_dat_i` | Write data |
| | `spr_bus_ack` | Access acknowledge |
| | `spr_dat_o` | Read data |
| Status | `spr_picmr_o` | Current PICMR (mask) value |
| | `spr_picsr_o` | Current PICSR (status) value |

## Port encodings

Only the offset field `spr_addr_i[10:0]` is decoded. Bits `[15:11]` (the SPR group, nominally 9 for the PIC) are **ignored**. The symbolic addresses and the offset-extraction macro are in the design's included defines.

| Register | Nominal address | `spr_addr_i[10:0]` | Read | Write |
|---|---|---|---|---|
| PICMR | 0x4800 | 0x000 | mask value | replaces all 32 bits |
| PICSR | 0x4802 | 0x002 | status value | no effect in "LEVEL" |
| any other | — | all other values | zero | no effect |

## Behaviour and timing contract

**`spr_picmr_o` (changes only through the clock or reset)**
- Reset value is 0x00000000.
- A mask write happens at a rising edge of `clk` when `rst` is 0, `spr_access_i` is 1, `spr_we_i` is 1 and `spr_addr_i[10:0]` is 0x000. The output then equals the `spr_dat_i` sampled at that edge, visible from just after the edge (one-cycle latency).
- Otherwise it holds its value, unless reset applies.
- All 32 bits are written together; there are no byte enables and no set or clear semantics.
- Reset has priority over a simultaneous write.
- Reset sensitivity follows the design-wide convention, the `OR_ASYNC_RST` macro from `mor1kx-defines.v`. When that macro adds asynchronous reset, the mask clears as soon as `rst` rises, without waiting for a clock edge.

**`spr_picsr_o` (combinational)**
- At all times `spr_picsr_o = spr_picmr_o & irq_i` (bitwise, 32 bits).
- A change on `irq_i` appears in the same cycle. Nothing is latched or remembered: when a request drops, its status bit drops immediately.
- A new mask affects status only after the write edge.
- During reset, once the mask is zero, status is zero whatever `irq_i` is.
- Writes to PICSR, with any data, change nothing.

**`spr_bus_ack` (combinational)**
- Always equals `spr_access_i`, in the same cycle, with no wait states.
- This holds for reads and writes, for unmapped offsets, and during reset.

**`spr_dat_o` (combinational)**
- If `spr_access_i` is 0, it is zero.
- If `spr_access_i` is 1 and the offset is 0x000, it equals `spr_picmr_o`.
- If `spr_access_i` is 1 and the offset is 0x002, it equals `spr_picsr_o`, so it also follows `irq_i` in the same cycle.
- For any other offset it is zero.
- It does not depend on `spr_we_i`. During a PICMR write cycle it shows the old mask, and the new value appears after the edge.

There are no handshakes beyond the immediate acknowledge, and no stalls, flushes or kills.

## Corner cases

- `spr_we_i` = 1 with `spr_access_i` = 0 does nothing; the acknowledge and read data are zero.
- Back-to-back mask writes each take effect at their own edge, and the last one wins. A held write rewrites the mask every cycle with the current `spr_dat_i`.
- An address such as 0x0000 or 0xF800 behaves exactly like 0x4800; likewise for any address with offset 0x002.
- Offsets 0x001, 0x003, 0x400, etc. are unmapped; all 11 offset bits are compared.
- Several active interrupts appear simultaneously in the status. The module applies no priority encoding among them.

## Where it is used

- `design/mor1kx_ctrl_cappuccino.v` (module `mor1kx_ctrl_cappuccino`): `irq_i` is the core's `irq_i[31:0]`. `spr_access_i` is the PIC group's bit of the SPR access select vector (`spr_access[OR1K_SPR_PIC_BASE]`). `spr_we_i`, `spr_addr_i` and `spr_dat_i` come from the control unit's SPR bus (`spr_we`, `spr_addr`, `spr_write_dat`). Any set status bit, gated by the interrupt-enable bit of SR and other pipeline conditions, raises the PIC exception.
- `design/mor1kx_ctrl_espresso.v` (module `mor1kx_ctrl_espresso`) and `design/mor1kx_ctrl_prontoespresso.v` (module `mor1kx_ctrl_prontoespresso`): the wiring is the same, except that `spr_access_i` is tied to 1. The status and mask outputs feed the control unit's interrupt exception logic and SPR visibility.

In all three, `clk` and `rst` are the control unit's clock and reset. When the PIC feature is disabled, the module is not instantiated and its outputs are tied to zero.

---

## Files

Edit: `mor1kx_pic.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_pic`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `irq_i` | in | 32 |  |
| `spr_access_i` | in | 1 |  |
| `spr_we_i` | in | 1 |  |
| `spr_addr_i` | in | 16 |  |
| `spr_dat_i` | in | 32 |  |
| `spr_picmr_o` | out | 32 | |
| `spr_picsr_o` | out | 32 | |
| `spr_bus_ack` | out | 1 | |
| `spr_dat_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_pic.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
