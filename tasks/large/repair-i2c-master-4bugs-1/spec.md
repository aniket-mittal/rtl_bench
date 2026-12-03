# I2C Master with AXI4-Lite Register Interface and FIFOs (`i2c_master_axil`)

## 1. Purpose and architecture

The design is a single-master-oriented I2C controller programmed through four 32-bit AXI4-Lite registers. It consists of:

- **Register front end** (`i2c_master_axil`): decodes AXI4-Lite accesses, holds the prescale value and sticky flags, and pushes and pops the FIFOs.
- **Command FIFO** (`axis_fifo`): each entry holds a 7-bit address and the flags start, read, write, write_multiple and stop.
- **Write data FIFO**: 8-bit data plus a `last` flag, from host to I2C.
- **Read data FIFO**: 8-bit data plus a `last` flag, from I2C to host.
- **I2C engine** (`i2c_master`): a transaction FSM that consumes commands and data, driving a bit-level PHY FSM that generates start, repeated start, bit write, bit read and stop waveforms.

All logic is on the rising edge of `clk`. `rst` is synchronous and active high.

## 2. Parameters in effect

| Parameter | Default | Effect |
|---|---|---|
| DEFAULT_PRESCALE | 1 | Reset value of the prescale register |
| FIXED_PRESCALE | 0 | Prescale is writable |
| CMD_FIFO / CMD_FIFO_DEPTH | 1 / 32 | Command FIFO present |
| WRITE_FIFO / WRITE_FIFO_DEPTH | 1 / 32 | Write FIFO present |
| READ_FIFO / READ_FIFO_DEPTH | 1 / 32 | Read FIFO present |

The engine's `stop_on_idle` input is tied low, so a stop is never generated merely because no command is waiting.

## 3. Interface

### AXI4-Lite slave
- `awprot` and `arprot` are ignored. Only address bits [3:2] are decoded.
- `bresp` and `rresp` are always OKAY (00).
- **Write:** accepted when `awvalid` and `wvalid` are both high and `bvalid` is low. On the following cycle `awready` and `wready` pulse high for one cycle and `bvalid` rises. `bvalid` stays high until a cycle with `bready` high. The register effect is applied at the accepting clock edge.
- **Read:** accepted when `arvalid` is high and `rvalid` is low. On the following cycle `arready` pulses for one cycle and `rvalid` rises with `rdata`. `rvalid` and `rdata` hold until `rready`.
- Read and write channels operate independently and may be accepted in the same cycle.

### I2C pins
The bus is open drain. `scl_t` equals `scl_o`, and `sda_t` equals `sda_o`. A value of 1 releases the line and 0 drives it low. `scl_i` and `sda_i` are the resolved line levels, each registered once inside the engine before use.

## 4. Register map

### 0x0 Status

| Bit | Name | Meaning |
|---|---|---|
| 0 | busy | Engine is performing an operation |
| 1 | bus_control | This master currently owns the bus |
| 2 | bus_active | A start has been seen on the bus with no later stop (any master) |
| 3 | miss_ack | Sticky: a slave failed to ACK. Write 1 to clear |
| 7:4 | – | 0 |
| 8 | cmd_empty | Command FIFO output has no valid entry |
| 9 | cmd_full | Command FIFO cannot accept an entry |
| 10 | cmd_ovf | Sticky command overflow. Write 1 to clear |
| 11 | wr_empty | Write FIFO output has no valid entry |
| 12 | wr_full | Write FIFO cannot accept an entry |
| 13 | wr_ovf | Sticky write-data overflow. Write 1 to clear |
| 14 | rd_empty | Read FIFO output has no valid entry |
| 15 | rd_full | Read FIFO cannot accept an entry |
| 31:16 | – | 0 |

Clearing bit 3 requires `wstrb[0]`. Clearing bits 10 and 13 requires `wstrb[1]`. Writing 0 has no effect. If a new missed-ACK event coincides with its clear, the flag remains set.

### 0x4 Command

| Bit | Field |
|---|---|
| 6:0 | address |
| 8 | start |
| 9 | read |
| 10 | write |
| 11 | write_multiple |
| 12 | stop |

- `wstrb[0]` updates the address. It does not by itself push a command.
- `wstrb[1]` updates all five flags. If any flag is 1, a command (the address, including one written in the same access, plus the flags) is submitted to the command FIFO.
- If the FIFO is full at the time of the write, cmd_ovf is set. The command stays pending in the holding register until the FIFO accepts it, unless a later command write replaces it.
- Reads return the holding fields. All other bits read 0.

### 0x8 Data
- **Write** (requires `wstrb[0]`): pushes bits [7:0] into the write FIFO. The `last` flag is taken from bit 9 only if `wstrb[1]` is also set; otherwise it is 0. If the FIFO is full, wr_ovf is set and the byte stays pending until accepted or overwritten.
- **Read:** bits [7:0] are the head byte, bit 8 is data_valid (read FIFO not empty), bit 9 is its `last` flag, and all other bits are 0. If data_valid is 1, exactly one entry is popped per read transaction. Reading an empty FIFO pops nothing, and the data bits are then meaningless.

### 0xC Prescale
Bits [15:0] are read/write, with per-byte strobes for the low and high bytes. Upper bits read 0. Reset value is 1. The intended setting is Fclk / (4 × FSCL).

### Reset
Reset clears all AXI handshake outputs, pending command and data valid indications, miss_ack and both overflow flags, empties all FIFOs, and sets prescale to 1. The engine returns to idle with SCL and SDA released, and busy, bus_active and bus_control at 0. Command holding fields power up as 0.

## 5. FIFO behaviour
Each FIFO is first-in first-out with valid/ready on both sides. A transfer occurs when both are high. It has 32 words of storage followed by a two-stage output pipeline, so it can hold up to 34 entries in total. "Full" reflects the 32-word storage only. "Empty" reflects the absence of a valid word at the final output stage, so a newly written word takes a few cycles to appear. Bubbles in the pipeline fill even when the consumer is not ready. Entries are never lost or duplicated.

## 6. Transaction FSM

A command is consumed on a cycle where the engine's command ready and the FIFO's valid are both high. Commands are accepted only in the Idle, Active-Write and Active-Read states, and only while the PHY is idle or active. All state processing waits while the PHY is executing a waveform.

A **data command** is one where read XOR (write OR write_multiple) is true. For such a command, the address, direction, write_multiple and stop flags are latched.

| State | Command / condition | Action |
|---|---|---|
| Idle | data command, bus not active | Start, then send address |
| Idle | data command, bus active (another master) | Start-Wait: wait until bus_active clears, then start |
| Idle | anything else | Consumed and ignored |
| Active-Write | data command with start, a different address, or read | Repeated start, then address |
| Active-Write | write or write_multiple, same address, no start | Go directly to data write |
| Active-Write | stop only (no read/write/write_multiple) | Stop, then Idle |
| Active-Read | data command with start, a different address, or write/write_multiple | Send NACK (SDA 1) for the previous byte, repeated start, address |
| Active-Read | read, same address, no start | Send ACK (SDA 0) for the previous byte, read the next byte |
| Active-Read | stop only | Send NACK, stop, Idle |
| Either active state | anything else (including read together with write, or start alone) | Consumed and ignored; state unchanged |

In Active-Read, command ready is withheld while a received byte is still waiting to be accepted by the read FIFO.

### Address phase
Seven address bits are sent MSB first, then R/W (1 = read). Then one ACK bit is read. If SDA is sampled high, missed_ack pulses for one cycle, which sets the sticky flag. The transaction continues regardless. The engine then proceeds to read or write according to the latched direction.

### Write phase
The engine asserts write-data ready and waits, with SCL held low, until a byte is available. It captures the byte and its `last` flag, shifts out 8 bits MSB first, and reads the ACK bit (a NACK pulses missed_ack). Then:
1. If write_multiple and the byte was not marked last, fetch the next byte.
2. Otherwise, if stop was requested, generate a stop and go to Idle.
3. Otherwise, go to Active-Write.

A plain write consumes exactly one byte. If both write and write_multiple are set, write_multiple behaviour applies.

### Read phase
Eight bits are sampled, MSB first, and the byte is presented to the read FIFO, with valid held until accepted.
- If stop was requested, the byte is marked `last`, a NACK is sent, a stop follows, and the engine goes to Idle.
- Otherwise `last` is 0 and the engine goes to Active-Read with SCL low. The ACK or NACK for this byte is deferred until the next command.

## 7. PHY waveforms and timing

Let P be the prescale value. Each timed phase loads a delay of P (or 2P); the PHY counts it down to zero and performs the next step on the following cycle. Whenever the PHY releases SCL, it first waits until the registered `scl_i` reads high (clock stretching), and only then counts the delay.

| Operation | Sequence |
|---|---|
| Start (from idle) | SDA low; wait P; SCL low; wait P; set bus_control |
| Repeated start | release SDA; wait P; release SCL (stretch), wait P; SDA low; wait P; SCL low; wait P |
| Write bit | set SDA; wait P; release SCL (stretch), wait 2P; SCL low; wait P |
| Read bit | release SDA; wait P; release SCL (stretch), wait P; sample SDA; wait P; SCL low; wait P |
| Stop | SDA low; wait P; release SCL (stretch), wait P; release SDA; wait P; clear bus_control |

SDA changes only while SCL is low, except in start and stop conditions. The nominal SCL period is about 4P clock cycles plus a few cycles of FSM and synchronization overhead. Between operations the owned bus rests with SCL low.

## 8. Status generation
- **bus_active** is set on a falling SDA edge while SCL is high and cleared on a rising SDA edge while SCL is high, using the registered inputs.
- **busy** is a registered (one-cycle delayed) indication that either the transaction FSM is outside Idle, Active-Write and Active-Read, or the PHY is outside its idle and active states. It therefore stays high while a write waits for data or a start waits for a free bus. It is low while the engine holds the bus awaiting a command.

## Bugs

This copy of the design has **4 independent bugs**, in different places. Each one on its own makes `i2c_master_axil` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `s_axil_awready`, `s_axil_wready`, `s_axil_bvalid`, `s_axil_rdata`, `i2c_scl_o`, `i2c_scl_t`, `i2c_sda_o`, `i2c_sda_t`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `axis_fifo.v`, `i2c_master.v`, `i2c_master_axil.v`. Only these files are graded.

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

    iverilog -g2012 -s tb -o sim public_tb.v axis_fifo.v i2c_master.v i2c_master_axil.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
