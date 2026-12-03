# Implement `i2c_slave_axil_master` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_slave_axil_master`, removed. `i2c_slave_axil_master.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_slave_axil_master` is used and which submodules you can instantiate (`i2c_slave`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `FILTER_LEN = 4`, `DATA_WIDTH = 32`, `ADDR_WIDTH = 16`, `STRB_WIDTH = 4`, `VALID_ADDR_WIDTH = 14`, `WORD_WIDTH = 4`, `WORD_SIZE = 8`, `WORD_PART_ADDR_WIDTH = 0`, `ADDR_WIDTH_ADJ = 16`, `ADDR_WORD_WIDTH = 2` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_slave_axil_master` is an I2C slave that acts as an AXI4-Lite master, letting an external I2C controller read and write an AXI-Lite address space.

- **I2C write:** the first `ADDR_WORD_WIDTH` bytes (2, MSB first) load an internal address pointer. Further bytes are packed into bus words and written over AXI-Lite. A word is issued when its top byte lane is filled or when the byte marked "last" arrives.
- **I2C read:** the module reads a word from the current address and streams its bytes to the I2C side, starting at the current byte offset.
- **Pointer:** it advances by one bus word after each completed AXI read or write.

All I2C protocol handling is done by the existing `i2c_slave` module. The new logic is a controller FSM between that module's byte streams and the AXI-Lite port.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| FILTER_LEN | 4 | I2C input glitch filter length, passed to `i2c_slave` |
| DATA_WIDTH | 32 | AXI data width |
| ADDR_WIDTH | 16 | AXI address width |
| STRB_WIDTH | 4 | Write strobe width (DATA_WIDTH/8) |
| VALID_ADDR_WIDTH | 14 | Word-address bits (ADDR_WIDTH − log2 STRB_WIDTH) |
| WORD_WIDTH | 4 | Words (lanes) per data bus |
| WORD_SIZE | 8 | Bits per lane |
| WORD_PART_ADDR_WIDTH | 0 | log2(WORD_SIZE/8) |
| ADDR_WIDTH_ADJ | 16 | Internal byte-address pointer width |
| ADDR_WORD_WIDTH | 2 | Number of I2C address bytes |

The derived parameters are already declared in the header. The original also has elaboration-time `$error` checks that the lane configuration is consistent. These have no effect on behaviour.

## Ports

- **Clock and reset:** `clk` (all logic uses the rising edge); `rst` (synchronous, active high).
- **I2C:** `i2c_scl_i`, `i2c_sda_i` are line inputs. `i2c_scl_o`, `i2c_scl_t`, `i2c_sda_o`, `i2c_sda_t` are open-drain output and tristate controls. All six connect directly to `i2c_slave`.
- **AXI-Lite write:** `m_axil_aw*` (address, protection, valid/ready), `m_axil_w*` (data, strobes, valid/ready), `m_axil_b*` (response, valid/ready). `m_axil_bresp` is ignored.
- **AXI-Lite read:** `m_axil_ar*` (address, protection, valid/ready), `m_axil_r*` (data, response, valid/ready). `m_axil_rresp` is ignored.
- **Status:** `busy` means this module's controller FSM is not idle. `bus_addressed` and `bus_active` come directly from `i2c_slave`.
- **Configuration:** `enable` and `device_address` (7-bit slave address) go directly to `i2c_slave`.

## Submodule: `i2c_slave`

Instantiate exactly one, with parameter FILTER_LEN passed through.

| `i2c_slave` port | Connection |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `release_bus` | constant 0 |
| `s_axis_data_tdata` / `tvalid` / `tready` / `tlast` | register `data_in_reg` (8 bits) / register `data_in_valid_reg` / wire `data_in_ready` / constant 0 |
| `m_axis_data_tdata` / `tvalid` / `tready` / `tlast` | wire `data_out` (8 bits) / wire `data_out_valid` / register `data_out_ready_reg` / wire `data_out_last` |
| `scl_i`, `scl_o`, `scl_t`, `sda_i`, `sda_o`, `sda_t` | the corresponding `i2c_*` ports |
| `busy`, `bus_address` | unconnected |
| `bus_addressed`, `bus_active` | ports `bus_addressed`, `bus_active` |
| `enable`, `device_address` | ports of the same name |
| `device_address_mask` | constant 7'h7F |

Here "rx" means the `data_out*` stream (bytes received from I2C) and "tx" means the `data_in*` stream (bytes to send to I2C). An **rx handshake** is `data_out_ready_reg && data_out_valid` in the current cycle.

## Registers

All have power-up initial value 0 (FSM in IDLE). The suggested names help equivalence matching.

**Cleared by `rst`.** Reset overrides everything else for these:
- FSM state `state_reg` (to IDLE)
- `data_in_valid_reg`, `data_out_ready_reg`
- `m_axil_awvalid_reg`, `m_axil_wvalid_reg`, `m_axil_bready_reg`, `m_axil_arvalid_reg`, `m_axil_rready_reg`
- `busy_reg`

**Not affected by `rst`.** These keep following their normal update rules, evaluated from the current state and inputs, **even during a reset cycle**:
- `count_reg` (8 bits): byte index
- `addr_reg` (ADDR_WIDTH_ADJ = 16 bits): byte address pointer
- `data_reg` (DATA_WIDTH bits): word buffer
- `m_axil_wstrb_reg` (STRB_WIDTH bits)
- `data_in_reg` (8 bits)
- `last_cycle_reg` (1 bit)

For example, a reset arriving in the same cycle as an rx handshake in an address or write state still updates `addr_reg`, `data_reg`, `count_reg` and so on, while the state goes to IDLE.

## Outputs

| Output | Value |
|---|---|
| `m_axil_awaddr`, `m_axil_araddr` | both {`addr_reg`[15:2], 2'b00}, combinational from the register |
| `m_axil_awprot`, `m_axil_arprot` | constant 3'b010 |
| `m_axil_wdata` | `data_reg` |
| `m_axil_wstrb` | `m_axil_wstrb_reg` |
| `m_axil_awvalid`, `m_axil_wvalid`, `m_axil_bready`, `m_axil_arvalid`, `m_axil_rready` | the corresponding registers |
| `busy` | `busy_reg`, loaded each cycle with (next state ≠ IDLE), 0 on reset |
| I2C outputs, `bus_addressed`, `bus_active` | from `i2c_slave` |

## Per-cycle default updates

These apply in every state unless a state rule below overrides them:

- `data_in_reg` ← 0 and `data_in_valid_reg` ← 0. A tx valid is therefore always a single-cycle pulse, never held.
- `data_out_ready_reg` ← 0.
- `count_reg`, `addr_reg`, `data_reg`, `m_axil_wstrb_reg` hold.
- `m_axil_awvalid_reg` ← `m_axil_awvalid_reg` AND NOT `m_axil_awready`. `m_axil_wvalid_reg` and `m_axil_arvalid_reg` follow the same rule with their own ready. Each valid is held until accepted, independently of the FSM state.
- `m_axil_bready_reg` ← 0 and `m_axil_rready_reg` ← 0.

Independently of state, on every rx handshake `last_cycle_reg` ← `data_out_last`; otherwise it holds.

## State machine

There are six states: IDLE, ADDRESS, READ_1, READ_2, WRITE_1, WRITE_2. Any unused encoding goes to IDLE with only the default updates.

### IDLE
In priority order:
1. If `data_out_valid`: `count_reg` ← ADDR_WORD_WIDTH − 1 (= 1) and go to ADDRESS. `data_out_ready_reg` is not set by this state.
2. Else if `data_in_ready` and not `data_in_valid_reg`: `m_axil_arvalid_reg` ← 1, `m_axil_rready_reg` ← 1, go to READ_1. `count_reg` is unchanged.
3. Else stay in IDLE.

### ADDRESS
`data_out_ready_reg` ← 1 in every cycle spent in this state, including the cycle that leaves it. Without an rx handshake, stay.

On an rx handshake:
- Byte `count_reg` of `addr_reg` (bits 8·count+7 down to 8·count) ← `data_out`. The first byte is therefore bits 15:8 and the second is bits 7:0.
- If `count_reg` ≠ 0: `count_reg` ← `count_reg` − 1. Go to IDLE if `data_out_last`, else stay in ADDRESS.
- If `count_reg` = 0 (final address byte):
  - `count_reg` ← bits [1:0] of the **new** address, that is `data_out`[1:0], zero-extended.
  - `m_axil_wstrb_reg` ← 0 and `data_reg` ← 0.
  - Go to IDLE if `data_out_last`, else go to WRITE_1.

### READ_1
`m_axil_rready_reg` ← 1 and stay, until `m_axil_rready && m_axil_rvalid`. On that handshake:
- `m_axil_rready_reg` ← 0.
- `data_reg` ← `m_axil_rdata`.
- `addr_reg` ← `addr_reg` + 4 (modulo 2^16; the low two bits are preserved).
- Go to READ_2.

`m_axil_arready` is not required for this transition. `m_axil_arvalid` simply stays high until accepted.

### READ_2
In priority order:
1. If `data_out_valid` or not `bus_addressed`: go to IDLE. `count_reg` is unchanged and no byte is sent.
2. Else if `data_in_ready` and not `data_in_valid_reg`:
   - `data_in_reg` ← byte `count_reg` of `data_reg`, and `data_in_valid_reg` ← 1.
   - If `count_reg` = 3: `count_reg` ← 0 and go to IDLE.
   - Else `count_reg` ← `count_reg` + 1 and stay.
3. Else stay.

### WRITE_1
`data_out_ready_reg` ← 1 in every cycle in this state, including the cycle that leaves it. Without an rx handshake, stay.

On an rx handshake:
- Byte lane `count_reg` of `data_reg` ← `data_out`.
- Bit `count_reg` of `m_axil_wstrb_reg` ← 1. Other bytes and strobes are retained.
- If `count_reg` = 3 or `data_out_last`: `count_reg` ← 0; set `m_axil_awvalid_reg`, `m_axil_wvalid_reg` and `m_axil_bready_reg` to 1; go to WRITE_2.
- Else `count_reg` ← `count_reg` + 1 and stay.

### WRITE_2
`m_axil_bready_reg` ← 1 and stay, until `m_axil_bready && m_axil_bvalid`. On that handshake:
- `data_reg` ← 0 and `m_axil_wstrb_reg` ← 0.
- `addr_reg` ← `addr_reg` + 4.
- `m_axil_bready_reg` ← 0.
- Go to IDLE if `last_cycle_reg` (its current registered value) is 1, else go to WRITE_1.

`count_reg` is unchanged (it is 0).

## Timing and corner cases

- **Residual rx ready:** `data_out_ready_reg` is still 1 in the first cycle after leaving ADDRESS or WRITE_1.
  - In WRITE_1 entered from ADDRESS, a byte can be accepted immediately.
  - In IDLE (after a last address byte) or WRITE_2, a valid byte in that cycle is handshaken by `i2c_slave` and updates `last_cycle_reg`, but its data is not stored.
  - In IDLE, `data_out_valid` still triggers the move to ADDRESS in that cycle.
  - In WRITE_2, if `bvalid` also completes in that cycle, the decision uses the old `last_cycle_reg`.
- **First WRITE_1 cycle after WRITE_2:** `data_out_ready_reg` is 0, so no byte can be accepted until the following cycle.
- **Early B or R response:** `bready` and `rready` are already high in the first cycle of WRITE_2 and READ_1, so a response can complete immediately. This can happen while AW, W or AR are still pending. The pending valid stays high, while `awaddr`/`araddr` and `wdata`/`wstrb` follow the updated or cleared registers.
- **After READ_2 sends the last lane:** in the first IDLE cycle `data_in_valid_reg` is still 1, which blocks a new read in that cycle.
- **Unaligned start:** the first write fills lanes from `address[1:0]` upward, with lower strobes 0. The first read sends bytes from that offset. Later words start at lane 0.
- **Persistence:** `addr_reg` persists across transactions and resets. A read that is abandoned in READ_2 has already advanced the pointer.

## Where it is used

This module is the top of this design configuration, and nothing in the design instantiates it. All of its ports are therefore external. In grading they are driven by random stimulus, with every input including `rst` changing each cycle.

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
