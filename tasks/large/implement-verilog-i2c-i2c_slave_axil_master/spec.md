# Implement `i2c_slave_axil_master` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_slave_axil_master`, removed. `i2c_slave_axil_master.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_slave_axil_master` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `FILTER_LEN = 4`, `DATA_WIDTH = 32`, `ADDR_WIDTH = 16`, `STRB_WIDTH = 4`, `VALID_ADDR_WIDTH = 14`, `WORD_WIDTH = 4`, `WORD_SIZE = 8`, `WORD_PART_ADDR_WIDTH = 0`, `ADDR_WIDTH_ADJ = 16`, `ADDR_WORD_WIDTH = 2` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_slave_axil_master` is an I2C target (slave) that bridges to an AXI4-Lite master. An external I2C controller writes a bus address and then data, which become AXI writes. I2C reads return bytes fetched by AXI reads. It is the top module of this configuration.

## Parameters

| Name | Meaning (graded value) |
|---|---|
| `FILTER_LEN` | I2C input glitch filter length in clocks (4) |
| `DATA_WIDTH` | AXI data width (32) |
| `ADDR_WIDTH` | AXI address width (16) |
| `STRB_WIDTH` | byte lanes (4) |

The derived values are `VALID_ADDR_WIDTH`=14, `WORD_WIDTH`=4, `WORD_SIZE`=8, `WORD_PART_ADDR_WIDTH`=0, `ADDR_WIDTH_ADJ`=16 and `ADDR_WORD_WIDTH`=2. Thus a bus address is sent as 2 bytes, and a word is 4 byte lanes.

## Ports

- `clk`, `rst`: clock and synchronous active-high reset.
- `i2c_scl_i`, `i2c_sda_i`: sensed line levels.
- `i2c_scl_o`/`_t`, `i2c_sda_o`/`_t`: open-drain drive (0 pulls low, 1 releases). Each `_t` always equals its `_o`.
- `m_axil_*`: AXI4-Lite master.
- `busy`: the bridge is processing a transfer.
- `bus_addressed`: this device is currently addressed.
- `bus_active`: the I2C bus is between START and STOP.
- `enable`, `device_address`: respond enable and 7-bit own address.

## Behaviour and timing: I2C side

**Input filtering.** Each of SCL and SDA has a filtered level, initially 1. If the raw input has the same value v at `FILTER_LEN` consecutive rising edges, the filtered level becomes v after the following edge. Otherwise it holds. All I2C events refer to filtered levels. An edge is acted on at the first clock edge after the filtered level changes, and resulting registered outputs change then.

- START: SDA falls while SCL is high. STOP: SDA rises while SCL is high.
- START and STOP take priority over any byte activity, in any phase, including repeated START. Any START begins a new address byte.
- `bus_active` is set by START and cleared by STOP.
- Address byte: 8 bits sampled on SCL rises, MSB first: 7 address bits, then R/W (1 = read). At the 8th rise, if the address equals the current `device_address` and `enable` is 1, `bus_addressed` becomes 1. Otherwise the device ignores the bus until the next START.
- `bus_addressed` is cleared by START, STOP or reset.
- Address ACK: SDA is driven low at the next SCL fall and held until the following fall.
- Controller write: SDA is released, 8 bits are sampled on SCL rises (MSB first), and every byte is ACKed the same way.
- A written byte reaches the bridge only once it is known whether it is final. It is delivered as non-final when the next byte's 8th bit is sampled. It is delivered as final at the next STOP or START. It stays pending until the bridge takes it.
- Controller read: at the SCL fall ending the ACK clock, SDA is released and a byte is requested from the bridge. While waiting, if filtered SCL is low, `i2c_scl_o` is driven low (clock stretching). When the byte is supplied, SCL is released and bit 7 is put on SDA. Each later SCL fall presents the next bit. At the fall after bit 0, SDA is released. The controller's ACK is sampled on the next rise: 0 requests another byte at the following fall; 1 (NACK) ends transmission until a new START.

## Behaviour and timing: bridge and AXI

All AXI valid/ready outputs, address, data, strobes and `busy` change only on clock edges. `m_axil_awprot` and `m_axil_arprot` are constant 3'b010. `m_axil_awaddr` and `m_axil_araddr` are always identical: the current 16-bit bus address with bits [1:0] forced to 0. `m_axil_bresp` and `m_axil_rresp` are ignored.

**When idle**, in priority order:

1. If a written byte is pending, an address phase starts.
2. Else, if the I2C side is requesting a read byte (and the bridge is not supplying one in that cycle), then after the next edge `m_axil_arvalid`=1 and `m_axil_rready`=1.

`busy` goes high at the edge that starts either operation and low at the edge where the bridge returns to idle.

**Byte acceptance** in the address and write-data phases: the first pending byte is taken two edges after the one that starts the address phase. Later bytes are taken as soon as they are pending while the bridge is waiting for them.

**Address phase.** The first byte replaces address bits [15:8] and the second replaces bits [7:0].

- If the first byte is final, the phase ends with only the high byte changed, and the byte-lane position becomes 0.
- On the second byte, the lane position becomes the new address bits [1:0], and `m_axil_wdata` and `m_axil_wstrb` clear to 0. If that byte is final, the bridge goes idle; otherwise write data follows.

**Write data.** Each byte goes into `m_axil_wdata` at the current lane (lane 0 = bits [7:0]), sets that `m_axil_wstrb` bit, and advances the lane. If the byte fills lane 3 or is final, then at that same edge `m_axil_awvalid`, `m_axil_wvalid` and `m_axil_bready` go high and the lane returns to 0.

- AW and W each drop after an edge where their ready is 1. They are independent of each other.
- The write completes at an edge where `m_axil_bvalid` and `m_axil_bready` are both 1, even if AW or W is still pending (those remain asserted until accepted).
- At completion, `m_axil_bready` drops, `m_axil_wdata` and `m_axil_wstrb` clear, and the address increases by 4.
- If the last byte taken was final, the bridge goes idle; otherwise it accepts more data. No further bytes are consumed while awaiting the response.

**Read.** `m_axil_arvalid` drops after an edge with `m_axil_arready`=1. At an edge with `m_axil_rvalid` and `m_axil_rready` both 1, `m_axil_rready` drops, `m_axil_wdata` takes `m_axil_rdata` (it is a shared visible value), and the address increases by 4. This does not depend on AR having been accepted.

After that, in priority order:

1. If a written byte is pending or `bus_addressed`=0, the bridge goes idle and the remaining read bytes are dropped.
2. Else each I2C byte request is answered with the `m_axil_wdata` byte at the current lane, and the lane advances. The byte is handed to the I2C side one edge after the request is seen. After lane 3, the lane becomes 0 and the bridge goes idle, so the next request starts a new AXI read.

## Corner cases

- An abandoned read keeps its lane position. A later read with no intervening address write fetches the (already incremented) address and starts at that lane.
- Address increments wrap modulo 2^16. Unaligned low bits are preserved by +4.
- An unaligned write starts at its lane, leaving lower strobes 0. A final byte produces a partial-strobe write.
- AXI responses arriving when the matching ready is low have no effect.

## Reset

Reset forces `i2c_scl_o`/`_t` and `i2c_sda_o`/`_t` to 1. It forces `busy`, `bus_addressed`, `bus_active` and all AXI valid/ready outputs to 0. It discards pending I2C bytes and requests and returns the bridge to idle.

Reset does not clear the bus address, lane position, `m_axil_wdata` or `m_axil_wstrb`; all power up as 0. Updates to these caused by an event on the same edge as reset (for example, read-data capture) still occur. Input filtering continues through reset.

## Where it is used

This is the top level; nothing else in the configuration instantiates it.

---

## Files

Edit: `i2c_slave_axil_master.v`. Only these files are graded.
Read-only (restored before grading): `design/i2c_slave.v`.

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

    iverilog -g2012 -s tb -o sim public_tb.v i2c_slave_axil_master.v design/i2c_slave.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
