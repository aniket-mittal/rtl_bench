# Implement `serv_bufreg2` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_bufreg2`, removed. `serv_bufreg2.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_bufreg2` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_bufreg2` is the second buffer register of the bit-serial SERV RISC-V core. It holds a 32-bit data word, built from an 8-bit high part and a 24-bit low part, and serves three roles:

- **Stores:** operand B is shifted in serially and positioned according to the address alignment. The word is then presented in parallel on `o_dat` (the data bus write data).
- **Loads:** bus read data is captured in parallel, then shifted out. `o_q` taps the byte lane selected by the address LSBs.
- **Shift instructions:** the shift amount is shifted in during the init phase. The low 6 bits of the high byte then act as a down-counter, and `o_sh_done` signals when the count wraps.

It also contains the operand-B multiplexer (rs2 or immediate).

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `W` | Serial datapath width in bits processed per cycle | 1 |
| `B` | Derived as `W-1`, the MSB index of the serial buses. Not to be overridden | 0 |

All behaviour below is for W = 1. (The original also supports W = 4, where the shift step is 4 bits, the counter decrements by 4, and the top two bits of the counter-mode value come from `o_op_b[3:2]`. This is not graded.)

## Ports

**Clock**
- `i_clk`: clock. All state updates on the rising edge. The module has no reset.

**State / sequencing inputs**
- `i_en`: serial counter enable (an operation phase is active).
- `i_init`: init (first) phase of a two-phase instruction.
- `i_cnt7`: the serial bit counter is at bit 7.
- `i_cnt_done`: last cycle of the 32-bit serial count.
- `i_sh_right`: the current shift is a right shift.
- `i_lsb`: the two LSBs of the data address (byte offset).
- `i_bytecnt`: index (0 to 3) of the byte currently being processed serially.
- `o_sh_done`: shift down-counter wrap indication.

**Control inputs**
- `i_op_b_sel`: selects the operand B source.
- `i_shift_op`: the current instruction is a shift.

**Data**
- `i_rs2`: serial rs2 bit.
- `i_imm`: serial immediate bit.
- `o_op_b`: selected operand B.
- `o_q`: serial data output from the buffered word.

**External (data bus)**
- `o_dat`: the full 32-bit buffer contents.
- `i_load`: parallel load strobe.
- `i_dat`: 32-bit parallel load data.

## Behaviour

### State

There are two registers, neither with a reset or a required initial value:

- `dhi`: 8 bits, forming bits 31:24 of the word.
- `dlo`: 24 bits, forming bits 23:0 of the word.

### Operand mux (combinational)

`o_op_b` equals `i_rs2` when `i_op_b_sel` is 1, otherwise `i_imm`.

### Internal conditions (combinational)

- **byte_valid** is true exactly when `i_lsb + i_bytecnt < 4`, with both treated as unsigned and the sum not truncated:

| `i_bytecnt` | `i_lsb` values giving byte_valid |
|---|---|
| 0 | 0, 1, 2, 3 |
| 1 | 0, 1, 2 |
| 2 | 0, 1 |
| 3 | 0 |

- **shift_en** depends on `i_shift_op`:
  - If `i_shift_op` = 1: `i_en` AND `i_init` AND (`i_bytecnt` = 0). byte_valid is irrelevant here.
  - If `i_shift_op` = 0: `i_en` AND byte_valid. `i_init` is irrelevant here.
- **cnt_en** (down-counter mode) is `i_shift_op` AND ( NOT `i_init` OR (`i_cnt_done` AND `i_sh_right`) ). It does **not** depend on `i_en` or `i_bytecnt`.

### Next high-byte candidate `nxt` (8 bits, combinational)

This value is always computed, whether or not any register is enabled.

| bit(s) of `nxt` | when cnt_en = 1 (counter mode) | when cnt_en = 0 (shift mode) |
|---|---|---|
| 7 | `o_op_b` | `o_op_b` |
| 6 | `dhi[7]` | `dhi[7]` |
| 5:0 | (`dhi[5:0]` − 1) mod 64 | `dhi[6:1]` |

In counter mode, the old `dhi[6]` is discarded, and the decrement never borrows from or affects bits 7:6.

### Outputs

All outputs are combinational. None has its own output register.

- `o_sh_done` = `nxt[5]`. So it is bit 5 of (`dhi[5:0]` − 1) mod 64 in counter mode, and `dhi[6]` otherwise. It is not gated by `i_shift_op`, `i_en` or `i_load`. It also uses `nxt` **before** the bit-5 mask described below.
- `o_dat` = {`dhi`, `dlo`}.
- `o_q` is one bit of `o_dat`, selected by `i_lsb`:

| `i_lsb` | `o_q` |
|---|---|
| 0 | `o_dat[0]` |
| 1 | `o_dat[8]` |
| 2 | `o_dat[16]` |
| 3 | `o_dat[24]` |

- `o_op_b`: as given under "Operand mux".

### Register updates (rising edge of `i_clk`)

**`dhi`** updates when shift_en OR cnt_en OR `i_load`; otherwise it holds.

1. If `i_load` = 1 (highest priority): `dhi` takes `i_dat[31:24]`, unmodified.
2. Otherwise `dhi` takes `nxt`, except that bit 5 is forced to 0 when `i_shift_op` AND `i_cnt7` AND NOT cnt_en. All other bits pass through.

**`dlo`** updates when shift_en OR `i_load`; otherwise it holds. cnt_en alone does **not** update `dlo`.

1. If `i_load` = 1: `dlo` takes `i_dat[23:0]`.
2. Otherwise `dlo` shifts right by one: new `dlo[22:0]` is old `dlo[23:1]`, and new `dlo[23]` is old `dhi[0]`.

## Timing

- A parallel load or a shift/count step becomes visible on `o_dat` and `o_q` in the cycle after the enabling edge.
- `o_op_b` follows its inputs in the same cycle.
- `o_sh_done` reflects, in the same cycle, the value that counter or shift mode would produce from the current `dhi` and inputs. In counter mode it first goes high in the cycle where `dhi[5:0]` is 0 (wrapping to 63), assuming bit 5 of the count was initially clear. It also reads high for any current count of 33 to 63, and for 0.
- There is no handshake. `i_load` is a single-cycle strobe that is honoured in any cycle, and holding it reloads every cycle.

## Corner cases

- `i_load` overrides shifting and counting for both registers, including the bit-5 mask.
- shift_en and cnt_en can both be true (`i_shift_op`, `i_en`, `i_init`, `i_bytecnt` = 0, `i_cnt_done`, `i_sh_right`). Then `dhi` takes the counter-mode `nxt` with no mask, and `dlo` shifts, taking the old `dhi[0]`.
- The bit-5 mask depends on neither `i_en` nor `i_init` directly. It applies to any non-load `dhi` write in which `i_shift_op` and `i_cnt7` are 1 and cnt_en is 0. Its purpose is to clear bit 5 of the shift amount as it is shifted in, so the counter starts with bit 5 at 0.
- With `i_shift_op` = 1, `i_init` = 0 and `i_en` = 0, the counter still decrements every cycle.
- With `i_shift_op` = 0, cnt_en is always 0 and the mask never applies.
- Every input combination is legal and follows the rules above. There is no reset, so any external reset has no effect on this module.

## Submodules

None.

## Where it is used

It is instantiated once, as `bufreg2`, in `design/serv_top.v` (module `serv_top`), with `W` passed through from the top level.

| Port | Connected to in `serv_top` |
|---|---|
| `i_clk` | `clk` |
| `i_en` | `cnt_en` (the top-level counter enable, distinct from the internal cnt_en condition above) |
| `i_init` | `init` |
| `i_cnt7` | `cnt7` |
| `i_cnt_done` | `cnt_done` |
| `i_sh_right` | `sh_right` |
| `i_lsb` | `lsb` |
| `i_bytecnt` | `mem_bytecnt` |
| `o_sh_done` | `sh_done` |
| `i_op_b_sel` | `op_b_sel` |
| `i_shift_op` | `shift_op` |
| `i_rs2` | `rs2` |
| `i_imm` | `imm` |
| `o_op_b` | `op_b` |
| `o_q` | `bufreg2_q` |
| `o_dat` | `o_dbus_dat` (data bus write data) |
| `i_load` | `dbus_ack` (data bus acknowledge) |
| `i_dat` | `dbus_rdt` (data bus read data) |

---

## Files

Edit: `serv_bufreg2.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_bufreg2`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_en` | in | 1 |  |
| `i_init` | in | 1 |  |
| `i_cnt7` | in | 1 |  |
| `i_cnt_done` | in | 1 |  |
| `i_sh_right` | in | 1 |  |
| `i_lsb` | in | 2 |  |
| `i_bytecnt` | in | 2 |  |
| `i_op_b_sel` | in | 1 |  |
| `i_shift_op` | in | 1 |  |
| `i_rs2` | in | 1 |  |
| `i_imm` | in | 1 |  |
| `i_load` | in | 1 |  |
| `i_dat` | in | 32 |  |
| `o_sh_done` | out | 1 | |
| `o_op_b` | out | 1 | |
| `o_q` | out | 1 | |
| `o_dat` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_bufreg2.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
