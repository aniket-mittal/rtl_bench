# Implement `cv32e40p_fifo` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_fifo`, removed. `cv32e40p_fifo.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_fifo` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

Graded at parameter values: `FALL_THROUGH = 1'b0`, `DATA_WIDTH = 32`, `DEPTH = 2`, `ADDR_DEPTH = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_fifo` is a small synchronous first-in, first-out queue of data words, used to buffer instruction fetch responses. It supports a full flush and a "flush all but the oldest word" operation.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `FALL_THROUGH` | 0 | When 0, a pushed word is never visible on the outputs in the cycle it is pushed. Only 0 is graded. |
| `DATA_WIDTH` | 32 | Width of a data word. |
| `DEPTH` | 2 | Maximum number of queued words. |
| `ADDR_DEPTH` | 1 | Index width associated with `DEPTH`; `cnt_o` is `ADDR_DEPTH+1` bits wide. |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous, active-low reset. |
| Flush | `flush_i`, `flush_but_first_i` | Discard all words, or all but the oldest. |
| Test | `testmode_i` | Has no effect on any output. |
| Write side | `push_i`, `data_i`, `full_o` | Request to append `data_i`; queue-full flag. |
| Read side | `pop_i`, `data_o`, `empty_o` | Request to remove the oldest word; oldest word; queue-empty flag. |
| Occupancy | `cnt_o` | Number of queued words (0, 1 or 2). |

## Behaviour and timing contract

All outputs depend only on history up to the last rising edge (and on asynchronous reset). No output has a combinational path from any current input, including `push_i`, `pop_i`, `data_i` and the flushes. Effects of inputs appear after the next rising edge.

- `empty_o` is 1 exactly when `cnt_o` is 0.
- `full_o` is 1 exactly when `cnt_o` is 2.

### Occupancy update at a rising edge

A push is eligible if `push_i`=1 and `full_o`=0. A pop is eligible if `pop_i`=1 and `empty_o`=0. Both use the flag values before the edge. The first matching row applies.

| Condition | New `cnt_o` and contents |
|---|---|
| `flush_i`=1 | 0; all words discarded. Overrides everything else. |
| `flush_but_first_i`=1, `cnt_o`>0 | 1; only the current oldest word remains and stays on `data_o`. A simultaneous push is not queued, and a simultaneous pop is ignored. |
| `flush_but_first_i`=1, `cnt_o`=0 | 0; a simultaneous push is not queued. |
| Eligible push and pop | Count unchanged; oldest word removed, `data_i` appended. |
| Eligible push only | Count +1; `data_i` appended. |
| Eligible pop only | Count −1; oldest word removed. |
| Otherwise | Unchanged. |

There is no bypass in either direction. When full, a simultaneous push and pop only pops, so `data_i` is dropped. When empty, a simultaneous push and pop only pushes.

### `data_o`

When `cnt_o`>0, `data_o` is the oldest queued word, in push order.

`data_o` is not forced to zero when empty, and the equivalence requirement covers its value then. The following rule defines `data_o` in **every** cycle, empty or not. All conditions are evaluated with port values just before a rising edge with `rst_ni`=1.

- **Capture:** any edge with an eligible push, **even if `flush_i` or `flush_but_first_i` is 1**.
- **Removal:** an edge with an eligible pop and both flush inputs 0.
- **Restart:** reset, or an edge with `flush_i`=1, or an edge with `flush_i`=0, `flush_but_first_i`=1 and `cnt_o`=0.
- **Current parity:** the number of removals since the latest restart, modulo 2. It is 0 immediately after a restart.
- **Capture tag:** each capture is tagged, permanently, with (current parity + `cnt_o`) modulo 2, both taken just before that edge.

`data_o` equals the `data_i` value of the most recent capture since reset whose tag equals the current parity. If there is no such capture, `data_o` is 0.

Flushes do not erase captured values or their tags. Only reset does.

## Reset

While `rst_ni`=0, taking effect immediately without a clock edge: `cnt_o`=0, `empty_o`=1, `full_o`=0, `data_o`=0. All earlier captures are forgotten, and pushes during reset have no effect.

## Port encodings

All controls are single-bit and active high, except `rst_ni`. `cnt_o` is an unsigned count; the value 3 never occurs. Data is passed through unmodified. Priority is: reset, then `flush_i`, then `flush_but_first_i`, then push and pop. Captures for `data_o` happen regardless of the two flushes.

## Corner cases

- Popping when empty changes nothing, apart from any effect of a simultaneous push or flush.
- Pushing when full changes nothing and captures nothing, even if popping or flushing in the same cycle.
- After the last word is popped, `data_o` generally shows an older captured value (or 0), as given by the rule above.
- After `flush_i`, `data_o` shows the latest capture tagged 0. This may be a word captured on the flush edge itself.
- With `flush_but_first_i` and `cnt_o`=1, a simultaneous push is captured but not queued, so `data_o` still shows the retained word. With `cnt_o`=0, such a capture may or may not appear on `data_o`, according to its tag.
- Back-to-back pushes, pops and flushes are accepted every cycle, with no recovery time.

## Where it is used

`design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`) instantiates it as `fifo_i`, with `FALL_THROUGH`=0, `DATA_WIDTH`=32 and `DEPTH` set by the parent.

- `clk_i` and `rst_ni` come from `clk` and `rst_n`.
- `flush_i`, `flush_but_first_i`, `push_i` and `pop_i` come from the parent's `fifo_flush`, `fifo_flush_but_first`, `fifo_push` and `fifo_pop`.
- `data_i` is `resp_rdata`, the read data from the instruction OBI interface.
- `testmode_i` is tied to 0.
- `empty_o`, `cnt_o` and `data_o` feed `fifo_empty`, `fifo_cnt` and `fifo_rdata`; `full_o` is unconnected.
- The parent forwards `resp_rdata` instead of `data_o` to `fetch_rdata_o` when `empty_o` is 1.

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
