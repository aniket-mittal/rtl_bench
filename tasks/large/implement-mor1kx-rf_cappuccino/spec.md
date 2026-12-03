# Implement `mor1kx_rf_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_rf_cappuccino`, removed. `mor1kx_rf_cappuccino.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_rf_cappuccino` is used and which submodules you can instantiate (`mor1kx_simple_dpram_sclk`).

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `FEATURE_FASTCONTEXTS = "NONE"`, `OPTION_RF_CLEAR_ON_INIT = 0`, `OPTION_RF_NUM_SHADOW_GPR = 0`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `FEATURE_DEBUGUNIT = "NONE"`, `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_rf_cappuccino` is the general-purpose register file of the Cappuccino pipeline. It holds the GPRs in two identical synchronous RAMs (one per read port, A and B) and supplies operands to two stages:

- **Decode operands** (`decode_rfa_o`, `decode_rfb_o`): combinational. They are RAM read data, overridden by forwarding from the ctrl stage and from write-back.
- **Execute operands** (`execute_rfa_o`, `execute_rfb_o`): the decode operands registered on decode advance, overridden by hazard forwarding.

Register 0 has no special treatment anywhere in this module. It is written, read and forwarded like any other address.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Data width | 32 |
| `OPTION_RF_ADDR_WIDTH` | GPR address width | 5 |
| `OPTION_RF_WORDS` | Number of GPRs (not used by the logic) | 32 |
| `OPTION_RF_NUM_SHADOW_GPR` | Number of shadow register sets | 0 |
| `OPTION_RF_CLEAR_ON_INIT` | Passed to the RAMs as `CLEAR_ON_INIT` | 0 |
| `FEATURE_FASTCONTEXTS` | Fast context switching | "NONE" |
| `FEATURE_DEBUGUNIT` | Debug unit present | "NONE" |

The internal RAM address width, `RF_ADDR_WIDTH`, comes from the function `calc_rf_addr_width(OPTION_RF_ADDR_WIDTH, OPTION_RF_NUM_SHADOW_GPR)` in `mor1kx_utils.vh` (include it inside the module body). It is 5 at the graded values.

SPR access to the GPRs exists only if `FEATURE_DEBUGUNIT != "NONE"`, `FEATURE_FASTCONTEXTS != "NONE"` or `OPTION_RF_NUM_SHADOW_GPR > 0`. **None of these holds in the graded configuration.** See "SPR outputs".

## Ports

**Clock and reset**
- `clk`: rising-edge clock.
- `rst`: active-high reset. It affects only the two write-back hazard flags.

**Pipeline control**
- `padv_decode_i`: the pipeline advances from decode to execute.
- `padv_ctrl_i`: advance into the ctrl stage. Used only by the SPR logic, so unused when graded.
- `decode_valid_i`: qualifies capture of the held forwarding values.
- `fetch_rf_adr_valid_i`: the fetch-stage register addresses are valid. This is the RAM read enable.
- `pipeline_flush_i`: pipeline flush (exception, rfe and similar).

**Register addresses**
- `fetch_rfa_adr_i`, `fetch_rfb_adr_i`: RAM read addresses from fetch.
- `decode_rfa_adr_i`, `decode_rfb_adr_i`: source registers of the instruction in decode.
- `execute_rfd_adr_i`, `ctrl_rfd_adr_i`, `wb_rfd_adr_i`: destination registers in execute, ctrl and write-back.

**Write-back indications and data**
- `execute_rf_wb_i`, `ctrl_rf_wb_i`, `wb_rf_wb_i`: the instruction in that stage writes its destination register.
- `result_i`: write-back stage result, which is the RAM write data.
- `ctrl_alu_result_i`: ALU result at the ctrl stage.

**SPR bus**
- `spr_bus_addr_i`, `spr_bus_stb_i`, `spr_bus_we_i`, `spr_bus_dat_i`: SPR request.
- `spr_gpr_ack_o`, `spr_gpr_dat_o`: SPR acknowledge and read data.

**Operand outputs**
- `decode_rfa_o`, `decode_rfb_o`, `execute_rfa_o`, `execute_rfb_o`.

## Behaviour

All state updates on the rising edge of `clk`. All address matches are full-width equality. "Hold" means the register keeps its value. Ports A and B are fully independent and symmetric. Below, `x` stands for `a` or `b`.

### Register RAMs

There are two RAMs, A and B, with the same write port:
- write enable = `wb_rf_wb_i`
- write address = `wb_rfd_adr_i`
- write data = `result_i`

Writes are not gated by `rst`, `pipeline_flush_i` or any `padv` signal.

Each RAM has its own read port:
- read address = `fetch_rfx_adr_i`
- read enable = `fetch_rf_adr_valid_i`

The read data (call it `rfx_ram_o`) is registered, appears the cycle after an enabled read, and holds while the enable is low. The RAM's internal bypass is **disabled**, so a read and a write to the same address on the same edge return the old contents. The forwarding below covers that case.

### Decode-stage write-back tracking (per port)

There are three registers, none with a reset: `wb_to_decode_result_x` (data), `wb_to_decode_bypass_x` (1 bit) and `use_last_wb_x` (1 bit). Their update, in priority order:

| Condition | `wb_to_decode_result_x` | `wb_to_decode_bypass_x` | `use_last_wb_x` |
|---|---|---|---|
| `fetch_rf_adr_valid_i` | `result_i` (unconditionally) | `wb_rf_wb_i` AND (`wb_rfd_adr_i` == `fetch_rfx_adr_i`) | 0 |
| else, `wb_rf_wb_i` AND (`decode_rfx_adr_i` == `wb_rfd_adr_i`) | `result_i` | hold | 1 |
| otherwise | hold | hold | hold |

Note that the first row compares against the **fetch** address and the second against the **decode** address.

### Decode outputs (combinational)

`decode_rfx_o` is the first matching entry:

1. If `ctrl_rf_wb_i` AND (`ctrl_rfd_adr_i` == `decode_rfx_adr_i`): `ctrl_alu_result_i`.
2. Else if `use_last_wb_x` is 1: `wb_to_decode_result_x`. This applies even if a matching write-back is also happening in the current cycle, so the stored (older) value wins in that cycle. It also applies regardless of the current decode address.
3. Else if `wb_rf_wb_i` AND (`wb_rfd_adr_i` == `decode_rfx_adr_i`): `result_i`.
4. Else if `wb_to_decode_bypass_x` is 1: `wb_to_decode_result_x`.
5. Else: `rfx_ram_o`.

### Flush tracking

`flushing` is a 1-bit register with no `rst` reset:
- If `pipeline_flush_i`, it becomes 1.
- Else if `padv_decode_i`, it becomes 0.
- Else it holds.

### Hazard flags

| Flag | Reset or clear | Load condition (otherwise hold) | Loaded value |
|---|---|---|---|
| `execute_hazard_x` | Synchronously cleared to 0 when `pipeline_flush_i` (highest priority). `rst` has no effect. | `padv_decode_i` AND NOT `flushing` (the value of `flushing` before the edge) | `execute_rf_wb_i` AND (`execute_rfd_adr_i` == `decode_rfx_adr_i`) |
| `ctrl_hazard_x` | None. Neither `rst` nor flush affects it. | `padv_decode_i` | `ctrl_rf_wb_i` AND (`ctrl_rfd_adr_i` == `decode_rfx_adr_i`) |
| `wb_hazard_x` | Reset to 0 by `rst`, which has priority. The block's sensitivity is `posedge clk` followed by the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v`; use that macro so the reset style matches. Flush has no effect. | `padv_decode_i` | `wb_rf_wb_i` AND (`wb_rfd_adr_i` == `decode_rfx_adr_i`) |

### Forwarding data registers (none has a reset or flush)

| Register | Load condition | Value |
|---|---|---|
| `execute_hazard_result_r` | `decode_valid_i` | `ctrl_alu_result_i` |
| `ctrl_hazard_result_r` | `decode_valid_i` | `result_i` |
| `wb_hazard_result` | `padv_decode_i` | `result_i` |
| `execute_rfa`, `execute_rfb` | `padv_decode_i` | the current `decode_rfa_o` and `decode_rfb_o` respectively, including all decode forwarding |

Two combinational values are derived from these:
- `execute_hazard_result` = `ctrl_alu_result_i` if `decode_valid_i`, else `execute_hazard_result_r`.
- `ctrl_hazard_result` = `result_i` if `decode_valid_i`, else `ctrl_hazard_result_r`.

### Execute outputs (combinational from registers and inputs)

`execute_rfx_o` is the first matching entry:

1. `execute_hazard_x`: `execute_hazard_result`.
2. `ctrl_hazard_x`: `ctrl_hazard_result`.
3. `wb_hazard_x`: `wb_hazard_result`.
4. Otherwise: `execute_rfx`.

### SPR outputs

In the graded configuration:
- `spr_gpr_ack_o` is constant 1.
- `spr_gpr_dat_o` is constant 0.
- No SPR input or `padv_ctrl_i` has any effect.

For completeness, when SPR access is enabled (not graded):
- A GPR access is selected when `spr_bus_addr_i[15:9]` equals 2 and `spr_bus_stb_i` is high.
- A write request is a selected access with `spr_bus_we_i` high.
- A read request is a selected access with `spr_bus_we_i` low and `padv_ctrl_i` low. A 1-bit register samples the read request every cycle.
- `spr_gpr_ack_o` = (write request AND NOT `wb_rf_wb_i`) OR (read request AND the registered read request).
- RAM write enable is `wb_rf_wb_i` OR write request. Write-back has priority for address and data. The SPR address is `spr_bus_addr_i[RF_ADDR_WIDTH-1:0]`, and the SPR data is `spr_bus_dat_i`.
- With shadow GPRs, the upper address bits of the pipeline read and write-back addresses are zero.
- `spr_gpr_dat_o` is the output of a third identical RAM with the same write port, read every cycle at `spr_bus_addr_i[RF_ADDR_WIDTH-1:0]`.

## Timing

- A fetch address presented with `fetch_rf_adr_valid_i` yields its RAM data on the decode outputs in the next cycle. A write to that register on the same edge is supplied through `wb_to_decode_bypass_x`.
- A write-back to the current decode source while fetch is not latching is visible combinationally in that cycle. From the next cycle it is held through `use_last_wb_x` until the next `fetch_rf_adr_valid_i`.
- After a `padv_decode_i` edge, the execute outputs reflect the captured decode operands and the newly loaded hazard flags.
- While `decode_valid_i` is high, a flagged execute or ctrl hazard passes the live input through. After it drops, the value sampled on the last edge with `decode_valid_i` high is used.
- After a flush edge, the execute hazard flags are 0. The first later `padv_decode_i` edge (without flush) only clears `flushing` and leaves them 0. They can be set from the following `padv_decode_i` onwards.

## Corner cases

- `pipeline_flush_i` and `padv_decode_i` together: `flushing` becomes 1 and the execute hazard flags clear. The ctrl and wb flags and all data registers still load normally.
- `rst` does not clear `flushing`, the execute or ctrl hazard flags, the decode bypass state, any data register or the RAM contents. It also does not block any of their updates.
- Several hazard flags may be set at once; the output priority above resolves this.
- A hazard flag stays set across cycles until its own load or clear condition occurs. Changing addresses between advances has no effect on it.
- `use_last_wb_x` can be set again by later matching write-backs, each overwriting the stored data.
- Add no initial values or extra resets beyond those listed, since formal equivalence compares the state behaviour. Reusing the register names above will help the equivalence check. The original's `` `ifdef FORMAL `` properties are not needed for functionality.

## Submodules

Instantiate `mor1kx_simple_dpram_sclk` twice, with instance names `rfa` and `rfb`.

| Item | Connection |
|---|---|
| `ADDR_WIDTH` | `RF_ADDR_WIDTH` |
| `DATA_WIDTH` | `OPTION_OPERAND_WIDTH` |
| `CLEAR_ON_INIT` | `OPTION_RF_CLEAR_ON_INIT` |
| `ENABLE_BYPASS` | 0 |
| `clk` | `clk` |
| `raddr` | `fetch_rfa_adr_i` for `rfa`, `fetch_rfb_adr_i` for `rfb` |
| `re` | `fetch_rf_adr_valid_i` |
| `dout` | the port's RAM read data |
| `waddr`, `we`, `din` | the common write port described above |

When SPR access is enabled, the third RAM has instance name `rfspr`, inside a generate block labelled `rfspr_gen`. It has the same parameters and write port, with `re` tied to 1 and `dout` driving `spr_gpr_dat_o`. Otherwise `spr_gpr_dat_o` is tied to 0.

## Where it is used

It is instantiated once, as `mor1kx_rf_cappuccino`, in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`). The parent passes through `OPTION_OPERAND_WIDTH`, `FEATURE_FASTCONTEXTS`, `OPTION_RF_CLEAR_ON_INIT`, `OPTION_RF_NUM_SHADOW_GPR`, `OPTION_RF_ADDR_WIDTH`, `OPTION_RF_WORDS` and `FEATURE_DEBUGUNIT`.

| Module port | Parent signal |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `padv_decode_i`, `padv_ctrl_i` | `padv_decode_o`, `padv_ctrl_o` |
| `decode_valid_i` | `decode_valid_o` |
| `fetch_rf_adr_valid_i` | `fetch_rf_adr_valid_o` |
| `fetch_rfa_adr_i`, `fetch_rfb_adr_i` | `fetch_rfa_adr_o`, `fetch_rfb_adr_o` |
| `decode_rfa_adr_i`, `decode_rfb_adr_i` | `decode_rfa_adr_o`, `decode_rfb_adr_o` |
| `execute_rfd_adr_i`, `ctrl_rfd_adr_i`, `wb_rfd_adr_i` | `execute_rfd_adr_o`, `ctrl_rfd_adr_o`, `wb_rfd_adr_o` |
| `execute_rf_wb_i`, `ctrl_rf_wb_i`, `wb_rf_wb_i` | `execute_rf_wb_o`, `ctrl_rf_wb_o`, `wb_rf_wb_o` |
| `result_i` | `rf_result_o` |
| `ctrl_alu_result_i` | `ctrl_alu_result_o` |
| `pipeline_flush_i` | `pipeline_flush_o` |
| `spr_bus_addr_i` | `spr_bus_addr_o[15:0]` |
| `spr_bus_stb_i`, `spr_bus_we_i`, `spr_bus_dat_i` | `spr_bus_stb_o`, `spr_bus_we_o`, `spr_bus_dat_o` |
| `spr_gpr_ack_o`, `spr_gpr_dat_o` | `spr_gpr_ack_o`, `spr_gpr_dat_o` |
| `decode_rfa_o`, `decode_rfb_o`, `execute_rfa_o`, `execute_rfb_o` | parent signals of the same names |

---

## Files

Edit: `mor1kx_rf_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_rf_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_decode_i` | in | 1 |  |
| `padv_ctrl_i` | in | 1 |  |
| `decode_valid_i` | in | 1 |  |
| `fetch_rf_adr_valid_i` | in | 1 |  |
| `fetch_rfa_adr_i` | in | 5 |  |
| `fetch_rfb_adr_i` | in | 5 |  |
| `decode_rfa_adr_i` | in | 5 |  |
| `decode_rfb_adr_i` | in | 5 |  |
| `execute_rfd_adr_i` | in | 5 |  |
| `ctrl_rfd_adr_i` | in | 5 |  |
| `wb_rfd_adr_i` | in | 5 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `execute_rf_wb_i` | in | 1 |  |
| `ctrl_rf_wb_i` | in | 1 |  |
| `wb_rf_wb_i` | in | 1 |  |
| `result_i` | in | 32 |  |
| `ctrl_alu_result_i` | in | 32 |  |
| `pipeline_flush_i` | in | 1 |  |
| `spr_gpr_ack_o` | out | 1 | |
| `spr_gpr_dat_o` | out | 32 | |
| `decode_rfa_o` | out | 32 | |
| `decode_rfb_o` | out | 32 | |
| `execute_rfa_o` | out | 32 | |
| `execute_rfb_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_rf_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
