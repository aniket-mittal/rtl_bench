# Implement `i2c_slave_wbm` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_slave_wbm`, removed. `i2c_slave_wbm.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_slave_wbm` is used and which submodules you can instantiate (`i2c_slave`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `FILTER_LEN = 4`, `WB_DATA_WIDTH = 32`, `WB_ADDR_WIDTH = 32`, `WB_SELECT_WIDTH = 4`, `WB_VALID_ADDR_WIDTH = 30`, `WB_WORD_WIDTH = 4`, `WB_WORD_SIZE = 8`, `WORD_PART_ADDR_WIDTH = 0`, `ADDR_WIDTH_ADJ = 32`, `ADDR_WORD_WIDTH = 4` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_slave_wbm` is an I2C slave that acts as a Wishbone bus master, letting an external I2C controller read and write a Wishbone address space. It wraps the byte-level `i2c_slave` module and adds a state machine, an address pointer, a word assembly/disassembly buffer and Wishbone control.

- **I2C write:** the first 4 bytes (MSB first) load the address pointer. Later bytes are packed into 32-bit words and written to Wishbone.
- **I2C read:** a Wishbone word is fetched and handed to the I2C slave byte by byte, starting at the current byte offset.
- The address pointer advances by one bus word (4) after every completed Wishbone cycle.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| FILTER_LEN | 4 | Input glitch filter length, passed to `i2c_slave` |
| WB_DATA_WIDTH | 32 | Wishbone data width |
| WB_ADDR_WIDTH | 32 | Wishbone address width |
| WB_SELECT_WIDTH | 4 | Number of byte-select lines |
| WB_VALID_ADDR_WIDTH | 30 | Address bits above the in-word offset |
| WB_WORD_WIDTH | 4 | Words per data bus |
| WB_WORD_SIZE | 8 | Bits per word |
| WORD_PART_ADDR_WIDTH | 0 | Byte-address bits within a word |
| ADDR_WIDTH_ADJ | 32 | Width of the internal byte-address register |
| ADDR_WORD_WIDTH | 4 | Number of address bytes sent over I2C |

The original also has simulation-only elaboration checks on the width relationships. They have no hardware effect.

## Ports

**Clock and reset:** `clk` (all logic is on the rising edge); `rst` (synchronous, active high).

**I2C:** `i2c_scl_i` and `i2c_sda_i` are the line inputs. `i2c_scl_o`, `i2c_scl_t`, `i2c_sda_o` and `i2c_sda_t` are the open-drain outputs and tristate controls. All six connect straight to `i2c_slave`.

**Wishbone master:**
- `wb_adr_o`: address
- `wb_dat_i`: read data
- `wb_dat_o`: write data
- `wb_we_o`: write enable
- `wb_sel_o`: byte selects
- `wb_stb_o`: strobe
- `wb_cyc_o`: cycle
- `wb_ack_i`: acknowledge
- `wb_err_i`: error, which terminates a cycle exactly like acknowledge

**Status:** `busy` means this module's state machine is not idle. `bus_addressed` and `bus_active` come directly from `i2c_slave`.

**Configuration:** `enable` and `device_address` (7 bits) go directly to `i2c_slave`.

## Submodules

Instantiate `i2c_slave` once (instance name `i2c_slave_inst`), with parameter FILTER_LEN passed through.

| `i2c_slave` port | Connection |
|---|---|
| clk, rst | `clk`, `rst` |
| release_bus | constant 0 |
| s_axis_data_tdata | register `data_in_reg` (8 bits) |
| s_axis_data_tvalid | register `data_in_valid_reg` |
| s_axis_data_tready | internal wire `data_in_ready` |
| s_axis_data_tlast | constant 0 |
| m_axis_data_tdata | internal wire `data_out` (8 bits) |
| m_axis_data_tvalid | internal wire `data_out_valid` |
| m_axis_data_tready | register `data_out_ready_reg` |
| m_axis_data_tlast | internal wire `data_out_last` |
| scl_i, scl_o, scl_t, sda_i, sda_o, sda_t | the matching `i2c_*` ports |
| busy, bus_address | left unconnected (this `busy` is **not** the module's `busy`) |
| bus_addressed, bus_active | the matching output ports |
| enable, device_address | the matching input ports |
| device_address_mask | constant 7'h7F |

In the names above, "data_out" is the stream **from** the I2C slave (bytes received over I2C), and "data_in" is the stream **to** it (bytes to transmit).

## Behaviour

### Registers

Using these names is recommended, as it helps equivalence matching. All registers have a power-up (declaration initial) value of 0, and the state starts in IDLE.

| Register | Width | Cleared by `rst`? |
|---|---|---|
| `state_reg` | 3 | yes, to IDLE |
| `data_in_valid_reg` | 1 | yes, to 0 |
| `data_out_ready_reg` | 1 | yes, to 0 |
| `wb_stb_o_reg` | 1 | yes, to 0 |
| `wb_cyc_o_reg` | 1 | yes, to 0 |
| `busy_reg` | 1 | yes, to 0 |
| `count_reg` | 8 | **no** |
| `last_cycle_reg` | 1 | **no** |
| `addr_reg` | 32 | **no** |
| `data_reg` | 32 | **no** |
| `wb_we_o_reg` | 1 | **no** |
| `wb_sel_o_reg` | 4 | **no** |
| `data_in_reg` | 8 | **no** |

Registers marked "no" keep following their normal next-value logic, based on the current state and inputs, even in cycles where `rst` is high. Reset only overrides the six registers marked "yes".

### Outputs

All module-owned outputs come directly from registers, with no combinational path from inputs:

- `wb_adr_o` = bits [31:2] of `addr_reg`, with the two LSBs forced to 0.
- `wb_dat_o` = `data_reg`.
- `wb_we_o`, `wb_sel_o`, `wb_stb_o`, `wb_cyc_o` and `busy` are their registers.

The I2C outputs, `bus_addressed` and `bus_active` come from the submodule.

`busy_reg` loads 1 when the next state (as chosen by the state machine) is not IDLE, otherwise 0. Reset forces it to 0.

### Handshake and last flag

Define **rx_hs** = `data_out_ready_reg` AND `data_out_valid`, using the registered ready.

In every state, and also during reset, `last_cycle_reg` loads `data_out_last` when rx_hs is true. Otherwise it holds.

### Per-cycle defaults

Unless a state says otherwise, each clock edge applies:

- `count_reg`, `addr_reg`, `data_reg`, `wb_we_o_reg` and `wb_sel_o_reg` hold.
- `data_in_reg`, `data_in_valid_reg`, `data_out_ready_reg`, `wb_stb_o_reg` and `wb_cyc_o_reg` load 0.

Define **tx_ok** = `data_in_ready` AND NOT `data_in_valid_reg`.

### State machine

There are six states: IDLE, ADDRESS, READ_1, READ_2, WRITE_1 and WRITE_2. The original encodes them 0 to 5 in that order in 3 bits. The encoding is not visible at any output. The two unused codes (6, 7) apply only the defaults and go to IDLE.

**IDLE.** `wb_we_o_reg` loads 0. In priority order:
1. If `data_out_valid`: `count` ← 3, go to ADDRESS. Ready is not raised by this transition.
2. Else if tx_ok: `cyc` ← 1, `stb` ← 1, `sel` ← 4'b1111, go to READ_1.
3. Else stay in IDLE.

**ADDRESS.** `data_out_ready_reg` ← 1 in every cycle spent in this state, including the cycle that leaves it. Without rx_hs, stay. With rx_hs:
- Byte lane `count` of `addr_reg` (bits 8·count+7 : 8·count) ← `data_out`. The other lanes hold.
- If `count` ≠ 0: `count` ← `count` − 1. Go to IDLE if `data_out_last`, else stay in ADDRESS.
- If `count` = 0 (final address byte):
  - `count` ← bits [1:0] of the **updated** address, which is `data_out[1:0]`, zero-extended.
  - `sel` ← 0 and `data_reg` ← 0.
  - Go to IDLE if `data_out_last`, else WRITE_1.

**READ_1** (waiting for the Wishbone read). `cyc` ← 1 and `stb` ← 1. If `wb_ack_i` OR `wb_err_i`:
- `data_reg` ← `wb_dat_i` (captured even on error).
- `addr_reg` ← `addr_reg` + 4.
- `cyc`, `stb` ← 0 and `sel` ← 0.
- Go to READ_2.

Otherwise stay. `count` is unchanged throughout.

**READ_2** (sending bytes to I2C). In priority order:
1. If `data_out_valid` OR NOT `bus_addressed`: go to IDLE. Nothing is sent and `count` holds.
2. Else if tx_ok:
   - `data_in_reg` ← byte lane `count` of `data_reg`, and `data_in_valid_reg` ← 1.
   - If `count` = 3: `count` ← 0, go to IDLE.
   - Else `count` ← `count` + 1, stay.
3. Else stay.

**WRITE_1** (collecting write bytes). `data_out_ready_reg` ← 1 in every cycle in this state, including the cycle that leaves it. Without rx_hs, stay. With rx_hs:
- Byte lane `count` of `data_reg` ← `data_out`.
- Bit `count` of `wb_sel_o_reg` is set. The other bits hold.
- If `count` = 3 OR `data_out_last`: `count` ← 0, `we` ← 1, `cyc` ← 1, `stb` ← 1, go to WRITE_2.
- Else `count` ← `count` + 1, stay.

No other condition leaves WRITE_1 (apart from reset). `bus_addressed` is not examined.

**WRITE_2** (waiting for the Wishbone write). `cyc` ← 1 and `stb` ← 1. If `wb_ack_i` OR `wb_err_i`:
- `data_reg` ← 0.
- `addr_reg` ← `addr_reg` + 4.
- `cyc`, `stb` ← 0 and `sel` ← 0.
- Go to IDLE if `last_cycle_reg` (its value before this edge) is 1, else WRITE_1.

Otherwise stay.

### Counter indexing

`count_reg` is a full 8-bit register. Its comparisons with 0 and 3 use all 8 bits, and increment and decrement are modulo 256. In reachable operation it stays within 0 to 3. If it were larger, a byte-lane write into `addr_reg` or `data_reg`, or a select-bit set, would have no effect (it must not alias onto a low lane).

## Timing

- `cyc` and `stb` rise together on the edge entering READ_1 or WRITE_2. They fall on the edge where ack or err is sampled. An ack in the first cycle with `stb` high gives a one-cycle strobe.
- Read data and the incremented address are visible the cycle after ack. `wb_adr_o` therefore shows the next word immediately after a cycle completes.
- `data_in_valid_reg` is a one-cycle pulse, issued without holding for acceptance. The NOT-valid term in tx_ok means there are never two pulses in consecutive cycles. `data_in_reg` returns to 0 the following cycle.
- `data_out_ready_reg` is first high in the second cycle of ADDRESS. It remains high for one cycle after leaving ADDRESS or WRITE_1.
- `busy` changes on the same edge as the state.

## Corner cases

- In the first cycle of WRITE_2, ready is still high. If `data_out_valid` is high then, rx_hs occurs: `last_cycle_reg` updates, but the byte is not stored. The same lingering ready can update `last_cycle_reg` in the first IDLE cycle after ADDRESS or WRITE_1.
- After a write completes and returns to WRITE_1, `wb_we_o` **stays 1** until an IDLE cycle clears it. When going to IDLE, it falls one edge after entering IDLE. READ_1 and READ_2 never modify it.
- `sel` keeps its value on returning to IDLE through paths that do not clear it. A read started from IDLE sets it to all ones.
- A short write (`data_out_last` before 4 bytes) writes only the lanes collected, with the others 0 in `data_reg` (it was cleared beforehand). An unaligned start address begins at lane addr[1:0].
- `data_out_last` before the fourth address byte leaves `addr_reg` partly updated and returns to IDLE.
- The low two bits of `addr_reg` are preserved by the +4 increments but never appear on `wb_adr_o`. The address wraps modulo 2^32.
- After an aborted READ_2, the nonzero `count` is retained, so a following read (without a new address phase) starts at that lane of the newly fetched word.
- Reset during a Wishbone cycle drops `cyc` and `stb` on that edge. Other updates computed for that edge (for example an ack-driven address increment or data capture) still happen in the non-reset registers.
- `wb_ack_i` and `wb_err_i` are ignored outside READ_1 and WRITE_2.

## Where it is used

`i2c_slave_wbm` is the top module of this design configuration, and no other module instantiates it. All its ports are driven or observed externally: the I2C pins by the bus (or testbench), the Wishbone signals by a Wishbone slave, and `enable` and `device_address` as external configuration. In grading, every input, including `rst`, is random each cycle, so no protocol assumptions may be relied on.

---

## Files

Edit: `i2c_slave_wbm.v`. Only these files are graded.
Read-only (restored before grading): `design/i2c_slave.v`.

## Interface of `i2c_slave_wbm`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `i2c_scl_i` | in | 1 |  |
| `i2c_sda_i` | in | 1 |  |
| `wb_dat_i` | in | 32 |  |
| `wb_ack_i` | in | 1 |  |
| `wb_err_i` | in | 1 |  |
| `enable` | in | 1 |  |
| `device_address` | in | 7 |  |
| `i2c_scl_o` | out | 1 | |
| `i2c_scl_t` | out | 1 | |
| `i2c_sda_o` | out | 1 | |
| `i2c_sda_t` | out | 1 | |
| `wb_adr_o` | out | 32 | |
| `wb_dat_o` | out | 32 | |
| `wb_we_o` | out | 1 | |
| `wb_sel_o` | out | 4 | |
| `wb_stb_o` | out | 1 | |
| `wb_cyc_o` | out | 1 | |
| `busy` | out | 1 | |
| `bus_addressed` | out | 1 | |
| `bus_active` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v i2c_slave_wbm.v design/i2c_slave.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
