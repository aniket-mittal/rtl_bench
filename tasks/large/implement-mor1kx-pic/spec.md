# Implement `mor1kx_pic` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_pic`, removed. `mor1kx_pic.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_pic` is used.

It is instantiated in `design/mor1kx_ctrl_cappuccino.v` (module `mor1kx_ctrl_cappuccino`), `design/mor1kx_ctrl_espresso.v` (module `mor1kx_ctrl_espresso`), `design/mor1kx_ctrl_prontoespresso.v` (module `mor1kx_ctrl_prontoespresso`).

Graded at parameter values: `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0` (the defaults in the header). The module only has to be correct at these values.

## `mor1kx_pic` specification

### Purpose

`mor1kx_pic` is the programmable interrupt controller of the mor1kx OpenRISC core. It holds the interrupt mask register (PICMR), derives the interrupt status register (PICSR) from the 32 external interrupt lines, and exposes both on the SPR bus and as direct outputs. The control unit uses PICSR to decide whether to raise an interrupt exception.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_PIC_TRIGGER` | String selecting how PICSR is derived: `"LEVEL"`, `"EDGE"` or `"LATCHED_LEVEL"` | `"LEVEL"` |
| `OPTION_PIC_NMI_WIDTH` | Number N of low-order interrupt lines that are non-maskable (their PICMR bits are always 1) | `0` |

### Ports

| Group | Port | Dir | Meaning |
|---|---|---|---|
| Clock/reset | `clk` | in | Clock; state updates on the rising edge |
| | `rst` | in | Active-high reset |
| Interrupts | `irq_i` | in | External interrupt request lines, one per bit, active high |
| Register view | `spr_picmr_o` | out | Current PICMR value |
| | `spr_picsr_o` | out | Current PICSR value |
| SPR bus | `spr_access_i` | in | This unit is being accessed |
| | `spr_we_i` | in | The access is a write |
| | `spr_addr_i` | in | SPR address |
| | `spr_dat_i` | in | Write data |
| | `spr_bus_ack` | out | Access acknowledge |
| | `spr_dat_o` | out | Read data |

### Behaviour

#### Address decode (combinational)

Only the SPR offset field of the address, `spr_addr_i[10:0]`, is compared. Use the `` `SPR_OFFSET `` macro on both `spr_addr_i` and the register address macros from the project defines. The group field `spr_addr_i[15:11]` is **ignored**.

| Select | Condition | Register address macro |
|---|---|---|
| PICMR selected | `spr_access_i` = 1 and offset = 0 | `` `OR1K_SPR_PICMR_ADDR `` |
| PICSR selected | `spr_access_i` = 1 and offset = 2 | `` `OR1K_SPR_PICSR_ADDR `` |

All other offsets select nothing. The two selects are mutually exclusive.

#### PICMR (the only register in the graded configuration)

- 32 bits, sequential, clocked on the rising edge of `clk`.
- Include the project's `` `OR_ASYNC_RST `` macro in the clocked block's sensitivity list, as other mor1kx modules do, so the reset style follows the build configuration.
- Priority, highest first:
  1. `rst` = 1: load the reset value. Bits [N-1:0] are 1 and all other bits are 0. For N = 0 the reset value is `32'h00000000`.
  2. `spr_we_i` = 1 and PICMR selected: bits [31:N] load `spr_dat_i[31:N]` and bits [N-1:0] load 1. For N = 0 the whole word loads `spr_dat_i`.
  3. Otherwise: hold.
- `spr_picmr_o` is the register value directly.
- Suggested internal name: `spr_picmr`.

#### PICSR, `"LEVEL"` mode (graded)

- Purely combinational: `spr_picsr_o` = PICMR & `irq_i`, bitwise over all 32 bits.
- There is no PICSR state, no latching and no clearing.
- SPR writes to PICSR have no effect.
- `rst` does not gate this expression directly. It affects PICSR only through PICMR.

#### SPR bus outputs (combinational)

- `spr_bus_ack` = `spr_access_i`. It is asserted for any address, for reads and writes alike, including during reset.
- `spr_dat_o`:

| Condition | Value |
|---|---|
| PICSR selected | current PICSR (`spr_picsr_o`) |
| PICMR selected | current PICMR |
| Anything else, including `spr_access_i` = 0 | `32'h00000000` |

`spr_dat_o` does not depend on `spr_we_i` or `rst`.

#### Other trigger modes (not graded; for completeness)

In both modes below, PICSR is a 32-bit register that resets to 0 (same reset style as PICMR), and each bit is independent. Let U = PICMR & `irq_i`.

- **`"EDGE"`**: a second register holds U from the previous cycle (reset 0). For each bit, in priority order after reset:
  1. If U is 1 and its previous value was 0, set the PICSR bit.
  2. Else if `spr_we_i`, PICSR is selected and that `spr_dat_i` bit is 1, clear it (write-one-to-clear).
  3. Else hold.
- **`"LATCHED_LEVEL"`**: on a PICSR write, the next PICSR is U | `spr_dat_i`, so the old value is discarded. Otherwise the next PICSR is the old PICSR | U.
- **Any other string**: simulation prints an invalid-option error and finishes.

### Timing

- `spr_bus_ack` and `spr_dat_o` respond in the same cycle as the request, with no wait states.
- A PICMR write takes effect after the clock edge. A read of PICMR during the write cycle returns the old value. `spr_picmr_o`, `spr_picsr_o` and reads show the new value from the next cycle.
- In LEVEL mode, a change on `irq_i` appears on `spr_picsr_o` (and on `spr_dat_o` if PICSR is selected) in the same cycle.

### Corner cases

- A write and reset in the same cycle: reset wins.
- `spr_we_i` = 1 with `spr_access_i` = 0: no write.
- Addresses with offset 0 or 2 but any value in bits [15:11] decode as PICMR or PICSR respectively.
- Writes to offset 2 or to unused offsets leave PICMR unchanged.
- Back-to-back writes each take effect on their own edge.
- With N = 0, avoid constructs that your tools reject for zero-width fields. A zero-count replication is legal only inside a concatenation that also has nonzero-width members. The part-select `spr_dat_i[31:N]` then covers the full word.

### Submodules

None. The module needs only the project defines included by the header.

### Where it is used

It is instantiated only when the control unit's `FEATURE_PIC` is not `"NONE"`. Both parameters are passed through from the parent. Otherwise the parent ties the PIC-related signals to 0. In all three parents, `irq_i` is `irq_i[31:0]`, `spr_we_i` is `spr_we`, `spr_addr_i` is `spr_addr`, `spr_dat_i` is `spr_write_dat`, and `spr_picmr_o`/`spr_picsr_o` drive `spr_picmr`/`spr_picsr`.

| File / module | `spr_access_i` | `spr_bus_ack` to | `spr_dat_o` to |
|---|---|---|---|
| `design/mor1kx_ctrl_cappuccino.v` (`mor1kx_ctrl_cappuccino`) | `` spr_access[`OR1K_SPR_PIC_BASE] `` | `` spr_access_ack[`OR1K_SPR_PIC_BASE] `` | `` spr_internal_read_dat[`OR1K_SPR_PIC_BASE] `` |
| `design/mor1kx_ctrl_espresso.v` (`mor1kx_ctrl_espresso`) | tied to 1 | `spr_access_ack[9]` | `spr_internal_read_dat[9]` |
| `design/mor1kx_ctrl_prontoespresso.v` (`mor1kx_ctrl_prontoespresso`) | tied to 1 | `spr_access_ack[9]` | `spr_internal_read_dat[9]` |

The parents raise the interrupt exception from the OR-reduction of `spr_picsr`, further qualified by the SR interrupt-enable bit and by pipeline conditions. That logic is outside this module.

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
