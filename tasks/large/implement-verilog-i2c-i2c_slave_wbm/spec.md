# Implement `i2c_slave_wbm` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `i2c_slave_wbm`, removed. `i2c_slave_wbm.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `i2c_slave_wbm` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `FILTER_LEN = 4`, `WB_DATA_WIDTH = 32`, `WB_ADDR_WIDTH = 32`, `WB_SELECT_WIDTH = 4`, `WB_VALID_ADDR_WIDTH = 30`, `WB_WORD_WIDTH = 4`, `WB_WORD_SIZE = 8`, `WORD_PART_ADDR_WIDTH = 0`, `ADDR_WIDTH_ADJ = 32`, `ADDR_WORD_WIDTH = 4` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`i2c_slave_wbm` is an I2C slave that acts as a Wishbone master. An I2C write supplies a 4-byte address (MSB first), then data bytes that are written to Wishbone. An I2C read returns data fetched from Wishbone at the current address pointer.

**I2C-side reference.** At the I2C level, cycle-for-cycle behaviour is that of the library's public `i2c_slave` block (read-only in this design) with the same `clk`, `rst` and `FILTER_LEN`. This covers `i2c_scl_o/t`, `i2c_sda_o/t`, `bus_addressed`, `bus_active`, and byte timing. Its `scl_i`, `sda_i`, `enable` and `device_address` take the corresponding inputs; its address mask is 7'h7F, bus release is never requested, and transmitted bytes are never marked last.

The contract below uses that block's byte-stream ports:
- **RX**: `m_axis_data_tvalid` (V), `tdata` (D), `tlast` (L), and `tready` (R, driven by this module).
- **TX**: `s_axis_data_tready` (T), and `tvalid` (W) and `tdata` (B), both driven by this module.

## Parameters

| Parameter(s) | Meaning (graded value) |
|---|---|
| `FILTER_LEN` | I2C input filter length (4) |
| `WB_DATA_WIDTH`, `WB_ADDR_WIDTH` | Bus widths (32, 32) |
| `WB_SELECT_WIDTH`, `WB_WORD_WIDTH`, `WB_WORD_SIZE` | 4 byte lanes of 8 bits |
| `WB_VALID_ADDR_WIDTH` | Significant word-address bits (30) |
| `WORD_PART_ADDR_WIDTH`, `ADDR_WIDTH_ADJ` | 0; byte-address width 32 |
| `ADDR_WORD_WIDTH` | Address bytes sent over I2C (4) |

## Ports

- `clk`, `rst`: clock and synchronous, active-high reset.
- `i2c_*`: open-drain I2C pins (input, output, tristate control).
- `wb_*`: Wishbone master.
- `busy`: a Wishbone/byte transaction is in progress.
- `bus_addressed`, `bus_active`: I2C status, as in the reference.
- `enable`, `device_address`: I2C slave configuration.

## Behaviour and timing contract

All `wb_*` outputs and `busy` change only on clock edges. `wb_adr_o` is the 32-bit byte-address pointer with bits [1:0] forced to 0. "Next cycle" means after the edge ending the described cycle.

**Stream outputs.** R is 1 in a cycle exactly when the previous cycle was spent collecting address or write bytes (below) and was not in reset. So R rises one cycle after collection begins and stays high one cycle after it ends. A byte is *accepted* when V and R are both 1 during collection. W is a one-cycle pulse, described under Serving. B is 0 whenever W is 0.

**Byte lane.** A lane index (0–3, lane 0 = bits [7:0]) persists across transactions and is shared by reads and writes.

**`busy`** is 1 in every cycle in which the module is not Waiting.

### Waiting (default, and after reset)
`wb_cyc_o`=`wb_stb_o`=0. `wb_we_o` becomes 0 next cycle. In priority order:
1. If V=1, address collection starts next cycle. This V byte is not consumed in this cycle.
2. Else if T=1 and W=0, a bus read starts next cycle: `wb_cyc_o`=`wb_stb_o`=1, `wb_sel_o`=4'hF, `wb_we_o`=0.
3. Else nothing changes.

### Address collection
Four accepted bytes replace pointer bits [31:24], [23:16], [15:8], [7:0], in that order. Each is visible on `wb_adr_o` (subject to the [1:0] masking) the next cycle. Cycles without acceptance hold.
- If L=1 on byte 1, 2 or 3, return to Waiting. The pointer stays partially updated, and the lane index becomes 2, 1 or 0 respectively.
- On byte 4, the lane index becomes the new pointer bits [1:0] (including this byte), and `wb_dat_o` and `wb_sel_o` become 0. If L=1, go to Waiting; otherwise start write collection.

### Write collection
Each accepted byte D is stored into the current lane of `wb_dat_o` (other lanes held) and sets that lane's `wb_sel_o` bit. If the lane is 3 or L=1, the lane index becomes 0 and a bus write starts next cycle with `wb_cyc_o`=`wb_stb_o`=`wb_we_o`=1. Otherwise the lane index increments. Only an accepted byte (or reset) leaves collection.

### Bus read / bus write
`wb_cyc_o`=`wb_stb_o`=1 until a cycle with `wb_ack_i` or `wb_err_i` (identical effect; may be the first strobe cycle). Next cycle: `wb_cyc_o`=`wb_stb_o`=0, `wb_sel_o`=0, and the pointer is increased by 4 (mod 2^32, bits [1:0] preserved).
- **Read:** `wb_dat_o` loads `wb_dat_i` from the ack/err cycle (also on error). Then Serving.
- **Write:** `wb_dat_o` becomes 0. If the "last" memory is 1, go to Waiting; otherwise resume write collection. `wb_we_o` stays 1 until a Waiting cycle clears it.

The "last" memory is L from the most recent earlier cycle where V and R were both 1, in any activity, including reset cycles. It is initially 0. A byte handshaken outside collection (the extra R cycle) is otherwise ignored.

### Serving read data
In priority order:
1. If V=1 or `bus_addressed`=0, go to Waiting.
2. Else if T=1 and W=0, next cycle W=1 for one cycle, with B equal to the current lane of `wb_dat_o`. The lane index increments. After lane 3 it becomes 0 and the module goes to Waiting in that same next cycle.
3. Else hold.

`wb_dat_o` keeps the read word afterwards until modified by the rules above.

## Reset

A reset edge forces Waiting, with `wb_cyc_o`, `wb_stb_o`, `busy`, R and W all 0.

Reset does **not** clear the pointer, `wb_dat_o`, `wb_sel_o`, `wb_we_o`, the lane index or the "last" memory. On a reset edge, these still update exactly as the current activity and inputs dictate. For example, a Waiting cycle meeting the read-start condition sets `wb_sel_o`=4'hF even though no cycle starts, and an ack during a bus access still advances the pointer. All of these power up as 0.

## Corner cases

- `wb_ack_i`/`wb_err_i` outside a bus access are ignored.
- V is ignored during bus accesses, apart from the "last" memory.
- A partial write asserts only the received lanes in `wb_sel_o`; unreceived lanes of a freshly cleared word are 0. An unaligned start address leaves the lower lanes unselected.
- A read started after an aborted or partial transfer begins at the retained lane index and ends after lane 3.
- `wb_sel_o` and `wb_dat_o` hold during address collection until byte 4.

## Where it is used

It is the top module of this design configuration.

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
