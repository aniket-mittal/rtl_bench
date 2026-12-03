# Implement `mor1kx_lsu_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_lsu_espresso`, removed. `mor1kx_lsu_espresso.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_lsu_espresso` is used.

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_REGISTERED_IO = "NO"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_lsu_espresso` is the load/store unit of the "espresso" family of mor1kx CPU pipelines. It does the following:

- Drives a simple data-bus master interface: address, request, write enable, byte selects and write data, with ack or error responses.
- Replicates store data across byte lanes.
- Selects and sign- or zero-extends load data (big-endian), and holds the result after the access completes.
- Detects misaligned accesses and latches alignment and bus-error exception flags.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | Data and address width. The lane logic below assumes 32. | 32 |
| `OPTION_REGISTERED_IO` | `"NO"` selects the unregistered bus-interface variant. Any other string selects a registered variant. | `"NO"` |

Everything below describes the `"NO"` configuration unless stated otherwise.

## Ports

**Clock and reset**
- `clk`: rising-edge clock.
- `rst`: active-high reset. For the sensitivity of reset registers, use the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v` in the clocked block's event list (after `posedge clk`), as other mor1kx modules do.

**Pipeline control**
- `padv_fetch_i`: pipeline advance. A new instruction is arriving.
- `exception_taken_i`: the CPU has taken an exception. This clears the latched exception flags.
- `du_restart_i`: debug-unit restart. This clears the "access done" state.
- `stepping_i`: debug single-step mode.
- `next_fetch_done_i`: the next fetch has completed. It is only relevant while stepping.

**Operation**
- `op_lsu_load_i`, `op_lsu_store_i`: the current instruction is a load or a store. Both may be high at once in random testing.
- `lsu_length_i`: access size. `00` is byte, `01` is halfword, `10` is word, and `11` is unused (see below).
- `lsu_zext_i`: 1 means zero-extend load data; 0 means sign-extend.
- `lsu_adr_i`: effective address from the ALU adder.
- `rfb_i`: store data (register file operand B).

**Results and status**
- `lsu_result_o`: load result.
- `lsu_valid_o`: the access has completed or is completing.
- `lsu_except_dbus_o`: data bus error exception.
- `lsu_except_align_o`: alignment exception.

**Data bus**
- Outputs: `dbus_adr_o`, `dbus_req_o`, `dbus_dat_o` (write data), `dbus_bsel_o` (byte selects, bit 3 = bits 31:24), `dbus_we_o`, `dbus_burst_o`.
- Inputs: `dbus_ack_i`, `dbus_err_i`, `dbus_dat_i` (read data).

## Behaviour

Define `op_lsu = op_lsu_load_i OR op_lsu_store_i`.

### State registers

| Register | Width | Reset value | Update when not in reset, at the rising edge (priority top to bottom; otherwise hold) |
|---|---|---|---|
| `execute_go` | 1 | 0 | Every cycle: loads `padv_fetch_i OR (stepping_i AND next_fetch_done_i)`. |
| `dbus_adr_r` | 32 | 0 | If `execute_go AND op_lsu`: loads `lsu_adr_i`. `execute_go` here is its current registered value. |
| `access_done` | 1 | 0 | (1) If `padv_fetch_i OR du_restart_i`: 0. (2) Else if `dbus_ack_i OR dbus_err_i OR lsu_except_align_o`: 1. |
| `except_align_r` | 1 | 0 | (1) If `exception_taken_i`: 0. (2) Else, every cycle: loads the combinational `except_align`. It is not sticky. |
| `except_dbus` | 1 | 0 | (1) If `exception_taken_i`: 0. (2) Else if `dbus_err_i`: 1. It is sticky. |
| `lsu_result_r` | 32 | **none (not reset)** | If `dbus_ack_i AND op_lsu_load_i`: loads the current extended load data (defined below). |

`lsu_result_r` is clocked on `posedge clk` only. `rst` has no effect on it: it neither clears it nor blocks a load into it. It has no initial value.

In `access_done`, the term `lsu_except_align_o` is the registered `except_align_r`, not the combinational `except_align`. None of the set conditions is qualified by `op_lsu`.

### Address and alignment (combinational)

- `dbus_adr_o` = `lsu_adr_i` if `execute_go` is 1, else `dbus_adr_r`.
- The alignment error `align_err` is evaluated on `dbus_adr_o` (the muxed address):
  - `lsu_length_i = 10`: error if `dbus_adr_o[1:0]` is not `00`.
  - `lsu_length_i = 01`: error if `dbus_adr_o[0]` is 1.
  - `lsu_length_i = 00` or `11`: never an error.
- `except_align = op_lsu AND align_err`. This is not gated by `execute_go` or `access_done`.

### Outputs

| Output | Function |
|---|---|
| `lsu_valid_o` | `dbus_ack_i OR dbus_err_i OR access_done` |
| `lsu_except_dbus_o` | `dbus_err_i OR except_dbus` |
| `lsu_except_align_o` | `except_align_r` (registered) |
| `dbus_req_o` | `op_lsu AND NOT except_align AND NOT access_done`. It uses the combinational `except_align`; `except_align_r` does not gate it directly. |
| `dbus_we_o` | `op_lsu_store_i`, ungated |
| `dbus_burst_o` | constant 0 |

### Store data `dbus_dat_o` (combinational, not gated by the operation type)

| `lsu_length_i` | `dbus_dat_o` |
|---|---|
| `00` | `rfb_i[7:0]` replicated four times |
| `01` | `rfb_i[15:0]` replicated twice |
| `10`, `11` | `rfb_i` |

### Byte selects `dbus_bsel_o` (combinational, from `lsu_length_i` and `dbus_adr_o[1:0]`)

| Length | Address low bits | `dbus_bsel_o` |
|---|---|---|
| `00` | `00` / `01` / `10` / `11` | `1000` / `0100` / `0010` / `0001` |
| `01` | bit 1 = 0 / bit 1 = 1 (bit 0 ignored) | `1100` / `0011` |
| `10`, `11` | any | `1111` |

### Load data path (combinational)

**Step 1: align.** Shift `dbus_dat_i` left by 8 × `dbus_adr_r[1:0]` bits, filling with zeros and truncating to 32 bits. This always uses the **registered** address `dbus_adr_r`, never `dbus_adr_o` or `lsu_adr_i`, even while `execute_go` is 1. It uses both low bits for every length.

**Step 2: extend**, selected by `{lsu_zext_i, lsu_length_i}`. Here A is the aligned word.

| Selector | Extended data |
|---|---|
| `100` | zero-extended A[31:24] |
| `101` | zero-extended A[31:16] |
| `000` | A[31:24], sign-extended from A[31] |
| `001` | A[31:16], sign-extended from A[31] |
| `010`, `011`, `110`, `111` | A unchanged |

**Result.** `lsu_result_o` = `lsu_result_r` if `access_done` is 1, else the current extended data.

## Timing

- In the cycle after `padv_fetch_i` (or after `stepping_i AND next_fetch_done_i`), `execute_go` is 1. `dbus_adr_o` then passes `lsu_adr_i` straight through. If `op_lsu` is high, that address is captured at the end of the cycle, and later cycles present the held copy. The address is registered because the source register value may change after the first cycle.
- `dbus_req_o` is combinational and can be high in that same first cycle. It stays high while `op_lsu` is high, there is no combinational alignment error, and `access_done` is 0.
- On `dbus_ack_i`, `lsu_valid_o` is high in the same cycle and `lsu_result_o` shows the live extended data (if `access_done` was 0). From the next cycle, `access_done` holds `lsu_valid_o` high and `dbus_req_o` low. This lasts until the edge following `padv_fetch_i` or `du_restart_i`.
- On `dbus_err_i`, `lsu_valid_o` and `lsu_except_dbus_o` are high in the same cycle. `except_dbus` keeps `lsu_except_dbus_o` high from the next cycle until the cycle after `exception_taken_i`.
- For a misaligned access:
  - `dbus_req_o` is suppressed in the same cycle.
  - `lsu_except_align_o` rises one cycle later.
  - `access_done`, and therefore `lsu_valid_o`, rises one cycle after that, unless `padv_fetch_i` or `du_restart_i` intervenes.

## Corner cases

- `padv_fetch_i` or `du_restart_i` coinciding with ack, error or alignment flag: `access_done` is cleared.
- `exception_taken_i` coinciding with `dbus_err_i`: `except_dbus` is cleared, but `lsu_except_dbus_o` is still high combinationally that cycle. `access_done` still follows its own rules.
- `dbus_ack_i` with a load while `access_done` is already 1 overwrites `lsu_result_r`, so the visible result changes on the next cycle.
- `lsu_result_r` captures using the `dbus_adr_r` value from before the edge. This applies even if `dbus_adr_r` is being updated at that same edge.
- `dbus_ack_i` and `dbus_err_i` are honoured even with no operation or no request pending.
- An access with both load and store high behaves as `op_lsu`, with `dbus_we_o` = 1. The result register still captures on ack, because load is high.

## Non-graded variant (`OPTION_REGISTERED_IO` other than `"NO"`)

Both variants should sit in named generate branches if you implement this one. It differs as follows:

- `dbus_adr_o` is always `dbus_adr_r`.
- `dbus_err_i` and `op_lsu` are each delayed by one flip-flop with no reset. The delayed error replaces `dbus_err_i` everywhere above.
- `except_align` = delayed `op_lsu` AND current (load OR store) AND `align_err` AND NOT `execute_go`.
- `dbus_req_o` = NOT `execute_go` AND delayed `op_lsu` AND NOT (`except_align` OR `except_align_r`) AND NOT `access_done`.
- The `dbus_adr_r` capture condition still uses the undelayed (load OR store).

## Submodules

None.

## Where it is used

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`) and `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`). Both override only `OPTION_OPERAND_WIDTH`, so `OPTION_REGISTERED_IO` stays at `"NO"`.

| LSU port | Driven by (both CPUs) |
|---|---|
| `padv_fetch_i` | `padv_fetch_o` |
| `lsu_adr_i` | `adder_result_o` |
| `rfb_i` | `rfb_o` |
| `op_lsu_load_i`, `op_lsu_store_i` | `decode_op_lsu_load_o`, `decode_op_lsu_store_o` |
| `lsu_length_i`, `lsu_zext_i` | `decode_lsu_length_o`, `decode_lsu_zext_o` |
| `exception_taken_i` | `exception_taken_o` |
| `du_restart_i`, `stepping_i` | `du_restart_o`, `stepping_o` |
| `next_fetch_done_i` | `next_fetch_done_o` in espresso; `fetch_ready_o` in prontoespresso |
| `clk`, `rst`, `dbus_*_i` | the CPU's signals of the same names |

The LSU outputs connect to the CPU-level signals of the same names. `lsu_result_o` also feeds the `lsu_result_i` input of `mor1kx_wb_mux_espresso`.

---

## Files

Edit: `mor1kx_lsu_espresso.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_lsu_espresso`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_fetch_i` | in | 1 |  |
| `lsu_adr_i` | in | 32 |  |
| `rfb_i` | in | 32 |  |
| `op_lsu_load_i` | in | 1 |  |
| `op_lsu_store_i` | in | 1 |  |
| `lsu_length_i` | in | 2 |  |
| `lsu_zext_i` | in | 1 |  |
| `exception_taken_i` | in | 1 |  |
| `du_restart_i` | in | 1 |  |
| `stepping_i` | in | 1 |  |
| `next_fetch_done_i` | in | 1 |  |
| `dbus_err_i` | in | 1 |  |
| `dbus_ack_i` | in | 1 |  |
| `dbus_dat_i` | in | 32 |  |
| `lsu_result_o` | out | 32 | |
| `lsu_valid_o` | out | 1 | |
| `lsu_except_dbus_o` | out | 1 | |
| `lsu_except_align_o` | out | 1 | |
| `dbus_adr_o` | out | 32 | |
| `dbus_req_o` | out | 1 | |
| `dbus_dat_o` | out | 32 | |
| `dbus_bsel_o` | out | 4 | |
| `dbus_we_o` | out | 1 | |
| `dbus_burst_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_lsu_espresso.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
