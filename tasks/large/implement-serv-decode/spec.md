# Implement `serv_decode` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_decode`, removed. `serv_decode.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_decode` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `PRE_REGISTER = 1'b1`, `MDU = 1'b0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_decode` is the instruction decoder of the SERV bit-serial RISC-V core. It captures the relevant fields of a fetched instruction word and derives the static control signals used by the state machine, buffer register, control (PC) unit, ALU, memory interface, CSR logic, immediate decoder and register-file interface.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `PRE_REGISTER` | 1: the instruction fields are registered and all outputs are combinational functions of those registers. 0: the fields are taken combinationally from `i_wb_rdt` and every output is instead a register loaded when `i_wb_en` is high. | 1 |
| `MDU` | Enables decoding of multiply/divide (M extension) instructions. | 0 |

Only the `PRE_REGISTER`=1 behaviour is graded. The sections below describe it.

## Ports

**Inputs**
- `clk`: clock. State updates on the rising edge.
- `i_wb_rdt`: bits 31:2 of the instruction word from the instruction bus. Bit numbering is that of the full instruction.
- `i_wb_en`: load strobe. The instruction on `i_wb_rdt` is valid and must be captured.

There is no reset input.

**Outputs**
- To state: `o_sh_right`, `o_bne_or_bge`, `o_cond_branch`, `o_e_op`, `o_ebreak`, `o_branch_op`, `o_shift_op`, `o_rd_op`, `o_two_stage_op`, `o_dbus_en`.
- MDU and extension: `o_mdu_op` (MDU operation), `o_ext_funct3` (funct3 for extensions).
- Buffer register: `o_bufreg_rs1_en`, `o_bufreg_imm_en`, `o_bufreg_clr_lsb`, `o_bufreg_sh_signed`.
- Control/PC: `o_ctrl_jal_or_jalr`, `o_ctrl_utype`, `o_ctrl_pc_rel`, `o_ctrl_mret`.
- ALU: `o_alu_sub`, `o_alu_bool_op`, `o_alu_cmp_eq`, `o_alu_cmp_sig`, `o_alu_rd_sel`.
- Memory interface: `o_mem_signed`, `o_mem_word`, `o_mem_half`, `o_mem_cmd` (1 = write).
- CSR: `o_csr_en`, `o_csr_addr`, `o_csr_mstatus_en`, `o_csr_mie_en`, `o_csr_mcause_en`, `o_csr_source`, `o_csr_d_sel`, `o_csr_imm_en`, `o_mtval_pc`.
- Top level: `o_immdec_ctrl`, `o_immdec_en` (immediate decoder control and enables), `o_op_b_source` (ALU operand B: 0 = immediate, 1 = rs2).
- Register-file interface: `o_rd_mem_en`, `o_rd_csr_en`, `o_rd_alu_en` (select the source of rd data).

## State

All state is loaded from `i_wb_rdt` on a rising `clk` edge when `i_wb_en` is 1, and holds otherwise. There is no reset and no specified initial value.

| Register (suggested name) | Width | Source bits of `i_wb_rdt` |
|---|---|---|
| `opcode` | 5 | 6:2 |
| `funct3` | 3 | 14:12 |
| `op20` | 1 | 20 |
| `op21` | 1 | 21 |
| `op22` | 1 | 22 |
| `op26` | 1 | 26 |
| `imm25` | 1 | 25 |
| `imm30` | 1 | 30 |

Using these register names may help the formal equivalence check match state. `imm25` only affects behaviour when `MDU`=1. No other input bits are used.

## Output functions

All outputs are purely combinational functions of the registers above. They never depend directly on the current inputs.

Notation: `op[n]` is bit n of the stored `opcode` (so `op[4:0]` corresponds to instruction bits 6:2), and `f[n]` is bit n of the stored `funct3`. `&`, `|` and `!` mean AND, OR and NOT. The equations apply to all 32 opcode values and all field combinations, including illegal ones. There are no other special cases or defaults.

Define these helper terms:
- **mdu** = `MDU` & (`op` == 5'b01100) & `imm25`. This is constant 0 at the graded setting.
- **sys** = `op[4]` & `op[2]`.
- **csr_op** = sys & (`f` != 000).

### Operation class and state control

| Output | Value |
|---|---|
| `o_mdu_op` | mdu |
| `o_ext_funct3` | `f` |
| `o_two_stage_op` | 1 if `op[2]`=0; or if `op[4]`=0 and `op[0]`=0 and `f` is one of 001, 101, 010, 011; or if mdu |
| `o_shift_op` | `op[2]` & !`f[1]` & !mdu (no other opcode qualification) |
| `o_branch_op` | `op[4]` |
| `o_dbus_en` | !`op[2]` & !`op[4]` |
| `o_rd_op` | `op[2]` \| (!`op[2]` & `op[4]` & `op[0]`) \| (!`op[2]` & !`op[3]` & !`op[0]`) |
| `o_sh_right` | `f[2]` |
| `o_bne_or_bge` | `f[0]` |
| `o_cond_branch` | !`op[0]` |
| `o_e_op` | sys & !`op21` & (`f` == 000) |
| `o_ebreak` | `op20` (unqualified) |

### Buffer register and PC control

| Output | Value |
|---|---|
| `o_bufreg_rs1_en` | !`op[4]` \| (!`op[1]` & `op[0]`) |
| `o_bufreg_imm_en` | !`op[2]` |
| `o_bufreg_clr_lsb` | `op[4]` & (`op[1:0]` is 00 or 11) |
| `o_bufreg_sh_signed` | `imm30` |
| `o_ctrl_jal_or_jalr` | `op[4]` & `op[0]` |
| `o_ctrl_utype` | !`op[4]` & `op[2]` & `op[0]` |
| `o_ctrl_pc_rel` | OR of four terms: (`op[2:0]` == 000); (`op[1:0]` == 11); (sys & `op20`); (`op[4:3]` == 00) |
| `o_ctrl_mret` | sys & `op21` & (`f` == 000) |

### ALU

| Output | Value |
|---|---|
| `o_alu_sub` | `f[1]` \| `f[0]` \| (`op[3]` & `imm30`) \| `op[4]` |
| `o_alu_bool_op` | `f[1:0]` |
| `o_alu_cmp_eq` | `f[2:1]` == 00 |
| `o_alu_cmp_sig` | 0 for `f` = 011, 110, 111; 1 for all other values |
| `o_alu_rd_sel[0]` | `f` == 000 |
| `o_alu_rd_sel[1]` | `f[2:1]` == 01 |
| `o_alu_rd_sel[2]` | `f[2]` |

### Memory interface

| Output | Value |
|---|---|
| `o_mem_signed` | !`f[2]` |
| `o_mem_word` | `f[1]` |
| `o_mem_half` | `f[0]` |
| `o_mem_cmd` | `op[3]` |

### CSR

The supported CSRs are distinguished by instruction bits 26, 22, 21 and 20. mtvec, mscratch, mepc and mtval live in external (register-file) storage and use `o_csr_en` with `o_csr_addr`. mstatus, mie and mcause have individual enables.

| Output | Value |
|---|---|
| `o_csr_en` | csr_op & (`op20` \| (`op26` & !`op21`)) |
| `o_csr_mstatus_en` | csr_op & !`op26` & !`op22` & !`op20` (`op21` is ignored) |
| `o_csr_mie_en` | csr_op & !`op26` & `op22` & !`op20` (`op21` is ignored) |
| `o_csr_mcause_en` | csr_op & `op21` & !`op20` (`op26` and `op22` are ignored) |
| `o_csr_addr[1]` | `op26` & `op20` |
| `o_csr_addr[0]` | !`op26` \| `op21` |
| `o_csr_source` | `f[1:0]` |
| `o_csr_d_sel` | `f[2]` |
| `o_csr_imm_en` | sys & `f[2]` |
| `o_mtval_pc` | `op[4]` |

For the real CSRs, `o_csr_addr` is 00 for mscratch, 01 for mtvec, 10 for mepc and 11 for mtval.

### Immediate decoder and operand B

| Output | Value |
|---|---|
| `o_immdec_ctrl[0]` | `op[3:0]` == 1000 |
| `o_immdec_ctrl[1]` | (`op[1:0]` == 00) \| (`op[2:1]` == 00) |
| `o_immdec_ctrl[2]` | `op[4]` & !`op[0]` |
| `o_immdec_ctrl[3]` | `op[4]` |
| `o_immdec_en[3]` | `op[4]` \| `op[3]` \| `op[2]` \| !`op[0]` |
| `o_immdec_en[2]` | sys \| !`op[3]` \| `op[0]` |
| `o_immdec_en[1]` | (`op[2:1]` == 01) \| (`op[2]` & `op[0]`) \| `o_csr_imm_en` |
| `o_immdec_en[0]` | !`o_rd_op` |
| `o_op_b_source` | `op[3]` |

### Register-file write source

| Output | Value |
|---|---|
| `o_rd_alu_en` | !`op[0]` & `op[2]` & !`op[4]` & !mdu |
| `o_rd_mem_en` | (!`op[2]` & !`op[0]`) \| mdu |
| `o_rd_csr_en` | csr_op |

## Timing

- When `i_wb_en` is high at a rising edge, all outputs reflect the new instruction immediately after that edge, so during the following cycle.
- While `i_wb_en` is low, all outputs stay constant regardless of changes on `i_wb_rdt`.
- Back-to-back strobes are allowed, and each edge with `i_wb_en` high reloads all fields.
- There is no handshake back to the source and no state machine.

## Corner cases

- Reset elsewhere in the design has no effect here. `i_wb_en` loads the registers even while the rest of the system is in reset.
- Instruction bits 1:0 are not inputs. No legality check is performed.
- Outputs such as `o_ebreak`, `o_shift_op`, the memory signals and the funct3-derived signals are not gated by instruction class beyond what the tables state.
- Several outputs can be active together for unused encodings. For example, `o_csr_mstatus_en`, `o_csr_mcause_en` and `o_csr_en` follow their own equations independently.
- With `MDU`=0, `o_mdu_op` is always 0 and the mdu terms have no effect.

## Submodules

None. The module is self-contained.

## Where it is used

It is instantiated as `decode` in `design/serv_top.v` (module `serv_top`), which passes its own `PRE_REGISTER` and `MDU` parameters through.

- `clk` is the core clock.
- `i_wb_rdt` is driven by the top-level `i_wb_rdt[31:2]`.
- `i_wb_en` is driven by `wb_ibus_ack`, the instruction-bus acknowledge.

The outputs drive internal control nets of the core. Examples are `o_op_b_source` to `op_b_sel`, `o_ctrl_jal_or_jalr` to `jal_or_jalr`, `o_ctrl_pc_rel` to `pc_rel`, and `o_mem_cmd` directly to the top-level data-bus write enable `o_dbus_we`. `o_ext_funct3` drives the top-level port of the same name.

---

## Files

Edit: `serv_decode.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_decode`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_wb_rdt` | in | 30 |  |
| `i_wb_en` | in | 1 |  |
| `o_sh_right` | out | 1 | |
| `o_bne_or_bge` | out | 1 | |
| `o_cond_branch` | out | 1 | |
| `o_e_op` | out | 1 | |
| `o_ebreak` | out | 1 | |
| `o_branch_op` | out | 1 | |
| `o_shift_op` | out | 1 | |
| `o_rd_op` | out | 1 | |
| `o_two_stage_op` | out | 1 | |
| `o_dbus_en` | out | 1 | |
| `o_mdu_op` | out | 1 | |
| `o_ext_funct3` | out | 3 | |
| `o_bufreg_rs1_en` | out | 1 | |
| `o_bufreg_imm_en` | out | 1 | |
| `o_bufreg_clr_lsb` | out | 1 | |
| `o_bufreg_sh_signed` | out | 1 | |
| `o_ctrl_jal_or_jalr` | out | 1 | |
| `o_ctrl_utype` | out | 1 | |
| `o_ctrl_pc_rel` | out | 1 | |
| `o_ctrl_mret` | out | 1 | |
| `o_alu_sub` | out | 1 | |
| `o_alu_bool_op` | out | 2 | |
| `o_alu_cmp_eq` | out | 1 | |
| `o_alu_cmp_sig` | out | 1 | |
| `o_alu_rd_sel` | out | 3 | |
| `o_mem_signed` | out | 1 | |
| `o_mem_word` | out | 1 | |
| `o_mem_half` | out | 1 | |
| `o_mem_cmd` | out | 1 | |
| `o_csr_en` | out | 1 | |
| `o_csr_addr` | out | 2 | |
| `o_csr_mstatus_en` | out | 1 | |
| `o_csr_mie_en` | out | 1 | |
| `o_csr_mcause_en` | out | 1 | |
| `o_csr_source` | out | 2 | |
| `o_csr_d_sel` | out | 1 | |
| `o_csr_imm_en` | out | 1 | |
| `o_mtval_pc` | out | 1 | |
| `o_immdec_ctrl` | out | 4 | |
| `o_immdec_en` | out | 4 | |
| `o_op_b_source` | out | 1 | |
| `o_rd_mem_en` | out | 1 | |
| `o_rd_csr_en` | out | 1 | |
| `o_rd_alu_en` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_decode.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
