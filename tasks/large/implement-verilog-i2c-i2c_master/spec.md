# Implement `i2c_master` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_master`, removed. `i2c_master.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_master` is used.

It is instantiated in `design/i2c_master_axil.v` (module `i2c_master_axil`).

## Purpose

`i2c_master` is a single-master-capable I2C bus controller. It takes commands (7-bit address plus start/read/write/write-multiple/stop flags) on a handshaked command port. Write bytes come in on an AXI-stream style input and read bytes leave on an AXI-stream style output. It drives open-drain SCL/SDA, supports clock stretching, waits for a free bus before taking it, and reports status.

It is built as two interacting state machines in one clock domain:

- a **transaction FSM** (commands, address/data bytes, ACKs);
- a **bit-level (PHY) FSM** (START, repeated START, write bit, read bit, STOP, with programmable delays).

## Parameters

The module has no parameters.

## Ports

**Clock and reset**
- `clk`: all state updates on the rising edge.
- `rst`: synchronous, active high.

**Command input** (handshake when `s_axis_cmd_valid` and `s_axis_cmd_ready` are both 1)
- `s_axis_cmd_address`: slave address.
- `s_axis_cmd_start`: force a (repeated) START.
- `s_axis_cmd_read`: read one byte.
- `s_axis_cmd_write`: write one byte.
- `s_axis_cmd_write_multiple`: write bytes until one is marked last.
- `s_axis_cmd_stop`: issue STOP after the operation, or a stand-alone STOP.
- `s_axis_cmd_valid`, `s_axis_cmd_ready`: handshake.

**Write data input**
- `s_axis_data_tdata`, `s_axis_data_tvalid`, `s_axis_data_tready`, `s_axis_data_tlast`: byte to transmit and its last marker.

**Read data output**
- `m_axis_data_tdata`, `m_axis_data_tvalid`, `m_axis_data_tready`, `m_axis_data_tlast`: received byte. `tlast` is set when the read command had stop set.

**I2C pins**
- `scl_i`, `sda_i`: sensed line levels.
- `scl_o`, `sda_o`: drive values (0 pulls low, 1 releases).
- `scl_t`, `sda_t`: tristate controls. `scl_t` is identical to `scl_o`, and `sda_t` is identical to `sda_o`.

**Status**
- `busy`: the controller is performing an operation.
- `bus_control`: this master currently owns the bus.
- `bus_active`: a START has been seen on the lines without a following STOP.
- `missed_ack`: pulse when a slave did not acknowledge.

**Configuration**
- `prescale` (16 bit): delay count, nominally Fclk / (4·F_SCL).
- `stop_on_idle`: automatically STOP when no command is waiting.

## Behaviour

### General structure

All outputs come directly from registers. No input reaches an output combinationally.

Throughout, "current value" means the register value before the clock edge. This includes `s_axis_cmd_ready`, `s_axis_data_tready`, `m_axis_data_tvalid` and `bus_active` when they are used in decisions.

### Registers, reset and power-up

| Register (suggested name) | Width | Power-up | Affected by `rst` |
|---|---|---|---|
| transaction state (`state_reg`) | 5 | IDLE | → IDLE |
| PHY state (`phy_state_reg`) | 5 | IDLE | → IDLE |
| `delay_reg` | **17** | 0 | → 0 |
| `delay_scl_reg` (waiting for SCL) | 1 | 0 | → 0 |
| `delay_sda_reg` | 1 | 0 | → 0 |
| `s_axis_cmd_ready_reg` | 1 | 0 | → 0 |
| `s_axis_data_tready_reg` | 1 | 0 | → 0 |
| `m_axis_data_tvalid_reg` | 1 | 0 | → 0 |
| `scl_o_reg`, `sda_o_reg` | 1 | 1 | → 1 |
| `busy_reg`, `bus_active_reg`, `bus_control_reg`, `missed_ack_reg` | 1 | 0 | → 0 |
| `phy_rx_data_reg` (last sampled bit) | 1 | 0 | **not reset** |
| `addr_reg` | 7 | 0 | **not reset** |
| `data_reg` (shift/holding byte) | 8 | 0 | **not reset** |
| `last_reg` | 1 | 0 | **not reset** |
| `mode_read_reg`, `mode_write_multiple_reg`, `mode_stop_reg` | 1 | 0 | **not reset** |
| `bit_count_reg` | 4 | 0 | **not reset** |
| `m_axis_data_tdata_reg` | 8 | 0 | **not reset** |
| `m_axis_data_tlast_reg` | 1 | 0 | **not reset** |
| `scl_i_reg`, `sda_i_reg` (sampled pins) | 1 | 1 | **not reset** |
| `last_scl_i_reg`, `last_sda_i_reg` | 1 | 1 | **not reset** |

Reset only overrides the registers marked as reset. In a cycle with `rst`=1, every non-reset register still takes its normal next value, computed from the current (pre-reset) state and inputs. For example:
- a command handshake still latches `addr_reg` and the mode flags;
- a completing read still loads `m_axis_data_tdata` and `m_axis_data_tlast`;
- a PHY sample still updates `phy_rx_data_reg`;
- the pin samplers keep running.

Declare these registers with the power-up values above.

### Pin sampling and `bus_active`

Every cycle, `scl_i_reg` ← `scl_i`, `sda_i_reg` ← `sda_i`, `last_scl_i_reg` ← `scl_i_reg`, and `last_sda_i_reg` ← `sda_i_reg`.

- START detected: `sda_i_reg`=0, `last_sda_i_reg`=1 and `scl_i_reg`=1.
- STOP detected: `sda_i_reg`=1, `last_sda_i_reg`=0 and `scl_i_reg`=1.

`bus_active` is set on a detected START, cleared on a detected STOP, and otherwise held. It is therefore updated on the second clock edge counting the one that first samples the new SDA level.

### `busy`

`busy` is registered from the current states. It is 1 if the transaction state is not one of {IDLE, ACTIVE_WRITE, ACTIVE_READ}, **or** the PHY state is not one of {IDLE, ACTIVE}. It therefore lags the states by one cycle.

### Per-cycle defaults of the transaction FSM

These apply unless a rule below overrides them:
- `s_axis_cmd_ready` next = 0.
- `s_axis_data_tready` next = 0.
- `missed_ack` next = 0.
- `m_axis_data_tvalid` next = `m_axis_data_tvalid` AND NOT `m_axis_data_tready`.
- `m_axis_data_tdata`, `m_axis_data_tlast`, address, data, last, mode flags and bit count hold.
- No PHY request.

**The transaction FSM only acts when the PHY state is IDLE or ACTIVE.** In all other PHY states it holds its state and only the defaults apply.

PHY requests (START, WRITE bit with a tx value, READ bit, STOP) are combinational and are consumed by the PHY at the same clock edge. At most one is raised per cycle.

### Command classification

- **Transfer command:** `s_axis_cmd_read` XOR (`s_axis_cmd_write` OR `s_axis_cmd_write_multiple`) is 1. So it is either read alone, or write and/or write_multiple without read.
- **Stop command:** `s_axis_cmd_stop`=1 and read, write and write_multiple are all 0.
- **Anything else** (all flags 0; or read together with write or write_multiple, with any stop value) is ignored. The handshake still consumes it.

Accepting a **transfer command** always latches:
- `addr_reg` ← `s_axis_cmd_address`
- `mode_read` ← `s_axis_cmd_read`
- `mode_write_multiple` ← `s_axis_cmd_write_multiple`
- `mode_stop` ← `s_axis_cmd_stop`

It also forces `s_axis_cmd_ready` next = 0. Address comparisons use the **old** `addr_reg`. Nothing else latches these fields.

### Transaction states

**IDLE.** `s_axis_cmd_ready` next = 1. On a handshake with a transfer command (latch, ready next 0):
- if `bus_active`=1, go to START_WAIT;
- otherwise request START, set bit_count = 8, and go to ADDRESS_1.

Stop commands and other commands are consumed with no effect (stay in IDLE, ready next stays 1). `s_axis_cmd_start` is irrelevant here.

**ACTIVE_WRITE** (bus held after a write). `s_axis_cmd_ready` next = 1. On a handshake:
- **Transfer command** (ready next 0):
  - If `s_axis_cmd_start`, or the address differs from `addr_reg`, or `s_axis_cmd_read`: request START (the PHY makes it a repeated start), set bit_count = 8, go to ADDRESS_1.
  - Otherwise: `s_axis_data_tready` next = 1, go to WRITE_1.
- **Stop command:** request STOP, go to IDLE. Ready next **remains 1**.
- **Other:** stay (ready next 1).

Without a handshake, if `stop_on_idle` AND `s_axis_cmd_ready` AND NOT `s_axis_cmd_valid`: request STOP and go to IDLE (ready next remains 1). Otherwise stay.

**ACTIVE_READ** (bus held after a read; the ACK/NACK for the last byte is still pending). `s_axis_cmd_ready` next = NOT `m_axis_data_tvalid`. On a handshake:
- **Transfer command** (ready next 0):
  - If `s_axis_cmd_start`, or the address differs, or `s_axis_cmd_write`: request WRITE bit 1 (NACK), go to START.
  - Otherwise: request WRITE bit 0 (ACK), set bit_count = 8 and data = 0, go to READ.
  - Note that only `s_axis_cmd_write` is tested, not `s_axis_cmd_write_multiple`. A write_multiple-only command with the same address and no start takes the ACK/READ path, with the new mode flags latched.
- **Stop command:** request WRITE bit 1, go to STOP. Ready next keeps the value NOT `m_axis_data_tvalid`.
- **Other:** stay.

Without a handshake, if `stop_on_idle` AND `s_axis_cmd_ready` AND NOT `s_axis_cmd_valid`: request WRITE bit **1** (NACK), go to STOP. Otherwise stay.

**START_WAIT.** If `bus_active`=1, stay. Otherwise request START, set bit_count = 8, go to ADDRESS_1.

**START.** Request START, set bit_count = 8, go to ADDRESS_1.

**ADDRESS_1.** bit_count next = bit_count − 1 (4-bit wrap), in every acting cycle. Based on the current bit_count:
- greater than 1: request WRITE bit `addr_reg[bit_count−2]` (sends bits 6 down to 0), stay;
- equal to 1: request WRITE bit `mode_read`, stay;
- equal to 0: request READ bit, go to ADDRESS_2.

**ADDRESS_2.** `missed_ack` next = `phy_rx_data_reg` (1 means NACK). No PHY request.
- If `mode_read`: bit_count = 8, data = 0, go to READ.
- Otherwise: `s_axis_data_tready` next = 1, go to WRITE_1.

The transfer proceeds even when the ACK was missed.

**WRITE_1.** `s_axis_data_tready` next = 1. If `s_axis_data_tready` AND `s_axis_data_tvalid`: data ← `s_axis_data_tdata`, last ← `s_axis_data_tlast`, bit_count = 8, tready next = 0, go to WRITE_2. Otherwise stay.

**WRITE_2.** bit_count next = bit_count − 1.
- If the current bit_count > 0: request WRITE bit `data_reg[bit_count−1]` (MSB first; the index is always 7..0 in reachable operation), stay.
- Otherwise: request READ bit, go to WRITE_3.

**WRITE_3.** `missed_ack` next = `phy_rx_data_reg`. Then, in priority order:
1. if `mode_write_multiple` AND NOT last: go to WRITE_1;
2. else if `mode_stop`: request STOP, go to IDLE;
3. else go to ACTIVE_WRITE.

**READ.** Every acting cycle: bit_count next = bit_count − 1, and data next = {data_reg[6:0], phy_rx_data_reg}.
- If the current bit_count > 0: request READ bit, stay.
- Otherwise:
  - `m_axis_data_tdata` ← that **new shifted** data value;
  - `m_axis_data_tvalid` next = 1 (overrides the default, and overwrites any unconsumed byte);
  - `m_axis_data_tlast` ← `mode_stop`;
  - if `mode_stop`: request WRITE bit 1 (NACK), go to STOP; else go to ACTIVE_READ.

Starting from bit_count 8, this makes 8 bit reads and 9 shifts. The first shift is of a stale bit that falls off the top.

**STOP.** Request STOP, go to IDLE.

### PHY FSM

Each cycle, the first matching rule applies:
1. **SCL wait flag set:** flag next = `scl_o_reg` AND NOT `scl_i_reg`. PHY state and delay counter hold.
2. **SDA wait flag set:** flag next = `sda_o_reg` AND NOT `sda_i_reg`; hold. Nothing ever sets this flag, so it is always 0.
3. **`delay_reg` > 0:** decrement; hold state.
4. **Otherwise:** execute the current phase (table below).

Anything not listed holds. "D=P" means `delay_reg` ← `prescale`, zero-extended and sampled at that moment. "D=2P" means `delay_reg` ← `prescale`×2 as a full 17-bit value (no truncation). "W" means set the SCL wait flag.

| Phase | Action when executed | Next phase |
|---|---|---|
| IDLE, START requested | `sda_o`←0, `scl_o`←1, D=P | START_1 |
| IDLE, otherwise (other requests ignored) | `sda_o`←1, `scl_o`←1 | IDLE |
| ACTIVE, START (1st priority) | `sda_o`←1, D=P | REPSTART_1 |
| ACTIVE, WRITE bit (2nd) | `sda_o`←tx bit, D=P | WRITE_BIT_1 |
| ACTIVE, READ bit (3rd) | `sda_o`←1, D=P | READ_BIT_1 |
| ACTIVE, STOP (4th) | `sda_o`←0, D=P | STOP_1 |
| ACTIVE, no request | hold | ACTIVE |
| REPSTART_1 | `scl_o`←1, W, D=P | REPSTART_2 |
| REPSTART_2 | `sda_o`←0, D=P | START_1 |
| START_1 | `scl_o`←0, D=P | START_2 |
| START_2 | `bus_control`←1 | ACTIVE |
| WRITE_BIT_1 | `scl_o`←1, W, D=2P | WRITE_BIT_2 |
| WRITE_BIT_2 | `scl_o`←0, D=P | WRITE_BIT_3 |
| WRITE_BIT_3 | none | ACTIVE |
| READ_BIT_1 | `scl_o`←1, W, D=P | READ_BIT_2 |
| READ_BIT_2 | `phy_rx_data_reg`←`sda_i_reg`, D=P | READ_BIT_3 |
| READ_BIT_3 | `scl_o`←0, D=P | READ_BIT_4 |
| READ_BIT_4 | none | ACTIVE |
| STOP_1 | `scl_o`←1, W, D=P | STOP_2 |
| STOP_2 | `sda_o`←1, D=P | STOP_3 |
| STOP_3 | `bus_control`←0 | IDLE |

There is no arbitration-loss detection and no bus-release request.

## Timing

- A phase that loads delay N causes the next phase to execute N+1 cycles later. With W, there is additionally at least one wait cycle before counting begins. That cycle is spent even if SCL already reads high. The flag clears in the first cycle where `scl_i_reg`=1 (or `scl_o_reg`=0), and counting starts the following cycle. A slave holding SCL low stretches this indefinitely.
- With `prescale`=0, each phase takes one cycle, plus the SCL wait cycles.
- When the PHY returns to ACTIVE or IDLE, the transaction FSM acts in that first cycle.
- `s_axis_cmd_ready` rises one cycle after the transaction FSM is first able to act in IDLE, ACTIVE_WRITE or ACTIVE_READ. After reset it is high from the second cycle after `rst` deasserts.
- `s_axis_data_tready` is already high in the first WRITE_1 cycle when entered from ACTIVE_WRITE or ADDRESS_2. When re-entered from WRITE_3 (write multiple), it rises one cycle later.
- `missed_ack` is a one-cycle pulse, in the cycle after ADDRESS_2 or WRITE_3 acts with a sampled 1.
- `m_axis_data_tvalid` stays high until a cycle with `m_axis_data_tready`=1. `tdata` and `tlast` hold otherwise.

## Corner cases

- After a stand-alone stop, or a `stop_on_idle` stop, from ACTIVE_WRITE, `s_axis_cmd_ready` is still 1 for one more cycle while the PHY is already busy. A command offered then appears handshaken but is ignored. The same one-cycle ready can occur after leaving ACTIVE_READ by those routes, if `m_axis_data_tvalid` was 0. Reproduce this exactly.
- In ACTIVE_READ, ready follows the *current* `m_axis_data_tvalid`. So it can be 1 in a cycle where `tvalid` is already 1, and it rises one cycle after `tvalid` drops. `stop_on_idle` depends on the current ready.
- `stop_on_idle` has no effect unless ready is currently 1.
- `prescale` may change at any time. Only the value present at each load matters.
- `bus_active` reflects the sampled pins only, independent of what this module drives. START_WAIT relies on it.

## Submodules

None. The module is self-contained.

## Where it is used

`design/i2c_master_axil.v` (module `i2c_master_axil`) instantiates it as `i2c_master_inst`:
- `clk` and `rst` are the wrapper's clock and reset.
- The command inputs are driven by the wrapper's internal `cmd_*_int` signals, and `s_axis_cmd_ready` returns on `cmd_ready_int`.
- The write data port connects to `data_in_int`, `data_in_valid_int`, `data_in_ready_int` and `data_in_last_int`.
- The read data port connects to the matching `data_out_*_int` signals.
- The I2C pins connect to the wrapper's `i2c_scl_i/o/t` and `i2c_sda_i/o/t`.
- The status outputs go to `busy_int`, `bus_control_int`, `bus_active_int` and `missed_ack_int`.
- `prescale` is driven by the wrapper register `prescale_reg`.
- `stop_on_idle` is tied to 0.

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
