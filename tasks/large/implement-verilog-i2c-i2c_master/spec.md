# Implement `i2c_master` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_master`, removed. `i2c_master.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_master` is used. You may instantiate modules from `design/`.

It is instantiated in `design/i2c_master_axil.v` (module `i2c_master_axil`).

## Purpose

`i2c_master` is an I2C bus master. A host issues commands (7-bit address plus start/read/write/write-multiple/stop flags) on a valid/ready port, supplies write bytes on an AXI-Stream input and receives read bytes on an AXI-Stream output. The module drives open-drain SCL/SDA, tolerates clock stretching, and reports status.

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Rising-edge clock; synchronous, active-high reset |
| Command | `s_axis_cmd_*` | Slave address, flags, valid/ready |
| Write data | `s_axis_data_*` | Bytes to send; `tlast` ends a write-multiple |
| Read data | `m_axis_data_*` | Received bytes; `tlast` marks a read issued with stop |
| I2C | `scl_i`, `sda_i`; `scl_o`, `sda_o`, `scl_t`, `sda_t` | Line inputs and drives (1 = released). Always `scl_t`=`scl_o` and `sda_t`=`sda_o` |
| Status | `busy`, `bus_control`, `bus_active`, `missed_ack` | See below |
| Config | `prescale`, `stop_on_idle` | Quarter-bit timing; automatic stop |

## Behaviour and timing contract

All outputs change only after clock edges; there are no combinational input-to-output paths. "Edge n" is a rising edge, and inputs are "sampled" there. A handshake is valid and ready both 1 at an edge.

**Reset and power-up.** Power-up and reset values are `scl_o`=`sda_o`=1, and 0 for both input-side readies, `m_axis_data_tvalid`, `busy`, `bus_control`, `bus_active` and `missed_ack`. Reset abandons everything at once, with no stop condition generated. `m_axis_data_tdata` and `m_axis_data_tlast` power up at 0 and are **not** reset. If a byte delivery falls on an edge with `rst`=1, they still take the new values, but `tvalid` is 0.

### Bus sequences

P is `prescale`, sampled at the edge that begins each interval. A sequence begins at edge A.

- A **fixed interval** places the next step P+1 edges after the previous one.
- An **SCL-release interval** follows a step that sets `scl_o`=1. Let k be the first edge, at or after that step, where `scl_i` is sampled 1. The next step is at k+L+2, where L is the stated length. SCL going low again after k has no effect.

| Sequence | Steps in order |
|---|---|
| START (bus not held) | A: `sda_o`=0. A+P+1: `scl_o`=0. P+1 later: `bus_control`=1; end |
| Repeated START | A: `sda_o`=1. A+P+1: `scl_o`=1. Release, L=P: `sda_o`=0. P+1 later: `scl_o`=0. P+1 later: `bus_control`=1; end |
| Send bit b | A: `sda_o`=b. A+P+1: `scl_o`=1. Release, L=2P (not truncated; 2P uses P at the release step): `scl_o`=0. P+1 later: end |
| Receive bit | A: `sda_o`=1. A+P+1: `scl_o`=1. Release, L=P, ending at edge C: the bit is the `sda_i` value sampled at edge C−1. C+P+1: `scl_o`=0. P+1 later: end |
| STOP | A: `sda_o`=0. A+P+1: `scl_o`=1. Release, L=P: `sda_o`=1. P+1 later: `bus_control`=0; end |

Outputs not mentioned hold. Unless stated otherwise, a following sequence or action occurs at the edge after "end" (end+1). Between sequences while the bus is held, SCL stays low and SDA holds.

### Commands

A command is **effective** if `s_axis_cmd_read` XOR (`s_axis_cmd_write` OR `s_axis_cmd_write_multiple`). Its address and flags are captured at the handshake edge T.

**From the unheld condition** (after reset or a STOP):
- Effective commands always do START, regardless of `s_axis_cmd_start`. If `bus_active` is 0 just before T, A=T. Otherwise A is the first later edge before which `bus_active` is 0.
- All other commands, including stop-only, are consumed with no effect.

**While held after a write** (no stop):
- Effective, with `s_axis_cmd_start`=1, or an address differing from the previous effective command, or read: repeated START at A=T.
- Effective write to the same address without start: no address phase. `s_axis_data_tready` rises at T.
- Stop-only (stop=1; read, write, write_multiple all 0): STOP at A=T.
- Anything else: consumed and ignored.

**While held after a read** (no stop; the last byte's ACK bit is still pending):
- Effective, with start=1, a different address, or write/write_multiple: send bit 1 (NACK) at A=T, then repeated START.
- Effective read to the same address without start: send bit 0 (ACK) at A=T, then receive the next byte.
- Stop-only: send 1 at A=T, then STOP.
- Anything else: ignored.

**`stop_on_idle`.** While held (either kind), an edge with `stop_on_idle`=1, `s_axis_cmd_ready`=1 and `s_axis_cmd_valid`=0 acts exactly like a stop-only command accepted there.

### Transfer flow

1. **Address phase** (after START or repeated START): send address bits 6 down to 0, then the R/W bit (1 for read, 0 for write), then receive the ACK bit. At end+1 (edge E), `missed_ack` reports it. For a write, `s_axis_data_tready` rises at E. For a read, the first data bit begins at E+1.
2. **Write byte:** `s_axis_data_tready` stays 1, indefinitely if needed, until a data handshake at edge H, then drops at H. Send `tdata` bits 7 down to 0 starting at A=H, plus one edge (H+1), then receive the ACK. At end+1 (edge W), `missed_ack` reports it, and:
   - If the command had `s_axis_cmd_write_multiple`=1 and this byte's `tlast`=0, `s_axis_data_tready` rises at W+1 for the next byte.
   - Otherwise, if the command's stop=1, STOP begins at A=W.
   - Otherwise the bus is held after a write.
   - Without write_multiple, `tlast` is ignored.
3. **Read byte:** receive 8 bits, MSB first. At end+1 of the eighth (edge R), `m_axis_data_tdata` gets the byte, `tvalid`=1 and `tlast` equals the command's stop flag. If stop=1, send 1 (NACK) at A=R, then STOP. Otherwise the bus is held after a read. A continuing read (after the ACK bit) starts its first receive at end+1.

A missed ACK never aborts or alters the flow.

### Output details

- **`s_axis_cmd_ready`**
  - Unheld and with no sequence running, it is 1 from the next edge: the first edge with `rst`=0, or STOP end+1.
  - Held after a write, it rises at W+1.
  - Held after a read, it rises at the first edge ≥R+1 before which `m_axis_data_tvalid` was 0.
  - It stays 1 until an effective command (or, while unheld, any effective command) is accepted, and drops at T. Ignored commands leave it 1.
  - **Quirk:** when a stop-only command or `stop_on_idle` triggers at T (either held kind), ready stays 1 for one more cycle and drops at T+1. A command handshaken at T+1 is silently discarded.
  - It is 0 during all other activity.
- **`s_axis_data_tready`** is 1 only while awaiting a write byte as above.
- **`m_axis_data_tvalid`** clears at any edge with `m_axis_data_tready`=1, unless a new byte is delivered at that edge (delivery wins). An unconsumed byte survives a STOP. A later delivery overwrites it. `tdata` and `tlast` hold between deliveries.
- **`missed_ack`** is a one-cycle pulse at E or W, only if the sampled ACK bit was 1.
- **`busy`** is a one-cycle-delayed activity flag. Activity begins at an accepted command or `stop_on_idle` trigger that causes action. It covers waiting for a free bus, all sequences, and waiting for write data. It ends at STOP end, or on reaching a held condition (edge W without stop or further bytes; edge R without stop). `busy` rises at the edge after activity begins and falls at the edge after it ends.
- **`bus_active`** monitors the lines, whoever drives them. At edge n, if `scl_i` sampled at n−1 is 1: `sda_i` 1 at n−2 and 0 at n−1 sets it; 0 then 1 clears it. Otherwise it holds. Input sampling history continues during reset (power-up history is all 1), while `bus_active` is forced to 0.

## Port encodings

| Flag | Effect |
|---|---|
| `s_axis_cmd_read` | Read one byte |
| `s_axis_cmd_write` | Write one byte |
| `s_axis_cmd_write_multiple` | Write bytes until `tlast`; takes precedence if `write` is also 1 |
| `s_axis_cmd_start` | Force repeated START while held |
| `s_axis_cmd_stop` | STOP after the transfer, or alone, STOP now |

`prescale` is an unsigned count of clock cycles, nominally Fclk/(4·FSCL). Zero is legal.

## Corner cases

- Read combined with either write flag is never effective, even with stop=1.
- `scl_i` held low stalls any SCL-release interval indefinitely.
- There is no arbitration-loss detection. `bus_active` only delays a START from the unheld condition.
- An unconsumed read byte blocks `s_axis_cmd_ready` only while held after a read.

## Where it is used

`design/i2c_master_axil.v` (module `i2c_master_axil`) instantiates it. `stop_on_idle` is tied to 0 and `prescale` comes from `prescale_reg`. The command and data ports connect to the wrapper's internal `cmd_*_int`, `data_in_*_int` and `data_out_*_int` signals. The I2C pins connect to the wrapper's `i2c_*` ports, and status goes to its `*_int` status signals.

---

## Files

Edit: `i2c_master.v`. Only these files are graded.
Read-only (restored before grading): `design/axis_fifo.v`, `design/i2c_master_axil.v`.

## Interface of `i2c_master`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `s_axis_cmd_address` | in | 7 |  |
| `s_axis_cmd_start` | in | 1 |  |
| `s_axis_cmd_read` | in | 1 |  |
| `s_axis_cmd_write` | in | 1 |  |
| `s_axis_cmd_write_multiple` | in | 1 |  |
| `s_axis_cmd_stop` | in | 1 |  |
| `s_axis_cmd_valid` | in | 1 |  |
| `s_axis_data_tdata` | in | 8 |  |
| `s_axis_data_tvalid` | in | 1 |  |
| `s_axis_data_tlast` | in | 1 |  |
| `m_axis_data_tready` | in | 1 |  |
| `scl_i` | in | 1 |  |
| `sda_i` | in | 1 |  |
| `prescale` | in | 16 |  |
| `stop_on_idle` | in | 1 |  |
| `s_axis_cmd_ready` | out | 1 | |
| `s_axis_data_tready` | out | 1 | |
| `m_axis_data_tdata` | out | 8 | |
| `m_axis_data_tvalid` | out | 1 | |
| `m_axis_data_tlast` | out | 1 | |
| `scl_o` | out | 1 | |
| `scl_t` | out | 1 | |
| `sda_o` | out | 1 | |
| `sda_t` | out | 1 | |
| `busy` | out | 1 | |
| `bus_control` | out | 1 | |
| `bus_active` | out | 1 | |
| `missed_ack` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v i2c_master.v design/axis_fifo.v design/i2c_master_axil.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
