# Implement `i2c_master_wbs_16` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_master_wbs_16`, removed. `i2c_master_wbs_16.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_master_wbs_16` is used and which submodules you can instantiate (`axis_fifo`, `i2c_master`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `DEFAULT_PRESCALE = 1`, `FIXED_PRESCALE = 0`, `CMD_FIFO = 1`, `CMD_FIFO_DEPTH = 32`, `WRITE_FIFO = 1`, `WRITE_FIFO_DEPTH = 32`, `READ_FIFO = 1`, `READ_FIFO_DEPTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_master_wbs_16` is a 16-bit Wishbone slave wrapper around the I2C master core `i2c_master`. A host uses four registers (status, command, data, prescale) to queue I2C commands and write data, read received data, check status and set the clock prescaler. Commands, write data and read data are each buffered in an `axis_fifo`. The wrapper holds only the bus-interface logic, a few holding registers and the sticky flags. All I2C protocol behaviour comes from `i2c_master`.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| DEFAULT_PRESCALE | Initial and reset value of the 16-bit prescale register | 1 |
| FIXED_PRESCALE | If nonzero, bus writes to the prescale register are ignored | 0 |
| CMD_FIFO | If nonzero, instantiate the command FIFO | 1 |
| CMD_FIFO_DEPTH | DEPTH of the command FIFO | 32 |
| WRITE_FIFO | If nonzero, instantiate the write-data FIFO | 1 |
| WRITE_FIFO_DEPTH | DEPTH of the write-data FIFO | 32 |
| READ_FIFO | If nonzero, instantiate the read-data FIFO | 1 |
| READ_FIFO_DEPTH | DEPTH of the read-data FIFO | 32 |

When a FIFO enable is 0, the intended behaviour is a direct wire-through of that stream (data, last, valid forward and ready backward) between the holding registers or host side and `i2c_master`. These configurations are not graded.

## Ports

- **Clock and reset:** `clk` (all logic is rising-edge) and `rst` (synchronous, active high).
- **Wishbone slave:**
  - `wbs_adr_i`: register address.
  - `wbs_dat_i` / `wbs_dat_o`: write and read data.
  - `wbs_we_i`: 1 for write, 0 for read.
  - `wbs_sel_i`: byte lane selects. Bit 0 is bits 7:0, bit 1 is bits 15:8.
  - `wbs_stb_i`, `wbs_cyc_i`: a bus access is active only when both are 1.
  - `wbs_ack_o`: acknowledge.
- **I2C:** `i2c_scl_i`, `i2c_sda_i` are line inputs. `i2c_scl_o`, `i2c_sda_o` are line outputs. `i2c_scl_t`, `i2c_sda_t` are tristate controls. All six connect directly to `i2c_master`.

## Submodules and connections

Reuse the design's `i2c_master` and `axis_fifo`. To help the formal equivalence check, use the instance names and the register and net names given below.

### `i2c_master`, instance `i2c_master_inst` (default parameters)

| `i2c_master` port | Connect to |
|---|---|
| clk, rst | `clk`, `rst` |
| s_axis_cmd_address, _start, _read, _write, _write_multiple, _stop, _valid | command stream output: `cmd_address_int`, `cmd_start_int`, `cmd_read_int`, `cmd_write_int`, `cmd_write_multiple_int`, `cmd_stop_int`, `cmd_valid_int` |
| s_axis_cmd_ready | `cmd_ready_int` |
| s_axis_data_tdata, _tvalid, _tlast | write stream output: `data_in_int`, `data_in_valid_int`, `data_in_last_int` |
| s_axis_data_tready | `data_in_ready_int` |
| m_axis_data_tdata, _tvalid, _tlast | read stream into the read FIFO: `data_out_int`, `data_out_valid_int`, `data_out_last_int` |
| m_axis_data_tready | `data_out_ready_int` |
| scl_i, scl_o, scl_t, sda_i, sda_o, sda_t | the matching `i2c_*` ports |
| busy, bus_control, bus_active, missed_ack | `busy_int`, `bus_control_int`, `bus_active_int`, `missed_ack_int` |
| prescale | `prescale_reg` |
| stop_on_idle | constant 0 |

### FIFOs (`axis_fifo`)

All three use `clk` and `rst`, with KEEP_ENABLE=0, ID_ENABLE=0, DEST_ENABLE=0, USER_ENABLE=0 and FRAME_FIFO=0. All other parameters stay at their defaults. The inputs s_axis_tkeep, tid, tdest and tuser are tied to 0. Unused outputs, including m_axis_tkeep, tid, tdest, tuser and any status outputs, are left unconnected.

Each FIFO sits in its own unlabelled generate-if on its enable parameter, in the order command, write, read.

| Instance | DEPTH | DATA_WIDTH | LAST_ENABLE | Input side (s_axis tdata / tvalid / tready / tlast) | Output side (m_axis tdata / tvalid / tready / tlast) |
|---|---|---|---|---|---|
| `cmd_fifo_inst` | CMD_FIFO_DEPTH | 12 | 0 | command word / `cmd_valid_reg` / `cmd_ready` / constant 0 | command word / `cmd_valid_int` / `cmd_ready_int` / unconnected |
| `write_fifo_inst` | WRITE_FIFO_DEPTH | 8 | 1 | `data_in_reg` / `data_in_valid_reg` / `data_in_ready` / `data_in_last_reg` | `data_in_int` / `data_in_valid_int` / `data_in_ready_int` / `data_in_last_int` |
| `read_fifo_inst` | READ_FIFO_DEPTH | 8 | 1 | `data_out_int` / `data_out_valid_int` / `data_out_ready_int` / `data_out_last_int` | `data_out` / `data_out_valid` / `data_out_ready_reg` / `data_out_last` |

The 12-bit command word, from MSB to LSB, is: address[6:0] (bits 11:5), start (4), read (3), write (2), write_multiple (1), stop (0). The input side is built from the `cmd_*_reg` registers, and the output side splits into the `cmd_*_int` nets in the same order.

## Behaviour

### Outputs

- `wbs_dat_o` is the 16-bit register `wbs_dat_o_reg`.
- `wbs_ack_o` is the register `wbs_ack_o_reg`.
- The I2C outputs come straight from `i2c_master`.

### Registers

| Register | Initial value | Reset by `rst`? |
|---|---|---|
| `wbs_dat_o_reg` [15:0] | 0 | **no** |
| `wbs_ack_o_reg` | 0 | yes, to 0 |
| `cmd_address_reg` [6:0] | 0 | **no** |
| `cmd_start_reg`, `cmd_read_reg`, `cmd_write_reg`, `cmd_write_multiple_reg`, `cmd_stop_reg` | 0 | **no** |
| `cmd_valid_reg` | 0 | yes, to 0 |
| `data_in_reg` [7:0], `data_in_last_reg` | 0 | **no** |
| `data_in_valid_reg` | 0 | yes, to 0 |
| `data_out_ready_reg` | 0 | yes, to 0 |
| `prescale_reg` [15:0] | DEFAULT_PRESCALE | yes, to DEFAULT_PRESCALE |
| `missed_ack_reg` | 0 | yes, to 0 |
| `cmd_fifo_overflow_reg` | 0 | yes, to 0 |
| `write_fifo_overflow_reg` | 0 | yes, to 0 |

Reset overrides all other updates, but only for the registers marked "yes". The registers marked "no" keep following the rules below while `rst` is high. For example, a bus write during reset still updates the command fields and data holding registers, and a read during reset still loads `wbs_dat_o_reg`.

### Default next values (every cycle unless overridden below)

- `wbs_dat_o_reg`: 0.
- `wbs_ack_o_reg`: 0.
- `data_out_ready_reg`: 0.
- `cmd_valid_reg`: `cmd_valid_reg AND NOT cmd_ready`.
- `data_in_valid_reg`: `data_in_valid_reg AND NOT data_in_ready`.
- `missed_ack_reg`: `missed_ack_reg OR missed_ack_int`.
- All other registers hold.

### Bus access (`wbs_cyc_i AND wbs_stb_i`)

For every address, read or write, the next `wbs_ack_o_reg` is `NOT wbs_ack_o_reg`. Below, "ack" means the current value of `wbs_ack_o_reg`. All 3 address bits are decoded, and only values 0, 2, 4 and 6 have effects. Addresses 1, 3, 5 and 7 only acknowledge, and reads of them return 0.

Unless stated otherwise, the write actions below happen in **every** cycle in which the write is presented, whether ack is 0 or 1.

#### Write, address 0 (status)

- If `sel[0]` and `dat[3]`: next `missed_ack_reg` = `missed_ack_int`. This clears the flag, but a simultaneous new pulse keeps it set.
- If `sel[1]` and `dat[10]`: clear `cmd_fifo_overflow_reg`.
- If `sel[1]` and `dat[13]`: clear `write_fifo_overflow_reg`.

#### Write, address 2 (command)

- If `sel[0]`: `cmd_address_reg` loads `dat[6:0]`.
- If `sel[1]`:
  - `cmd_start_reg`, `cmd_read_reg`, `cmd_write_reg`, `cmd_write_multiple_reg` and `cmd_stop_reg` load `dat[8]`, `dat[9]`, `dat[10]`, `dat[11]` and `dat[12]` respectively.
  - Next `cmd_valid_reg` = `NOT ack AND (dat[8] | dat[9] | dat[10] | dat[11] | dat[12])`. This **replaces** the default. So with ack=1, or with all five bits 0, a still-pending valid is cleared.
  - `cmd_fifo_overflow_reg` is set if that new valid value is 1 and `cmd_ready` is currently 0. Otherwise it holds.
- Without `sel[1]`, the command flags hold and `cmd_valid_reg` follows the default.
- No combination of command bits is filtered here (for example, read together with write is passed through).

#### Write, address 4 (data)

Only if `sel[0]`:

- `data_in_reg` loads `dat[7:0]`.
- `data_in_last_reg` loads `dat[9]` if `sel[1]`, else 0.
- Next `data_in_valid_reg` = `NOT ack`. This replaces the default, so ack=1 clears a pending valid.
- `write_fifo_overflow_reg` is set if `data_in_ready` is 0. This is **not** qualified by ack.

`dat[8]` and `dat[15:10]` are ignored. A write with `sel` = 2'b10 or 2'b00 changes no data state.

#### Write, address 6 (prescale), only if FIXED_PRESCALE = 0

| `sel` | Next `prescale_reg` |
|---|---|
| 00 | hold |
| 01 | bits 15:8 hold, bits 7:0 = `dat[7:0]` |
| 10 or 11 | all 16 bits = `dat[15:0]` (`sel[1]` writes the whole word) |

#### Reads

Next `wbs_dat_o_reg` depends on the address, using current-cycle values. It does not depend on `sel` or ack.

**Address 0 (status):**

| Bit | Value |
|---|---|
| 0 | `busy_int` |
| 1 | `bus_control_int` |
| 2 | `bus_active_int` |
| 3 | `missed_ack_reg` |
| 7:4 | 0 |
| 8 | command FIFO empty = NOT `cmd_valid_int` |
| 9 | command FIFO full = NOT `cmd_ready` |
| 10 | `cmd_fifo_overflow_reg` |
| 11 | write FIFO empty = NOT `data_in_valid_int` |
| 12 | write FIFO full = NOT `data_in_ready` |
| 13 | `write_fifo_overflow_reg` |
| 14 | read FIFO empty = NOT `data_out_valid` |
| 15 | read FIFO full = NOT `data_out_ready_int` |

**Address 2 (command):** bits 6:0 = `cmd_address_reg`, bit 7 = 0, bits 8..12 = start, read, write, write_multiple, stop registers, bits 15:13 = 0.

**Address 4 (data):** bits 7:0 = `data_out`, bit 8 = `data_out_valid`, bit 9 = `data_out_last`, bits 15:10 = 0. `data_out` and `data_out_last` are passed through even when not valid. In addition, if `sel[0]`, next `data_out_ready_reg` = `NOT ack AND data_out_valid`.

**Address 6:** `prescale_reg`.

Reads have no other side effects; in particular, they clear no flags. Reads of any address follow the default rules for the valid, flag and holding registers. Write cycles and idle cycles load 0 into `wbs_dat_o_reg`.

## Timing and handshakes

- An access presented in cycle N with ack=0 produces `wbs_ack_o`=1 and, for reads, valid `wbs_dat_o` in cycle N+1.
- If `cyc` and `stb` stay high, ack alternates 0, 1, 0, 1. If either drops, ack is 0 in the next cycle. A new access that starts while ack happens to be 1 gets next ack = 0.
- **Command or data push:** the valid register goes high in cycle N+1 and the FIFO accepts it in any cycle where its ready is high. If not ready, valid stays high until accepted, unless a later command write with `sel[1]` (or data write with `sel[0]`) overrides it as described above. A new write with ack=0 overwrites the holding registers and re-asserts valid.
- If the master still presents the write in the ack cycle N+1, the FIFO sees the values registered at the end of cycle N in that cycle. The valid register then goes low in N+2 whether or not the item was accepted.
- **Read pop:** a data read in cycle N (ack=0, `sel[0]`, valid data) captures the head word into `wbs_dat_o`. `data_out_ready_reg` is high during N+1, and the read FIFO consumes the word at the end of that cycle. It is high for one cycle per such event.
- **Missed ACK:** a `missed_ack_int` pulse in cycle N makes `missed_ack_reg` 1 from N+1 until it is cleared by a status write or by reset.

## Corner cases

- Overflow flags are sticky. Clearing happens only through status writes (address 0) or reset. The set and clear conditions are on different addresses, so they never coincide.
- A data write in the ack cycle with a full write FIFO still sets the write overflow flag. A command write in the ack cycle never sets the command overflow flag.
- `cmd_ready` and `data_in_ready` are the FIFO input-side readys. The "full" status bits and the overflow logic use these. The "empty" bits for the command and write FIFOs use the FIFO output-side valids.
- `stb` without `cyc`, or `cyc` without `stb`, is idle.

## Where it is used

`i2c_master_wbs_16` is the top module of this design configuration, and no other module instantiates it. All its inputs, including `rst`, the Wishbone signals and the I2C line inputs, are driven externally. In grading they are randomized every cycle, so no Wishbone protocol compliance or I2C bus behaviour may be assumed.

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
