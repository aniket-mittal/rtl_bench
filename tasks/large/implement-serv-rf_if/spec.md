# Implement `serv_rf_if` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_rf_if`, removed. `serv_rf_if.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_rf_if` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `WITH_CSR = 1`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_rf_if` is the adapter between the SERV core and its register file, which has two read ports and two write ports. The register file holds the 32 general-purpose registers and four CSRs in one address space. The block:

- selects the register file addresses for reads and writes;
- selects and gates the write data and write enables, including the two CSR writes made on a trap;
- returns read data to the rest of the core.

**The block is purely combinational.** It has no clock, no reset and no stored state. Every output is a function of the current inputs only, with zero cycles of latency. There are no handshakes, stalls or history dependence.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `WITH_CSR` | Nonzero enables CSR and trap support. It also makes register file addresses 6 bits wide. | 1 |
| `W` | Data path width in bits per cycle | 1 |
| `B` | Data MSB index, `W-1` | 0 |

Everything below describes `WITH_CSR = 1`, `W = 1`.

## Ports

- **Register file side:**
  - `i_cnt_en` qualifies both write enables.
  - `o_wreg0`, `o_wdata0`, `o_wen0` form write port 0.
  - `o_wreg1`, `o_wdata1`, `o_wen1` form write port 1.
  - `o_rreg0` / `i_rdata0` form read port 0.
  - `o_rreg1` / `i_rdata1` form read port 1.
- **Trap:**
  - `i_trap`: trap entry.
  - `i_mret`: return from trap.
  - `i_mepc`: exception PC data to save on a trap.
  - `i_mtval_pc`: selects the source of the trap value saved on a trap.
  - `i_bufreg_q`, `i_bad_pc`: the two trap value sources.
  - `o_csr_pc`: CSR read data used as a PC target.
- **CSR:**
  - `i_csr_en`: CSR access active.
  - `i_csr_addr`: selects the CSR.
  - `i_csr`: CSR write data.
  - `o_csr`: CSR read data.
- **Destination register write:**
  - `i_rd_wen`: write request.
  - `i_rd_waddr`: register number.
  - `i_ctrl_rd`, `i_alu_rd`, `i_csr_rd`, `i_mem_rd`: data sources.
  - `i_rd_alu_en`, `i_rd_csr_en`, `i_rd_mem_en`: source enables.
- **Source operands:** `i_rs1_raddr` and `i_rs2_raddr` are register numbers. `o_rs1` and `o_rs2` are their read data.

## Port encodings

Register file addresses are 6 bits, unsigned:

| Address (decimal) | Contents |
|---|---|
| 0–31 | General-purpose registers x0–x31 |
| 32 | CSR: machine scratch (`i_csr_addr` = 0) |
| 33 | CSR: trap vector (`i_csr_addr` = 1) |
| 34 | CSR: exception PC (`i_csr_addr` = 2) |
| 35 | CSR: trap value (`i_csr_addr` = 3) |

## Behaviour and timing contract

### Write port 0

| Output | `i_trap` = 1 | `i_trap` = 0 |
|---|---|---|
| `o_wreg0` | 35 | `i_rd_waddr`, zero-extended |
| `o_wdata0` | `i_bad_pc` if `i_mtval_pc` = 1, else `i_bufreg_q` | `i_ctrl_rd` OR (`i_alu_rd` AND `i_rd_alu_en`) OR (`i_csr_rd` AND `i_rd_csr_en`) OR (`i_mem_rd` AND `i_rd_mem_en`) |

`o_wen0` = `i_cnt_en` AND (`i_trap` OR (`i_rd_wen` AND `i_rd_waddr` ≠ 0)).

### Write port 1

| Output | `i_trap` = 1 | `i_trap` = 0 |
|---|---|---|
| `o_wreg1` | 34 | 32 + `i_csr_addr` |
| `o_wdata1` | `i_mepc` | `i_csr` |

`o_wen1` = `i_cnt_en` AND (`i_trap` OR `i_csr_en`).

### Read addresses

- `o_rreg0` is always `i_rs1_raddr`, zero-extended.
- When `i_trap`, `i_mret` and `i_csr_en` are all 0, `o_rreg1` is `i_rs2_raddr`, zero-extended.
- When any of those three is 1, `o_rreg1` = 32 + K, and `i_rs2_raddr` has no effect. K is a 2-bit value formed as the **bitwise OR** of every active contribution:
  - `i_trap` contributes 1;
  - `i_mret` contributes 2;
  - `i_csr_en` contributes `i_csr_addr`.

### Read data

- `o_rs1` = `i_rdata0`.
- `o_rs2` = `i_rdata1`, always, including during trap, return or CSR access.
- `o_csr` = `i_rdata1` AND `i_csr_en`, so it is 0 when `i_csr_en` = 0.
- `o_csr_pc` = `i_rdata1`, ungated.

## Corner cases

- There is no priority among `i_trap`, `i_mret` and `i_csr_en` on `o_rreg1`; they combine by OR. For example, trap with return gives 35. Trap with CSR access at `i_csr_addr` = 2 gives 35. Return with CSR access at address 1 gives 35.
- `i_trap` overrides the normal address and data on both write ports. It enables both writes (subject to `i_cnt_en`) regardless of `i_rd_wen`, `i_rd_waddr` and `i_csr_en`.
- `i_mret` has no effect on any write output.
- Multiple destination source enables may be active together; their data are ORed. `i_ctrl_rd` has no enable and always contributes when `i_trap` = 0.
- Writes to x0 are suppressed only through `o_wen0`. `o_wreg0` and `o_wdata0` still follow the table.
- Addresses and write data are not gated by `i_cnt_en` or by the write enables. When idle, they still reflect the current inputs.
- `i_csr_en` affects `o_wen1`, `o_rreg1` and `o_csr`. It does not gate `o_wdata1` or `o_wreg1`. It is also independent of `i_rd_csr_en`.
- Reset elsewhere in the design has no direct effect, and back-to-back operations do not interact.

## Where it is used

It is instantiated once, as `rf_if`, in `design/serv_top.v` (module `serv_top`), with `WITH_CSR` and `W` passed through. The drivers there are:

| Port(s) | Top-level signal(s) |
|---|---|
| `i_cnt_en` | `cnt_en` |
| `i_trap`, `i_mret` | `trap`, `mret` |
| `i_mepc` | `wb_ibus_adr[B:0]` |
| `i_mtval_pc`, `i_bufreg_q`, `i_bad_pc` | `mtval_pc`, `bufreg_q`, `bad_pc` |
| `i_csr_en`, `i_csr_addr`, `i_csr` | `csr_en`, `csr_addr`, `csr_in` |
| `i_rd_wen`, `i_rd_waddr` | `rd_en`, `rd_addr` |
| `i_ctrl_rd`, `i_alu_rd`, `i_csr_rd`, `i_mem_rd` | `ctrl_rd`, `alu_rd`, `csr_rd`, `mem_rd` |
| `i_rd_alu_en`, `i_rd_csr_en`, `i_rd_mem_en` | `rd_alu_en`, `rd_csr_en`, `rd_mem_en` |
| `i_rs1_raddr`, `i_rs2_raddr` | `rs1_addr`, `rs2_addr` |
| `i_rdata0`, `i_rdata1` | the top-level ports of the same names |

The register file address, data and enable outputs connect to the top-level ports of the same names. `o_rs1`, `o_rs2`, `o_csr` and `o_csr_pc` drive `rs1`, `rs2`, `rf_csr_out` and `csr_pc`.

---

## Files

Edit: `serv_rf_if.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_rf_if`

| port | dir | width | note |
|---|---|---|---|
| `i_cnt_en` | in | 1 |  |
| `i_rdata0` | in | 1 |  |
| `i_rdata1` | in | 1 |  |
| `i_trap` | in | 1 |  |
| `i_mret` | in | 1 |  |
| `i_mepc` | in | 1 |  |
| `i_mtval_pc` | in | 1 |  |
| `i_bufreg_q` | in | 1 |  |
| `i_bad_pc` | in | 1 |  |
| `i_csr_en` | in | 1 |  |
| `i_csr_addr` | in | 2 |  |
| `i_csr` | in | 1 |  |
| `i_rd_wen` | in | 1 |  |
| `i_rd_waddr` | in | 5 |  |
| `i_ctrl_rd` | in | 1 |  |
| `i_alu_rd` | in | 1 |  |
| `i_rd_alu_en` | in | 1 |  |
| `i_csr_rd` | in | 1 |  |
| `i_rd_csr_en` | in | 1 |  |
| `i_mem_rd` | in | 1 |  |
| `i_rd_mem_en` | in | 1 |  |
| `i_rs1_raddr` | in | 5 |  |
| `i_rs2_raddr` | in | 5 |  |
| `o_wreg0` | out | 6 | |
| `o_wreg1` | out | 6 | |
| `o_wen0` | out | 1 | |
| `o_wen1` | out | 1 | |
| `o_wdata0` | out | 1 | |
| `o_wdata1` | out | 1 | |
| `o_rreg0` | out | 6 | |
| `o_rreg1` | out | 6 | |
| `o_csr_pc` | out | 1 | |
| `o_csr` | out | 1 | |
| `o_rs1` | out | 1 | |
| `o_rs2` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_rf_if.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
