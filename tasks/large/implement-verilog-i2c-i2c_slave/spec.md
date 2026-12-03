# Implement `i2c_slave` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_slave`, removed. `i2c_slave.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_slave` is used.

It is instantiated in `design/i2c_slave_axil_master.v` (module `i2c_slave_axil_master`).

Graded at parameter values: `FILTER_LEN = 4` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_slave` is an I2C target (slave) that bridges an I2C bus to byte-wide AXI-Stream interfaces:

- It glitch-filters SCL and SDA and detects START, STOP and SCL edges.
- It matches a 7-bit address under a mask.
- Bytes written by the bus master leave on the `m_axis_data_*` stream. Each byte is delayed by one byte time so that the final byte can be marked with `tlast`.
- Bytes read by the bus master are taken from the `s_axis_data_*` stream. SCL is held low (clock stretching) while data is unavailable, or while the output stream is blocked during writes.

All behaviour is synchronous to the rising edge of `clk`. Reset `rst` is synchronous and active high.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `FILTER_LEN` | Length, in `clk` samples, of the SCL and SDA glitch filters | 4 |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Clock; synchronous reset |
| Host control | `release_bus` | Abort the current transaction and return to idle |
| Read data (stream sink) | `s_axis_data_tdata/tvalid/tready` | Bytes to send to the I2C master |
| | `s_axis_data_tlast` | Ignored |
| Write data (stream source) | `m_axis_data_tdata/tvalid/tready/tlast` | Bytes received from the I2C master |
| I2C | `scl_i`, `sda_i` | Bus line inputs |
| | `scl_o`, `sda_o` | Open-drain drive: 0 pulls low, 1 releases |
| | `scl_t`, `sda_t` | Tristate controls, always identical to `scl_o` and `sda_o` respectively |
| Status | `busy` | State machine was not idle |
| | `bus_address` | Last matched address |
| | `bus_addressed` | This device is currently addressed |
| | `bus_active` | Between a detected START and STOP |
| Config | `enable` | Permits an address match |
| | `device_address`, `device_address_mask` | Own address; mask bits that are 1 are compared |

## Behaviour

All outputs come directly from registers. There is no combinational path from any input to any output.

### Input filtering and event detection (never affected by `rst`)

Each line (SCL and SDA separately) has:

- A `FILTER_LEN`-bit shift register (`scl_i_filter`, `sda_i_filter`). Every cycle it shifts left by one and takes the raw input into bit 0. Power-up value is all ones.
- A filtered bit (`scl_i_reg`, `sda_i_reg`), power-up 1. At each edge it becomes 1 if the filter's current (pre-shift) value is all ones, and 0 if it is all zeros. Otherwise it holds.
- A delayed copy (`last_scl_i_reg`, `last_sda_i_reg`), power-up 1, which takes the filtered bit's previous value every cycle.

Combinational events, derived from these registers:

- SCL rise: filtered SCL is 1 and its delayed copy is 0. SCL fall: the reverse.
- START: filtered SDA falls (now 0, delayed copy 1) while filtered SCL is currently 1.
- STOP: filtered SDA rises (now 1, delayed copy 0) while filtered SCL is currently 1.

Wherever "sampled SDA" appears below, it means the filtered SDA bit.

### Registers

| Register (suggested name) | Power-up | `rst` value | Drives |
|---|---|---|---|
| `state_reg` | IDLE | IDLE | (internal) |
| `addr_reg` [6:0] | 0 | not reset | `bus_address` |
| `data_reg` [7:0] (shift register) | 0 | not reset | |
| `data_valid_reg` | 0 | not reset | |
| `data_out_reg_valid_reg` | 0 | not reset | |
| `mode_read_reg` | 0 | not reset | |
| `bit_count_reg` [3:0] | 0 | not reset | |
| `s_axis_data_tready_reg` | 0 | 0 | `s_axis_data_tready` |
| `m_axis_data_tdata_reg` [7:0] | 0 | not reset | `m_axis_data_tdata` |
| `m_axis_data_tvalid_reg` | 0 | 0 | `m_axis_data_tvalid` |
| `m_axis_data_tlast_reg` | 0 | not reset | `m_axis_data_tlast` |
| `scl_o_reg` | 1 | 1 | `scl_o`, `scl_t` |
| `sda_o_reg` | 1 | 1 | `sda_o`, `sda_t` |
| `busy_reg` | 0 | 0 | `busy` |
| `bus_active_reg` | 0 | 0 | `bus_active` |
| `bus_addressed_reg` | 0 | 0 | `bus_addressed` |

**Reset semantics.** `rst` only overrides the registers that have a reset value above. Registers marked "not reset" keep following the normal update rules during reset cycles, evaluated from the current (pre-edge) state and inputs. For example, `release_bus`, START or STOP during reset still sets `m_axis_data_tlast`, and a pending state action can still load `addr_reg`, `data_reg` or `m_axis_data_tdata`. The filter and edge-detect registers also run normally during reset.

### `busy` and `bus_active`

- `busy` next value is 1 if the **current** state is not IDLE, so it lags the state by one cycle.
- `bus_active`: set on START, else cleared on STOP, else held. `release_bus` has no effect on it.

### Per-cycle defaults (before the rules below)

- `s_axis_data_tready` next = 0.
- `m_axis_data_tvalid` next = current `m_axis_data_tvalid` AND NOT `m_axis_data_tready`.
- Every other register holds. This includes `scl_o`, `sda_o` and `bus_addressed`.

### Priority 1: START

This applies in any state, even if `release_bus` is also high.

- Next state is ADDRESS.
- `data_valid` = 0, `data_out_reg_valid` = 0, `bit_count` = 7, `bus_addressed` = 0.
- `m_axis_data_tlast` = 1.
- `m_axis_data_tvalid` = old `data_out_reg_valid`. This **replaces** the default.

### Priority 2: `release_bus` or STOP

- Next state is IDLE.
- Same actions as START, except that `bit_count` is not changed.

In both priority cases, `scl_o` and `sda_o` are **not** changed.

### Priority 3: state machine

**IDLE:** clear `data_valid`, `data_out_reg_valid` and `bus_addressed`. Remain in IDLE. `scl_o` and `sda_o` hold.

**ADDRESS:** act only on an SCL rise; otherwise stay.

- If `bit_count` > 0: `data_reg` becomes {`data_reg`[6:0], sampled SDA}, `bit_count` decrements, stay.
- If `bit_count` = 0 (the R/W bit), check for a match: `enable` AND (`device_address` & `device_address_mask`) == (`data_reg`[6:0] & `device_address_mask`).
  - Match: `addr_reg` = `data_reg`[6:0], `mode_read` = sampled SDA (1 = read), `bus_addressed` = 1, go to ACK.
  - No match: go to IDLE.
  - `data_reg` is not shifted in either case.

**ACK:** act only on an SCL fall; otherwise stay.

- `sda_o` = 0 and `bit_count` = 7.
- If `mode_read` = 1: `s_axis_data_tready` = 1, `data_valid` = 0, go to READ_1.
- Otherwise go to WRITE_1.

**WRITE_1:** act when there is an SCL fall **or** `scl_o` is currently 0; otherwise stay. When acting:

- `sda_o` = 1.
- If `m_axis_data_tvalid` = 1 and `m_axis_data_tready` = 0: `scl_o` = 0, stay (stretch).
- Otherwise:
  - `scl_o` = 1.
  - If `data_valid` = 1: `m_axis_data_tdata` = `data_reg` and `m_axis_data_tlast` = 0.
  - `data_out_reg_valid` = old `data_valid`.
  - `data_valid` = 0.
  - Go to WRITE_2.

**WRITE_2:** act only on an SCL rise; otherwise stay.

- `data_reg` becomes {`data_reg`[6:0], sampled SDA}.
- If `bit_count` > 0: decrement, stay.
- Otherwise:
  - `m_axis_data_tvalid` = old `data_out_reg_valid`. This replaces the default.
  - `data_out_reg_valid` = 0.
  - `data_valid` = 1.
  - Go to ACK.

**READ_1:** two rules are evaluated every cycle, the stream rule first and then the shift rule.

1. Stream rule:
   - If the current `s_axis_data_tready` and `s_axis_data_tvalid` are both 1: `s_axis_data_tready` next = 0, `data_reg` = `s_axis_data_tdata`, `data_valid` = 1.
   - Otherwise: `s_axis_data_tready` next = NOT current `data_valid`.
2. Shift rule, which acts when there is an SCL fall **or** `scl_o` is currently 0; otherwise stay. It uses the **current** `data_valid`:
   - If `data_valid` = 0: `scl_o` = 0, stay. Any load from rule 1 still happens.
   - If `data_valid` = 1: `scl_o` = 1, `sda_o` = `data_reg`[7], and `data_reg` = {`data_reg`[6:0], 0}. This shift takes precedence over a simultaneous load into `data_reg`. Then, if `bit_count` > 0, decrement and stay; otherwise go to READ_2. `data_valid` is not cleared by shifting.

**READ_2:** on an SCL fall, `sda_o` = 1 and go to READ_3; otherwise stay.

**READ_3:** act only on an SCL rise; otherwise stay.

- If sampled SDA = 1 (NACK): go to IDLE.
- If sampled SDA = 0 (ACK): `bit_count` = 7, `s_axis_data_tready` = 1, `data_valid` = 0, go to READ_1.

Any unused state encoding takes only the per-cycle defaults and goes to IDLE (priorities 1 and 2 still apply).

## Timing

- **Input latency (`FILTER_LEN` = 4):** suppose a new raw level is first sampled at edge N and stays stable.
  - The filter is uniform after edge N+3.
  - The filtered bit changes at edge N+4.
  - The edge, START or STOP event is true during the following cycle only.
  - State and outputs react at edge N+5. `bus_active` also changes there.
  - Pulses shorter than `FILTER_LEN` samples never change the filtered bit.
- **Read handshake:** `s_axis_data_tready` first goes high the cycle after the ACK-state SCL fall, or after the master's ACK is sampled in READ_3. It stays high until a transfer, then drops the next cycle.
- **Read stretching:** if the SCL fall arrives with no data, `scl_o` drops the next cycle. After a transfer at edge T, edge T+1 releases `scl_o` and drives the MSB simultaneously.
- **Read bits:** each SCL fall drives one bit, MSB first. The eighth bit moves the machine to READ_2. The next fall releases SDA, and the following rise samples ACK/NACK.
- **Write output:** byte k is copied to `m_axis_data_tdata` in WRITE_1 after its ACK begins. `tvalid` rises for it with `tlast` = 0 when the eighth bit of byte k+1 is sampled. The final byte is presented with `tlast` = 1 the cycle after STOP, repeated START or `release_bus`.
- **ACK release:** in writes, `sda_o` is driven low at the SCL fall entering ACK's exit, and released at the next WRITE_1 action (the next SCL fall).
- **NACK:** `bus_addressed` stays high for the first cycle in IDLE and clears at the following edge. `busy` falls at that same edge.

## Corner cases

- `m_axis_data_tvalid` holds until a cycle with `m_axis_data_tready` = 1. However, START, STOP, `release_bus` and the last-bit action in WRITE_2 overwrite it with `data_out_reg_valid`. A pending, unaccepted beat is therefore dropped if that flag is 0.
- START, STOP and `release_bus` set `m_axis_data_tlast` = 1 even when no beat is emitted. `tlast` can change while a beat is pending.
- Holding `release_bus` high keeps the machine in IDLE, unless a START occurs in that cycle. Its first cycle may emit the pending byte. Because that cycle clears `data_out_reg_valid`, the next such cycle forces `tvalid` to 0.
- Since START, STOP and `release_bus` do not release the lines, `scl_o` or `sda_o` can stay low in IDLE, ADDRESS or ACK until a later state action or reset. If WRITE_1 or READ_1 is entered with `scl_o` = 0, it acts immediately without waiting for an SCL fall.
- If a START, STOP or `release_bus` cycle coincides with a valid/ready transfer on the `s_axis` side, the byte is not captured.
- `enable` and the address inputs matter only at the R/W-bit SCL rise. Dropping `enable` later does not end a transaction.
- A mask of 0 matches every address. `bus_address` reports the received address, not `device_address`, and holds until the next match, including through reset.

## Submodules

None. The module is self-contained.

## Where it is used

`design/i2c_slave_axil_master.v`, module `i2c_slave_axil_master`, instantiates it as `i2c_slave_inst`:

| Port(s) | Connection |
|---|---|
| `FILTER_LEN` | Passed through from the parent's `FILTER_LEN` |
| `clk`, `rst` | Parent's `clk`, `rst` |
| `release_bus` | Tied to 0 |
| `s_axis_data_tdata`, `s_axis_data_tvalid`, `s_axis_data_tready` | `data_in_reg`, `data_in_valid_reg`, `data_in_ready` |
| `s_axis_data_tlast` | Tied to 0 |
| `m_axis_data_tdata`, `m_axis_data_tvalid`, `m_axis_data_tready`, `m_axis_data_tlast` | `data_out`, `data_out_valid`, `data_out_ready_reg`, `data_out_last` |
| `scl_i/o/t`, `sda_i/o/t` | Parent's `i2c_scl_i/o/t`, `i2c_sda_i/o/t` |
| `busy`, `bus_address` | Unconnected |
| `bus_addressed`, `bus_active` | Parent signals of the same names |
| `enable`, `device_address` | Parent's `enable`, `device_address` |
| `device_address_mask` | Constant 7'h7f |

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
