# Implement `serv_mem_if` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_mem_if`, removed. `serv_mem_if.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_mem_if` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `WITH_CSR = 1'b1`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## `serv_mem_if` specification

### Purpose

`serv_mem_if` is the load/store helper of the bit-serial SERV RISC-V core. It has three jobs:

1. **Load data extension.** It forwards the serial load data stream to the register file write path. Once the stream is past the width of the access (byte or halfword), it substitutes sign or zero extension bits.
2. **Byte lane selection.** It generates the Wishbone data bus byte select from the two address LSBs and the access size.
3. **Misalignment detection.** It flags misaligned halfword and word accesses.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `WITH_CSR` | Enables misalignment reporting. When 0, `o_misalign` is constantly 0. | 1 |
| `W` | Datapath width in bits per cycle. | 1 |
| `B` | Datapath MSB index, defaulting to `W-1`. | 0 |

With the graded values, `i_bufreg2_q` and `o_rd` are single bits.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock | `i_clk` | Clock. State updates on the rising edge. The module has **no reset input**. |
| State | `i_bytecnt` | Index (0–3) of the byte of the 32-bit word currently being streamed. |
| State | `i_lsb` | The two least significant bits of the memory address. |
| State | `o_misalign` | The access is misaligned for its size. |
| Control | `i_signed` | Sign-extend the load data (otherwise zero-extend). |
| Control | `i_word` | Word-sized access. |
| Control | `i_half` | Halfword-sized access. |
| MDU | `i_mdu_op` | Multiply/divide operation. The data stream passes through for all bytes. |
| Data | `i_bufreg2_q` | Incoming serial data from the second buffer register. |
| Data | `o_rd` | Outgoing serial result, after extension. |
| External | `o_wb_sel` | Wishbone byte select, where bit n enables byte lane n. |

### Behaviour

#### Internal "data valid" condition (combinational)

Call this `dat_valid`. It is true if **any** of the following holds:

- `i_mdu_op` is 1.
- `i_word` is 1.
- `i_bytecnt` is 0.
- `i_half` is 1 and `i_bytecnt` is 0 or 1 (bit 1 of `i_bytecnt` is 0).

Equivalently:

| Condition | `i_bytecnt`=0 | 1 | 2 | 3 |
|---|---|---|---|---|
| `i_mdu_op` or `i_word` set | 1 | 1 | 1 | 1 |
| Neither set, `i_half`=1 | 1 | 1 | 0 | 0 |
| Neither set, `i_half`=0 (byte) | 1 | 0 | 0 | 0 |

#### Sequential state

There is exactly one register, a single bit holding the most recently seen sign bit. Naming it `signbit` is recommended, as it helps the equivalence check match state.

- **Update:** on each rising edge of `i_clk` where `dat_valid` is true, it loads `i_bufreg2_q[B]` (the MSB of the current data chunk).
- **Hold:** when `dat_valid` is false, it keeps its value.
- **Reset:** none, and no specified initial value. Do not add a reset or initializer.
- **Gating:** the update depends only on `dat_valid`. It is not qualified by `i_signed`, any counter enable, or any other signal.

#### `o_rd` (combinational)

- If `dat_valid` is true, `o_rd` equals `i_bufreg2_q`.
- Otherwise, every bit of `o_rd` (W bits) equals `i_signed` AND the **current registered** sign bit.

`i_signed` acts combinationally in the same cycle.

#### `o_wb_sel` (combinational)

Each bit is an OR of the listed terms:

| Bit | Set when |
|---|---|
| 3 | `i_lsb`=3, OR `i_word`, OR (`i_half` AND `i_lsb[1]`) |
| 2 | `i_lsb`=2, OR `i_word` |
| 1 | `i_lsb`=1, OR `i_word`, OR (`i_half` AND NOT `i_lsb[1]`) |
| 0 | `i_lsb`=0 |

The resulting values, written as bits [3:0]:

| Size inputs | `i_lsb`=0 | 1 | 2 | 3 |
|---|---|---|---|---|
| `i_word`=0, `i_half`=0 | 0001 | 0010 | 0100 | 1000 |
| `i_word`=0, `i_half`=1 | 0011 | 0010 | 1100 | 1000 |
| `i_word`=1, `i_half`=either | 1111 | 1110 | 1110 | 1110 |

`o_wb_sel` does not depend on `i_bytecnt`, `i_mdu_op`, `i_signed` or the register.

#### `o_misalign` (combinational)

`o_misalign` is `WITH_CSR` AND [ (`i_lsb[0]` AND (`i_word` OR `i_half`)) OR (`i_lsb[1]` AND `i_word`) ].

With `WITH_CSR`=1:

| Size inputs | `o_misalign`=1 when `i_lsb` is |
|---|---|
| Word (with or without `i_half`) | 1, 2 or 3 |
| Halfword only | 1 or 3 |
| Neither | never |

`o_misalign` does not depend on `i_mdu_op`, `i_bytecnt` or the register.

### Timing

- All three outputs are combinational, with zero latency from the inputs. None is registered.
- The only delayed effect is through the sign bit. A value captured at a rising edge can appear on `o_rd` from the following cycle, in any cycle where `dat_valid` is false and `i_signed` is 1.
- In a normal byte load, the last capture happens while `i_bytecnt`=0, so the final bit of byte 0 is replicated through bytes 1–3. In a halfword load, the last capture is the final bit of byte 1, replicated through bytes 2–3.
- The module has no handshakes and no state machine.
- In the core, `o_misalign` is only meaningful when sampled after the init stage, to choose between a bus transaction and a trap. The module itself drives it continuously, with no qualification.

### Corner cases

- `i_word` and `i_half` both set: this behaves as a word access for `dat_valid`, `o_wb_sel` and `o_misalign`.
- Misaligned accesses do not suppress or alter `o_wb_sel`. It still follows the table above.
- `o_wb_sel` bit 0 is set only by `i_lsb`=0, even for word accesses.
- `i_mdu_op` affects only `dat_valid`, and therefore `o_rd` and the register update.
- Inputs may change arbitrarily every cycle. The register simply tracks the data bit from the latest edge at which `dat_valid` was true.
- Any reset applied elsewhere in the design has no effect on this module.

### Submodules

None. The module is self-contained.

### Where it is used

It is instantiated once, as `mem_if`, in `design/serv_top.v` (module `serv_top`), passing `WITH_CSR` (bit 0 of the top-level parameter) and `W`. `B` is left at its default.

| Port | Connected to in `serv_top` |
|---|---|
| `i_clk` | `clk` |
| `i_bytecnt` | `mem_bytecnt` |
| `i_lsb` | `lsb` |
| `o_misalign` | `mem_misalign` |
| `i_mdu_op` | `mdu_op` |
| `i_signed` | `mem_signed` |
| `i_word` | `mem_word` |
| `i_half` | `mem_half` |
| `i_bufreg2_q` | `bufreg2_q` |
| `o_rd` | `mem_rd` |
| `o_wb_sel` | `o_dbus_sel` (the top-level data bus byte select) |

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
