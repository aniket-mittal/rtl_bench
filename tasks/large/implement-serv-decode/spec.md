# Implement `serv_decode` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_decode`, removed. `serv_decode.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_decode` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `PRE_REGISTER = 1'b1`, `MDU = 1'b0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_decode` is the instruction decoder of the SERV bit-serial RISC-V core. It takes an instruction word from the instruction bus and produces the static control signals for the rest of the core: state sequencing, buffer register, PC control, ALU, memory interface, CSRs, immediate decoder and register-file write selection. It does no legality checking. Every input encoding, including reserved and illegal ones, produces outputs according to the formulas below.

## Parameters

| Name | Meaning |
|---|---|
| `PRE_REGISTER` | Selects where the clock-edge boundary sits relative to the decode logic. With 1 (the graded value), outputs are a decode of the instruction most recently accepted at a clock edge. With 0, the decoded outputs themselves are captured at the accepting edge. Port timing is the same in both cases. |
| `MDU` | Enables multiply/divide extension decoding. Graded at 0, so there is no MDU decoding: `o_mdu_op` is always 0 and instruction bit 25 has no effect on any output. |

## Ports

| Group | Ports |
|---|---|
| Clock | `clk` (rising edge) |
| Instruction input | `i_wb_rdt[31:2]`: instruction bits 31..2. `i_wb_en`: accept this word |
| To state control | `o_sh_right`, `o_bne_or_bge`, `o_cond_branch`, `o_e_op`, `o_ebreak`, `o_branch_op`, `o_shift_op`, `o_rd_op`, `o_two_stage_op`, `o_dbus_en` |
| Extension | `o_mdu_op`, `o_ext_funct3` |
| Buffer register | `o_bufreg_rs1_en`, `o_bufreg_imm_en`, `o_bufreg_clr_lsb`, `o_bufreg_sh_signed` |
| PC control | `o_ctrl_jal_or_jalr`, `o_ctrl_utype`, `o_ctrl_pc_rel`, `o_ctrl_mret` |
| ALU | `o_alu_sub`, `o_alu_bool_op`, `o_alu_cmp_eq`, `o_alu_cmp_sig`, `o_alu_rd_sel` |
| Memory interface | `o_mem_signed`, `o_mem_word`, `o_mem_half`, `o_mem_cmd` |
| CSR | `o_csr_en`, `o_csr_addr`, `o_csr_mstatus_en`, `o_csr_mie_en`, `o_csr_mcause_en`, `o_csr_source`, `o_csr_d_sel`, `o_csr_imm_en`, `o_mtval_pc` |
| Top level / immediate | `o_immdec_ctrl`, `o_immdec_en`, `o_op_b_source` |
| Register file interface | `o_rd_mem_en`, `o_rd_csr_en`, `o_rd_alu_en` |

## Behaviour and timing contract

- A word is accepted at each rising edge of `clk` where `i_wb_en` is 1.
- Every output reflects the word accepted at the **most recent** such edge. The new decode is visible right after that edge (one-edge latency).
- While `i_wb_en` is 0, all outputs hold, whatever `i_wb_rdt` does. There is no combinational path from any input to any output.
- Back-to-back accepts are allowed. Each edge with `i_wb_en` = 1 fully replaces the previous decode. No output depends on older words.
- There is no reset port, handshake response, stall, flush or kill. System reset has no effect on this module. Before the first accept, output values are unspecified (no defined initial value is required), except constants such as `o_mdu_op` = 0.

## Port encodings and output functions

In this section, **bN** means the value `i_wb_rdt[N]` had at the most recent accepting edge. **f3** is {b14,b13,b12}. The major opcode is `i_wb_rdt[6:2]`: LOAD 00000, MISC-MEM 00011, OP-IMM 00100, AUIPC 00101, STORE 01000, OP 01100, LUI 01101, BRANCH 11000, JALR 11001, JAL 11011, SYSTEM 11100. The formulas apply to all 32 values. Notation: `!` is NOT, `&` is AND, `|` is OR.

| Output | Value |
|---|---|
| `o_sh_right` | b14 |
| `o_bne_or_bge` | b12 |
| `o_cond_branch` | !b2 |
| `o_branch_op`, `o_mtval_pc` | b6 |
| `o_dbus_en` | !b4 & !b6 |
| `o_two_stage_op` | !b4 \| (!b2 & !b6 & (f3 is 1, 2, 3 or 5)) |
| `o_shift_op` | b4 & !b13 |
| `o_rd_op` | b4 \| (b6 & b2) \| (!b5 & !b2) |
| `o_e_op` | b6 & b4 & !b21 & (f3 = 0) |
| `o_ebreak` | b20 (for any opcode) |
| `o_ctrl_mret` | b6 & b4 & b21 & (f3 = 0) |
| `o_mdu_op` | 0 |
| `o_ext_funct3` | f3 |
| `o_bufreg_rs1_en` | !b6 \| (!b3 & b2) |
| `o_bufreg_imm_en` | !b4 |
| `o_bufreg_clr_lsb` | b6 & (b3 equals b2) |
| `o_bufreg_sh_signed` | b30 |
| `o_ctrl_jal_or_jalr` | b6 & b2 |
| `o_ctrl_utype` | !b6 & b4 & b2 |
| `o_ctrl_pc_rel` | ({b4,b3,b2} = 000) \| (b3 & b2) \| (b6 & b4 & b20) \| (!b6 & !b5) |
| `o_alu_sub` | b12 \| b13 \| (b5 & b30) \| b6 |
| `o_alu_bool_op` | {b13,b12}; for logic ops 00 = XOR, 10 = OR, 11 = AND |
| `o_alu_cmp_eq` | f3 is 0 or 1 |
| `o_alu_cmp_sig` | !((b12 & b13) \| (b13 & b14)) |
| `o_alu_rd_sel` | bit 0 (add/sub) = (f3 = 0); bit 1 (set-less-than) = (f3 is 2 or 3); bit 2 (boolean) = b14. All bits are 0 for f3 = 1 |
| `o_mem_signed` | !b14 |
| `o_mem_word` | b13 |
| `o_mem_half` | b12 |
| `o_mem_cmd` | b5 (1 = store/write) |
| `o_op_b_source` | b5 (0 = immediate, 1 = rs2) |
| `o_rd_alu_en` | !b2 & b4 & !b6 |
| `o_rd_mem_en` | !b2 & !b4 |
| `o_rd_csr_en` | b6 & b4 & (f3 ≠ 0) |

### CSR outputs

Below, "CSR access" means the condition given for `o_rd_csr_en`.

| Output | Value |
|---|---|
| `o_csr_en` | CSR access & (b20 \| (b26 & !b21)) |
| `o_csr_mstatus_en` | CSR access & !b26 & !b22 & !b20 |
| `o_csr_mie_en` | CSR access & !b26 & b22 & !b20 |
| `o_csr_mcause_en` | CSR access & b21 & !b20 |
| `o_csr_addr` | bit 1 = b26 & b20; bit 0 = !b26 \| b21 |
| `o_csr_source` | {b13,b12} |
| `o_csr_d_sel` | b14 |
| `o_csr_imm_en` | b6 & b4 & b14 (also true for f3 = 100) |

For the supported CSRs, `o_csr_addr` is: mscratch (0x340) = 00, mtvec (0x305) = 01, mepc (0x341) = 10, mtval (0x343) = 11. mstatus (0x300), mie (0x304) and mcause (0x342) use their individual enables.

### Immediate decoder controls

| Bit | Value |
|---|---|
| `o_immdec_ctrl[0]` | {b5,b4,b3,b2} = 1000 |
| `o_immdec_ctrl[1]` | ({b3,b2} = 00) \| ({b4,b3} = 00) |
| `o_immdec_ctrl[2]` | b6 & !b2 |
| `o_immdec_ctrl[3]` | b6 |
| `o_immdec_en[3]` | b6 \| b5 \| b4 \| !b2 |
| `o_immdec_en[2]` | (b6 & b4) \| !b5 \| b2 |
| `o_immdec_en[1]` | ({b4,b3} = 01) \| (b4 & b2) \| `o_csr_imm_en` |
| `o_immdec_en[0]` | !`o_rd_op` |

## Corner cases

- Only bits 2–6, 12–14, 20, 21, 22, 26 and 30 affect outputs at `MDU` = 0.
- Several outputs may be asserted together for odd encodings. There is no priority or mutual exclusion beyond the formulas.
- CSR addresses are only partially decoded, using b20, b21, b22 and b26. Other address bits are ignored.
- Field-derived outputs (memory, ALU, shift, immediate, etc.) are driven for every opcode, whether or not they are meaningful for it.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it once, passing through `PRE_REGISTER` and `MDU`. `i_wb_rdt` is driven by `serv_top`'s `i_wb_rdt[31:2]`, and `i_wb_en` by `wb_ibus_ack` (instruction bus acknowledge). `o_mem_cmd` drives the data bus write enable `o_dbus_we`, and `o_op_b_source` drives the operand-B select.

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
