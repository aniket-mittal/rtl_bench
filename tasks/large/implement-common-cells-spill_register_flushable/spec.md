# Implement `cc_spill_register_flushable_2BB01_DDEE2` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_spill_register_flushable_2BB01_DDEE2`, removed. `cc_spill_register_flushable_2BB01_DDEE2.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_spill_register_flushable_2BB01_DDEE2` is used.

It is instantiated in `design/cc_spill_register_08AA0_8E89D.v` (module `cc_spill_register_08AA0_8E89D`).

Graded at parameter values: `data_t_data_t_DataWidth = 1`, `data_t_data_t_IdxWidth = 1`, `Bypass = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cc_spill_register_flushable_2BB01_DDEE2` is a valid/ready stream register stage (a "spill register") with a flush input and a synchronous clear. When `Bypass` is 0, it is a two-entry buffer that cuts the combinational paths between the upstream and downstream sides. When `Bypass` is 1, it is fully transparent. **The graded configuration is `Bypass = 1'b1`.**

## Parameters

| Name | Meaning | Default in header | Graded value |
|---|---|---|---|
| `data_t_data_t_DataWidth` | Width of the data field of the payload | 1 | 1 |
| `data_t_data_t_IdxWidth` | Width of the index field of the payload | 1 | 1 |
| `Bypass` | 1 selects the transparent version; 0 selects the registered version | `1'b1` | `1'b1` |

The payload is treated as one opaque vector whose width is the sum of the two width parameters (2 bits when graded). The module never interprets or splits its fields.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk_i` | Clock, rising edge |
| | `rst_ni` | Asynchronous reset, active low |
| Control | `clr_i` | Synchronous clear, active high; ignores handshakes |
| | `flush_i` | Flush request: drains the buffered contents. Intended to be mutually exclusive with `valid_i`, but this is not enforced |
| Upstream | `valid_i` | Input payload valid |
| | `ready_o` | Module can accept input |
| | `data_i` | Input payload |
| Downstream | `valid_o` | Output payload valid |
| | `ready_i` | Consumer accepts output |
| | `data_o` | Output payload |

## Behaviour

### Bypass mode (`Bypass = 1`, the graded case)

The module is purely combinational wiring with no state.

| Output | Value |
|---|---|
| `valid_o` | equals `valid_i` |
| `ready_o` | equals `ready_i` |
| `data_o` | equals `data_i`, all bits, unmodified |

`clk_i`, `rst_ni`, `clr_i` and `flush_i` have **no effect** on any output. In particular:
- During reset or clear, the outputs still follow the inputs. Nothing is forced to 0.
- `flush_i` does not suppress `valid_o` or `ready_o`.
- `data_o` follows `data_i` even when `valid_i` is 0.

### Registered mode (`Bypass = 0`, not graded; implement as a separate generate branch)

**State.** There are two entries, A (the input side) and B (the spill, holding the older item). Each has a payload register and a "full" flag. All four registers:
- reset asynchronously to 0 when `rst_ni` is low;
- otherwise are synchronously set to 0 when `clr_i` is high at a rising edge, which has priority over any load;
- otherwise update as described below, and hold when no update condition applies.

**Internal events** (combinational):

| Event | Condition |
|---|---|
| A fill | `valid_i` and `ready_o` are high and `flush_i` is low |
| A drain | (A full and B not full), or `flush_i` |
| B fill | A drain is true, `ready_i` is low and `flush_i` is low |
| B drain | (B full and `ready_i`), or `flush_i` |

Note that B fill uses the A drain event. It is therefore only possible when A is full and B is empty, given that `flush_i` is low.

**Register updates:**

| Register | Updates when | New value |
|---|---|---|
| A payload | A fill | `data_i` |
| A full | A fill or A drain | 1 if A fill, else 0 (fill wins over drain) |
| B payload | B fill | previous A payload |
| B full | B fill or B drain | 1 if B fill, else 0 |

**Outputs** (combinational functions of state only):

| Output | Value |
|---|---|
| `ready_o` | high unless both A and B are full |
| `valid_o` | high if A or B is full |
| `data_o` | B payload if B is full, else A payload (including when both are empty) |

## Timing

- **Bypass mode:** zero latency. Handshakes pass straight through in the same cycle.
- **Registered mode:**
  - An accepted input appears at the output in the next cycle.
  - If A holds an item, B is empty and `ready_i` is low, the item moves to B at the next edge. A can accept a new item at that same edge.
  - Items leave in order, B before A.
  - Sustained throughput is one item per cycle.

## Corner cases

- **Bypass mode:** every input combination, including `flush_i` together with `valid_i`, or `clr_i`/reset activity during a handshake, gives the same direct pass-through.
- **Registered mode, flush:** `ready_o` and `valid_o` are not gated by `flush_i` in the flush cycle. Both full flags are 0 after the edge. An input offered during the flush is not stored, even if `ready_o` is high. Payload registers are not zeroed by flush.
- **Registered mode, both entries full:** `ready_o` is low. If `ready_i` is high, B drains, and A becomes the output from the next cycle. A is not moved into B.

## Submodules

None are required. The module is self-contained. The original SystemVerilog describes its flip-flops with register macros, but the converted design needs no module instances.

## Where it is used

It is instantiated once, as `spill_register_flushable_i`, in `design/cc_spill_register_08AA0_8E89D.v` (module `cc_spill_register_08AA0_8E89D`), which is a non-flushable wrapper:
- The wrapper's `data_t_DataWidth`, `data_t_IdxWidth` and `Bypass` parameters map to `data_t_data_t_DataWidth`, `data_t_data_t_IdxWidth` and `Bypass`.
- `flush_i` is tied to constant 0.
- `clk_i`, `rst_ni`, `clr_i`, `valid_i`, `ready_o`, `data_i`, `valid_o`, `ready_i` and `data_o` connect directly to the wrapper's signals of the same names.

The grading applies to this module on its own, with `flush_i` randomized like every other input.

---

## Files

Edit: `cc_spill_register_flushable_2BB01_DDEE2.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_lzc.v`, `design/cc_rr_arb_tree_7180A_13301.v`, `design/cc_spill_register_08AA0_8E89D.v`, `design/cc_stream_demux.v`, `design/cc_stream_xbar.v`.

## Interface of `cc_spill_register_flushable_2BB01_DDEE2`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `valid_i` | in | 1 |  |
| `flush_i` | in | 1 |  |
| `data_i` | in | 2 |  |
| `ready_i` | in | 1 |  |
| `ready_o` | out | 1 | |
| `valid_o` | out | 1 | |
| `data_o` | out | 2 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_spill_register_flushable_2BB01_DDEE2.v design/cc_lzc.v design/cc_rr_arb_tree_7180A_13301.v design/cc_spill_register_08AA0_8E89D.v design/cc_stream_demux.v design/cc_stream_xbar.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
