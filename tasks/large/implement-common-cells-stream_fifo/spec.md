# Implement `cc_stream_fifo` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_stream_fifo`, removed. `cc_stream_fifo.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_stream_fifo` is used and which submodules you can instantiate (`cc_fifo_599A2_361B4`).

It is instantiated in `design/cc_mem_to_banks_detailed.v` (module `cc_mem_to_banks_detailed`).

Graded at parameter values: `FallThrough = 1'b1`, `DataWidth = 9`, `Depth = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cc_stream_fifo` specification

### Purpose

`cc_stream_fifo` is a FIFO with valid/ready handshakes on both sides. It is a thin wrapper around the design's generic FIFO (`cc_fifo`). The wrapper turns `valid_i`/`ready_i` into qualified push and pop strobes, and turns the FIFO's full and empty flags into `ready_o` and `valid_o`. All storage and state live in the submodule.

**Basis of this spec:** the wrapper logic and connections below come from the original module. The `cc_fifo` source was not available to the spec author. Statements about its internal behaviour (state, usage, fall-through, clear and flush) are the expected behaviour, and you should confirm them against its source in the read-only files. Instantiating that submodule gives you the exact behaviour.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `FallThrough` | When 1, data offered to an empty FIFO appears at the output in the same cycle | `1'b1` |
| `DataWidth` | Width of the data word | 9 |
| `Depth` | Number of storage entries | 1 |

`UsageWidth` is a derived localparam, already in the header. It is the number of bits needed to count from 0 to `Depth`, and equals 1 for `Depth = 1`.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk_i` | Clock, rising edge |
| | `rst_ni` | Asynchronous reset, active low |
| Control | `clr_i` | Synchronous clear, active high. Clears FIFO control state and stored data |
| | `flush_i` | Synchronous flush, active high. Empties the FIFO (control state only) |
| Status | `usage_o` | Fill level reported by the FIFO |
| Input stream | `data_i` | Input data |
| | `valid_i` | Input data is valid |
| | `ready_o` | FIFO can accept data (it is not full) |
| Output stream | `data_o` | Output data |
| | `valid_o` | Output data is valid (FIFO is not empty) |
| | `ready_i` | Consumer accepts the output |

### Submodule

The original instantiates exactly one module, the sv2v specialisation of `cc_fifo` named `cc_fifo_599A2_361B4`, as instance `fifo_i`.

Parameter connections:

| Submodule parameter | Value |
|---|---|
| `data_t_DataWidth` | `DataWidth` |
| `FallThrough` | `FallThrough` |
| `DataWidth` | `DataWidth` |
| `Depth` | `Depth` |

Port connections:

| Submodule port | Connected to |
|---|---|
| `clk_i`, `rst_ni`, `clr_i`, `flush_i` | The same-named wrapper ports, unmodified |
| `data_i`, `data_o`, `usage_o` | The same-named wrapper ports, directly |
| `full_o` | Internal net `full` |
| `empty_o` | Internal net `empty` |
| `push_i` | Internal net `push` |
| `pop_i` | Internal net `pop` |

### Wrapper logic (all combinational)

| Signal | Function |
|---|---|
| `push` | `valid_i` AND NOT `full` |
| `pop` | `ready_i` AND NOT `empty` |
| `ready_o` | NOT `full` |
| `valid_o` | NOT `empty` |

The wrapper adds no registers. It does not gate `push`, `pop`, `ready_o` or `valid_o` with `clr_i`, `flush_i` or `rst_ni`.

In fall-through mode `empty` depends combinationally on `push`, and `pop` depends on `empty`. `full` does not depend on `push` or `pop`, so there is no combinational loop.

### Expected behaviour at the graded configuration (`FallThrough = 1`, `Depth = 1`)

#### State

- An occupancy count, 0 or 1. Reset value 0.
- One 9-bit storage word. Reset value 0.
- Any read and write pointers in the submodule have only one legal position at this depth.

#### Outputs

| Output | Occupancy 0 | Occupancy 1 |
|---|---|---|
| `ready_o` | 1 | 0 |
| `valid_o` | `valid_i` | 1 |
| `data_o` | `data_i` if `valid_i` is 1, otherwise the storage word | storage word |
| `usage_o` | 0 | 1 |

`ready_o` and `usage_o` depend only on state. `valid_o` and `data_o` have a combinational path from the inputs when the FIFO is empty. `ready_o` has no combinational path from `ready_i`.

#### Next state at each rising clock edge

Control priority, highest first: asynchronous reset, then `clr_i`, then `flush_i`, then normal operation.

| Condition | Occupancy | Storage word |
|---|---|---|
| `rst_ni` = 0 (asynchronous) | 0 | 0 |
| `clr_i` = 1 | 0 | 0 |
| `flush_i` = 1 | 0 | not cleared |
| Occupancy 0, `valid_i` = 1, `ready_i` = 0 | 1 | `data_i` |
| Occupancy 0, `valid_i` = 1, `ready_i` = 1 | stays 0 (word passes through) | expected to capture `data_i` |
| Occupancy 0, `valid_i` = 0 | stays 0 | holds |
| Occupancy 1, `ready_i` = 1 | 0 | holds |
| Occupancy 1, `ready_i` = 0 | stays 1 | holds |

Check in the submodule source whether a push that coincides with `flush_i` still writes the storage word. This is observable later on `data_o` while the FIFO is empty and `valid_i` is 0.

### Timing

- **Latency:** zero cycles from input to output when the FIFO is empty. Otherwise the word is held until it is accepted.
- **Stalled word:** if a word is offered while the FIFO is empty and `ready_i` = 0, then from the next cycle `valid_o` = 1, `ready_o` = 0, `usage_o` = 1 and `data_o` shows that word.
- **Draining:** when the FIFO is full and `ready_i` = 1, the stored word is consumed in that cycle. `ready_o` returns to 1 only in the next cycle. A new word cannot be pushed in the same cycle as the pop.
- **Pass-through:** with the FIFO empty and `valid_i` = `ready_i` = 1, one word transfers per cycle and occupancy stays 0.

### Corner cases

- While full, `valid_i` and `data_i` are ignored.
- While empty with `valid_i` = 0, `ready_i` has no effect. `data_o` still drives the storage word, which is compared every cycle even though `valid_o` = 0.
- `clr_i` and `flush_i` take effect only at the clock edge. In the cycle they are asserted, the outputs still reflect the current state and inputs, including fall-through.
- During reset, state is held at its reset values, so `ready_o` = 1, `usage_o` = 0 and `valid_o` = `valid_i`. `data_o` is `data_i` if `valid_i` = 1, otherwise 0.
- The input stream is not required to follow handshake rules. `valid_i` may drop, or `data_i` may change, at any time.

### Where it is used

`design/cc_mem_to_banks_detailed.v` (module `cc_mem_to_banks_detailed`) instantiates it as `i_ft_reg` inside a generate loop indexed by bank `i`, as a fall-through response register for each bank.

| Item | Connection |
|---|---|
| `FallThrough` | `1'b1` |
| `DataWidth` | (parent `DataWidth` / `NumBanks`) + `RUserWidth` |
| `Depth` | parent `FifoDepth` |
| `clk_i`, `rst_ni`, `clr_i` | Parent signals of the same names |
| `flush_i` | Tied to 0 |
| `usage_o` | Unconnected |
| `data_i` | Concatenation of bank `i`'s slice of `bank_rdata_i` (upper bits) and its slice of `bank_ruser_i` (lower `RUserWidth` bits) |
| `valid_i` | `bank_rvalid_i[i]` |
| `ready_o` | `resp_ready[i]` |
| `data_o` | Split in the same order into bank `i`'s slices of `rdata_o` and `ruser_o` |
| `valid_o` | `resp_valid[i]` |
| `ready_i` | `rvalid_o` AND NOT `dead_response[i]` |

In the parent, `rvalid_o` is the AND-reduction of (`resp_valid` OR `dead_response`).

---

## Files

Edit: `cc_stream_fifo.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_fifo.v`, `design/cc_fifo_599A2_361B4.v`, `design/cc_fifo_88853_0873C.v`, `design/cc_mem_to_banks_detailed.v`, `design/cc_stream_fifo_2084E_2BA2C.v`.

## Interface of `cc_stream_fifo`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `flush_i` | in | 1 |  |
| `data_i` | in | 9 |  |
| `valid_i` | in | 1 |  |
| `ready_i` | in | 1 |  |
| `usage_o` | out | 1 | |
| `ready_o` | out | 1 | |
| `data_o` | out | 9 | |
| `valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_stream_fifo.v design/cc_fifo.v design/cc_fifo_599A2_361B4.v design/cc_fifo_88853_0873C.v design/cc_mem_to_banks_detailed.v design/cc_stream_fifo_2084E_2BA2C.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
