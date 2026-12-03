# Implement `axis_fifo` in verilog_i2c

This folder holds a large design, alexforencich/verilog-i2c (https://github.com/alexforencich/verilog-i2c), with the body of one module, `axis_fifo`, removed. `axis_fifo.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `axis_fifo` is used.

It is instantiated in `design/i2c_master_axil.v` (module `i2c_master_axil`).

Graded at parameter values: `DEPTH = 32`, `DATA_WIDTH = 12`, `KEEP_ENABLE = 0`, `KEEP_WIDTH = 1`, `LAST_ENABLE = 0`, `ID_ENABLE = 0`, `ID_WIDTH = 8`, `DEST_ENABLE = 0`, `DEST_WIDTH = 8`, `USER_ENABLE = 0`, `USER_WIDTH = 1`, `PIPELINE_OUTPUT = 2`, `FRAME_FIFO = 0`, `USER_BAD_FRAME_VALUE = 1'b1`, `USER_BAD_FRAME_MASK = 1'b1`, `DROP_BAD_FRAME = 0`, `DROP_WHEN_FULL = 0`, `ADDR_WIDTH = 5` (the defaults in the header). The module only has to be correct at these values.

## `axis_fifo` specification

### Purpose

`axis_fifo` is a synchronous, single-clock AXI-Stream FIFO. It has a circular RAM and a chain of `PIPELINE_OUTPUT` output registers, plus status flags. In this design it buffers I2C commands and data inside `i2c_master_axil`.

### Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `DEPTH` | 32 | Nominal depth. It does **not** size anything; `ADDR_WIDTH` does. |
| `ADDR_WIDTH` | 5 | Declared in the module body (already in the header). RAM has 2^`ADDR_WIDTH` = 32 words. Pointers are `ADDR_WIDTH`+1 = 6 bits. |
| `DATA_WIDTH` | 12 | `tdata` width |
| `KEEP_ENABLE`, `KEEP_WIDTH` | 0, 1 | Store and propagate `tkeep`; its width |
| `LAST_ENABLE` | 0 | Store and propagate `tlast` |
| `ID_ENABLE`, `ID_WIDTH` | 0, 8 | Store and propagate `tid`; its width |
| `DEST_ENABLE`, `DEST_WIDTH` | 0, 8 | Store and propagate `tdest`; its width |
| `USER_ENABLE`, `USER_WIDTH` | 0, 1 | Store and propagate `tuser`; its width |
| `PIPELINE_OUTPUT` | 2 | Number of output register stages (at least 1) |
| `FRAME_FIFO` | 0 | Frame (packet) mode; requires `LAST_ENABLE` |
| `USER_BAD_FRAME_VALUE`, `USER_BAD_FRAME_MASK` | 1'b1, 1'b1 | Bad-frame detection on `tuser` |
| `DROP_BAD_FRAME` | 0 | Discard bad frames; requires `FRAME_FIFO` |
| `DROP_WHEN_FULL` | 0 | Always accept input in frame mode; requires `FRAME_FIFO` |

Invalid combinations (the "requires" rules above, `PIPELINE_OUTPUT` < 1, or `DROP_BAD_FRAME` with an all-zero mask) are reported with `$error` and `$finish` in an initial block. This has no effect on the graded configuration.

### Ports

- **Clock and reset:** `clk` (all state updates on the rising edge) and `rst` (synchronous, active high).
- **Input stream:** `s_axis_tdata`, `s_axis_tkeep`, `s_axis_tvalid`, `s_axis_tready` (output), `s_axis_tlast`, `s_axis_tid`, `s_axis_tdest`, `s_axis_tuser`.
- **Output stream:** `m_axis_tdata`, `m_axis_tkeep`, `m_axis_tvalid`, `m_axis_tready` (input), `m_axis_tlast`, `m_axis_tid`, `m_axis_tdest`, `m_axis_tuser`.
- **Status:** `status_overflow`, `status_bad_frame`, `status_good_frame`, `status_full`, `status_empty`.

### Behaviour

#### Stored word

The stored word is the concatenation, from the LSB upward, of `tdata`, then each of `tkeep`, `tlast` (1 bit), `tid`, `tdest` and `tuser`, each present only if its enable is set. In the graded configuration the word is just the 12-bit `s_axis_tdata`. All other input sideband signals are ignored.

#### State

Using these register names is recommended, as it helps formal equivalence matching.

| Register | Size (graded) | Power-up value | On `rst` |
|---|---|---|---|
| `wr_ptr_reg` | 6 bits | 0 | 0 |
| `wr_ptr_cur_reg` (frame mode) | 6 bits | 0 | 0 |
| `rd_ptr_reg` | 6 bits | 0 | 0 |
| `mem` | 32 words × 12 bits | uninitialized | **not reset** |
| `m_axis_pipe_reg[0..1]` (stage data) | 2 × 12 bits | uninitialized | **not reset** |
| `m_axis_tvalid_pipe_reg` | 2 bits (one per stage) | 0 | 0 |
| `drop_frame_reg` (frame mode) | 1 bit | 0 | 0 |
| `overflow_reg`, `bad_frame_reg`, `good_frame_reg` | 1 bit each | 0 | 0 |

#### Flags (combinational, from current registers only)

- `empty`: `wr_ptr_reg` equals `rd_ptr_reg` (all 6 bits).
- `full`: `wr_ptr_reg` equals `rd_ptr_reg` with its MSB inverted (MSBs differ, low 5 bits equal).

#### Outputs (graded configuration)

| Output | Value |
|---|---|
| `s_axis_tready` | not `full` |
| `status_full` | `full` |
| `status_empty` | `empty` (reflects the RAM only, not the output pipeline) |
| `status_overflow`, `status_bad_frame`, `status_good_frame` | constant 0 |
| `m_axis_tvalid` | valid bit of the last stage (stage 1) |
| `m_axis_tdata` | data of stage 1, driven whether or not it is valid |
| `m_axis_tkeep` | all ones, `KEEP_WIDTH` bits |
| `m_axis_tlast` | constant 1 |
| `m_axis_tid`, `m_axis_tdest`, `m_axis_tuser` | all zeros |

When an enable is set, the corresponding output instead comes from its field in the last stage's word.

No output depends combinationally on any input, and `rst` does not gate any output.

#### Write side (`FRAME_FIFO` = 0)

On a rising edge where `s_axis_tvalid` and `s_axis_tready` are both high:
- The input word is written to `mem` at the address given by the low 5 bits of `wr_ptr_reg`.
- `wr_ptr_reg` increments, wrapping modulo 64.

`rst` overrides the pointer update, leaving the pointer at 0. **It does not block the RAM write.** A handshake during reset still writes `mem` at the pre-reset write address.

#### Read side and output pipeline (`PIPELINE_OUTPUT` = 2)

Let v0 and v1 be the current stage valid bits, d0 and d1 the stage data, and R = `m_axis_tready`. All conditions use pre-edge values.

Define two load conditions:
- **A** (stage 1 loads) = R, or v1 = 0.
- **B** (stage 0 loads) = R, or v0 = 0, or v1 = 0. This means a bubble in *either* stage, or a ready sink.

| State | If its condition holds | Otherwise |
|---|---|---|
| d1 | takes d0 (condition A), even if v0 = 0 | holds |
| v1 | takes v0 (condition A) | holds |
| d0 | takes `mem` at the low 5 bits of `rd_ptr_reg` (condition B), **even if `empty`** | holds |
| v0 | takes not `empty` (condition B) | holds (if A holds, B also holds) |
| `rd_ptr_reg` | increments modulo 64 if B holds and not `empty` | holds |

`rst` overrides v0, v1 and `rd_ptr_reg` to 0. The data registers d0 and d1 still update during reset according to A and B, evaluated on the pre-edge values.

The RAM read returns the old contents if the same address is written on that edge. This can happen when the FIFO is empty: d0 captures the stale word, v0 becomes 0, and the new word is read on a later edge.

### Timing

- **Latency:** a word accepted at edge N into an idle, empty FIFO makes `status_empty` low after edge N. It moves to stage 0 at edge N+1 (and `status_empty` returns high if nothing else was written). It reaches stage 1 at edge N+2, so `m_axis_tvalid` and the data are visible after edge N+2.
- **Throughput:** one word per cycle in each direction.
- **Output handshake:** while `m_axis_tvalid` is high and `m_axis_tready` is low, stage 1 holds. Stage 0 can still fill behind it.
- **Capacity:** 32 words in RAM plus 2 in the pipeline.
- **Full:** `s_axis_tready` is low whenever `full`, even if a read happens on the same edge. It rises the cycle after the read pointer advances.

### Corner cases

- Because `m_axis_tdata` is compared every cycle, stale and invalid data movement must match exactly. Do not reset, zero or valid-gate the data registers or RAM, and do not skip loads when empty or when the source stage is invalid.
- During the first reset cycle, outputs reflect the power-up state. During reset, `s_axis_tready` is high once the pointers are 0.
- Simultaneous read and write update both pointers independently.
- Pointer wrap is natural 6-bit overflow.

### Other parameterizations (not graded)

- **Other `PIPELINE_OUTPUT` values, N:** stage j (j ≥ 1) loads data and valid from stage j−1 when `m_axis_tready` is high or any valid bit in stages j..N−1 is 0. Stage 0 loads from RAM when `m_axis_tready` is high or any of the N valid bits is 0. A last stage consumed with no replacement becomes invalid; for N = 1, stage 0 follows the RAM-load rule.
- **Frame mode flags:**
  - `full_cur`: `wr_ptr_cur_reg` equals `rd_ptr_reg` with MSB inverted.
  - `full_wr`: `wr_ptr_reg` equals `wr_ptr_cur_reg` with MSB inverted.
  - `s_axis_tready` = not `full_cur`, or `full_wr`, or `DROP_WHEN_FULL`.
  - `status_full` = `full_cur` or `full_wr`.
  - `empty` still compares `wr_ptr_reg` with `rd_ptr_reg`.
- **Frame mode, handshake while `full_cur`, `full_wr` or `drop_frame_reg`:** nothing is written and `drop_frame_reg` is set. If `s_axis_tlast` is high, `wr_ptr_cur_reg` is restored to `wr_ptr_reg`, `drop_frame_reg` clears, and `status_overflow` pulses.
- **Frame mode, any other handshake:** the word is written at `wr_ptr_cur_reg`, which then increments. On `s_axis_tlast`:
  - If `DROP_BAD_FRAME` is set and `USER_BAD_FRAME_MASK` AND NOT(`s_axis_tuser` XOR `USER_BAD_FRAME_VALUE`) is nonzero, `wr_ptr_cur_reg` is restored to `wr_ptr_reg` and `status_bad_frame` pulses.
  - Otherwise `wr_ptr_reg` takes the old `wr_ptr_cur_reg` + 1 and `status_good_frame` pulses.
- **Status pulses** are registered, last one cycle (the cycle after the event), and are cleared by `rst`.

### Submodules

None. The module is self-contained.

### Where it is used

`design/i2c_master_axil.v`, module `i2c_master_axil`, instantiates it for its optional FIFOs.

- **`cmd_fifo_inst`:**
  - Parameters: `DEPTH` = `CMD_FIFO_DEPTH`, `DATA_WIDTH` = 12, all sideband enables 0, `FRAME_FIFO` = 0.
  - `clk` and `rst` connect to the parent's clock and reset.
  - `s_axis_tdata` is, from the MSB down, `cmd_address_reg` (7 bits), `cmd_start_reg`, `cmd_read_reg`, `cmd_write_reg`, `cmd_write_multiple_reg`, `cmd_stop_reg`.
  - `s_axis_tvalid` is `cmd_valid_reg`, and `s_axis_tready` drives `cmd_ready`.
  - `s_axis_tkeep`, `s_axis_tlast`, `s_axis_tid`, `s_axis_tdest` and `s_axis_tuser` are tied to 0.
  - `m_axis_tdata` unpacks in the same order into the `cmd_*_int` signals. `m_axis_tvalid` drives `cmd_valid_int`, and `m_axis_tready` is `cmd_ready_int`.
  - The remaining master sideband outputs are unconnected.
  - When this FIFO is not generated, the parent wires these signals straight through.
- **`write_fifo_inst`** (generated if `WRITE_FIFO`): `DEPTH` = `WRITE_FIFO_DEPTH`, `DATA_WIDTH` = 8, `LAST_ENABLE` = 1, other enables 0, `FRAME_FIFO` = 0. `s_axis_tdata` is `data_in_reg` and `s_axis_tkeep` is tied to 0. This spec's source excerpt does not show its remaining connections; see the file. With `LAST_ENABLE` = 1, `tlast` must be stored as the bit above `tdata`.

---

## Files

Edit: `axis_fifo.v`. Only these files are graded.
Read-only (restored before grading): `design/i2c_master.v`, `design/i2c_master_axil.v`.

## Interface of `axis_fifo`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `s_axis_tdata` | in | 12 |  |
| `s_axis_tkeep` | in | 1 |  |
| `s_axis_tvalid` | in | 1 |  |
| `s_axis_tlast` | in | 1 |  |
| `s_axis_tid` | in | 8 |  |
| `s_axis_tdest` | in | 8 |  |
| `s_axis_tuser` | in | 1 |  |
| `m_axis_tready` | in | 1 |  |
| `s_axis_tready` | out | 1 | |
| `m_axis_tdata` | out | 12 | |
| `m_axis_tkeep` | out | 1 | |
| `m_axis_tvalid` | out | 1 | |
| `m_axis_tlast` | out | 1 | |
| `m_axis_tid` | out | 8 | |
| `m_axis_tdest` | out | 8 | |
| `m_axis_tuser` | out | 1 | |
| `status_overflow` | out | 1 | |
| `status_bad_frame` | out | 1 | |
| `status_good_frame` | out | 1 | |
| `status_full` | out | 1 | |
| `status_empty` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v axis_fifo.v design/i2c_master.v design/i2c_master_axil.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
