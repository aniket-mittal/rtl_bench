# I2C Slave to AXI4-Lite Master Bridge (`i2c_slave_axil_master`)

## 1. Purpose and architecture

The design lets an external I2C controller read and write a 32-bit AXI4-Lite address space. It is an I2C target (slave) on one side and an AXI4-Lite master on the other. It has two layers:

| Block | Role |
|---|---|
| `i2c_slave` (instance inside the top) | Filters SCL and SDA, detects START and STOP, matches the device address, serialises and deserialises bytes, drives ACK, and stretches SCL. It exchanges bytes with the bridge over two 8-bit stream interfaces. |
| Bridge logic (in `i2c_slave_axil_master`) | Collects the address pointer, packs written bytes into AXI words with strobes, fetches AXI words and unpacks them into read bytes, and advances the pointer. |

Internal byte streams use valid/ready handshakes; a transfer occurs on a clock edge where both are high.

- **Received stream** (I2C to bridge): data, valid, ready, and a `last` flag marking the final byte of an I2C write.
- **Transmit stream** (bridge to I2C): data, valid, ready. Its `last` input is tied low.

In the I2C core, the bus-release input is tied low and the address mask is `7'h7F`, so all seven address bits are compared. The core's own busy and bus-address outputs are unconnected.

## 2. Parameters in effect

| Parameter | Value | Consequence |
|---|---|---|
| `FILTER_LEN` | 4 | A line must be stable for 4 samples to change its filtered value |
| `DATA_WIDTH` | 32 | 4 byte lanes |
| `ADDR_WIDTH` | 16 | Byte-addressed, 16-bit pointer |
| `STRB_WIDTH` | 4 | One strobe per byte |

Derived values: the word-address width is 14 bits, there are 4 words of 8 bits per bus word, the pointer is 16 bits, **2 address bytes** are sent over I2C, and the pointer increment per AXI word is **4**.

## 3. Interface

### Clock, reset, configuration
- `clk`: all logic is rising-edge synchronous.
- `rst`: synchronous, active high.
- `enable`: when low, no address match occurs. It is examined only at the moment of address comparison.
- `device_address[6:0]`: the 7-bit I2C address to respond to.

### I2C pins
- `i2c_scl_i`, `i2c_sda_i`: sampled bus levels.
- `i2c_scl_o`, `i2c_sda_o`: open-drain drive values (0 pulls low, 1 releases).
- `i2c_scl_t`, `i2c_sda_t`: tristate controls, always equal to the corresponding `_o`.

### AXI4-Lite master
- **Write address:** `awaddr` is the pointer with its two low bits forced to 0. `awprot` is constant `3'b010`.
- **Write data:** `wdata` is the 32-bit data buffer; `wstrb` marks the lanes received from I2C.
- `awvalid` and `wvalid` rise together. Each stays high until its own ready is sampled high, independently of the other.
- **Write response:** `bready` is high while a write response is awaited and drops after the B handshake. `bresp` is ignored.
- **Read address:** `araddr` is formed like `awaddr`; `arprot` is `3'b010`. `arvalid` is held until `arready`.
- **Read data:** `rready` is high from the cycle `arvalid` rises until the R handshake. `rresp` is ignored.
- Only one AXI transaction is outstanding at a time. Error responses have no effect.

### Status
- `busy`: registered; high exactly while the bridge FSM is not in IDLE. It does not simply follow I2C activity.
- `bus_addressed`: high from the clock after a matching address and R/W bit are sampled, until a START, a STOP, or the core returning to idle (for example after a read NACK).
- `bus_active`: set by any detected START and cleared by any detected STOP, whether or not this device is addressed.

## 4. Programmer-visible state

| State | Width | Power-up | Effect of `rst` |
|---|---|---|---|
| Address pointer | 16 | 0 | Retained |
| Data buffer (`wdata`) | 32 | 0 | Retained |
| Byte-lane counter | 8 (uses 0–3) | 0 | Retained |
| `wstrb` | 4 | 0 | Retained |
| Bridge FSM | — | IDLE | IDLE |
| AXI valid/ready outputs, `busy` | 1 each | 0 | 0 |
| I2C core FSM | — | IDLE | IDLE |
| SCL/SDA outputs | 1 each | 1 | 1 (released) |
| `bus_addressed`, `bus_active` | 1 each | 0 | 0 |
| Internal stream valids and readies | 1 each | 0 | Transmit valid, transmit ready, received valid and received ready cleared |
| Input filters and filtered SCL/SDA | — | all 1 | Not reset |

## 5. I2C core behaviour

### Line conditioning
Each input shifts into a 4-bit history every clock. The filtered value becomes 1 when the history is all ones, 0 when all zeros, and otherwise holds. Edges are found by comparing the filtered value with its one-cycle-delayed copy. A clean input change therefore appears on the filtered signal about 5 clocks later. START is an SDA falling edge while filtered SCL is high; STOP is an SDA rising edge while SCL is high.

### Priority
START overrides everything, then STOP, then the state machine.

- **START (including repeated START):** go to ADDRESS with a bit count of 7, and clear `bus_addressed`.
- **STOP:** go to IDLE and clear `bus_addressed`.
- **Both:** if a received byte is being held back (see below), it is presented on the received stream with `last` = 1. Otherwise the received stream valid is cleared. Held-byte flags are then cleared.

### States

| State | Behaviour |
|---|---|
| IDLE | Wait for START; not addressed. |
| ADDRESS | On SCL rising edges, shift in 7 address bits, MSB first. On the 8th edge, compare with `device_address` (requires `enable`). On a match, latch the R/W bit (1 = read), set `bus_addressed`, and go to ACK. Otherwise go to IDLE without acknowledging. |
| ACK | On the next SCL falling edge, drive SDA low and reload the bit count to 7. A read goes to READ_1 and requests a transmit byte. A write goes to WRITE_1. |
| WRITE_1 | On the SCL falling edge ending the ACK bit (or while already stretching), release SDA. If the previous received-stream byte is still unaccepted, hold SCL low. Otherwise release SCL, move any just-received byte into the output register (`last` = 0), mark it held, and go to WRITE_2. |
| WRITE_2 | Shift in SDA on each SCL rising edge, MSB first. On the 8th bit, publish the held previous byte (if any) as valid, mark the new byte pending, and go to ACK. |
| READ_1 | Keep transmit ready high until a byte is accepted. On each SCL falling edge (or while stretching), if no byte is available hold SCL low. Otherwise release SCL and drive the next bit, MSB first. After the 8th bit go to READ_2. |
| READ_2 | On the next SCL falling edge, release SDA and go to READ_3. |
| READ_3 | On the SCL rising edge, sample the controller's acknowledge. High (NACK) goes to IDLE. Low (ACK) requests another byte and returns to READ_1. |

Every byte of an addressed write is acknowledged. Received bytes are delivered **one byte late**: a byte is released when the following byte completes (`last` = 0), or at STOP or repeated START (`last` = 1).

## 6. Bridge behaviour

### Transaction format
- **Write:** START, address+W, pointer high byte, pointer low byte, data bytes, STOP.
- **Random read:** START, address+W, two pointer bytes, repeated START, address+R, data bytes (controller NACKs the last), STOP.
- A read without a pointer phase continues from the current pointer and lane counter.

Data is little-endian: byte lane 0 (bits 7:0) corresponds to the lowest byte address.

### FSM

**IDLE.** A valid received byte has priority: load the address-byte index with 1 and go to ADDRESS, without consuming the byte yet. Otherwise, if the core is requesting a transmit byte and no transmit byte is currently being presented, start an AXI read (assert `arvalid` and `rready`) and go to READ_1.

**ADDRESS.** Accept bytes. The first goes to pointer bits 15:8, the second to bits 7:0. After the second:
- set the lane counter to pointer bits 1:0;
- clear the data buffer and strobes;
- go to IDLE if that byte had `last`, otherwise to WRITE_1.

If `last` arrives on the first address byte, return to IDLE; only the high byte has been updated.

**WRITE_1.** Each accepted byte is stored in the lane selected by the counter, its strobe bit is set, and the counter increments. If the lane was 3, or the byte had `last`, reset the counter to 0, assert `awvalid`, `wvalid` and `bready`, and go to WRITE_2.

**WRITE_2.** Wait for the B handshake. Then clear the data buffer and strobes, add 4 to the pointer, and drop `bready`. Go to IDLE if the most recently accepted received byte had `last`, otherwise back to WRITE_1.

An unaligned or short write therefore produces strobes only on the bytes supplied, with zeros in the other lanes. A burst crossing a word boundary becomes successive word writes. A pointer-only write produces no AXI traffic.

**READ_1.** Wait for the R handshake. Then capture `rdata` into the data buffer, add 4 to the pointer (low two bits unchanged), and go to READ_2.

**READ_2.** In priority order:
1. If a received byte is valid, or `bus_addressed` is low, go to IDLE. The rest of the buffered word is discarded.
2. Else, when the core is ready and no transmit byte is being presented, present the lane selected by the counter, with valid pulsed for one cycle, and increment the counter. After lane 3, reset the counter to 0 and go to IDLE; the next request then fetches the next word.
3. Else wait.

A read ending mid-word leaves the lane counter at the next unsent lane, while the pointer has already advanced by 4. A new AXI read is issued only when a byte is actually requested; there is no further prefetch after a NACK. The pointer wraps modulo 2^16.

## 7. Timing

- The bridge's received-stream ready is registered. It rises one cycle after entering ADDRESS or WRITE_1 and remains high for one cycle after leaving them.
- `awvalid`/`wvalid` assert the cycle after the byte completing a word (or marked `last`) is accepted.
- `arvalid` asserts the cycle after IDLE sees a transmit request.
- A transmit byte is presented at the earliest one cycle after the FSM enters READ_2, which follows the R handshake.
- AXI latency is absorbed by SCL stretching. On reads, SCL is held low until a byte is available. On writes, it is held low at a byte boundary while the previous byte remains unaccepted. SCL is released in the same cycle that the core proceeds, and for reads the new SDA bit is updated in that cycle too.

## Bugs

This copy of the design has **4 independent bugs**, in different places. Each one on its own makes `i2c_slave_axil_master` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `m_axil_awaddr`, `m_axil_wdata`, `m_axil_wvalid`, `m_axil_araddr`, `m_axil_arprot`, `m_axil_arvalid`, `m_axil_rready`, `busy`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `i2c_slave.v`, `i2c_slave_axil_master.v`. Only these files are graded.

## Interface of `i2c_slave_axil_master`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `i2c_scl_i` | in | 1 |  |
| `i2c_sda_i` | in | 1 |  |
| `m_axil_awready` | in | 1 |  |
| `m_axil_wready` | in | 1 |  |
| `m_axil_bresp` | in | 2 |  |
| `m_axil_bvalid` | in | 1 |  |
| `m_axil_arready` | in | 1 |  |
| `m_axil_rdata` | in | 32 |  |
| `m_axil_rresp` | in | 2 |  |
| `m_axil_rvalid` | in | 1 |  |
| `enable` | in | 1 |  |
| `device_address` | in | 7 |  |
| `i2c_scl_o` | out | 1 | |
| `i2c_scl_t` | out | 1 | |
| `i2c_sda_o` | out | 1 | |
| `i2c_sda_t` | out | 1 | |
| `m_axil_awaddr` | out | 16 | |
| `m_axil_awprot` | out | 3 | |
| `m_axil_awvalid` | out | 1 | |
| `m_axil_wdata` | out | 32 | |
| `m_axil_wstrb` | out | 4 | |
| `m_axil_wvalid` | out | 1 | |
| `m_axil_bready` | out | 1 | |
| `m_axil_araddr` | out | 16 | |
| `m_axil_arprot` | out | 3 | |
| `m_axil_arvalid` | out | 1 | |
| `m_axil_rready` | out | 1 | |
| `busy` | out | 1 | |
| `bus_addressed` | out | 1 | |
| `bus_active` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v i2c_slave.v i2c_slave_axil_master.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
