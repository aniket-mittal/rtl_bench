# Implement `i2c_slave` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_slave`, removed. `i2c_slave.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_slave` is used. You may instantiate modules from `design/`.

It is instantiated in `design/i2c_slave_axil_master.v` (module `i2c_slave_axil_master`).

Graded at parameter values: `FILTER_LEN = 4` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_slave` is an I2C target (slave) that bridges the bus to byte streams. Bytes written by the I2C controller leave on `m_axis`. Bytes the controller reads are taken from `s_axis`. The module stretches SCL when the stream side is not ready. It drives open-drain style line controls.

## Parameters

`FILTER_LEN` (default 4, graded at 4) is the number of consecutive identical samples needed to change the accepted level of `scl_i` or `sda_i`.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clocking | `clk`, `rst` | Rising-edge clock; synchronous, active-high reset |
| Control | `release_bus` | Abort the current transaction |
| Transmit stream | `s_axis_data_tdata/tvalid/tready/tlast` | Bytes returned to I2C reads. `tlast` is ignored |
| Receive stream | `m_axis_data_tdata/tvalid/tready/tlast` | Bytes received from I2C writes. `tlast` marks the final byte |
| I2C | `scl_i`, `sda_i`; `scl_o`, `scl_t`, `sda_o`, `sda_t` | Line inputs; line drives (0 = pull low, 1 = release). `scl_t` always equals `scl_o`, and `sda_t` equals `sda_o` |
| Status | `busy`, `bus_address`, `bus_addressed`, `bus_active` | See below |
| Configuration | `enable`, `device_address`, `device_address_mask` | Address matching |

## Behaviour and timing contract

All outputs change only after a clock edge. There are no combinational input-to-output paths.

### Line qualification and events

Each line has an accepted level, initially high. After edge k it becomes v if the raw input sampled at edges k−4 … k−1 (four samples, not including edge k's own sample) was v every time. Otherwise it is unchanged. Samples before the first edge count as high. Reset does not affect this, and qualification continues during reset.

An event is **acted on at edge E** by comparing the accepted levels just before E with those one cycle earlier:

- **SCL rise / SCL fall:** the accepted SCL changed 0→1 / 1→0.
- **START:** accepted SDA changed 1→0 while accepted SCL (the newer value) is 1.
- **STOP:** accepted SDA changed 0→1 while the newer accepted SCL is 1.

So a clean input change first sampled at edge m takes effect on outputs at edge m+5. Any SDA value "sampled" below is the accepted SDA level just before the acting edge. The module never looks at its own `scl_o`/`sda_o` as bus levels.

### Priority at each edge

1. START.
2. Otherwise, STOP or `release_bus`=1 (level sensitive).
3. Otherwise, normal transaction progress.

Cases 1 and 2 are **aborts**. An abort suppresses all normal progress at that edge, including any SCL event or stream capture.

### Abort effects

- `bus_addressed` becomes 0 and `s_axis_data_tready` becomes 0.
- `m_axis_data_tlast` becomes 1.
- `m_axis_data_tvalid` becomes 1 if a received byte is **awaiting offer** (defined below), otherwise 0. This overrides the stream handshake: an unaccepted valid beat is **dropped** if nothing is awaiting offer. Afterwards nothing is awaiting offer, so a second consecutive abort edge clears `tvalid`.
- `scl_o` and `sda_o` **keep their current values**. An abort does not release the lines.
- START begins a new address phase, even mid-transaction. STOP or `release_bus` ends the transaction. While not in a transaction, SCL activity is ignored and all line drives hold.

### Address phase

After START, the next seven SCL rises sample the address, MSB first. The eighth samples R/W (1 = read, 0 = write). At that eighth edge the module matches if `enable`=1 and (address & `device_address_mask`) == (`device_address` & `device_address_mask`), using the configuration values present at that edge.

- On a match, `bus_address` takes the 7 received bits (unmasked) and `bus_addressed` becomes 1.
- On a mismatch, the transaction ends, with no ACK.

### ACK drive

After a matching address, and after each received write byte, the next SCL fall sets `sda_o`=0. For a read address, `s_axis_data_tready` also becomes 1 at that edge.

### "Slot opening"

Below, a slot opens at an edge that has an SCL fall **or** at which `scl_o` is already 0 before the edge. This applies from the cycle after the preceding step. It matters while stretching, and also if `scl_o` was left low by an earlier abort: the slot then opens immediately.

### Write transaction

For each byte, including the first, after the ACK drive:

1. At a slot opening, `sda_o` becomes 1.
   - If `m_axis_data_tvalid`=1 and `m_axis_data_tready`=0 at that edge, `scl_o` becomes 0, and this repeats every cycle.
   - Otherwise `scl_o` becomes 1. If a previous byte of this write has been received, `m_axis_data_tdata` takes it, `m_axis_data_tlast` becomes 0, and that byte is now awaiting offer. For the first byte, `tdata` and `tlast` are unchanged.
2. On later edges (not the opening edge itself), eight SCL rises sample the data, MSB first. SCL rises during stretching are not counted.
3. At the eighth rise, an awaiting byte is offered: `m_axis_data_tvalid` becomes 1 (with `tlast`=0), and it is no longer awaiting. The ACK drive then follows.

Thus byte N reaches `tdata` when its ACK clock ends. It is offered with `tlast`=0 when byte N+1 completes, or with `tlast`=1 at an abort. A just-received byte not yet placed on `tdata` is lost on abort.

### Receive stream handshake

`m_axis_data_tvalid` clears at an edge with `tvalid` and `tready` both 1, subject to the abort and offer rules above. `tdata` and `tlast` otherwise hold.

### Read transaction

- `s_axis_data_tready` stays 1 from the request until an edge with `s_axis_data_tvalid`=1. That edge captures `s_axis_data_tdata`, and `tready` becomes 0. `tready` is 0 at all other times.
- At each slot opening:
  - If no byte had been captured **before** this edge, `scl_o` becomes 0 and `sda_o` holds. A capture on this same edge does not count.
  - Otherwise `scl_o` becomes 1 and `sda_o` takes the next bit, MSB first. So after a stretch, bit 7 appears one edge after the capture.
- After bit 0 has been presented, the next SCL fall (a real fall only) sets `sda_o`=1.
- The following SCL rise samples the controller's acknowledge:
  - 0 (ACK): `tready` becomes 1 and the next byte proceeds as above.
  - 1 (NACK): the transaction ends. `bus_addressed` stays 1 for that edge and clears at the next edge.

### Status

- `busy` is a one-cycle-delayed indication of "in a transaction" (from the START edge until STOP, release, mismatch, NACK or reset). It rises one edge after START takes effect and falls one edge after the ending edge. This includes unmatched address phases and happens regardless of `enable`.
- `bus_active` becomes 1 at START and 0 at STOP. It ignores `release_bus` and `enable`.

### Reset

At an edge with `rst`=1:

- `scl_o`, `scl_t`, `sda_o` and `sda_t` become 1.
- `s_axis_data_tready`, `m_axis_data_tvalid`, `busy`, `bus_addressed` and `bus_active` become 0.
- The transaction ends.

`m_axis_data_tdata`, `m_axis_data_tlast` and `bus_address` (all initially 0) are **not reset**. On a reset edge they still update by the rules above, based on the situation before the edge. For example, an abort sets `tlast`=1, a matching eighth address rise loads `bus_address`, and a write slot opening may load `tdata` and clear `tlast`.

Likewise, if a reset edge is not an abort and leaves a byte awaiting offer (previously awaiting and not offered at that edge, or placed on `tdata` at that edge), it survives exactly one more edge. If that next edge has `rst`=0 and is an abort, `tvalid` becomes 1. Otherwise the byte is discarded.

## Port encodings

| Item | Encoding |
|---|---|
| Address byte | bits 7:1 = 7-bit address, bit 0 = R/W (1 read, 0 write) |
| Acknowledge | 0 = ACK, 1 = NACK |
| Mask | 1 = compare that bit; 7'h7f = exact match; 0 = match any address |

## Corner cases

- An SCL rise coinciding with START (SDA falling) is treated only as START.
- SDA changing in the same accepted cycle as SCL falls is neither START nor STOP.
- Holding `release_bus` prevents any progress except that START still wins on its edge. A following release edge cancels that new transaction.
- A line held low by an abort stays low until a later transaction step rewrites it, or until reset.
- Changes to `enable` or the address inputs after the match have no effect on the current transaction.

## Where it is used

`design/i2c_slave_axil_master.v` (module `i2c_slave_axil_master`) instantiates it, passing `FILTER_LEN` through:

- `clk` and `rst` come from the wrapper's clock and reset.
- `release_bus` and `s_axis_data_tlast` are tied to 0.
- `s_axis_data_tdata` and `s_axis_data_tvalid` come from `data_in_reg` and `data_in_valid_reg`.
- `m_axis_data_tready` comes from `data_out_ready_reg`.
- `scl_i` and `sda_i` come from `i2c_scl_i` and `i2c_sda_i`.
- `enable` and `device_address` come from the like-named wrapper signals.
- `device_address_mask` is 7'h7f.
- `busy` and `bus_address` are unconnected.

---

## Files

Edit: `i2c_slave.v`. Only these files are graded.
Read-only (restored before grading): `design/i2c_slave_axil_master.v`.

## Interface of `i2c_slave`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `release_bus` | in | 1 |  |
| `s_axis_data_tdata` | in | 8 |  |
| `s_axis_data_tvalid` | in | 1 |  |
| `s_axis_data_tlast` | in | 1 |  |
| `m_axis_data_tready` | in | 1 |  |
| `scl_i` | in | 1 |  |
| `sda_i` | in | 1 |  |
| `enable` | in | 1 |  |
| `device_address` | in | 7 |  |
| `device_address_mask` | in | 7 |  |
| `s_axis_data_tready` | out | 1 | |
| `m_axis_data_tdata` | out | 8 | |
| `m_axis_data_tvalid` | out | 1 | |
| `m_axis_data_tlast` | out | 1 | |
| `scl_o` | out | 1 | |
| `scl_t` | out | 1 | |
| `sda_o` | out | 1 | |
| `sda_t` | out | 1 | |
| `busy` | out | 1 | |
| `bus_address` | out | 7 | |
| `bus_addressed` | out | 1 | |
| `bus_active` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v i2c_slave.v design/i2c_slave_axil_master.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
