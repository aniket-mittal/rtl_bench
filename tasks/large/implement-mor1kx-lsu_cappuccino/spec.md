# Implement `mor1kx_lsu_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_lsu_cappuccino`, removed. `mor1kx_lsu_cappuccino.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_lsu_cappuccino` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `FEATURE_DATACACHE = "NONE"`, `OPTION_OPERAND_WIDTH = 32`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `OPTION_DCACHE_LIMIT_WIDTH = 32`, `OPTION_DCACHE_SNOOP = "NONE"`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1`, `FEATURE_STORE_BUFFER = "ENABLED"`, `OPTION_STORE_BUFFER_DEPTH_WIDTH = 8`, `FEATURE_ATOMIC = "ENABLED"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_lsu_cappuccino` is the load/store unit of the Cappuccino pipeline. It:

- performs loads on the data bus,
- queues stores in an in-order store buffer and writes them out,
- aligns and extends load data,
- reports alignment and bus errors,
- implements the load-linked/store-conditional reservation, and
- stalls `msync` while writes are draining.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| OPTION_OPERAND_WIDTH | Data/address width (32) |
| FEATURE_DATACACHE, OPTION_DCACHE_* | Data cache presence and geometry; limit and snoop ("NONE") |
| FEATURE_DMMU, FEATURE_DMMU_HW_TLB_RELOAD, OPTION_DMMU_* | Data MMU ("NONE") |
| FEATURE_STORE_BUFFER, OPTION_STORE_BUFFER_DEPTH_WIDTH | Store queue enabled, capacity 2^8 = 256 entries |
| FEATURE_ATOMIC | Atomic support ("ENABLED") |

Only the graded configuration is specified here.

## Ports

- **Pipeline:** `padv_execute_i` and `padv_ctrl_i` are stage advances. `pipeline_flush_i` is a flush.
- **Operation (control stage):** `ctrl_op_lsu_load_i`, `ctrl_op_lsu_store_i`, `ctrl_op_lsu_atomic_i`, `ctrl_op_msync_i`, `ctrl_lsu_length_i`, `ctrl_lsu_zext_i`, `ctrl_lsu_adr_i` (address), `ctrl_rfb_i` (store data), `ctrl_epcr_i` (PC carried with a store).
- **Results:** `lsu_result_o`, `lsu_valid_o`, the `lsu_except_*` outputs, `store_buffer_err_o`, `store_buffer_epcr_o`, `atomic_flag_set_o`, `atomic_flag_clear_o`, `msync_stall_o`.
- **Data bus:** the `dbus_*` ports.
- **Constant zero in this configuration:** `lsu_except_dtlb_miss_o`, `lsu_except_dpagefault_o`, `spr_bus_dat_dc_o`, `spr_bus_ack_dc_o`, `spr_bus_dat_dmmu_o`, `spr_bus_ack_dmmu_o`, `dc_hit_o`, `dbus_burst_o`.
- **No effect in this configuration:** `exec_*` inputs, `spr_bus_*_i`, `dc_enable_i`, `supervisor_mode_i`, `snoop_*`. `dmmu_enable_i` does matter (see below).

## Port encodings

`ctrl_lsu_length_i`: 00 byte, 01 halfword, 10 word, 11 behaves as word but never misaligns.

Byte lanes are big-endian:

| Size | Address bits | Lanes | Store data on bus |
|---|---|---|---|
| byte | adr[1:0] = 0, 1, 2, 3 | 1000, 0100, 0010, 0001 | `ctrl_rfb_i[7:0]` replicated 4 times |
| half | adr[1] = 0, 1 | 1100, 0011 | `ctrl_rfb_i[15:0]` replicated twice |
| 10 or 11 | any | 1111 | `ctrl_rfb_i` |

**Load result** is combinational at all times. Take `dbus_dat_o` (not `dbus_dat_i`) and shift it left by 8·`ctrl_lsu_adr_i[1:0]`, filling with zeros. Then select by {`ctrl_lsu_zext_i`, length}:

- 100: bits [31:24], zero-extended.
- 000: bits [31:24], sign-extended.
- 101: bits [31:16], zero-extended.
- 001: bits [31:16], sign-extended.
- All other codes: the whole shifted word.

**Word address of an operation:** {`ctrl_lsu_adr_i[31:2]`, 00} if `dmmu_enable_i`=0, else 0.

## Behaviour and timing contract

### Reset style
Items marked † reset to 0 using the project's `` `OR_ASYNC_RST `` convention (see `mor1kx-defines.v`). Other reset behaviour is as stated.

### Alignment and bus errors
- **Misaligned** means (load or store) and ((length=10 and adr[1:0]≠0) or (length=01 and adr[0]=1)).
- `lsu_except_align_o` = misaligned & !`pipeline_flush_i` (combinational).
- **Sticky bus error†:** set after any edge with `dbus_err_i`=1, in any situation. Otherwise it is cleared by `padv_execute_i` or `pipeline_flush_i`.
- `store_buffer_err_o`† (registered): `pipeline_flush_i` clears it (highest priority). Otherwise `dbus_err_i` & `dbus_we_o` sets it. Otherwise it holds.
- `lsu_except_dbus_o` = sticky bus error OR `store_buffer_err_o`.

### Store acceptance (combinational event)
A store is **accepted** in a cycle when all of these hold:
- (`ctrl_op_lsu_store_i` & `padv_ctrl_i`) or a deferred store is pending,
- the queue is not full,
- not misaligned, no sticky bus error, and `pipeline_flush_i`=0.

A deferred store becomes pending when `ctrl_op_lsu_store_i` & `padv_ctrl_i` occur with a full queue and none of the three blocking conditions. It is cleared by acceptance, flush or `rst` (synchronous).

Acceptance captures the word address, replicated data, byte lanes, `ctrl_epcr_i` and `ctrl_op_lsu_atomic_i` as they are in that cycle.

### Bus activity
Every cycle is **quiet**, part of a **load**, or part of a **write drain**. Bus outputs are registered. A cycle following an edge with `rst`=1 is quiet.

**Queue fetching.** Accepted stores are fetched from the queue in order, at most one per edge. A fetched store is then the next one waiting to be driven; a later fetch replaces it. A store accepted into an empty queue can be fetched on that same edge. Only unfetched stores count toward empty/full. `store_buffer_epcr_o` is the PC of the most recently fetched store. It is updated at the fetch edge, held otherwise, and not reset.

**Quiet cycle.** By default the next cycle has `dbus_req_o`=0, write off, `dbus_adr_o`=0, `dbus_bsel_o`=1111, and `dbus_dat_o` held. If the queue is non-empty or a store is accepted, a fetch occurs. Then, in priority order:
1. If `dbus_err_i` is 1 now, or was 1 in the previous cycle (that history is reset†), nothing starts. The fetch above still happens, so such stores are lost, one per cycle.
2. Else, if a fetch occurs, a drain begins. The first drain cycle still shows `dbus_req_o`=0.
3. Else, a load or store op may use the bus if all hold: no load-completion pulse this cycle, no sticky bus error, no remembered completion (below), no flush, and not misaligned. The next cycle then has `dbus_adr_o` = full `ctrl_lsu_adr_i` (0 if `dmmu_enable_i`), even for a non-accepted store. If it is a load, also `dbus_req_o`=1, `dbus_bsel_o` = lanes, and a load begins.

**Load cycle.** Request, address and lanes hold, with write off. `dbus_dat_o` takes `dbus_dat_i` at every load-cycle edge. The load ends at the first cycle with `dbus_ack_i` or `dbus_err_i`; `dbus_req_o` drops next cycle, with address and lanes still held for that one cycle. If `dbus_ack_i` was 1, that next cycle carries the **load-completion pulse** (even if err was also 1). Flush does not abort a load.

**Drain cycles.**
- When `dbus_req_o`=0, or on `dbus_ack_i` while the driven store is not final, the next cycle drives the waiting fetched store: its address, data, lanes and atomic attribute, with request and write on.
- On those same cycles (`dbus_req_o`=0 or ack, driven store not final), the following queued or just-accepted store is fetched.
- A driven store is **final** if the queue was empty (nothing unfetched) when it was put on the bus, and no store has been accepted since, including on that edge.
- If the driven store is final, an acceptance also fetches (the new store) and makes it non-final.
- Otherwise the bus values hold, with request and write on.
- **Termination:** (final & `dbus_ack_i`) or `dbus_err_i` gives `dbus_req_o`=0 and write off next cycle. Address, data and lanes may still update under the first rule.
  - If no store is accepted in that cycle, the drain ends, and the next (quiet) cycle carries the **write-done pulse**.
  - If a store is accepted, the drain continues, re-requesting one cycle later with the waiting fetched store.
- An errored store is not retried. If an error ends the drain, an already-fetched, undriven store is lost.
- Flush neither aborts a drain nor empties the queue.

`dbus_we_o` = registered write indication AND (driven store not atomic OR reservation valid). This is combinational with respect to the reservation, so a failed atomic store still requests, but as a read.

### Completion
- The **completion event** is:
  - if `ctrl_op_lsu_store_i` or in a drain cycle: the write-done pulse when `ctrl_op_lsu_atomic_i`, else store acceptance;
  - otherwise: the load-completion pulse.
- **Remembered completion†:** cleared by `padv_execute_i` (priority), else set by a completion event.
- `lsu_valid_o` = completion event OR remembered completion. It is not qualified by there being an operation.
- `msync_stall_o` = `ctrl_op_msync_i` & in a drain cycle (including its `dbus_req_o`=0 cycles).

### Atomics
- On an edge with atomic load & `padv_ctrl_i`, the reserved address takes the current word address. This happens regardless of reset, flush or alignment.
- **Reservation valid†**, in priority order:
  1. Flush clears it.
  2. It is cleared by (atomic store & write-done pulse), or by (a store accepted with `ctrl_op_lsu_atomic_i`=0 whose word address equals the reserved address).
  3. It is set by atomic load & `padv_ctrl_i`.
  4. Otherwise it holds.
- **Success** = atomic store & reservation valid & `dbus_adr_o` == reserved address.
- Atomic flags are registered with **no reset**. `padv_ctrl_i` clears both (priority). Else, on a write-done pulse, set ← success & `lsu_valid_o`, and clear ← !success & `lsu_valid_o` & atomic store. Else they hold.

## Corner cases

- Load and store both high: store rules govern completion, and the quiet-cycle load can still start.
- `rst` clears the queue, the deferred store and the activity at the edge. In that cycle, the bus-register updates, fetch/`store_buffer_epcr_o` update, and generation of load-completion/write-done pulses still follow the normal rules for the current cycle. For example, `dbus_req_o` may be 1 after a reset edge for a qualifying load, then follows quiet-cycle rules.
- `dbus_dat_o`, `store_buffer_epcr_o`, the reserved address and the atomic flags are never reset.
- `dbus_ack_i` in quiet cycles is ignored. `dbus_err_i` still sets the sticky error.

## Where it is used

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (`mor1kx_cpu_cappuccino`):
- Advances and flush come from pipeline control (`padv_execute_o`, `padv_ctrl_o`, `pipeline_flush_o`).
- `exec_lsu_adr_i` is the ALU adder result.
- `ctrl_*` inputs are the execute-to-control stage outputs.
- `dc_enable_i`, `dmmu_enable_i` and `supervisor_mode_i` are SR bits DCE, DME and SM.
- The SPR bus comes from the control unit.
- The `dbus_*` ports go to the CPU's data bus.

---

## Files

Edit: `mor1kx_lsu_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_lsu_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_execute_i` | in | 1 |  |
| `padv_ctrl_i` | in | 1 |  |
| `exec_lsu_adr_i` | in | 32 |  |
| `ctrl_lsu_adr_i` | in | 32 |  |
| `ctrl_rfb_i` | in | 32 |  |
| `exec_op_lsu_load_i` | in | 1 |  |
| `exec_op_lsu_store_i` | in | 1 |  |
| `exec_op_lsu_atomic_i` | in | 1 |  |
| `ctrl_op_lsu_load_i` | in | 1 |  |
| `ctrl_op_lsu_store_i` | in | 1 |  |
| `ctrl_op_lsu_atomic_i` | in | 1 |  |
| `ctrl_op_msync_i` | in | 1 |  |
| `ctrl_lsu_length_i` | in | 2 |  |
| `ctrl_lsu_zext_i` | in | 1 |  |
| `ctrl_epcr_i` | in | 32 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `dc_enable_i` | in | 1 |  |
| `dmmu_enable_i` | in | 1 |  |
| `supervisor_mode_i` | in | 1 |  |
| `dbus_err_i` | in | 1 |  |
| `dbus_ack_i` | in | 1 |  |
| `dbus_dat_i` | in | 32 |  |
| `pipeline_flush_i` | in | 1 |  |
| `snoop_adr_i` | in | 32 |  |
| `snoop_en_i` | in | 1 |  |
| `store_buffer_epcr_o` | out | 32 | |
| `lsu_result_o` | out | 32 | |
| `lsu_valid_o` | out | 1 | |
| `lsu_except_dbus_o` | out | 1 | |
| `lsu_except_align_o` | out | 1 | |
| `lsu_except_dtlb_miss_o` | out | 1 | |
| `lsu_except_dpagefault_o` | out | 1 | |
| `store_buffer_err_o` | out | 1 | |
| `atomic_flag_set_o` | out | 1 | |
| `atomic_flag_clear_o` | out | 1 | |
| `msync_stall_o` | out | 1 | |
| `spr_bus_dat_dc_o` | out | 32 | |
| `spr_bus_ack_dc_o` | out | 1 | |
| `spr_bus_dat_dmmu_o` | out | 32 | |
| `spr_bus_ack_dmmu_o` | out | 1 | |
| `dc_hit_o` | out | 1 | |
| `dbus_adr_o` | out | 32 | |
| `dbus_req_o` | out | 1 | |
| `dbus_dat_o` | out | 32 | |
| `dbus_bsel_o` | out | 4 | |
| `dbus_we_o` | out | 1 | |
| `dbus_burst_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_lsu_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
