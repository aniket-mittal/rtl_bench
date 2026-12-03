# Implement `axis_fifo` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `axis_fifo`, removed. `axis_fifo.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `axis_fifo` is used. You may instantiate modules from `design/`.

It is instantiated in `design/i2c_master_axil.v` (module `i2c_master_axil`).

Graded at parameter values: `DEPTH = 32`, `DATA_WIDTH = 12`, `KEEP_ENABLE = 0`, `KEEP_WIDTH = 1`, `LAST_ENABLE = 0`, `ID_ENABLE = 0`, `ID_WIDTH = 8`, `DEST_ENABLE = 0`, `DEST_WIDTH = 8`, `USER_ENABLE = 0`, `USER_WIDTH = 1`, `PIPELINE_OUTPUT = 2`, `FRAME_FIFO = 0`, `USER_BAD_FRAME_VALUE = 1'b1`, `USER_BAD_FRAME_MASK = 1'b1`, `DROP_BAD_FRAME = 0`, `DROP_WHEN_FULL = 0`, `ADDR_WIDTH = 5` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`axis_fifo` is a synchronous, single-clock AXI4-Stream FIFO. It delivers accepted words in order through a registered output with ready/valid handshaking. In the graded configuration it is a plain word FIFO with no frame handling. It queues 32 words and can additionally hold up to 2 words on the output side.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| DEPTH (32), ADDR_WIDTH (5) | Queue capacity is 2^ADDR_WIDTH = 32 words |
| DATA_WIDTH (12) | Data width |
| KEEP/LAST/ID/DEST/USER_ENABLE (0) | When 1, the matching sideband travels with its data word. All are disabled here |
| KEEP_WIDTH (1), ID_WIDTH (8), DEST_WIDTH (8), USER_WIDTH (1) | Sideband widths |
| PIPELINE_OUTPUT (2) | Output buffering depth; sets the latency and extra capacity below |
| FRAME_FIFO (0) | Frame mode, off |
| USER_BAD_FRAME_VALUE, USER_BAD_FRAME_MASK, DROP_BAD_FRAME (0), DROP_WHEN_FULL (0) | Frame-mode options, with no effect here |

## Ports

- `clk`: all state changes on the rising edge.
- `rst`: synchronous, active-high reset.
- `s_axis_*`: input stream. A **write handshake** is an edge with `s_axis_tvalid` and `s_axis_tready` both 1. Only `s_axis_tdata` matters here; the other sidebands are ignored.
- `m_axis_*`: output stream.
- `status_full`, `status_empty`: queue status.
- `status_overflow`, `status_bad_frame`, `status_good_frame`: frame-mode event flags.

## Behaviour and timing contract

### Constant outputs

At all times: `m_axis_tkeep` is all ones, `m_axis_tlast` = 1, `m_axis_tid` = 0, `m_axis_tdest` = 0, `m_axis_tuser` = 0, and `status_overflow` = `status_bad_frame` = `status_good_frame` = 0.

### Queue occupancy

Let N be the number of words written (by write handshakes) since the last reset and not yet fetched (defined below).

- `s_axis_tready` = 1 exactly when N < 32.
- `status_full` = 1 exactly when N = 32.
- `status_empty` = 1 exactly when N = 0.

These depend only on past edges. There is no combinational path from any input, including `rst` and `m_axis_tready`. `status_empty` can be 1 while `m_axis_tvalid` is 1, because words on the output side are not counted in N.

### Fetching

Every rising edge is a **fetch edge** except when, just before it, all three hold:

1. `m_axis_tready` = 0.
2. `m_axis_tvalid` = 1.
3. The most recent earlier fetch edge obtained a valid word, and no reset has occurred at or after that edge.

A fetch edge with N > 0 (value before the edge) obtains the oldest queued word as a valid result and removes it from the queue. With N = 0 it obtains an invalid result, which still carries a data value (see below).

### Output update

An **output update edge** is any edge where, just before it, `m_axis_tready` = 1 or `m_axis_tvalid` = 0. Every such edge is also a fetch edge.

At an output update edge, `m_axis_tvalid` and `m_axis_tdata` take the validity and data obtained at the most recent **earlier** fetch edge (not the current one). At all other edges both hold.

Consequences:

- A word written into an idle, empty FIFO at edge E is fetched at E+1 and appears with `m_axis_tvalid` = 1 after edge E+2.
- With continuous input and `m_axis_tready` = 1, throughput is one word per cycle.
- While `m_axis_tvalid` = 1 and `m_axis_tready` = 0, the output is stable.
- Bubbles collapse: with `m_axis_tready` = 0, the output side still fills to 2 words, so total capacity is 34.
- `m_axis_tvalid` and `m_axis_tdata` are registered.

### Data carried by invalid results

`m_axis_tdata` is compared even when `m_axis_tvalid` = 0, so this must match.

Number write handshakes 0, 1, 2, … in order, restarting at 0 after each reset. A fetch edge with N = 0 obtains the data of the latest write handshake, **strictly before** that edge, whose number is congruent modulo 32 to the number the next write will receive. This write may predate one or more resets. In steady operation, it is the word written 32 writes earlier.

A write on the same edge is not seen by that fetch. If no such write has ever occurred, the value is unspecified.

### Reset

At an edge with `rst` = 1:

- N becomes 0, and write numbering restarts at 0.
- `m_axis_tvalid` becomes 0.
- Any word held on the output side, including one obtained at this edge, becomes invalid.

Data is **not** cleared. The fetch-edge and output-update rules still move data values on reset edges, using pre-edge conditions. A fetch on a reset edge obtains the same data it would without reset.

`s_axis_tready` is not forced by `rst`. A write handshake on a reset edge is not queued. However, its data counts, under its pre-reset number, as a past write for the invalid-data rule above, until a later write with a congruent number replaces it.

At power-up the FIFO is empty and `m_axis_tvalid` = 0.

## Port encodings

There are no opcodes or reserved encodings. `s_axis_tdata` is opaque and passed through unmodified.

## Corner cases

- When N = 32, `s_axis_tvalid` is ignored, even if a fetch frees space on that same edge. `s_axis_tready` rises the following cycle.
- When N = 0, a simultaneous write and fetch edge does not bypass: the fetch result is invalid and N becomes 1.
- A simultaneous write and valid fetch leaves N unchanged.
- `m_axis_tready` = 1 while `m_axis_tvalid` = 0 transfers nothing, but still counts for the update rules.
- Order is preserved across any number of wraps past 32.

## Where it is used

`design/i2c_master_axil.v` (module `i2c_master_axil`) instantiates it as `cmd_fifo_inst` with a 12-bit word: {address[6:0], start, read, write, write_multiple, stop}. The inputs come from the AXI-Lite command registers, with `cmd_valid_reg` as `s_axis_tvalid`. The output feeds the I2C master command interface, which drives `m_axis_tready`.

The same file also instantiates it for data buffering, for example `write_fifo_inst` with DATA_WIDTH 8 and LAST_ENABLE 1.

---

## Files

Edit: `axis_fifo.v`. Only these files are graded.
Read-only (restored before grading): `design/i2c_master.v`, `design/i2c_master_axil.v`.

## Interface of `axis_fifo`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `s_axis_tdata` | in | 12 |  |
| `s_axis_tkeep` | in | 1 |  |
| `s_axis_tvalid` | in | 1 |  |
| `s_axis_tlast` | in | 1 |  |
| `s_axis_tid` | in | 8 |  |
| `s_axis_tdest` | in | 8 |  |
| `s_axis_tuser` | in | 1 |  |
| `m_axis_tready` | in | 1 |  |
| `s_axis_tready` | out | 1 | |
| `m_axis_tdata` | out | 12 | |
| `m_axis_tkeep` | out | 1 | |
| `m_axis_tvalid` | out | 1 | |
| `m_axis_tlast` | out | 1 | |
| `m_axis_tid` | out | 8 | |
| `m_axis_tdest` | out | 8 | |
| `m_axis_tuser` | out | 1 | |
| `status_overflow` | out | 1 | |
| `status_bad_frame` | out | 1 | |
| `status_good_frame` | out | 1 | |
| `status_full` | out | 1 | |
| `status_empty` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v axis_fifo.v design/i2c_master.v design/i2c_master_axil.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
