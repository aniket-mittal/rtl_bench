# Implement `serv_immdec` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_immdec`, removed. `serv_immdec.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_immdec` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `SHARED_RFADDR_IMM_REGS = 1`, `W = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_immdec` is the immediate decoder of the bit-serial SERV RISC-V core. When an instruction word arrives from the instruction bus, the module captures bits 31:7. While the core's bit counter runs, it shifts these fields through a set of shift registers, so that the immediate appears serially, LSB first, on `o_imm`. The same registers supply the register-file addresses (rd, rs1, rs2) and the serial CSR immediate (zimm).

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `W` | Datapath width in bits per cycle (1 or 4 in the core). | 1 |
| `SHARED_RFADDR_IMM_REGS` | Nonzero: the register addresses are read directly from the immediate shift registers, with no separate address registers. Zero: separate address registers. | 1 |

Only `W` = 1 with `SHARED_RFADDR_IMM_REGS` = 1 is graded, and this specification describes only that configuration.

## Ports

**Clock**
- `i_clk`: all state updates on its rising edge.

**State**
- `i_cnt_en`: the serial counter is active, so shifting is allowed.
- `i_cnt_done`: marks the last cycle of a serial pass. It makes `o_imm` show the sign bit.

**Control**
- `i_immdec_en[3:0]`: per-register shift enables (see Behaviour).
- `i_csr_imm_en`: a CSR immediate is in use. It forces the sign bit to 0, because CSR immediates are zero-extended.
- `i_ctrl[3:0]`: selects the shift-chain routing and the output tap.

**Register addresses (outputs)**
- `o_rd_addr`, `o_rs1_addr`, `o_rs2_addr`: destination and source register numbers.

**Data (outputs)**
- `o_csr_imm`: serial CSR immediate bit.
- `o_imm`: serial instruction immediate bit.

**Instruction input**
- `i_wb_en`: the instruction word is valid; load it.
- `i_wb_rdt[31:7]`: instruction bits. The indices are the instruction's own bit numbers.

## Behaviour

### State

There is **no reset** (the module has no reset port) and no initial value. Registers are undefined until loaded or shifted. All are clocked on the rising edge of `i_clk`.

The names below are the original's register names. Using the same names, widths and bit order is recommended for the formal equivalence check. In the original they sit inside a generate block labelled `gen_immdec_w_eq_1` (chosen when `W` = 1). The shared/separate address choice is a nested generate, with the shared branch labelled `gen_shared_imm_regs`.

| Register | Width | Loaded from instruction |
|---|---|---|
| `imm31` | 1 | bit 31 |
| `imm19_12_20` | 9 | register bits 8:1 = instruction bits 19:12; register bit 0 = instruction bit 20 |
| `imm7` | 1 | bit 7 |
| `imm30_25` | 6 | bits 30:25 (register bit 0 = instruction bit 25) |
| `imm24_20` | 5 | bits 24:20 (register bit 0 = instruction bit 20) |
| `imm11_7` | 5 | bits 11:7 (register bit 0 = instruction bit 7) |

### Sign bit (combinational)

`signbit` = `imm31` AND NOT `i_csr_imm_en`.

It uses the current registered `imm31` and the current value of `i_csr_imm_en`. `i_csr_imm_en` does not alter what is stored in `imm31`.

### Register updates

For every register, **`i_wb_en` = 1 has priority**: the register loads the instruction field from the table above, whatever the values of `i_cnt_en` and `i_immdec_en`. When `i_wb_en` = 0, a register shifts only if its shift condition holds; otherwise it holds its value.

A "right shift" means that each bit i takes the old bit i+1, the old bit 0 is dropped from that register, and the stated source enters at the MSB. All sources are the values from before the clock edge, and all registers update simultaneously.

| Register | Shift condition (with `i_wb_en` = 0) | New value on shift |
|---|---|---|
| `imm31` | never | holds; it changes only on load |
| `imm19_12_20` | `i_cnt_en` and `i_immdec_en[1]` | right shift; new bit 8 = `signbit` if `i_ctrl[3]`, else `imm24_20[0]` |
| `imm7` | `i_cnt_en` (**not** gated by any `i_immdec_en` bit) | `signbit` |
| `imm30_25` | `i_cnt_en` and `i_immdec_en[3]` | right shift; new bit 5 is chosen by priority: if `i_ctrl[2]`, `imm7`; else if `i_ctrl[1]`, `signbit`; else `imm19_12_20[0]` |
| `imm24_20` | `i_cnt_en` and `i_immdec_en[2]` | right shift; new bit 4 = `imm30_25[0]` |
| `imm11_7` | `i_cnt_en` and `i_immdec_en[0]` | right shift; new bit 4 = `imm30_25[0]` |

A source register supplies its current value even when it is not itself enabled to shift in that cycle.

### Outputs (all combinational from state and, where noted, inputs)

| Output | Function |
|---|---|
| `o_rs1_addr` | `imm19_12_20[8:4]` |
| `o_rs2_addr` | `imm24_20[4:0]` |
| `o_rd_addr` | `imm11_7[4:0]` |
| `o_csr_imm` | `imm19_12_20[4]` |
| `o_imm` | if `i_cnt_done`: `signbit`; else if `i_ctrl[0]`: `imm11_7[0]`; else `imm24_20[0]` |

`o_imm` depends combinationally on `i_cnt_done`, `i_ctrl[0]` and, through `signbit`, `i_csr_imm_en`. It does not depend on `i_cnt_en`, `i_immdec_en` or `i_wb_en`. The other outputs depend only on registers.

## Timing

- **Load:** when `i_wb_en` is high at a rising edge, the new fields are visible from the following cycle. At that point `o_rs1_addr` equals instruction bits 19:15, `o_rs2_addr` bits 24:20, `o_rd_addr` bits 11:7, and `o_csr_imm` bit 15. There is no same-cycle bypass from `i_wb_rdt` to any output, and no handshake back to the source.
- **Shift:** each enabled edge advances the chains by one bit. `o_imm` presents the current tap before the edge.
- **Address validity:** shifting disturbs the address outputs of whichever registers are enabled. A register whose enable bit is low keeps its address stable throughout the count.
- **CSR immediate:** while `imm19_12_20` shifts, `o_csr_imm` presents instruction bits 15, 16, 17, 18, 19 over successive shifts, starting with bit 15 before the first shift. Later bits are whatever has been shifted in.

## Corner cases

- `i_wb_en` and `i_cnt_en` high together: all registers load; nothing shifts.
- `i_wb_en` may be held high or pulse at any time, including in the middle of a count. It reloads every time.
- `i_cnt_en` high with `i_immdec_en` = 0: only `imm7` changes.
- `i_cnt_done` affects only `o_imm`. It neither loads nor stops shifting.
- All 16 values of `i_ctrl` and of `i_immdec_en` are legal inputs and follow the rules above. For example, with `i_ctrl[2]` and `i_ctrl[1]` both set, `imm7` wins.
- In the load cycle itself, `signbit` and `o_imm` still reflect the old register contents.

## Submodules

None. The module is self-contained.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it once, as `immdec`. It passes only `W`, so `SHARED_RFADDR_IMM_REGS` keeps its default of 1.

| Port | Connected to in `serv_top` |
|---|---|
| `i_clk` | `clk` |
| `i_cnt_en` | `cnt_en` |
| `i_cnt_done` | `cnt_done` |
| `i_immdec_en` | `immdec_en` |
| `i_csr_imm_en` | `csr_imm_en` |
| `i_ctrl` | `immdec_ctrl` |
| `o_rd_addr`, `o_rs1_addr`, `o_rs2_addr` | `rd_addr`, `rs1_addr`, `rs2_addr` |
| `o_csr_imm` | `csr_imm` |
| `o_imm` | `imm` (for example, the `i_imm` input of `serv_bufreg`) |
| `i_wb_en` | `wb_ibus_ack` (instruction-bus acknowledge) |
| `i_wb_rdt` | `i_wb_rdt[31:7]` |

---

## Files

Edit: `serv_immdec.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_immdec`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_cnt_en` | in | 1 |  |
| `i_cnt_done` | in | 1 |  |
| `i_immdec_en` | in | 4 |  |
| `i_csr_imm_en` | in | 1 |  |
| `i_ctrl` | in | 4 |  |
| `i_wb_en` | in | 1 |  |
| `i_wb_rdt` | in | 25 |  |
| `o_rd_addr` | out | 5 | |
| `o_rs1_addr` | out | 5 | |
| `o_rs2_addr` | out | 5 | |
| `o_csr_imm` | out | 1 | |
| `o_imm` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_immdec.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
