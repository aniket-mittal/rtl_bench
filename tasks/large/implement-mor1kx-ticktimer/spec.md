# Implement `mor1kx_ticktimer` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_ticktimer`, removed. `mor1kx_ticktimer.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_ticktimer` is used.

It is instantiated in `design/mor1kx_ctrl_cappuccino.v` (module `mor1kx_ctrl_cappuccino`), `design/mor1kx_ctrl_espresso.v` (module `mor1kx_ctrl_espresso`), `design/mor1kx_ctrl_prontoespresso.v` (module `mor1kx_ctrl_prontoespresso`).

## Purpose

`mor1kx_ticktimer` implements the OpenRISC 1000 tick timer. It holds two 32-bit special purpose registers (SPRs):

- **TTMR**, the tick timer mode register.
- **TTCR**, the tick timer count register.

Software reads and writes both through a simple SPR bus. TTCR counts clock cycles according to the mode in TTMR. When the count matches the programmed period and interrupts are enabled, a pending bit is set in TTMR. The control unit uses that bit to raise the tick timer exception.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk` | Clock; registers update on the rising edge. |
| | `rst` | Reset, active high. |
| Register values | `spr_ttmr_o` | Current TTMR register value. |
| | `spr_ttcr_o` | Current TTCR register value. |
| SPR bus inputs | `spr_access_i` | The SPR bus is addressing this unit. |
| | `spr_we_i` | SPR write strobe. |
| | `spr_addr_i` | SPR address. |
| | `spr_dat_i` | SPR write data. |
| SPR bus outputs | `spr_bus_ack` | Access acknowledge. |
| | `spr_dat_o` | SPR read data. |

## Behaviour

### Address decode (combinational)

Only the SPR offset field of the address is compared. Use the `SPR_OFFSET` macro on both `spr_addr_i` and the register address constants `OR1K_SPR_TTMR_ADDR` and `OR1K_SPR_TTCR_ADDR`. These come in through `mor1kx-defines.v` and the files it relates to; check the definitions there. The offset is the low-order part of the address (bits [10:0]). TTMR is at offset 0 and TTCR at offset 1 within SPR group 10.

- A **TTMR access** is `spr_access_i` high and the offset of `spr_addr_i` equal to the TTMR offset.
- A **TTCR access** is `spr_access_i` high and the offset of `spr_addr_i` equal to the TTCR offset.
- The group bits of the address (above the offset field) are ignored. Any group value with a matching offset hits.
- The two accesses are mutually exclusive.

### Combinational outputs

- `spr_bus_ack` equals `spr_access_i`. It does not depend on the address, `spr_we_i`, `rst` or any state. Unmapped offsets are acknowledged too.
- `spr_dat_o`:
  - TTCR access: the current TTCR register.
  - TTMR access: the current TTMR register.
  - Otherwise (no access, or any other offset): all 32 bits zero.
  - It does not depend on `spr_we_i`. During a write cycle it shows the old register value.

### Register-value outputs

`spr_ttmr_o` and `spr_ttcr_o` are driven directly from the two registers, with no added logic or delay.

### TTMR fields

| Bits | Name | Meaning |
|---|---|---|
| [31:30] | M | Timer mode. |
| [29] | IE | Interrupt enable. |
| [28] | IP | Interrupt pending. |
| [27:0] | TP | Time period (compare value). |

### Match condition (internal, combinational)

`match` is true when TTCR[27:0] equals TTMR[27:0], using the current register values. TTCR[31:28] takes no part in the comparison. `match` is evaluated in every mode, including disabled, and is true after reset because both registers are zero.

### TTMR register (reset value 0)

On each clock edge, in priority order:

1. If `rst` is high, TTMR becomes 0.
2. Else, if `spr_we_i` is high and this is a TTMR access, TTMR takes all 32 bits of `spr_dat_i`. This includes IP, so software can set or clear it.
3. Else, if `match` is true and TTMR[29] (IE) is 1, TTMR[28] (IP) is set to 1. All other bits hold.
4. Else, TTMR holds.

IP is sticky: hardware never clears it. Only a TTMR write or reset clears it. Setting IP does not depend on the mode field, so it happens even in mode 00 if IE is set and `match` is true.

### TTCR register (reset value 0)

Mode encoding, TTMR[31:30]:

| Mode | When `match` is false | When `match` is true |
|---|---|---|
| `00` (disabled) | hold | hold |
| `01` (restart) | increment | clear to 0 |
| `10` (one-shot) | increment | hold |
| `11` (continuous) | increment | increment |

On each clock edge, in priority order:

1. If `rst` is high, TTCR becomes 0.
2. Else, if `spr_we_i` is high and this is a TTCR access, TTCR takes `spr_dat_i`. This applies in every mode.
3. Else, TTCR follows the mode table above.

Incrementing is a full 32-bit add of 1. It wraps from `0xFFFFFFFF` to 0, and the carry propagates into bits [31:28].

### Reset style

Both registers must use the design's reset convention: a clocked process whose sensitivity list is `posedge clk` followed by the `OR_ASYNC_RST` macro from `mor1kx-defines.v`, with `rst` tested first. Whether reset is asynchronous therefore follows that macro. Do not hard-code either style.

## Timing

- Reads are zero-latency (combinational), and the acknowledge is in the same cycle as the access. There are no wait states or handshake state.
- A write is visible on `spr_ttmr_o`, `spr_ttcr_o` and `spr_dat_o` after the next clock edge.
- The mode, IE, TP and `match` used at a clock edge are the values held *before* that edge. During a TTMR write cycle, TTCR still counts, clears or holds according to the old TTMR. The new settings take effect from the following cycle.
- During a TTCR write cycle, TTMR[28] can still be set, based on the old TTCR value matching.
- IP becomes visible one cycle after the first cycle in which `match` and IE are both true.

## Corner cases

- `spr_we_i` without `spr_access_i`, or with a non-matching offset, writes nothing. Counting and IP setting proceed normally.
- A TTMR write in the same cycle as a match with IE set: the write data wins, including bit 28.
- A TTCR write in the same cycle as a mode 01 clear or any increment: the write data wins.
- In mode 10, TTCR stays stopped while `match` holds. It resumes if TTMR or TTCR is rewritten so that they no longer match.
- In mode 01 with TP = 0 and TTCR[27:0] = 0, TTCR is cleared every cycle, including any nonzero upper nibble.
- If TTCR is written past TP, it keeps counting until TTCR[27:0] next equals TP (modulo 2^28).

## Submodules

None.

## Where it is used

All three control units instantiate it only when their `FEATURE_TIMER` parameter is not `"NONE"`. Otherwise they tie its outputs to zero. In all three, `clk` and `rst` are the control unit's own, `spr_we_i` is `spr_we`, `spr_addr_i` is `spr_addr`, and `spr_dat_i` is `spr_write_dat` (debug unit write data or the operand register).

| File / module | `spr_access_i` | Ack and read data go to |
|---|---|---|
| `design/mor1kx_ctrl_cappuccino.v` (`mor1kx_ctrl_cappuccino`) | `spr_access[OR1K_SPR_TT_BASE]` | `spr_access_ack` and `spr_internal_read_dat`, at index `OR1K_SPR_TT_BASE` |
| `design/mor1kx_ctrl_espresso.v` (`mor1kx_ctrl_espresso`) | tied to 1 | `spr_access_ack[10]`, `spr_internal_read_dat[10]` |
| `design/mor1kx_ctrl_prontoespresso.v` (`mor1kx_ctrl_prontoespresso`) | tied to 1 | `spr_access_ack[10]`, `spr_internal_read_dat[10]` |

In each, `spr_ttmr_o` and `spr_ttcr_o` connect to `spr_ttmr` and `spr_ttcr`. Bit 28 of `spr_ttmr` is combined with the SR tick timer enable bit and pipeline conditions to form the tick timer exception request.

---

## Files

Edit: `mor1kx_ticktimer.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_ticktimer`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `spr_access_i` | in | 1 |  |
| `spr_we_i` | in | 1 |  |
| `spr_addr_i` | in | 16 |  |
| `spr_dat_i` | in | 32 |  |
| `spr_ttmr_o` | out | 32 | |
| `spr_ttcr_o` | out | 32 | |
| `spr_bus_ack` | out | 1 | |
| `spr_dat_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_ticktimer.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
