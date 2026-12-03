# Implement `serv_rf_if` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_rf_if`, removed. `serv_rf_if.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_rf_if` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `WITH_CSR = 1`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## `serv_rf_if` specification

## Purpose

`serv_rf_if` is the glue logic between the SERV core and its register file (RF), which has two write ports and two read ports. It:

- selects the data, address and enable for both RF write ports (normal rd and CSR writes, or `mtval`/`mepc` writes on a trap);
- selects the addresses of both RF read ports (rs1, and rs2, a CSR, `mtvec` or `mepc`);
- routes RF read data back to the core.

The module is **purely combinational**. It has no clock, reset, registers or state machine. Every output is a function of the current-cycle inputs only, with zero latency and no handshake.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `WITH_CSR` | Nonzero: CSRs are stored in the RF above the 32 GPRs, and register addresses are 6 bits (`4+WITH_CSR` is the MSB index). Zero: no CSR support, 5-bit addresses. | 1 |
| `W` | Datapath width in bits processed per cycle | 1 |
| `B` | MSB index of data buses, equal to `W-1` | 0 |

Choose between the two variants below at elaboration time (generate on `WITH_CSR` being nonzero). Data operations are bitwise across `W` bits, and every one-bit enable that gates data applies to all `W` bits (replicate it).

## Ports

**RF interface**
- `i_cnt_en`: the core's bit counter is active. It qualifies both write enables.
- `o_wreg0`, `o_wreg1`: write addresses for ports 0 and 1.
- `o_wen0`, `o_wen1`: write enables.
- `o_wdata0`, `o_wdata1`: write data.
- `o_rreg0`, `o_rreg1`: read addresses.
- `i_rdata0`, `i_rdata1`: read data from ports 0 and 1.

**Trap interface**
- `i_trap`: a trap is being taken.
- `i_mret`: an MRET instruction is executing.
- `i_mepc`: PC value to save into `mepc`.
- `i_mtval_pc`: selects the source of the `mtval` value.
- `i_bufreg_q`: `mtval` source when `i_mtval_pc` = 0.
- `i_bad_pc`: `mtval` source when `i_mtval_pc` = 1.
- `o_csr_pc`: PC value read from the RF (`mtvec` or `mepc`).

**CSR interface**
- `i_csr_en`: an RF-resident CSR is being accessed.
- `i_csr_addr`: which of the four RF CSRs.
- `i_csr`: new CSR value to write.
- `o_csr`: old CSR value read from the RF.

**Rd write port**
- `i_rd_wen`: rd write requested.
- `i_rd_waddr`: rd index.
- `i_ctrl_rd`: rd data from the control unit (not gated by any enable).
- `i_alu_rd`, `i_rd_alu_en`: ALU result and its select.
- `i_csr_rd`, `i_rd_csr_en`: CSR result and its select.
- `i_mem_rd`, `i_rd_mem_en`: memory load result and its select.

**Read ports**
- `i_rs1_raddr`, `o_rs1`: rs1 index and data.
- `i_rs2_raddr`, `o_rs2`: rs2 index and data.

## RF address map (WITH_CSR nonzero)

| Address | Binary | Contents |
|---|---|---|
| 0–31 | `0xxxxx` | GPRs x0–x31 |
| 32 | `100000` | mscratch |
| 33 | `100001` | mtvec |
| 34 | `100010` | mepc |
| 35 | `100011` | mtval |

## Behaviour with WITH_CSR nonzero (graded configuration)

### Write side

Define an internal "effective rd write" as `i_rd_wen` AND (`i_rd_waddr` ≠ 0). Writes to x0 are suppressed.

Define the "rd value" as the bitwise OR of:
- `i_ctrl_rd` (always included);
- `i_alu_rd` if `i_rd_alu_en`;
- `i_csr_rd` if `i_rd_csr_en`;
- `i_mem_rd` if `i_rd_mem_en`.

There is no priority among these. Multiple enabled sources are ORed together.

Define the "mtval value" as `i_bad_pc` if `i_mtval_pc` = 1, else `i_bufreg_q`.

| Output | `i_trap` = 1 | `i_trap` = 0 |
|---|---|---|
| `o_wdata0` | mtval value | rd value |
| `o_wdata1` | `i_mepc` | `i_csr` |
| `o_wreg0` | 35 | `i_rd_waddr`, zero-extended to 6 bits |
| `o_wreg1` | 34 | 32 + `i_csr_addr` (upper four bits `1000`, lower two bits `i_csr_addr`) |

Write enables:
- `o_wen0` = `i_cnt_en` AND (`i_trap` OR effective rd write)
- `o_wen1` = `i_cnt_en` AND (`i_trap` OR `i_csr_en`)

Data and address outputs are not gated by `i_cnt_en` or by the write enables. `i_mret` has no effect on the write side.

### Read side

`o_rreg0` = `i_rs1_raddr`, zero-extended to 6 bits. It is unconditional.

For `o_rreg1`, define "rs2 selected" as true only when `i_trap`, `i_mret` and `i_csr_en` are all 0.

| Bits of `o_rreg1` | Value |
|---|---|
| [5] | NOT (rs2 selected) |
| [4:2] | `i_rs2_raddr[4:2]` if rs2 selected, else 0 |
| [1:0] | bitwise OR of the four contributions below |

Contributions to bits [1:0]:
- `01` if `i_trap`;
- `10` if `i_mret`;
- `i_csr_addr` if `i_csr_en`;
- `i_rs2_raddr[1:0]` if rs2 selected.

The result for normal cases:

| Condition (only this one active) | `o_rreg1` |
|---|---|
| none | `i_rs2_raddr` (0–31) |
| `i_trap` | 33 (mtvec) |
| `i_mret` | 34 (mepc) |
| `i_csr_en` | 32 + `i_csr_addr` |

When several of `i_trap`, `i_mret` and `i_csr_en` are active together, there is **no priority**: the low two bits are ORed. For example:
- trap and mret give 35;
- trap and csr_en give 32 + (`i_csr_addr` OR 1);
- mret and csr_en give 32 + (`i_csr_addr` OR 2);
- all three give 35.

### Read data outputs

| Output | Value |
|---|---|
| `o_rs1` | `i_rdata0` |
| `o_rs2` | `i_rdata1` |
| `o_csr` | `i_rdata1` if `i_csr_en`, else all zeros. It is not affected by `i_trap` or `i_mret`. |
| `o_csr_pc` | `i_rdata1`, unconditionally |

## Behaviour with WITH_CSR = 0 (not graded, include for completeness)

| Output | Value |
|---|---|
| `o_wdata0` | `i_ctrl_rd` OR (`i_alu_rd` if `i_rd_alu_en`) OR (`i_mem_rd` if `i_rd_mem_en`). The CSR source is excluded. |
| `o_wdata1` | 0 |
| `o_wreg0` | `i_rd_waddr` |
| `o_wreg1` | 0 |
| `o_wen0` | `i_cnt_en` AND `i_rd_wen` AND (`i_rd_waddr` ≠ 0) |
| `o_wen1` | 0 |
| `o_rreg0` | `i_rs1_raddr` |
| `o_rreg1` | `i_rs2_raddr` |
| `o_rs1` | `i_rdata0` |
| `o_rs2` | `i_rdata1` |
| `o_csr` | 0 |
| `o_csr_pc` | 0 |

## Timing and corner cases

- All outputs respond in the same cycle as their inputs. Nothing carries over to the next cycle, and reset has no relevance.
- A trap forces both write enables high whenever `i_cnt_en` = 1, regardless of `i_rd_wen`, `i_rd_waddr` and `i_csr_en`.
- With `i_rd_waddr` = 0 and no trap, `o_wen0` = 0, but `o_wreg0` and `o_wdata0` still follow their normal functions.
- `o_wreg1` and `o_wdata1` take their non-trap values even when `i_csr_en` = 0.
- With no rd source enabled and no trap, `o_wdata0` = `i_ctrl_rd`.

## Submodules

None.

## Where it is used

It is instantiated once, as `rf_if`, in `design/serv_top.v` (module `serv_top`), with `WITH_CSR` and `W` passed down from the parent and `B` left at its default.

| Ports | Connected in `serv_top` to |
|---|---|
| `i_cnt_en` | `cnt_en` |
| RF interface ports (`o_wreg*`, `o_wen*`, `o_wdata*`, `o_rreg*`, `i_rdata*`) | identically named `serv_top` signals |
| `i_trap`, `i_mret` | `trap`, `mret` |
| `i_mepc` | `wb_ibus_adr[B:0]` |
| `i_mtval_pc`, `i_bufreg_q`, `i_bad_pc` | `mtval_pc`, `bufreg_q`, `bad_pc` |
| `o_csr_pc` | `csr_pc` |
| `i_csr_en`, `i_csr_addr`, `i_csr` | `csr_en`, `csr_addr`, `csr_in` |
| `o_csr` | `rf_csr_out` |
| `i_rd_wen`, `i_rd_waddr` | `rd_en`, `rd_addr` |
| `i_ctrl_rd` | `ctrl_rd` |
| `i_alu_rd`, `i_rd_alu_en` | `alu_rd`, `rd_alu_en` |
| `i_csr_rd`, `i_rd_csr_en` | `csr_rd`, `rd_csr_en` |
| `i_mem_rd`, `i_rd_mem_en` | `mem_rd`, `rd_mem_en` |
| `i_rs1_raddr`, `o_rs1` | `rs1_addr`, `rs1` |
| `i_rs2_raddr`, `o_rs2` | `rs2_addr`, `rs2` |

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
