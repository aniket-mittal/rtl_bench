# Implement `i2c_master_axil` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_master_axil`, removed. `i2c_master_axil.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_master_axil` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `DEFAULT_PRESCALE = 1`, `FIXED_PRESCALE = 0`, `CMD_FIFO = 1`, `CMD_FIFO_DEPTH = 32`, `WRITE_FIFO = 1`, `WRITE_FIFO_DEPTH = 32`, `READ_FIFO = 1`, `READ_FIFO_DEPTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_master_axil` is an AXI4-Lite slave that lets a host drive an I2C bus as a master. Through four 32-bit registers the host queues commands and write bytes, retrieves read bytes, reads status and sets the SCL prescale.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| `DEFAULT_PRESCALE` (1) | 16-bit prescale value at power-up and after reset |
| `FIXED_PRESCALE` (0) | If nonzero, host writes to the prescale register are ignored |
| `CMD_FIFO`, `CMD_FIFO_DEPTH` (1, 32) | Enable and depth of command queue |
| `WRITE_FIFO`, `WRITE_FIFO_DEPTH` (1, 32) | Enable and depth of write-data queue |
| `READ_FIFO`, `READ_FIFO_DEPTH` (1, 32) | Enable and depth of read-data queue |

## Ports

- `clk`, `rst`: clock and synchronous active-high reset.
- `s_axil_aw*`, `s_axil_w*`, `s_axil_b*`: AXI4-Lite write address, data and response.
- `s_axil_ar*`, `s_axil_r*`: AXI4-Lite read address and data.
- `i2c_scl_i`, `i2c_sda_i`: bus line inputs. `i2c_scl_o`/`i2c_scl_t` and `i2c_sda_o`/`i2c_sda_t`: open-drain line outputs and tristate controls.

## Behaviour and timing contract, at the ports

All `s_axil_*` outputs change only after a clock edge. `s_axil_bresp` and `s_axil_rresp` are always 0. `s_axil_awprot`, `s_axil_arprot` and address bits [1:0] are ignored.

### Write channel
A write is **accepted** at a rising edge where `s_axil_awvalid`, `s_axil_wvalid` are 1 and `s_axil_bvalid` is 0. Address, data and strobes are taken at that edge. In the following cycle `s_axil_awready`, `s_axil_wready` and `s_axil_bvalid` are 1. The two readys last exactly one cycle. `s_axil_bvalid` stays 1 until an edge with `s_axil_bready` = 1. No write is accepted at that edge, even though the response completes there.

### Read channel
A read is accepted at an edge where `s_axil_arvalid` = 1 and `s_axil_rvalid` = 0. In the next cycle `s_axil_arready` = 1 (one cycle only), `s_axil_rvalid` = 1 and `s_axil_rdata` holds the result. `s_axil_rvalid` holds until an edge with `s_axil_rready` = 1. `s_axil_rdata` changes only on accepted reads.

Reads and writes are independent and may be accepted on the same edge. Read results reflect values *before* that edge, so they do not include that write's effect.

### Reset
At an edge with `rst` = 1, `s_axil_awready`, `s_axil_wready`, `s_axil_bvalid`, `s_axil_arready` and `s_axil_rvalid` become 0. Reset also sets prescale to `DEFAULT_PRESCALE`, clears the three sticky flags, cancels outstanding queue submissions and read-data pops, and resets the queues and I2C engine.

Reset does **not** clear `s_axil_rdata`, the command readback fields, or the write byte/last value. These power up as 0. The acceptance conditions above (using the pre-edge `s_axil_bvalid`/`s_axil_rvalid`) still apply to them during reset. So a read accepted while `rst` = 1 still updates `s_axil_rdata`, using pre-edge values. A command or data write accepted during reset still updates those stored fields, but submits nothing.

### Queues and I2C engine (behaviour defined by reference)
Cycle-exact queue and bus behaviour is that of the design library's `axis_fifo` and `i2c_master`, available read-only:

- Command queue: depth `CMD_FIFO_DEPTH`, carrying 12 bits (7-bit address, start, read, write, write-multiple, stop). It feeds the I2C master's command stream.
- Write queue: depth `WRITE_FIFO_DEPTH`, 8-bit data plus last. It feeds the master's input data stream.
- Read queue: depth `READ_FIFO_DEPTH`, 8-bit data plus last. It is fed by the master's output data stream.
- Queues have last enabled only where listed (not on the command queue). Keep, ID, destination, user and frame mode are disabled, and other options are at library defaults.
- The I2C master uses the current prescale value, has stop-on-idle tied to 0, and directly determines the four `i2c_*` outputs.

## Port encodings

The register is selected by address bits [3:2]. `s_axil_wdata[31:16]` and `s_axil_wstrb[3:2]` have no effect.

### 0x0 Status
Read (all other bits 0):

| Bit | Meaning |
|---|---|
| 0, 1, 2 | I2C master busy, bus control, bus active |
| 3 | missed ACK (sticky) |
| 8 | command queue empty: its output is not valid |
| 9 | command queue full: its input is not ready |
| 10 | command overflow (sticky) |
| 11, 12 | write queue empty, full (same definitions) |
| 13 | write overflow (sticky) |
| 14 | read queue empty: output not valid |
| 15 | read queue full: input not ready |

Write: `wstrb[0]` with `wdata[3]` clears missed ACK. A missed-ACK pulse from the master on the same edge wins and leaves it set. `wstrb[1]` with `wdata[10]` clears command overflow, and with `wdata[13]` clears write overflow. Any master missed-ACK pulse sets bit 3.

### 0x4 Command
Fields: [6:0] address, 8 start, 9 read, 10 write, 11 write-multiple, 12 stop.

- `wstrb[0]` updates the address. `wstrb[1]` updates all five flags.
- Readback returns the most recently written address and flags (each per its strobe), with all other bits 0.
- A write with `wstrb[1]` and any of `wdata[12:8]` set creates an outstanding submission, presented to the queue from the next cycle. It uses the new flags and the address as updated.
- The submission remains outstanding until an edge where the queue input is ready.
- If the queue input is not ready at the accepting edge of such a write, command overflow is set.
- A write with `wstrb[1]` and all five flags 0 cancels any outstanding submission.
- A write with only `wstrb[0]` submits nothing, but changes the address of a still-outstanding submission.
- A new submission replaces an outstanding one.
- No flag combination is filtered here.

### 0x8 Data
Write: only if `wstrb[0]`. It submits byte `wdata[7:0]` to the write queue, with last = `wstrb[1]` AND `wdata[9]`. The submission stays outstanding until the queue input is ready, and a newer write replaces it. Write overflow is set if the queue input is not ready at the accepting edge. `wstrb[1]` alone does nothing.

Read: [7:0] read-queue output data, 8 output valid, 9 output last, others 0. Data and last are passed through even when valid is 0. If valid was 1 at the accepting edge (and `rst` = 0), the queue output is given ready for exactly the following cycle, popping one entry regardless of `s_axil_rready`. Otherwise nothing is popped.

### 0xC Prescale
Read: zero-extended 16-bit prescale. Write: `wstrb[0]` updates [7:0] and `wstrb[1]` updates [15:8], unless `FIXED_PRESCALE` is nonzero.

## Corner cases

- `awvalid` without `wvalid`, or the reverse, does nothing.
- Maximum acceptance rate per channel is one transfer every two cycles.
- A status read returns sticky flags as they were before the accepting edge.
- A new submission written on the same edge an older one is taken by the queue is not lost.

## Where it is used

It is the top module of this design configuration; its ports are the design's external interface.

---

## Files

Edit: `i2c_master_axil.v`. Only these files are graded.
Read-only (restored before grading): `design/axis_fifo.v`, `design/i2c_master.v`.

## Interface of `i2c_master_axil`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `s_axil_awaddr` | in | 4 |  |
| `s_axil_awprot` | in | 3 |  |
| `s_axil_awvalid` | in | 1 |  |
| `s_axil_wdata` | in | 32 |  |
| `s_axil_wstrb` | in | 4 |  |
| `s_axil_wvalid` | in | 1 |  |
| `s_axil_bready` | in | 1 |  |
| `s_axil_araddr` | in | 4 |  |
| `s_axil_arprot` | in | 3 |  |
| `s_axil_arvalid` | in | 1 |  |
| `s_axil_rready` | in | 1 |  |
| `i2c_scl_i` | in | 1 |  |
| `i2c_sda_i` | in | 1 |  |
| `s_axil_awready` | out | 1 | |
| `s_axil_wready` | out | 1 | |
| `s_axil_bresp` | out | 2 | |
| `s_axil_bvalid` | out | 1 | |
| `s_axil_arready` | out | 1 | |
| `s_axil_rdata` | out | 32 | |
| `s_axil_rresp` | out | 2 | |
| `s_axil_rvalid` | out | 1 | |
| `i2c_scl_o` | out | 1 | |
| `i2c_scl_t` | out | 1 | |
| `i2c_sda_o` | out | 1 | |
| `i2c_sda_t` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v i2c_master_axil.v design/axis_fifo.v design/i2c_master.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
