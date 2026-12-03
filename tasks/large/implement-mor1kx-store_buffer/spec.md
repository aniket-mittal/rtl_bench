# Implement `mor1kx_store_buffer` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_store_buffer`, removed. `mor1kx_store_buffer.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_store_buffer` is used and which submodules you can instantiate (`mor1kx_simple_dpram_sclk`).

It is instantiated in `design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`).

Graded at parameter values: `DEPTH_WIDTH = 8`, `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_store_buffer` is a synchronous FIFO used by the load/store unit to queue pending stores. Each entry holds a store's address, data, byte selects, program counter and atomic flag. Entries are pushed with `write_i`, popped with `read_i` in first-in, first-out order, and the buffer reports `full_o` and `empty_o`. All logic runs on the rising edge of `clk`.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `DEPTH_WIDTH` | log2 of the number of entries (depth = 2^`DEPTH_WIDTH`) | 8 (256 entries) |
| `OPTION_OPERAND_WIDTH` | Width of address, data and PC; the byte-select width is this divided by 8 | 32 |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Clock; active-high reset |
| Push side | `pc_i`, `adr_i`, `dat_i`, `bsel_i`, `atomic_i` | Fields of the entry to store |
| | `write_i` | Push request |
| Pop side | `pc_o`, `adr_o`, `dat_o`, `bsel_o`, `atomic_o` | Fields of the most recently read entry |
| | `read_i` | Pop request |
| Status | `full_o`, `empty_o` | FIFO status |

## Behaviour

### Entry format

An entry is a single word of width 3·`OPTION_OPERAND_WIDTH` + `OPTION_OPERAND_WIDTH`/8 + 1, which is 101 bits at the graded values. From MSB to LSB:

| Bits (graded values) | Field |
|---|---|
| [100:69] | address (`adr_i` → `adr_o`) |
| [68:37] | data (`dat_i` → `dat_o`) |
| [36:33] | byte selects (`bsel_i` → `bsel_o`) |
| [32:1] | PC (`pc_i` → `pc_o`) |
| [0] | atomic (`atomic_i` → `atomic_o`) |

All five outputs are slices of the storage RAM's read-data word, with no further logic.

### Registers in this module

There are two pointers, `write_pointer` and `read_pointer`, each `DEPTH_WIDTH`+1 bits wide (9 bits). The low `DEPTH_WIDTH` bits are the RAM address, and the extra MSB is a wrap bit. Keeping these register names is advisable for the formal equivalence check.

| Register | Reset value | Update when not in reset |
|---|---|---|
| `write_pointer` | 0 | +1 when `write_i` is 1, otherwise holds |
| `read_pointer` | 0 | +1 when `read_i` is 1, otherwise holds |

- Both wrap modulo 2^(`DEPTH_WIDTH`+1).
- `rst` has priority over `write_i` and `read_i`.
- The reset style must follow the design-wide convention. Include `mor1kx-defines.v` and put the `OR_ASYNC_RST` macro after the `posedge clk` term in each pointer's clocked sensitivity list. The macro determines whether reset is asynchronous.
- The two pointers are independent of each other.

### Status outputs (combinational, from the pointers only)

- `empty_o` = 1 when the two full-width pointers are equal.
- `full_o` = 1 when the wrap bits (bit `DEPTH_WIDTH`) differ **and** the low `DEPTH_WIDTH` bits are equal.

Neither depends combinationally on `write_i` or `read_i`.

### No protection against overflow or underflow

`write_i` and `read_i` are **never** qualified by `full_o` or `empty_o`, either for the pointers or for the RAM.

- A write while full (without a read) still writes the RAM and advances `write_pointer`. This overwrites the oldest slot, and `full_o` drops because the low address bits no longer match.
- A read while empty still reads the RAM and advances `read_pointer`. `empty_o` drops, and the pointers then look "more than full" or wrapped.
- After such illegal sequences, the flags simply follow the two formulas above. Do not add saturation, an occupancy counter or any guards.

## Submodules

Storage must reuse `mor1kx_simple_dpram_sclk` from the read-only design files, as a single instance (the original names it `fifo_ram`).

Parameters:

| Parameter | Value |
|---|---|
| `ADDR_WIDTH` | `DEPTH_WIDTH` |
| `DATA_WIDTH` | the entry width above |
| `ENABLE_BYPASS` | 1 |

Connections:

| RAM port | Driven by / drives |
|---|---|
| `clk` | `clk` |
| `raddr` | `read_pointer[DEPTH_WIDTH-1:0]` (current value, before increment) |
| `re` | `read_i`, ungated |
| `waddr` | `write_pointer[DEPTH_WIDTH-1:0]` (current value, before increment) |
| `we` | `write_i`, ungated |
| `din` | the packed entry from the current inputs |
| `dout` | unpacked onto `adr_o`, `dat_o`, `bsel_o`, `pc_o`, `atomic_o` |

The RAM has no reset input. `we` and `re` must **not** be masked with `rst`. Writes and reads therefore still take effect in the RAM during reset cycles, even though the pointers are held at or forced to 0.

## Timing

- **Push:** with `write_i` = 1 at a clock edge, the current input fields are written at the current write address and `write_pointer` increments. The flags reflect this in the following cycle.
- **Pop:** the read is synchronous, not first-word fall-through. With `read_i` = 1 at a clock edge, the entry at the pre-increment read address appears on the data outputs after that edge, and `read_pointer` increments.
- **Hold:** while `read_i` = 0, the data outputs keep the last read result. Writes alone do not change them, even a write into an empty FIFO.
- **Same-address read and write:** if `read_i` and `write_i` are both 1 and the two low-bit addresses are equal (typically when empty or full), the bypass makes the data outputs show the **new** input entry after the edge.
- **Different addresses:** simultaneous read and write act independently.
- **Throughput:** one push and one pop per cycle. There is no ready/valid handshake beyond the flags.

The bypass and hold details are properties of the RAM submodule, so instantiating it reproduces them. Its source file is the authority on its internals.

## Corner cases

- Reset clears only the pointers, giving `empty_o` = 1 and `full_o` = 0. It does not clear the RAM contents or the data outputs.
- Data outputs are undefined in simulation until a read has returned a written location. Add no initialisation or reset for them.
- Simultaneous read and write when empty: both pointers advance, the FIFO stays empty, and the outputs show the pushed entry.
- Simultaneous read and write when full: both pointers advance, the FIFO stays full, and the outputs show the new input entry, because the addresses collide.
- `bsel_i` and `atomic_i` are stored verbatim. No encoding is interpreted.
- The original has an `ifdef FORMAL` property section. It does not affect function and need not be reproduced.

## Where it is used

`design/mor1kx_lsu_cappuccino.v` (module `mor1kx_lsu_cappuccino`) instantiates it inside the store-buffer-enabled branch of a generate block, with `DEPTH_WIDTH` = `OPTION_STORE_BUFFER_DEPTH_WIDTH` and the LSU's `OPTION_OPERAND_WIDTH`.

| Port | Connected to |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `pc_i` | `ctrl_epcr_i` |
| `adr_i` | `store_buffer_wadr` (assigned from `dc_adr_match`) |
| `dat_i` | `lsu_sdat` |
| `bsel_i` | `dbus_bsel` |
| `atomic_i` | `ctrl_op_lsu_atomic_i` |
| `write_i` | `store_buffer_write` |
| `read_i` | `store_buffer_read` |
| `pc_o` | `store_buffer_epcr_o` |
| `adr_o` | `store_buffer_radr` |
| `dat_o` | `store_buffer_dat` |
| `bsel_o` | `store_buffer_bsel` |
| `atomic_o` | `store_buffer_atomic` |
| `full_o` | `store_buffer_full` |
| `empty_o` | `store_buffer_empty` |

The alternative generate branch, without a buffer, replaces the module with pass-through assignments and a one-bit full flag. That logic belongs to the LSU and is not part of this module.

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
