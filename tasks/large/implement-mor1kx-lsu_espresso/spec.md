# Implement `mor1kx_lsu_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_lsu_espresso`, removed. `mor1kx_lsu_espresso.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_lsu_espresso` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_REGISTERED_IO = "NO"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_lsu_espresso` is the load/store unit of the espresso-style mor1kx CPUs. It turns a decoded load or store into a data-bus request, with big-endian byte lanes. It aligns and extends load data, reports completion, and reports alignment and bus-error exceptions.

## Parameters

| Parameter | Meaning |
|---|---|
| `OPTION_OPERAND_WIDTH` | Data and address width. Graded at 32. |
| `OPTION_REGISTERED_IO` | Selects registered or unregistered bus-side timing. Graded at `"NO"`, and only that behaviour is specified here. |

## Ports

- **Clock and reset:** `clk` (rising edge); `rst` (active high).
- **Operation:** `op_lsu_load_i`, `op_lsu_store_i`, `lsu_length_i` (access size), `lsu_zext_i` (zero-extend loads), `lsu_adr_i` (effective address), `rfb_i` (store data).
- **Pipeline control:** `padv_fetch_i`, `stepping_i`, `next_fetch_done_i`, `du_restart_i`, `exception_taken_i`.
- **CPU results:** `lsu_result_o`, `lsu_valid_o`, `lsu_except_dbus_o`, `lsu_except_align_o`.
- **Data bus:** `dbus_adr_o`, `dbus_req_o`, `dbus_dat_o`, `dbus_bsel_o`, `dbus_we_o`, `dbus_burst_o`, `dbus_dat_i`, `dbus_ack_i`, `dbus_err_i`.

## Behaviour and timing contract

Below, "load or store" means `op_lsu_load_i | op_lsu_store_i`. Reset follows the design's convention: include `mor1kx-defines.v` and use its `OR_ASYNC_RST` macro in reset-sensitive clocked logic. With `OPTION_REGISTERED_IO = "NO"`, `dbus_err_i` and the operation inputs act in the same cycle, without added delay.

### Address (`dbus_adr_o`)

A cycle is an **address cycle** if, at the rising edge that began it, `padv_fetch_i | (stepping_i & next_fetch_done_i)` was 1 and `rst` was 0. No cycle is an address cycle while reset is in effect.

- In an address cycle, `dbus_adr_o = lsu_adr_i` (combinational).
- Otherwise it equals the **held address**: the `lsu_adr_i` value from the most recent address cycle whose closing edge had "load or store" = 1 and `rst` = 0. It is 0 if there has been no such event since reset.
- An address cycle without a load or store leaves the held address unchanged. So the following non-address cycle shows the older value.
- Consecutive address cycles each pass `lsu_adr_i` through.

### Misalignment condition (current cycle)

"Misaligned" is true when there is a load or store and either:
- `lsu_length_i == 2'b10` and `dbus_adr_o[1:0] != 0`, or
- `lsu_length_i == 2'b01` and `dbus_adr_o[0] == 1`.

Lengths `00` and `11` are never misaligned.

### `lsu_except_align_o`

This output changes only on clock or reset. After each rising edge it equals the misalignment condition of the cycle just ended. It is 0 instead if `exception_taken_i` was 1 at that edge. Reset makes it 0. It is not sticky.

### Completion history

A cycle is **completed** if there was an earlier rising edge at which `dbus_ack_i | dbus_err_i | lsu_except_align_o` was 1, with none of `rst`, `padv_fetch_i` or `du_restart_i` at that edge, and no later edge before this cycle had any of those three.

- Clearing (`rst`, `padv_fetch_i`, `du_restart_i`) wins over a simultaneous completion event.
- `stepping_i`, `next_fetch_done_i` and `exception_taken_i` do not end the completed condition.
- Completion events count even when no load or store is requested.

### Handshake outputs

- `lsu_valid_o = dbus_ack_i | dbus_err_i | completed` (combinational on ack and err). A misalignment therefore raises it only from the cycle after `lsu_except_align_o` first shows 1 (absent ack or err).
- `dbus_req_o = (load or store) & !misaligned & !completed`.
  - It is combinational and stays high in the ack or err cycle itself.
  - It is not directly gated by `rst`, `exception_taken_i` or `lsu_except_align_o`.
  - If no completion or clearing occurs, it stays high as long as the operation inputs request it. Back-to-back accesses need the completed condition cleared.

### `lsu_except_dbus_o`

It is 1 if `dbus_err_i` is 1 now (combinational). It is also 1 if `dbus_err_i` was 1 at some earlier rising edge and neither that edge nor any later one had `exception_taken_i` or `rst`. It is therefore sticky, and `exception_taken_i` wins over a simultaneous error for the stored indication. `padv_fetch_i` and `du_restart_i` do not clear it.

### `lsu_result_o`

Let X be the formatted load value of the current cycle (defined below).

- When not completed, `lsu_result_o = X`, whether or not a load or ack is present.
- When completed, it equals X as it was at the most recent rising edge with `dbus_ack_i & op_lsu_load_i` = 1.
- That capture ignores `rst`, completion, misalignment and `dbus_err_i`. The captured value is **never reset**. Before any such edge it is undefined.

### Other outputs

- `dbus_we_o = op_lsu_store_i` (combinational, ungated).
- `dbus_burst_o` is constant 0.
- `dbus_dat_o` and `dbus_bsel_o` are combinational and driven regardless of whether an operation is requested.

## Port encodings

| `lsu_length_i` | Size | `dbus_dat_o` | `dbus_bsel_o` |
|---|---|---|---|
| `00` | byte | `rfb_i[7:0]` repeated 4 times | by `dbus_adr_o[1:0]` = 0,1,2,3: `1000`, `0100`, `0010`, `0001` |
| `01` | halfword | `rfb_i[15:0]` repeated twice | `dbus_adr_o[1]` = 0: `1100`; 1: `0011` (bit 0 ignored) |
| `10` | word | `rfb_i` | `1111` |
| `11` | reserved, treated as word | `rfb_i` | `1111` |

**Load formatting (X):** first compute W = `dbus_dat_i` shifted left by 8·k bits within 32 bits, zero-filled. Here k is bits [1:0] of the **held address** as it stands in the current cycle. In an address cycle this is the old held address, *not* `lsu_adr_i`/`dbus_adr_o`.

| `lsu_length_i` | `lsu_zext_i`=1 | `lsu_zext_i`=0 |
|---|---|---|
| `00` | zero-extend W[31:24] | sign-extend W[31:24] |
| `01` | zero-extend W[31:16] | sign-extend W[31:16] |
| `10`, `11` | W | W |

Formatting uses the current `lsu_length_i` and `lsu_zext_i`, including for misaligned offsets.

## Corner cases

- Load and store both high: it counts as one operation, `dbus_we_o` = 1, and an ack still captures load data.
- Ack and err together: valid and bus exception are both 1, and an ack with a load captures X.
- Reset clears the held address, address-cycle status, alignment exception, completion history and sticky bus error. While reset is in effect, outputs still follow their combinational inputs. For example, `lsu_valid_o` and `lsu_except_dbus_o` follow `dbus_err_i`, and `dbus_req_o` can be 1.

## Where it is used

It is instantiated in `design/mor1kx_cpu_espresso.v` (`mor1kx_cpu_espresso`) and `design/mor1kx_cpu_prontoespresso.v` (`mor1kx_cpu_prontoespresso`). Both set only `OPTION_OPERAND_WIDTH`.

In both:
- `padv_fetch_i`, `exception_taken_i`, `du_restart_i` and `stepping_i` come from the correspondingly named `*_o` control signals.
- `lsu_adr_i` is `adder_result_o`, and `rfb_i` is `rfb_o`.
- The operation, length and extension inputs come from the `decode_*` outputs.
- The `dbus_*` inputs come from the CPU's data-bus ports.
- `lsu_result_o` feeds the writeback mux.

`next_fetch_done_i` is driven by `next_fetch_done_o` in espresso and by `fetch_ready_o` in prontoespresso.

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
