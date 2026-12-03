# Implement `cv32e40p_fifo` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_fifo`, removed. `cv32e40p_fifo.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_fifo` is used.

It is instantiated in `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

Graded at parameter values: `FALL_THROUGH = 1'b0`, `DATA_WIDTH = 32`, `DEPTH = 2`, `ADDR_DEPTH = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cv32e40p_fifo`: Specification

## Purpose

A small synchronous FIFO queue with a circular buffer, a read pointer, a write pointer and an occupancy counter. It supports two kinds of flush: a full flush, and a "flush all but the head entry". In cv32e40p it buffers instruction words in the instruction prefetch buffer. It has an optional fall-through mode, in which data pushed into an empty FIFO appears on the output in the same cycle.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FALL_THROUGH` | 1 enables fall-through (same-cycle bypass when empty) | `1'b0` |
| `DATA_WIDTH` | Width of one entry | 32 |
| `DEPTH` | Number of entries | 2 |
| `ADDR_DEPTH` | Pointer width. The counter and `cnt_o` are `ADDR_DEPTH+1` bits wide | 1 |

The storage size is `FIFO_DEPTH` = `DEPTH` if `DEPTH > 0`, else 1. This is a natural local parameter.

## Ports

| Group | Port | Dir | Meaning |
|---|---|---|---|
| Clock/reset | `clk_i` | in | Clock, rising edge |
| | `rst_ni` | in | Asynchronous reset, active low |
| Control | `flush_i` | in | Empty the whole FIFO |
| | `flush_but_first_i` | in | Discard everything except the current head entry, if there is one |
| | `testmode_i` | in | Unused. It has no effect on anything |
| Status | `full_o` | out | FIFO full |
| | `empty_o` | out | FIFO empty (nothing available to pop) |
| | `cnt_o` | out | Occupancy counter |
| Write | `data_i` | in | Data to push |
| | `push_i` | in | Push request |
| Read | `data_o` | out | Head data. Declared `reg`, but purely combinational |
| | `pop_i` | in | Pop request |

## State

| Register (suggested name) | Width | Reset value | Content |
|---|---|---|---|
| `read_pointer_q` | `ADDR_DEPTH` | 0 | Index of the head entry |
| `write_pointer_q` | `ADDR_DEPTH` | 0 | Index of the next entry to write |
| `status_cnt_q` | `ADDR_DEPTH+1` | 0 | Number of stored entries |
| `mem_q` | `FIFO_DEPTH*DATA_WIDTH` (flat vector) | all 0 | Entry k occupies the `DATA_WIDTH` bits starting at bit `k*DATA_WIDTH` |

All registers use the rising edge of `clk_i` and are cleared asynchronously while `rst_ni` is 0. Using these names is recommended, since it helps the formal equivalence check match state.

## Combinational outputs

These apply for `DEPTH > 0`.

- `cnt_o` = `status_cnt_q`. It is the registered value and does not reflect the current cycle's push, pop or flush.
- `full_o` = (`status_cnt_q` == `FIFO_DEPTH`). This is an exact equality, 2 in the graded configuration, not "greater than or equal".
- `empty_o` = (`status_cnt_q` == 0) AND NOT (`FALL_THROUGH` AND `push_i`). With the graded `FALL_THROUGH = 0`, this is simply count == 0.
- `data_o`:
  - If `FALL_THROUGH` is 1, `status_cnt_q` == 0 and `push_i` is 1, then `data_o` = `data_i`.
  - Otherwise `data_o` = the `mem_q` entry at `read_pointer_q`. This holds even when the FIFO is empty, so stale or zero contents are shown. There is no masking.

The flush inputs do not affect any output combinationally. `pop_i` affects no output when `DEPTH > 0`.

For `DEPTH == 0` (not graded): `empty_o` = NOT `push_i`, `full_o` = NOT `pop_i`, and `data_o` = `data_i` (the fall-through override above also yields `data_i`).

## Sequential behaviour

Define the accepted operations as follows:

- `do_push` = `push_i` AND NOT `full_o`
- `do_pop` = `pop_i` AND NOT `empty_o`

### Memory write (independent of the flush inputs)

When out of reset and `do_push` is true, the entry at the **current** `write_pointer_q` takes `data_i`. All other entries hold. When `do_push` is false, the whole memory holds.

**This write happens even if `flush_i` or `flush_but_first_i` is asserted in the same cycle.** It also happens during a fall-through push-and-pop. Flushes never clear the memory; only reset does.

### Pointers and counter

The conditions are listed in priority order.

**1. `flush_i` = 1** (wins over `flush_but_first_i`, push and pop):
`read_pointer_q`, `write_pointer_q` and `status_cnt_q` all become 0.

**2. Else `flush_but_first_i` = 1** (push and pop are ignored for pointers and counter). The decision uses the current `status_cnt_q`:

| Current count | Next `read_pointer_q` | Next `write_pointer_q` | Next `status_cnt_q` |
|---|---|---|---|
| > 0 | unchanged | `read_pointer_q` + 1, truncated to `ADDR_DEPTH` bits | 1 |
| = 0 | 0 | 0 | 0 |

A simultaneous `pop_i` does not remove the retained head. A simultaneous push does not increase the count, although the memory write above still occurs if `do_push` is true.

**3. Else, normal operation:**

- **Fall-through bypass:** if `FALL_THROUGH` is 1, the count is 0, and both `push_i` and `pop_i` are 1, then both pointers and the counter hold.
- **Otherwise:**
  - `write_pointer_q` advances by one if `do_push`, else holds.
  - `read_pointer_q` advances by one if `do_pop`, else holds.
  - `status_cnt_q` is +1 for `do_push` only, −1 for `do_pop` only, and unchanged for both or neither. The arithmetic is modulo 2^(`ADDR_DEPTH`+1).

"Advance by one" means increment, wrapping from `FIFO_DEPTH`−1 to 0. In the graded configuration each 1-bit pointer simply toggles. For `DEPTH` = 1 the pointers stay at 0.

## Timing

- All state changes take effect after the rising edge. `full_o`, `empty_o` and `cnt_o` reflect an accepted operation or flush in the following cycle.
- With `FALL_THROUGH` = 0, data pushed into an empty FIFO appears on `data_o`, and `empty_o` falls, one cycle later.
- After a pop, `data_o` shows the next entry in the following cycle.
- There is no ready/valid handshake beyond the rules that a push is silently dropped when full and a pop is silently ignored when empty.

## Corner cases (graded configuration)

- **Full with push and pop:** the push is rejected (no memory write, even though a pop frees space) and the pop is performed. The count goes from 2 to 1.
- **Empty with push and pop:** the pop is ignored and the push is performed. The count goes from 0 to 1.
- **Count 1 with push and pop:** both are performed. The count stays 1 and both pointers toggle.
- **Flush with a push while not full:** the memory is written at the old write pointer. The pointers and counter follow the flush rule. The written value may therefore be visible on `data_o` afterwards, even while the FIFO is empty.
- **`flush_but_first_i` with count 2:** the count becomes 1 and the write pointer becomes the other slot. No memory write occurs, because the FIFO is full.
- **Count 3:** this is unreachable from reset. The formulas above still define it consistently: `full_o` = 0, `empty_o` = 0, a push alone wraps the count to 0, and `flush_but_first_i` sets it to 1. Implement the comparisons exactly as stated so that no extra behaviour is introduced.
- **Reset:** while reset is asserted, `cnt_o` = 0, `full_o` = 0, `empty_o` = 1 and `data_o` = 0 (with `FALL_THROUGH` = 0), regardless of the other inputs.
- Do not add assertions or any error behaviour for pushing when full or popping when empty. These inputs occur during grading.

## Submodules

None. The module is self-contained. No clock-gating cell is instantiated: the conditional memory update is a plain register enable equal to `do_push`.

## Where it is used

`design/cv32e40p_prefetch_buffer.v`, module `cv32e40p_prefetch_buffer`, instance `fifo_i`:

| Item | Connection |
|---|---|
| `FALL_THROUGH` | `1'b0` |
| `DATA_WIDTH` | 32 |
| `DEPTH` | the prefetch buffer's `FIFO_DEPTH` (`ADDR_DEPTH` is not overridden) |
| `clk_i`, `rst_ni` | `clk`, `rst_n` |
| `flush_i` | `fifo_flush` |
| `flush_but_first_i` | `fifo_flush_but_first` |
| `testmode_i` | tied to 0 |
| `full_o` | unconnected |
| `empty_o` | `fifo_empty` |
| `cnt_o` | `fifo_cnt` |
| `data_i` | `resp_rdata`, the response data from the instruction OBI interface |
| `push_i` | `fifo_push` |
| `data_o` | `fifo_rdata` |
| `pop_i` | `fifo_pop` |

The prefetch buffer outputs `fetch_rdata_o` as `resp_rdata` when `fifo_empty` is set and as `fifo_rdata` otherwise. The bypass is therefore done outside this FIFO, which is why `FALL_THROUGH` is 0.

---

## Files

Edit: `cv32e40p_fifo.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_fifo`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `flush_i` | in | 1 |  |
| `flush_but_first_i` | in | 1 |  |
| `testmode_i` | in | 1 |  |
| `data_i` | in | 32 |  |
| `push_i` | in | 1 |  |
| `pop_i` | in | 1 |  |
| `full_o` | out | 1 | |
| `empty_o` | out | 1 | |
| `cnt_o` | out | 2 | |
| `data_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_fifo.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
