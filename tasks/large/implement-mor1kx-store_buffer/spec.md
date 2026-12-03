# Implement `mor1kx_store_buffer` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_store_buffer`, removed. `mor1kx_store_buffer.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_store_buffer` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`).

Graded at parameter values: `DEPTH_WIDTH = 8`, `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_store_buffer` is a first-in, first-out queue of pending stores. It sits in the load/store unit and decouples the CPU's stores from data-bus writes. Each entry holds a store's address, data, byte selects, PC and atomic flag. All five fields are written together and read together.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `DEPTH_WIDTH` | log2 of the capacity; capacity is 2^`DEPTH_WIDTH` entries | 8 (256 entries) |
| `OPTION_OPERAND_WIDTH` | width of PC, address and data; byte-select width is this divided by 8 | 32 (4 byte selects) |

## Ports

- **Clock and reset:** `clk` (rising edge active) and `rst` (active-high reset).
- **Write side:** `write_i` pushes one entry made of `pc_i`, `adr_i`, `dat_i`, `bsel_i` and `atomic_i`.
- **Read side:** `read_i` pops one entry. The popped entry appears on `pc_o`, `adr_o`, `dat_o`, `bsel_o` and `atomic_o`.
- **Status:** `empty_o` and `full_o`.

## Behaviour and timing contract

### Accepting requests

There is no internal protection or handshake. Every rising edge with `rst` low and `write_i` high counts as a write, even when `full_o` is high. Every such edge with `read_i` high counts as a read, even when `empty_o` is high. The two are independent and may occur on the same edge or on back-to-back edges.

### Status flags

Let D be (number of writes counted since the most recent reset − number of reads counted since then), taken modulo 2^(`DEPTH_WIDTH`+1), which is 512 when graded.

- `empty_o` is 1 exactly when D = 0.
- `full_o` is 1 exactly when D = 2^`DEPTH_WIDTH` (256).
- For every other value of D, both are 0. This includes the values above 256 reached by underflow or overflow.

Both flags reflect only past edges (and reset). They have no combinational dependence on `write_i`, `read_i` or the data inputs. A write or read changes them immediately after its clock edge.

### Storage positions

Storage has 2^`DEPTH_WIDTH` positions.

- The first write after reset goes to position 0, and each later write goes to the next position, modulo 256.
- Reads independently follow the same sequence, starting at position 0.

In legal use this gives strict FIFO order.

### Data outputs

The five data outputs are registered. They change **only** at a rising edge where `read_i` is 1, and hold their value at all other times. They never depend combinationally on any input. The new value is visible after that edge (one-cycle read latency; there is no first-word fall-through).

At an edge with `read_i` = 1:

1. If `write_i` is also 1 and the write position equals the read position at that edge (D modulo 256 = 0, so either empty or full), the outputs take that same cycle's `pc_i`, `adr_i`, `dat_i`, `bsel_i` and `atomic_i`. Each output takes its matching input.
2. Otherwise, the outputs take the entry most recently stored at the read position by an earlier edge. A simultaneous write to a different position has no effect on this read.

A write without a read never changes the data outputs, even if the buffer was empty. Overwriting a position whose contents are currently shown on the outputs does not change them either.

### Reset

Reset follows the design-wide convention: use the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v` in the sensitivity of whatever reset affects.

- Reset returns both the write and read positions to 0 and clears the write/read counts. So `empty_o` = 1 and `full_o` = 0. With asynchronous reset this takes effect as soon as `rst` rises; if the macro is empty, it takes effect at the next edge.
- Reset has priority over `write_i` and `read_i` for the positions and counts: nothing advances while `rst` is high.
- **Reset does not clear stored entries or the data outputs.**
- **Data storage and output loading are not gated by `rst`.** During reset, an edge with `write_i` = 1 still stores the inputs at the current write position. An edge with `read_i` = 1 still updates the data outputs by the two rules above. With asynchronous reset, both positions are 0 at such edges, so a simultaneous read and write during reset passes the inputs to the outputs. A read alone shows the contents of position 0. With synchronous reset, the first reset edge still uses the pre-reset positions.

## Port encodings

There are no opcodes or commands. `bsel_i`/`bsel_o` and `atomic_i`/`atomic_o` are carried through unmodified, as are PC, address and data. All bit patterns are legal, including `bsel_i` = 0. No arithmetic or alignment is applied to any field.

## Corner cases

- **Write while full, no read:** the data is stored over the oldest position. D becomes 257, so `full_o` drops and `empty_o` stays 0.
- **Read and write while full:** the outputs get the **new** input values, not the old oldest entry. `full_o` stays 1.
- **Read and write while empty:** the inputs appear on the outputs after the edge, and `empty_o` stays 1. The entry is also stored.
- **Read while empty, no write:** the outputs load the stale contents of that position. D wraps to 511, so both flags are 0. A following write returns D to 0, so `empty_o` is 1.
- **Never-written positions and outputs before the first read:** these are undefined. No initialisation or reset value is required.
- **Stored entries after a reset:** they survive, and can be observed by reading positions not rewritten since.

## Where it is used

It is instantiated in `design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`), in the configuration with the store buffer enabled. `DEPTH_WIDTH` is set from `OPTION_STORE_BUFFER_DEPTH_WIDTH`.

| Input | Driven by |
|---|---|
| `pc_i` | `ctrl_epcr_i` |
| `adr_i` | `store_buffer_wadr` (assigned from `dc_adr_match`) |
| `dat_i` | `lsu_sdat` |
| `bsel_i` | `dbus_bsel` |
| `atomic_i` | `ctrl_op_lsu_atomic_i` |
| `write_i` | `store_buffer_write` |
| `read_i` | `store_buffer_read` |

The outputs drive `store_buffer_epcr_o`, `store_buffer_radr`, `store_buffer_dat`, `store_buffer_bsel`, `store_buffer_atomic`, `store_buffer_full` and `store_buffer_empty`. The surrounding logic is expected to avoid overflow and underflow, but the module must still behave as specified above when they happen.

---

## Files

Edit: `mor1kx_store_buffer.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_store_buffer`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `pc_i` | in | 32 |  |
| `adr_i` | in | 32 |  |
| `dat_i` | in | 32 |  |
| `bsel_i` | in | 4 |  |
| `atomic_i` | in | 1 |  |
| `write_i` | in | 1 |  |
| `read_i` | in | 1 |  |
| `pc_o` | out | 32 | |
| `adr_o` | out | 32 | |
| `dat_o` | out | 32 | |
| `bsel_o` | out | 4 | |
| `atomic_o` | out | 1 | |
| `full_o` | out | 1 | |
| `empty_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_store_buffer.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
