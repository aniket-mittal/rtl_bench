# Implement `i2c_master_axil` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_master_axil`, removed. `i2c_master_axil.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_master_axil` is used and which submodules you can instantiate (`axis_fifo`, `i2c_master`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `DEFAULT_PRESCALE = 1`, `FIXED_PRESCALE = 0`, `CMD_FIFO = 1`, `CMD_FIFO_DEPTH = 32`, `WRITE_FIFO = 1`, `WRITE_FIFO_DEPTH = 32`, `READ_FIFO = 1`, `READ_FIFO_DEPTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_master_axil` is an AXI4-Lite slave that exposes an I2C master through four 32-bit registers (status, command, data, prescale). It is a register front end around the existing `i2c_master` core, with optional FIFOs for commands (host to core), write data (host to core) and read data (core to host).

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `DEFAULT_PRESCALE` | Initial and reset value of the 16-bit prescale register | 1 |
| `FIXED_PRESCALE` | If nonzero, host writes cannot change the prescale register | 0 |
| `CMD_FIFO` | Insert a command FIFO | 1 |
| `CMD_FIFO_DEPTH` | `DEPTH` of the command FIFO | 32 |
| `WRITE_FIFO` | Insert a write-data FIFO | 1 |
| `WRITE_FIFO_DEPTH` | `DEPTH` of the write-data FIFO | 32 |
| `READ_FIFO` | Insert a read-data FIFO | 1 |
| `READ_FIFO_DEPTH` | `DEPTH` of the read-data FIFO | 32 |

When a FIFO is disabled, the corresponding valid, ready and payload signals connect straight between the host-side registers and the core. Only the enabled configuration is graded. The original's `WRITE_FIFO = 0` branch is defective, so it is not a useful reference.

## Ports

- **Clock and reset:** `clk` is the single clock (rising edge). `rst` is a synchronous, active-high reset.
- **AXI4-Lite write address:** `s_axil_awaddr`, `s_axil_awprot` (ignored), `s_axil_awvalid`, `s_axil_awready`.
- **Write data:** `s_axil_wdata`, `s_axil_wstrb`, `s_axil_wvalid`, `s_axil_wready`.
- **Write response:** `s_axil_bresp` (constant 0), `s_axil_bvalid`, `s_axil_bready`.
- **Read address:** `s_axil_araddr`, `s_axil_arprot` (ignored), `s_axil_arvalid`, `s_axil_arready`.
- **Read data:** `s_axil_rdata`, `s_axil_rresp` (constant 0), `s_axil_rvalid`, `s_axil_rready`.
- **I2C:** `i2c_scl_i` and `i2c_sda_i` are line inputs. `i2c_scl_o`, `i2c_scl_t`, `i2c_sda_o` and `i2c_sda_t` are line outputs and tristate controls. All six connect directly to the `i2c_master` core.

## Submodules

Reuse the existing modules. For the closest match in formal equivalence, use the instance and register names given in this document.

### `i2c_master`, instance `i2c_master_inst` (no parameter overrides)

| Core port(s) | Connected to |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `s_axis_cmd_address`, `_start`, `_read`, `_write`, `_write_multiple`, `_stop`, `_valid` | Command FIFO output (payload and valid) |
| `s_axis_cmd_ready` | Drives the command FIFO output ready |
| `s_axis_data_tdata`, `_tvalid`, `_tlast` | Write FIFO output |
| `s_axis_data_tready` | Drives the write FIFO output ready |
| `m_axis_data_tdata`, `_tvalid`, `_tlast` | Read FIFO input |
| `m_axis_data_tready` | Read FIFO input ready |
| `scl_i`, `scl_o`, `scl_t`, `sda_i`, `sda_o`, `sda_t` | The corresponding `i2c_*` ports |
| `busy`, `bus_control`, `bus_active`, `missed_ack` | Internal status signals |
| `prescale` | `prescale_reg` |
| `stop_on_idle` | Constant 0 |

### `axis_fifo`, three instances

All three set `KEEP_ENABLE`=0, `ID_ENABLE`=0, `DEST_ENABLE`=0, `USER_ENABLE`=0 and `FRAME_FIFO`=0. All other unlisted parameters stay at their defaults. All use `clk` and `rst`. The `tkeep`, `tid`, `tdest` and `tuser` inputs are tied to 0, and the unused outputs are left open.

| Instance | `DEPTH` | `DATA_WIDTH` | `LAST_ENABLE` | Input side (`s_axis`) | Output side (`m_axis`) |
|---|---|---|---|---|---|
| `cmd_fifo_inst` | `CMD_FIFO_DEPTH` | 12 | 0 | Data from the command registers, valid = `cmd_valid_reg`, ready = `cmd_ready`, `tlast` = 0 | To the core command port |
| `write_fifo_inst` | `WRITE_FIFO_DEPTH` | 8 | 1 | `data_in_reg`, valid = `data_in_valid_reg`, last = `data_in_last_reg`, ready = `data_in_ready` | To the core write-data port |
| `read_fifo_inst` | `READ_FIFO_DEPTH` | 8 | 1 | From the core read-data port | `data_out`, `data_out_valid`, `data_out_last`; ready = `data_out_ready_reg` |

The 12-bit command word, MSB first, is: `cmd_address_reg[6:0]`, `cmd_start_reg`, `cmd_read_reg`, `cmd_write_reg`, `cmd_write_multiple_reg`, `cmd_stop_reg` (stop is bit 0). The FIFO output is unpacked in the same order.

## Behaviour

### State

All AXI handshake outputs and `s_axil_rdata` are driven directly from registers. Every register has a power-up initial value of 0, except `prescale_reg`, which starts at `DEFAULT_PRESCALE`.

| Register | Width | Value when `rst` is high at a clock edge |
|---|---|---|
| `s_axil_awready_reg`, `s_axil_wready_reg`, `s_axil_bvalid_reg` | 1 each | 0 |
| `s_axil_arready_reg`, `s_axil_rvalid_reg` | 1 each | 0 |
| `cmd_valid_reg`, `data_in_valid_reg`, `data_out_ready_reg` | 1 each | 0 |
| `prescale_reg` | 16 | `DEFAULT_PRESCALE` |
| `missed_ack_reg`, `cmd_fifo_overflow_reg`, `write_fifo_overflow_reg` | 1 each | 0 |
| `s_axil_rdata_reg` | 32 | **Not reset** |
| `cmd_address_reg` | 7 | **Not reset** |
| `cmd_start_reg`, `cmd_read_reg`, `cmd_write_reg`, `cmd_write_multiple_reg`, `cmd_stop_reg` | 1 each | **Not reset** |
| `data_in_reg` | 8 | **Not reset** |
| `data_in_last_reg` | 1 | **Not reset** |

The registers marked "Not reset" follow their normal update rules even while `rst` is high. The access decode below does not look at `rst`, so a write or read presented during reset still updates them. It is evaluated using the current register values.

### Access strobes (combinational, from current values)

- **Write accept (W)** = `s_axil_awvalid` AND `s_axil_wvalid` AND NOT `s_axil_bvalid_reg`.
- **Read accept (R)** = `s_axil_arvalid` AND NOT `s_axil_rvalid_reg`.

W and R are independent and may occur in the same cycle. The register is selected only by address bits [3:2]; bits [1:0] are ignored. Selector 0 is status, 1 is command, 2 is data, 3 is prescale.

### Handshake registers (next value)

- `awready` and `wready`: equal to W, so each is a one-cycle pulse.
- `bvalid`: 1 if W; otherwise `bvalid` AND NOT `s_axil_bready`.
- `arready`: equal to R.
- `rvalid`: 1 if R; otherwise `rvalid` AND NOT `s_axil_rready`.
- `rdata`: loaded with the read value (below) if R; otherwise held.

### Default updates, applied every cycle unless a write overrides them

- `cmd_valid_reg` becomes `cmd_valid_reg` AND NOT `cmd_ready`.
- `data_in_valid_reg` becomes `data_in_valid_reg` AND NOT `data_in_ready`.
- `data_out_ready_reg` becomes 0, except on a data-register read.
- `missed_ack_reg` becomes `missed_ack_reg` OR the core's `missed_ack`.
- All command fields, `data_in_reg`, `data_in_last_reg`, `prescale_reg` and both overflow flags hold.

### Writes (only when W)

`s_axil_wdata[31:16]` and `s_axil_wstrb[3:2]` have no effect.

**Status (selector 0)**
- If `wstrb[0]` and `wdata[3]`: `missed_ack_reg` becomes the core's current `missed_ack`. The old sticky value is cleared, but a simultaneous new pulse is kept.
- If `wstrb[1]` and `wdata[10]`: `cmd_fifo_overflow_reg` becomes 0.
- If `wstrb[1]` and `wdata[13]`: `write_fifo_overflow_reg` becomes 0.

**Command (selector 1)**
- If `wstrb[0]`: `cmd_address_reg` takes `wdata[6:0]`.
- If `wstrb[1]`:
  - start, read, write, write_multiple and stop take `wdata[8]`, `[9]`, `[10]`, `[11]` and `[12]` respectively.
  - `cmd_valid_reg` becomes the OR of `wdata[12:8]`. This overrides the default, so writing all zeros cancels a still-pending command.
  - `cmd_fifo_overflow_reg` is set (OR-ed with its old value) if that OR is 1 and `cmd_ready` is 0 in this cycle.
- With only `wstrb[0]`, the command flags are unchanged and `cmd_valid_reg` follows the default. No new command is issued, but the address of a pending one changes.
- No combination of command bits is filtered here, including read together with write.

**Data (selector 2)**
- Only if `wstrb[0]`:
  - `data_in_reg` takes `wdata[7:0]`.
  - `data_in_last_reg` takes `wdata[9]` if `wstrb[1]` is also set, else 0.
  - `data_in_valid_reg` becomes 1.
  - `write_fifo_overflow_reg` is set (OR-ed with its old value) if `data_in_ready` is 0 in this cycle.
- `wstrb[1]` without `wstrb[0]` does nothing.

**Prescale (selector 3)**
- Only if `FIXED_PRESCALE` is 0: `wstrb[0]` loads `prescale_reg[7:0]` from `wdata[7:0]`, and `wstrb[1]` loads `prescale_reg[15:8]` from `wdata[15:8]`. Each byte is independent.

### Read values (captured into `s_axil_rdata_reg` when R)

All unlisted bits are 0. All sources are the values in the accepting cycle, before any simultaneous write takes effect.

**Status (selector 0)**

| Bit | Value |
|---|---|
| 0 | core `busy` |
| 1 | core `bus_control` |
| 2 | core `bus_active` |
| 3 | `missed_ack_reg` (the register only, not the live pulse) |
| 7:4 | 0 |
| 8 | command FIFO empty: NOT command FIFO output valid |
| 9 | command FIFO full: NOT `cmd_ready` |
| 10 | `cmd_fifo_overflow_reg` |
| 11 | write FIFO empty: NOT write FIFO output valid |
| 12 | write FIFO full: NOT `data_in_ready` |
| 13 | `write_fifo_overflow_reg` |
| 14 | read FIFO empty: NOT `data_out_valid` |
| 15 | read FIFO full: NOT read FIFO input ready (the ready seen by the core) |
| 31:16 | 0 |

**Command (selector 1):** [6:0] `cmd_address_reg`, [7] 0, [8] start, [9] read, [10] write, [11] write_multiple, [12] stop (all from the registers), [31:13] 0.

**Data (selector 2):** [7:0] `data_out`, [8] `data_out_valid`, [9] `data_out_last`, [31:10] 0. `data_out` and `data_out_last` are passed through even when `data_out_valid` is 0. In the same cycle, the next value of `data_out_ready_reg` is `data_out_valid`.

**Prescale (selector 3):** `prescale_reg`, zero-extended to 32 bits.

## Timing

- **Write:** register effects, `awready`, `wready` and `bvalid` all appear in the cycle after W. Address and data must be valid together; neither channel is accepted alone.
- **Back-to-back writes:** W is blocked while `bvalid` is high, including the cycle in which `bready` completes the response. The maximum rate is therefore one write every two cycles. Reads behave the same way with `rvalid` and `rready`.
- **Command or data push:** the valid register rises the cycle after the write. It stays high, with its payload, until a cycle in which the FIFO input ready is high, then drops (unless a new write sets it again).
- **Read-data pop:** a data read with `data_out_valid` high makes `data_out_ready_reg` high for exactly the following cycle, which consumes that word from the read FIFO. A read with `data_out_valid` low pops nothing.
- **Missed ack:** a core pulse is visible in `missed_ack_reg` from the next cycle and stays until cleared or reset.

## Corner cases

- A write while a previous command or data word is still pending (FIFO full) overwrites the holding registers. The overflow flag is set as described above, based only on ready being low in that cycle.
- Overflow flags are set only by writes. A clear (status register) and a set (command or data register) cannot happen in the same cycle, because there is one write address.
- `rdata` holds its last value after `rvalid` falls, and is not cleared by reset.
- `bvalid` and `rvalid` stay high indefinitely while the matching ready is low, until reset.
- During reset, the reset values take priority over any simultaneous access for the reset registers only.

## Where it is used

`i2c_master_axil` is the top module of this design configuration. No other module instantiates it, so its ports are driven directly by the external environment: an AXI4-Lite host and the I2C pins.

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
