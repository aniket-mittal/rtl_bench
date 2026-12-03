# Implement `serv_bufreg` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_bufreg`, removed. `serv_bufreg.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_bufreg` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `MDU = 1'b0`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## `serv_bufreg` specification

### Purpose

`serv_bufreg` is the buffer register of the bit-serial SERV RISC-V core. It does two things:

- **Serial add:** it adds the (gated) `rs1` and immediate streams one bit per cycle, LSB first, with a registered carry. During the init phase the sum is shifted into a 32-bit register, which forms an effective address or holds an operand.
- **Shift out:** outside init, the 32-bit register shifts right, with zero or sign fill, and presents its LSB serially. The full word and its two low bits are also available in parallel.

### Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `MDU` | Enables multiply/divide extension support. It affects only `o_lsb`. | 1'b0 |
| `W` | Datapath width in bits per cycle. | 1 |
| `B` | MSB index of the serial data ports (`W-1`). | 0 |

Only the `W` = 1 behaviour is specified and graded. The original also has a `W` = 4 variant, which is outside the scope of this specification.

### Ports

**Clock**
- `i_clk`: all state updates on its rising edge. The module has **no reset input**.

**State / sequencing**
- `i_cnt0`: high during serial bit position 0.
- `i_cnt1`: high during serial bit position 1.
- `i_cnt_done`: end-of-count flag. Unused for `W` = 1.
- `i_en`: enables carry propagation, register shifting and the serial output.
- `i_init`: init phase. The adder result is loaded into the register.
- `i_mdu_op`: a multiply/divide operation is active. It matters only if `MDU` = 1.
- `o_lsb`: the two low bits of the buffered word.

**Control**
- `i_rs1_en`: includes `i_rs1` as an adder operand.
- `i_imm_en`: includes `i_imm` as an adder operand.
- `i_clr_lsb`: forces the immediate operand bit to 0 during bit position 0.
- `i_shift_op`, `i_right_shift_op`, `i_shamt`: shift controls. All are unused for `W` = 1.
- `i_sh_signed`: selects sign fill (rather than zero fill) when shifting outside init.

**Data**
- `i_rs1`: serial rs1 bit.
- `i_imm`: serial immediate bit.
- `o_q`: serial output bit.

**External / extension**
- `o_dbus_adr`: word-aligned data bus address.
- `o_ext_rs1`: the full 32-bit buffer, for extensions.

### Behaviour (`W` = 1)

#### State

| Register | Width | Reset |
|---|---|---|
| carry | 1 | none |
| `data` | 32 (bits 31..0) | none |

Neither register has a reset or needs a defined initial value. Do not add one that depends on any input.

#### Serial adder (combinational)

- Operand A = `i_rs1` AND `i_rs1_en`.
- Operand B = `i_imm` AND `i_imm_en` AND NOT (`i_cnt0` AND `i_clr_lsb`).
- The 2-bit result of A + B + carry gives the sum bit `q` (bit 0) and the carry-out `c` (bit 1).
- `i_clr_lsb` affects only the immediate operand, never `i_rs1` or the stored carry.

#### Carry register

On **every** rising edge, carry takes the value `c` AND `i_en`. So any cycle with `i_en` low clears it for the next cycle. It does not depend on `i_init`. `i_cnt0` does not clear the carry used in the current cycle.

#### `data[31:2]`

These bits update only when `i_en` is high; otherwise they hold.

- `data[30:2]` takes the old `data[31:3]` (right shift by one).
- `data[31]` takes:
  - `q`, if `i_init` is high;
  - otherwise, the old `data[31]` AND `i_sh_signed`.

#### `data[1:0]`

These bits have their **own enable**, selected by `i_init`:

| `i_init` | Update condition |
|---|---|
| 1 | `i_cnt0` OR `i_cnt1`, **regardless of `i_en`** |
| 0 | `i_en`, regardless of `i_cnt0` and `i_cnt1` |

When enabled:

- `data[0]` takes the old `data[1]`.
- `data[1]` takes `q` if `i_init` is high, otherwise the old `data[2]`.

When not enabled, both bits hold.

As a result, during init `data[1:0]` captures the first two sum bits and then freezes, while `data[31:2]` keeps shifting. During init, the path from `data[2]` into `data[1]` is not used. Outside init, the whole of `data[31:0]` behaves as one right shift register.

#### Outputs

All outputs are combinational functions of the current state and inputs.

| Output | Value |
|---|---|
| `o_q` | `data[0]` AND `i_en` |
| `o_lsb` | 2'b00 if `MDU` = 1 and `i_mdu_op` = 1; otherwise `data[1:0]`. With `MDU` = 0 it is always `data[1:0]`. |
| `o_dbus_adr` | `data[31:2]` in bits 31..2, with bits 1..0 equal to 2'b00 |
| `o_ext_rs1` | `data[31:0]` |

### Timing

- A sum bit `q` loaded into `data` becomes visible on the register outputs in the cycle after the clock edge.
- The carry generated in one enabled cycle is added in the immediately following cycle.
- In a normal 32-cycle init pass (`i_en` and `i_init` high, `i_cnt0` high in the first cycle, `i_cnt1` in the second), `data[1:0]` ends up holding sum bits 1 and 0. `data[31:2]` ends up holding sum bits 31..2, so `data` equals the 32-bit sum.
- In a shift-out pass (`i_en` high, `i_init` low), `o_q` presents the current `data[0]` in the same cycle, and the register shifts at the edge.
- There are no handshakes or state machines.

### Corner cases

Inputs may take any combination, including the following.

- `i_init` high with `i_en` low and `i_cnt0` or `i_cnt1` high: `data[1:0]` updates (`data[1]` takes `q`, which still includes the current carry). `data[31:2]` holds, and the carry becomes 0 at that edge.
- `i_init` high, `i_en` high, and both `i_cnt0` and `i_cnt1` low: `data[31:2]` shifts in `q`, while `data[1:0]` holds.
- `i_cnt0` and `i_cnt1` both high: this acts as a single enable.
- `i_init` low with `i_en` high: the adder still runs and the carry still updates, but `q` is not stored in `data`.
- `i_sh_signed` has no effect while `i_init` is high.
- With the carry set, A = B = 1 gives `q` = 1 and `c` = 1.
- `i_cnt_done`, `i_shift_op`, `i_right_shift_op`, `i_shamt` and (with `MDU` = 0) `i_mdu_op` have no effect on any output or state.

### Submodules

None.

### Where it is used

It is instantiated once, as `bufreg`, in `design/serv_top.v` (module `serv_top`). `MDU` and `W` are passed through from the top level, and `B` is left at its default.

| Port | Connected to in `serv_top` |
|---|---|
| `i_clk` | `clk` |
| `i_cnt0`, `i_cnt1`, `i_cnt_done` | `cnt0`, `cnt1`, `cnt_done` |
| `i_en` | `bufreg_en` |
| `i_init` | `init` |
| `i_mdu_op` | `mdu_op` |
| `o_lsb` | `lsb` (also feeds `i_lsb` of `serv_bufreg2`) |
| `i_sh_signed`, `i_rs1_en`, `i_imm_en`, `i_clr_lsb` | `bufreg_sh_signed`, `bufreg_rs1_en`, `bufreg_imm_en`, `bufreg_clr_lsb` |
| `i_shift_op`, `i_right_shift_op` | `shift_op`, `sh_right` |
| `i_shamt` | `o_dbus_dat[26:24]` |
| `i_rs1`, `i_imm` | `rs1`, `imm` |
| `o_q` | `bufreg_q` |
| `o_dbus_adr`, `o_ext_rs1` | the top-level signals of the same names |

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
