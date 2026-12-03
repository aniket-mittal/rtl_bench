# Implement `serv_bufreg` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_bufreg`, removed. `serv_bufreg.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_bufreg` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `MDU = 1'b0`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_bufreg` is the bit-serial address and operand buffer of the SERV core. It adds the rs1 and immediate bit streams, least significant bit first, and collects the 32-bit result. It presents that word in parallel (as a data-bus address and as an extension operand) and can read it back serially while shifting it right.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `MDU` | Enables multiply/divide extension support (affects `o_lsb`) | 0 |
| `W` | Serial width in bits per cycle | 1 |
| `B` | Top index of the serial ports, `W-1` | 0 |

Only this configuration needs to be implemented to pass grading.

## Ports

- **Clock:** `i_clk`; all state changes on its rising edge. There is no reset port.
- **Sequencing:** `i_en` enables a serial cycle. `i_init` selects the add-and-collect phase (1) or read-back/shift phase (0). `i_cnt0` and `i_cnt1` mark serial bit positions 0 and 1. `i_cnt_done` marks the last position.
- **Operand control:** `i_rs1_en` and `i_imm_en` include each addend. `i_clr_lsb` forces the immediate's bit to 0 during position 0. `i_sh_signed` selects sign fill when shifting.
- **Other control:** `i_mdu_op`, `i_shift_op`, `i_right_shift_op`, `i_shamt`.
- **Serial operands and result:** `i_rs1`, `i_imm` (inputs), `o_q` (output).
- **Parallel outputs:** `o_lsb`, `o_dbus_adr`, `o_ext_rs1`.

## Behaviour and timing contract

### Serial sum

In every cycle there is a one-bit sum of three bits:

- the rs1 term, `i_rs1 & i_rs1_en`;
- the immediate term, `i_imm & i_imm_en & ~(i_cnt0 & i_clr_lsb)`;
- a carry-in.

The sum bit is their XOR. The carry-in is 1 only if, in the immediately preceding clock cycle, `i_en` was 1 and at least two of that cycle's three bits were 1. Therefore a single cycle with `i_en` = 0 makes the following cycle's carry-in 0. The carry does not depend on `i_init`, and `i_cnt0` does not clear the carry-in.

The sum bit is computed whether or not `i_en` is 1, from the current inputs and carry-in.

### Effect of a rising edge on `o_ext_rs1`

All right-hand values below are those before the edge. Bits 31:2 and bits 1:0 have different update conditions.

**Bits 31:2** change only if `i_en` = 1:

- Bits 30:2 take the previous `o_ext_rs1[31:3]`.
- Bit 31 takes the sum bit if `i_init` = 1. Otherwise it takes `o_ext_rs1[31] & i_sh_signed`.

**Bits 1:0** change under this condition:

- If `i_init` = 1, they change only when `i_cnt0 | i_cnt1` = 1, **regardless of `i_en`**.
- If `i_init` = 0, they change only when `i_en` = 1.

When they change:

- Bit 0 takes the previous `o_ext_rs1[1]`.
- Bit 1 takes the sum bit if `i_init` = 1, otherwise the previous `o_ext_rs1[2]`.

In all other cases the bits hold.

### Outputs

| Output | Value | Timing |
|---|---|---|
| `o_ext_rs1` | The 32-bit word described above | Changes only after a clock edge |
| `o_dbus_adr` | `o_ext_rs1` with bits 1:0 forced to 00 | Changes only after a clock edge |
| `o_lsb` | `o_ext_rs1[1:0]`; forced to 00 only if `MDU` = 1 and `i_mdu_op` = 1 | With `MDU` = 0, changes only after a clock edge |
| `o_q` | `o_ext_rs1[0] & i_en` | Combinational in `i_en`; shows the word as it is before the coming edge |

There are no handshakes, stalls or flush inputs. Pausing is controlled solely by the conditions above.

### Normal operation

- **Collect:** take 32 consecutive cycles with `i_en` = `i_init` = 1, `i_cnt0` high in the first and `i_cnt1` in the second, following at least one cycle with `i_en` = 0. Afterwards `o_ext_rs1` equals the 32-bit sum of the serially supplied operands, modulo 2^32. The final carry does not appear in the word. `o_lsb` holds sum bits 1:0 from the edge ending the second cycle through the rest of the phase.
- **Read-back:** each cycle with `i_en` = 1 and `i_init` = 0 presents the current bit 0 on `o_q`. At the edge, the whole word shifts right by one. The new bit 31 is the old bit 31 if `i_sh_signed` = 1, else 0.

## Port encodings

There are no opcodes or multi-bit command fields to decode at `W` = 1. `o_lsb` is the binary value of word bits 1:0 (the byte offset of an address). `i_sh_signed`: 0 gives zero fill, 1 gives sign fill. The addition is plain binary addition; signedness comes only from the supplied bit streams.

## Corner cases

- `i_cnt_done`, `i_shift_op`, `i_right_shift_op`, `i_shamt` and, with `MDU` = 0, `i_mdu_op` have **no effect** on any output at the graded configuration.
- `i_cnt0` and `i_cnt1` may be high together or at arbitrary times. During `i_init` = 1, either or both causes a single one-position update of bits 1:0. During `i_init` = 0, they do not gate updates.
- `i_cnt0 & i_clr_lsb` masks the immediate term in any phase, whatever `i_en` is. It never masks `i_rs1`.
- `i_init` = 1, `i_en` = 1, and both position markers low: bits 31:2 shift in the sum bit while bits 1:0 hold.
- `i_init` = 1, `i_en` = 0, and a position marker high: bits 1:0 update while bits 31:2 hold.
- Back-to-back operations do not clear the word. Only the carry is dropped, by a cycle with `i_en` = 0.
- No reset affects the module, and no power-on value is specified for the word. A reset elsewhere in the design does not clear the outputs. The carry becomes 0 after any edge with `i_en` = 0.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it, passing `MDU` and `W`. Its inputs are connected there as follows:

| Inputs | Driven by |
|---|---|
| `i_clk` | `clk` |
| `i_cnt0`, `i_cnt1`, `i_cnt_done`, `i_en`, `i_init` | `cnt0`, `cnt1`, `cnt_done`, `bufreg_en`, `init` |
| `i_mdu_op`, `i_shift_op`, `i_right_shift_op`, `i_sh_signed` | `mdu_op`, `shift_op`, `sh_right`, `bufreg_sh_signed` |
| `i_rs1_en`, `i_imm_en`, `i_clr_lsb` | `bufreg_rs1_en`, `bufreg_imm_en`, `bufreg_clr_lsb` |
| `i_rs1`, `i_imm` | `rs1`, `imm` |
| `i_shamt` | `o_dbus_dat[26:24]` |

`o_q` drives `bufreg_q`, `o_dbus_adr` and `o_ext_rs1` drive the top-level signals of the same names, and `o_lsb` also feeds the neighbouring `serv_bufreg2` instance.

---

## Files

Edit: `serv_bufreg.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_bufreg`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_cnt0` | in | 1 |  |
| `i_cnt1` | in | 1 |  |
| `i_cnt_done` | in | 1 |  |
| `i_en` | in | 1 |  |
| `i_init` | in | 1 |  |
| `i_mdu_op` | in | 1 |  |
| `i_rs1_en` | in | 1 |  |
| `i_imm_en` | in | 1 |  |
| `i_clr_lsb` | in | 1 |  |
| `i_shift_op` | in | 1 |  |
| `i_right_shift_op` | in | 1 |  |
| `i_shamt` | in | 3 |  |
| `i_sh_signed` | in | 1 |  |
| `i_rs1` | in | 1 |  |
| `i_imm` | in | 1 |  |
| `o_lsb` | out | 2 | |
| `o_q` | out | 1 | |
| `o_dbus_adr` | out | 32 | |
| `o_ext_rs1` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_bufreg.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
