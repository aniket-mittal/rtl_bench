# Implement `serv_mem_if` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_mem_if`, removed. `serv_mem_if.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_mem_if` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `WITH_CSR = 1'b1`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_mem_if` is the data-memory interface helper of the bit-serial SERV core. It:

- produces the Wishbone byte-select mask for a load or store,
- flags misaligned halfword and word accesses,
- passes serial load data towards the register file, replacing positions beyond the access size with sign or zero extension. It also passes data straight through for multiply/divide (MDU) results.

## Parameters

| Parameter | Meaning |
|---|---|
| `WITH_CSR` | When 1, misalignment detection is active. When 0, `o_misalign` is constant 0. |
| `W` | Width of the serial data path. |
| `B` | `W-1`, the index of the most significant data bit. |

Grading uses `WITH_CSR` = 1, `W` = 1, `B` = 0.

## Ports

| Group | Port | Dir | Meaning |
|---|---|---|---|
| Clock | `i_clk` | in | Clock; rising edge active. |
| State | `i_bytecnt` | in | Index (0–3) of the byte of the 32-bit word currently being streamed. |
| State | `i_lsb` | in | Two least significant bits of the memory address. |
| State | `o_misalign` | out | The access is misaligned for its size. |
| Control | `i_signed` | in | 1 selects sign extension; 0 selects zero extension. |
| Control | `i_word` | in | Word access. |
| Control | `i_half` | in | Halfword access. |
| MDU | `i_mdu_op` | in | MDU operation: data passes through at all byte positions. |
| Data | `i_bufreg2_q` | in | Incoming serial data. |
| Data | `o_rd` | out | Serial result data. |
| Bus | `o_wb_sel` | out | Wishbone byte selects; bit n selects byte lane n. |

There is no reset port and no enable, valid or handshake port.

## Behaviour and timing contract

### Data-valid condition

A cycle is a **data cycle** when at least one of these holds, based on the current inputs:

- `i_mdu_op` = 1
- `i_word` = 1
- `i_bytecnt` = 0
- `i_half` = 1 and `i_bytecnt` is 0 or 1

### `o_rd`

- **In a data cycle:** `o_rd` equals the current `i_bufreg2_q`, combinationally with zero latency. `i_signed` has no effect.
- **In any other cycle:** every bit of `o_rd` equals `i_signed` AND *S*.
  - *S* is the value that `i_bufreg2_q[B]` had at the most recent earlier rising edge of `i_clk` at which the data-cycle condition was true.
  - `i_signed` is used with its current value, not its value at that edge.
  - The current `i_bufreg2_q` has no effect.

Rules for *S*:

- Every rising edge in a data cycle updates *S*, including edges in MDU cycles, and regardless of `i_signed`.
- Edges outside data cycles leave *S* unchanged, however many there are.
- A new value of *S* is visible to non-data cycles after that edge, so the latency is one clock. Back-to-back data cycles simply leave the last one's bit in effect.
- Nothing else clears or initialises *S*. A system reset does not affect it, and it carries across instructions and accesses. Before the first data-cycle edge its value is unspecified; no particular initial value is required.

### `o_wb_sel` and `o_misalign`

Both are purely combinational functions of the current inputs, with zero latency and no history.

- `o_wb_sel` depends only on `i_lsb`, `i_word` and `i_half`.
- `o_misalign` depends only on `i_lsb`, `i_word`, `i_half` and `WITH_CSR`.
- Neither depends on `i_bytecnt`, `i_signed`, `i_mdu_op` or the data.

Both are driven at all times, whether or not a memory operation is in progress.

## Port encodings

### Access size

`i_word` = 1 means word. Otherwise, `i_half` = 1 means halfword. With both 0, the access is a byte.

If both are 1, all outputs behave exactly as for a word.

### `o_wb_sel` (written as bits 3..0)

| `i_lsb` | Byte | Halfword | Word (or both flags) |
|---|---|---|---|
| 00 | 0001 | 0011 | 1111 |
| 01 | 0010 | 0010 | 1110 |
| 10 | 0100 | 1100 | 1110 |
| 11 | 1000 | 1000 | 1110 |

The values for misaligned combinations are part of the contract and must match exactly.

### `o_misalign` (with `WITH_CSR` = 1)

| `i_lsb` | Byte | Halfword | Word (or both flags) |
|---|---|---|---|
| 00 | 0 | 0 | 0 |
| 01 | 0 | 1 | 1 |
| 10 | 0 | 0 | 1 |
| 11 | 0 | 1 | 1 |

In the core, `o_misalign` is only consulted at one point in an instruction (after the initial pass, to choose between a bus access and a trap). The module must still follow this table in every cycle.

## Corner cases

- **Byte access:** only `i_bytecnt` = 0 is a data cycle, unless `i_mdu_op` = 1. Bytes 1–3 show the extension value.
- **Halfword access:** bytes 0 and 1 are data cycles; bytes 2 and 3 show the extension value.
- **Arbitrary input changes:** `i_bytecnt` need not advance in order, and size, signedness and MDU inputs may change every cycle. Each cycle is evaluated by the rules above.
- **Capture bit:** *S* is always taken from the most significant bit, `i_bufreg2_q[B]`.
- **Unsigned access:** with `i_signed` = 0, `o_rd` is all zeros in non-data cycles, but *S* is still updated by data cycles.

## Where it is used

It is instantiated once, as `mem_if`, in `design/serv_top.v` (module `serv_top`), with `WITH_CSR` and `W` passed down.

| Port | Connected net in `serv_top` | Role / source |
|---|---|---|
| `i_clk` | `clk` | Core clock |
| `i_bytecnt` | `mem_bytecnt` | Byte position from the core's sequencing logic |
| `i_lsb` | `lsb` | Low address bits from the address buffer |
| `i_mdu_op`, `i_signed`, `i_word`, `i_half` | `mdu_op`, `mem_signed`, `mem_word`, `mem_half` | Instruction decode |
| `i_bufreg2_q` | `bufreg2_q` | Serial output of the second buffer register (load or MDU data) |
| `o_rd` | `mem_rd` | Memory/MDU result towards register write-back |
| `o_misalign` | `mem_misalign` | Misalignment indication for trap handling |
| `o_wb_sel` | `o_dbus_sel` | Data bus byte selects |

---

## Files

Edit: `serv_mem_if.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_mem_if`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_bytecnt` | in | 2 |  |
| `i_lsb` | in | 2 |  |
| `i_signed` | in | 1 |  |
| `i_word` | in | 1 |  |
| `i_half` | in | 1 |  |
| `i_mdu_op` | in | 1 |  |
| `i_bufreg2_q` | in | 1 |  |
| `o_misalign` | out | 1 | |
| `o_rd` | out | 1 | |
| `o_wb_sel` | out | 4 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_mem_if.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
