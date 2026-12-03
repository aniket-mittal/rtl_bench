# Implement `i2c_master_wbs_16` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_master_wbs_16`, removed. `i2c_master_wbs_16.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_master_wbs_16` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `DEFAULT_PRESCALE = 1`, `FIXED_PRESCALE = 0`, `CMD_FIFO = 1`, `CMD_FIFO_DEPTH = 32`, `WRITE_FIFO = 1`, `WRITE_FIFO_DEPTH = 32`, `READ_FIFO = 1`, `READ_FIFO_DEPTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_master_wbs_16` is an I2C bus master controlled through a 16-bit Wishbone slave port. The host queues commands and write bytes, reads received bytes, polls status and sets the bit-rate prescale.

## Parameters

| Name | Meaning (graded value) |
|---|---|
| DEFAULT_PRESCALE | Prescale value after reset (1) |
| FIXED_PRESCALE | If nonzero, host writes cannot change prescale (0) |
| CMD_FIFO, CMD_FIFO_DEPTH | Enable and depth of the command queue (1, 32) |
| WRITE_FIFO, WRITE_FIFO_DEPTH | Enable and depth of the transmit byte queue (1, 32) |
| READ_FIFO, READ_FIFO_DEPTH | Enable and depth of the receive byte queue (1, 32) |

## Ports

- **Clock and reset:** `clk` (rising edge); `rst` (synchronous, active high).
- **Wishbone:** `wbs_adr_i`, `wbs_dat_i`, `wbs_dat_o`, `wbs_we_i`, `wbs_sel_i` (bit 0 is the low byte, bit 1 the high byte), `wbs_stb_i`, `wbs_cyc_i`, `wbs_ack_o`.
- **I2C (open drain):** `i2c_scl_i` and `i2c_sda_i` are the sensed lines. `i2c_scl_o` and `i2c_sda_o` drive them (0 pulls low, 1 releases). `i2c_scl_t` and `i2c_sda_t` are the matching tristate controls.

## Behaviour and timing contract

### Normative library behaviour

Cycle-exact I2C behaviour (all four I2C outputs, command interpretation, byte handshakes, busy, bus-control, bus-active and missed-acknowledge indications) is that of the library's AXI-stream I2C master, with stop-on-idle disabled and its prescale equal to the current prescale register value. It takes commands from the command queue, transmit bytes (with last flag) from the write queue, and delivers received bytes (with last flag) to the read queue.

Each queue has the cycle-level latency, capacity, ready/valid, reset and idle-output behaviour of the library's AXI-stream FIFO at the given depth, with default output pipelining, no frame mode, and a last flag on the two byte queues. The command queue carries the 7-bit address and five command flags. All blocks share `clk` and `rst`.

### Wishbone handshake

An *access* is a cycle with `wbs_cyc_i` and `wbs_stb_i` both 1.

- `wbs_ack_o` is registered. After each edge it is 1 only if that cycle was an access, `wbs_ack_o` was 0 during it, and `rst` was 0. A held access therefore gives ack 0,1,0,1…
- A *first cycle* below means an access cycle with `wbs_ack_o` = 0. An *ack cycle* means an access cycle with `wbs_ack_o` = 1.
- `wbs_dat_o` is registered. After each edge it holds the read value (table below) if that cycle was a read access, using values present during that cycle. Otherwise it is 0. This applies in ack cycles too, and **`rst` does not clear it**.

### Command submission

A write access to address 2 updates the stored command fields in every such cycle, first or ack: the address if `wbs_sel_i[0]`, the five flags if `wbs_sel_i[1]`. The stored fields are **not reset**, and update even while `rst` = 1.

The block holds at most one pending command submission, offered to the command queue from the following cycle. Its content is always the current stored fields, so later writes alter a still-pending command.

- A command write with `wbs_sel_i[1]` in a first cycle makes a submission pending if any of the new flags `wbs_dat_i[12:8]` is 1. If all are 0, it cancels any pending one.
- The same write in an ack cycle cancels any pending submission, even an unaccepted one.
- Otherwise (including a write with only `wbs_sel_i[0]`), a pending submission persists until an edge where the queue is ready, which accepts it.
- Reset clears it.

### Transmit data submission

Only writes to address 4 with `wbs_sel_i[0]` act. They store byte = `wbs_dat_i[7:0]` and last = `wbs_sel_i[1]` AND `wbs_dat_i[9]`. There is likewise one pending submission toward the write queue. Such a write makes it pending in a first cycle and cancels it in an ack cycle. Otherwise it persists until accepted. Reset clears it. A write with only `wbs_sel_i[1]` does nothing except get acknowledged.

### Receive data

A read of address 4 with `wbs_sel_i[0]`, in a first cycle in which the read queue presents a valid byte, consumes that byte. The consume request is presented to the queue during exactly the following cycle (taking effect at its ending edge), regardless of the bus inputs then. The first `wbs_dat_o` sample, and the one taken at the consuming edge if the read is still held, both show the old head. Other reads consume nothing. Reset cancels a pending consume.

### Sticky flags

All reset to 0.

- **Missed acknowledge:** set by any cycle with the missed-ACK indication. Cleared by a write to address 0 with `wbs_sel_i[0]` and `wbs_dat_i[3]`. A simultaneous indication wins (stays 1).
- **Command overflow:** set at a first-cycle command write with `wbs_sel_i[1]` and a nonzero flag while the command queue is not ready. Cleared by a write to address 0 with `wbs_sel_i[1]` and `wbs_dat_i[10]`.
- **Write overflow:** set in **every** cycle (first or ack) of a write to address 4 with `wbs_sel_i[0]` while the write queue is not ready. Cleared by a write to address 0 with `wbs_sel_i[1]` and `wbs_dat_i[13]`.

Clears act in both first and ack cycles.

### Prescale

16 bits; reset to DEFAULT_PRESCALE (reset overrides writes). When FIXED_PRESCALE = 0, a write to address 6 with `wbs_sel_i[1]` loads all of `wbs_dat_i[15:0]`, whatever `wbs_sel_i[0]` is. With only `wbs_sel_i[0]`, it loads just bits [7:0]. This happens in every such cycle.

## Port encodings

| `wbs_adr_i` | Read value | Write |
|---|---|---|
| 0 | Status | Clear sticky flags |
| 2 | [6:0] address; [8] start, [9] read, [10] write, [11] write-multiple, [12] stop; others 0 | Same layout |
| 4 | [7:0] read-queue head byte; [8] head valid; [9] head last; others 0 | [7:0] byte; [9] last |
| 6 | prescale | prescale |
| 1, 3, 5, 7 | 0 | ignored (still acknowledged) |

| Status bit | Meaning |
|---|---|
| 0, 1, 2 | busy, bus control, bus active |
| 3 | missed-acknowledge sticky |
| 7:4 | 0 |
| 8 | command queue output not valid (empty) |
| 9 | command queue input not ready (full) |
| 10 | command overflow |
| 11 | write queue output not valid |
| 12 | write queue input not ready |
| 13 | write overflow |
| 14 | read queue output not valid |
| 15 | read queue input not ready |

## Corner cases

- Read data bits [7:0] and [9] are passed through from the queue output even when bit 8 is 0. They are not forced to zero.
- Reads never clear sticky flags. `wbs_sel_i` does not mask read data.
- Status reads show flag values from before the sampling edge.
- Conflicting command flags (such as read with write) are queued unchanged, and the I2C master's rules decide the effect.
- Dropping `wbs_cyc_i` or `wbs_stb_i` does not cancel pending submissions.

## Where it is used

It is the top module of this design configuration.

---

## Files

Edit: `i2c_master_wbs_16.v`. Only these files are graded.
Read-only (restored before grading): `design/axis_fifo.v`, `design/i2c_master.v`.

## Interface of `i2c_master_wbs_16`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `wbs_adr_i` | in | 3 |  |
| `wbs_dat_i` | in | 16 |  |
| `wbs_we_i` | in | 1 |  |
| `wbs_sel_i` | in | 2 |  |
| `wbs_stb_i` | in | 1 |  |
| `wbs_cyc_i` | in | 1 |  |
| `i2c_scl_i` | in | 1 |  |
| `i2c_sda_i` | in | 1 |  |
| `wbs_dat_o` | out | 16 | |
| `wbs_ack_o` | out | 1 | |
| `i2c_scl_o` | out | 1 | |
| `i2c_scl_t` | out | 1 | |
| `i2c_sda_o` | out | 1 | |
| `i2c_sda_t` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v i2c_master_wbs_16.v design/axis_fifo.v design/i2c_master.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
