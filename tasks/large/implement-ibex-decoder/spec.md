# Implement `ibex_decoder` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_decoder`, removed. `ibex_decoder.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_decoder` is used.

It is instantiated in `design/ibex_id_stage.v` (module `ibex_id_stage`).

Graded at parameter values: `RV32E = 1'b0`, `RV32M = 1`, `RV32B = 1`, `BranchTargetALU = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_decoder` is the instruction decoder of the Ibex RISC-V core and sits in the ID stage. From the 32-bit (already decompressed) instruction it produces:

- immediates and register-file addresses and enables
- ALU, multiplier/divider, CSR and load/store control
- jump, branch and special-instruction flags
- the illegal-instruction indication

It is purely combinational except for **one 1-bit register** used to sequence three-operand (rs3) bit-manipulation instructions.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `RV32E` | 1 = only 16 registers (x16–x31 are illegal) | 0 |
| `RV32M` | Multiplier/divider variant: 0 = none, 1 = slow, 2 = fast, 3 = single cycle | 1 (M supported) |
| `RV32B` | Bit-manipulation level: 0 = none, 1 = balanced, 2 = OTEarlGrey, 3 = full | 1 (balanced) |
| `BranchTargetALU` | 1 = a separate adder computes branch/jump targets | 1 |

All behaviour below is for the graded values. With `RV32E` = 0 there is no register-range check, so `illegal_insn_o` is just the internal illegal flag and `rf_we_o` is just the internal write enable. (With `RV32E` = 1 the original also flags illegal, and kills `rf_we_o`, when bit 4 is set on a used register address: port A when the ALU operand A select is register A, port B when operand B select is register B, or the write address when writing.)

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Clock and asynchronous active-low reset, used only by the rs3 register |
| Controller flags | `illegal_insn_o` | Illegal instruction |
| | `ebrk_insn_o`, `mret_insn_o`, `dret_insn_o`, `ecall_insn_o`, `wfi_insn_o` | EBREAK, MRET, DRET, ECALL, WFI decoded |
| | `jump_set_o` | Take the jump (first cycle) |
| | `branch_taken_i` | Branch decision; selects the branch-target offset |
| | `icache_inval_o` | Invalidate the instruction cache (FENCE.I) |
| | `jump_in_dec_o`, `branch_in_dec_o` | A jump or branch is being decoded |
| Instruction | `instr_first_cycle_i` | First cycle of this instruction in ID |
| | `instr_rdata_i` | Instruction word for the main decoder |
| | `instr_rdata_alu_i` | Replica of the instruction for the ALU decoder (fan-out relief) |
| | `illegal_c_insn_i` | Compressed decoding failed |
| Operand selects | `imm_a_mux_sel_o`, `imm_b_mux_sel_o` | ALU immediate selects |
| | `bt_a_mux_sel_o`, `bt_b_mux_sel_o` | Branch-target adder operand selects |
| | `alu_op_a_mux_sel_o`, `alu_op_b_mux_sel_o` | ALU operand selects |
| Immediates | `imm_i_type_o`, `imm_s_type_o`, `imm_b_type_o`, `imm_u_type_o`, `imm_j_type_o`, `zimm_rs1_type_o` | Extracted immediates |
| Register file | `rf_wdata_sel_o`, `rf_we_o`, `rf_raddr_a_o`, `rf_raddr_b_o`, `rf_waddr_o`, `rf_ren_a_o`, `rf_ren_b_o` | Write-data source, write enable, addresses, read-used flags |
| ALU | `alu_operator_o`, `alu_multicycle_o` | Operation, and multicycle ALU operation flag |
| Mult/div | `mult_en_o`, `div_en_o`, `mult_sel_o`, `div_sel_o`, `multdiv_operator_o`, `multdiv_signed_mode_o` | Enables (gated by legality), ungated selects, operation, signedness |
| CSR | `csr_access_o`, `csr_op_o`, `csr_addr_o` | CSR instruction, operation, address |
| LSU | `data_req_o`, `data_we_o`, `data_type_o`, `data_sign_extension_o` | Request, store, size, load sign extension |

## Behaviour

### Two independent decoders

The testbench drives `instr_rdata_i` and `instr_rdata_alu_i` independently, so each output must use the correct one.

- **ALU decoder**, from `instr_rdata_alu_i` (called A below), with `instr_first_cycle_i` and `branch_taken_i`: `alu_operator_o`, `alu_op_a_mux_sel_o`, `alu_op_b_mux_sel_o`, `imm_a_mux_sel_o`, `imm_b_mux_sel_o`, `bt_a_mux_sel_o`, `bt_b_mux_sel_o`, `alu_multicycle_o`, `mult_sel_o`, `div_sel_o`, and the rs3 register's next value.
- **Everything else** comes from `instr_rdata_i` (called I below).

A[19:15] and A[11:7] are unused. Opcodes are the full bits [6:0]. "f3" means bits [14:12].

### Wires that depend only on I (never gated by legality)

| Output | Value |
|---|---|
| `imm_i_type_o` | I[31:20], sign-extended from I[31] |
| `imm_s_type_o` | {I[31:25], I[11:7]}, sign-extended |
| `imm_b_type_o` | {I[31], I[7], I[30:25], I[11:8], 0}, sign-extended (13-bit value) |
| `imm_u_type_o` | {I[31:12], twelve zeros} |
| `imm_j_type_o` | {I[31], I[19:12], I[20], I[30:21], 0}, sign-extended (21-bit value) |
| `zimm_rs1_type_o` | I[19:15], zero-extended |
| `csr_addr_o` | I[31:20] |
| `rf_raddr_b_o` | I[24:20] |
| `rf_waddr_o` | I[11:7] |
| `rf_raddr_a_o` | I[31:27] if (rs3 register = 1 and `instr_first_cycle_i` = 0); otherwise I[19:15] |

`zimm_rs1_type_o` and the CSR rs1 check below always use I[19:15], even when `rf_raddr_a_o` is showing rs3.

### Sequential state: the rs3 register

- There is one flop, with asynchronous reset to 0 when `rst_ni` is low.
- On every rising edge of `clk_i` out of reset it loads "use_rs3_next". There is no enable.
- use_rs3_next = `instr_first_cycle_i` AND (A is an rs3 instruction). The rs3 instructions are:
  - A opcode 0x33, A[26] = 1, f3 = 001 or 101 (A[25] either value, A[31:27] ignored)
  - A opcode 0x13, f3 = 101, A[26] = 1
- It does not depend on I, on illegality, or on `illegal_c_insn_i`.
- Its only effect is on `rf_raddr_a_o`, which also requires `instr_first_cycle_i` = 0 in the current cycle.

### Main decoder (from I)

**Defaults:** all of the following are 0: `jump_in_dec_o`, `jump_set_o`, `branch_in_dec_o`, `icache_inval_o`, `multdiv_operator_o`, `multdiv_signed_mode_o`, `rf_wdata_sel_o`, internal rf_we, `rf_ren_a_o`, `rf_ren_b_o`, `csr_access_o`, internal csr_op, `data_we_o`, `data_type_o`, `data_sign_extension_o`, `data_req_o`, internal illegal, and the five special-instruction flags.

| Opcode | Settings | Illegal when |
|---|---|---|
| 0x6F JAL | `jump_in_dec_o`=1; rf_we=1 (both cycles); `jump_set_o`=`instr_first_cycle_i` | never |
| 0x67 JALR | as JAL, plus `rf_ren_a_o`=1 | f3 ≠ 000 |
| 0x63 BRANCH | `branch_in_dec_o`=1; both ren=1; no rf_we | f3 = 010 or 011 |
| 0x23 STORE | both ren=1; `data_req_o`=1; `data_we_o`=1; `data_type_o` from I[13:12]: 00→2, 01→1, 10→0, 11→0 | I[14]=1, or I[13:12]=11 |
| 0x03 LOAD | `rf_ren_a_o`=1; `data_req_o`=1; `data_sign_extension_o`=NOT I[14]; `data_type_o` as for store. **rf_we stays 0** | I[13:12]=11, or (I[13:12]=10 and I[14]=1) |
| 0x37 LUI, 0x17 AUIPC | rf_we=1 | never |
| 0x13 OP-IMM | `rf_ren_a_o`=1; rf_we=1 | see below |
| 0x33 OP | both ren=1; rf_we=1; M fields below | see below |
| 0x0F MISC-MEM | f3=000: nothing set. f3=001: `jump_in_dec_o`=1, `jump_set_o`=`icache_inval_o`=`instr_first_cycle_i`; rf_we=0 | f3 not 000 or 001 |
| 0x73 SYSTEM | see below | see below |
| any other | nothing | always |

#### OP-IMM legality

f3 = 000, 010, 011, 100, 110 and 111 are always legal.

**f3 = 001**, by I[31:27]:

| I[31:27] | Legal |
|---|---|
| 00000 | only if I[26:25] = 00 |
| 01001, 00101, 01101 | always (I[26:20] unchecked) |
| 01100 | only if I[26:20] is 0000000, 0000001, 0000010, 0000100 or 0000101 (CRC encodings are illegal) |
| all others, including 00100 and 00001 | illegal |

**f3 = 101:** if I[26] = 1 it is always legal (FSRI). If I[26] = 0, by I[31:27]:

| I[31:27] | Legal |
|---|---|
| 00000, 01000 | only if I[26:25] = 00 |
| 01100, 01001 | always |
| 01101 | only if I[24:20] = 11000 (rev8) |
| 00101 | only if I[24:20] = 00111 (orc.b) |
| all others, including 00100 and 00001 | illegal |

#### OP legality

If I[26] = 1 and I[13:12] = 01, the instruction is legal regardless of all other funct bits. Otherwise it is legal only for these (funct7 = I[31:25] : f3 list) pairs:

| funct7 | legal f3 |
|---|---|
| 0000000 | all eight |
| 0100000 | 000, 100, 101, 110, 111 |
| 0000001 (M) | all eight |
| 0010000 | 010, 100, 110 |
| 0110000 | 001, 101 |
| 0000101 | 100, 101, 110, 111 |
| 0000100 | 100, 111 |
| 0100100 | 001, 100, 101, 111 |
| 0010100 | 001 |
| 0110100 | 001 |

Everything else is illegal. This includes slo/sro, grev/gorc, shfl/unshfl, xperm, clmul\*, bcompress and bdecompress.

For funct7 = 0000001 only, `multdiv_operator_o` and `multdiv_signed_mode_o` are set as follows (they are 0 in all other cases):

| f3 | operator | signed mode |
|---|---|---|
| 000 | 0 | 00 |
| 001 | 1 | 11 |
| 010 | 1 | 01 |
| 011 | 1 | 00 |
| 100 | 2 | 11 |
| 101 | 2 | 00 |
| 110 | 3 | 11 |
| 111 | 3 | 00 |

#### SYSTEM (0x73)

**f3 = 000:** I[31:20] selects one flag:

| I[31:20] | Flag |
|---|---|
| 0x000 | `ecall_insn_o` |
| 0x001 | `ebrk_insn_o` |
| 0x302 | `mret_insn_o` |
| 0x7B2 | `dret_insn_o` |
| 0x105 | `wfi_insn_o` |

Any other value is illegal. It is also illegal if I[19:15] ≠ 0 or I[11:7] ≠ 0, but **the matching flag stays asserted** in that case.

**f3 ≠ 000 (CSR):** `csr_access_o`=1, `rf_wdata_sel_o`=1, rf_we=1, `rf_ren_a_o`=NOT I[14]. The internal csr_op comes from I[13:12]: 01→1 (write), 10→2 (set), 11→3 (clear). I[13:12]=00 (f3=100) is illegal and leaves csr_op=0.

`csr_op_o` equals the internal csr_op, except that set or clear (2 or 3) with I[19:15] = 0 becomes 0 (read).

#### Illegal handling

`illegal_c_insn_i` = 1 forces illegal, whatever the opcode.

When illegal, force these to 0: rf_we, `data_req_o`, `data_we_o`, `jump_in_dec_o`, `jump_set_o`, `branch_in_dec_o`, `csr_access_o`.

**Nothing else is cleared.** `rf_ren_a_o`, `rf_ren_b_o`, `data_type_o`, `data_sign_extension_o`, `rf_wdata_sel_o`, `csr_op_o`, `multdiv_*`, `icache_inval_o`, the five special flags, and all ALU-decoder outputs except the mult/div enables keep their decoded values. For example, FENCE.I in its first cycle with `illegal_c_insn_i` = 1 still raises `icache_inval_o`.

`illegal_insn_o` = illegal. `rf_we_o` = rf_we.

`mult_en_o` = `mult_sel_o` AND NOT illegal. `div_en_o` = `div_sel_o` AND NOT illegal. Here the selects come from A, while illegal comes from I and `illegal_c_insn_i`.

### ALU decoder (from A)

**Encodings:**

- ALU operand A and `bt_a_mux_sel_o`: 0 register A, 1 forward, 2 current PC, 3 immediate
- ALU operand B: 0 register B, 1 immediate
- Immediate A: 0 zimm, 1 zero
- Immediate B and `bt_b_mux_sel_o`: 0 I, 1 S, 2 B, 3 U, 4 J, 5 PC increment

**Defaults:** `alu_operator_o`=44, `alu_op_a_mux_sel_o`=3, `alu_op_b_mux_sel_o`=1, `imm_a_mux_sel_o`=1, `imm_b_mux_sel_o`=0, `bt_a_mux_sel_o`=2, `bt_b_mux_sel_o`=0, `alu_multicycle_o`=0, `mult_sel_o`=0, `div_sel_o`=0, use_rs3_next=0.

The table lists changes from the defaults. ADD is operator 0.

| A opcode | Settings |
|---|---|
| 0x6F JAL | bt_a=2, bt_b=4; opA=2, opB=1, immB=5, op=0 (same in both cycles) |
| 0x67 JALR | bt_a=0, bt_b=0; opA=2, opB=1, immB=5, op=0 (same in both cycles; f3 ignored) |
| 0x63 BRANCH | op by f3: 000→29, 001→30, 100→25, 101→27, 110→26, 111→28, 010/011→44. bt_a=2; bt_b = 2 if `branch_taken_i`, else 5. If first cycle: opA=0, opB=0; otherwise opA, opB and immB stay at defaults (the operator is still the compare) |
| 0x23 STORE | opA=0, op=0. If A[14]=0: immB=1, opB=1. If A[14]=1: opB=0, immB=0 |
| 0x03 LOAD | opA=0, opB=1, immB=0, op=0 |
| 0x37 LUI | opA=3, opB=1, immA=1, immB=3, op=0 |
| 0x17 AUIPC | opA=2, opB=1, immB=3, op=0 |
| 0x13 OP-IMM | opA=0, opB=1, immB=0; operator below |
| 0x33 OP | opA=0, opB=0; operator below |
| 0x0F MISC-MEM | f3=000: op=0, opA=0, opB=1. f3=001: bt_a=2, bt_b=5 only (ALU fields stay default). Other f3: defaults |
| 0x73 SYSTEM | f3=000: opA=0, opB=1. Otherwise: immA=0; opA = 3 if A[14], else 0. Operator stays 44 |
| other | defaults |

The ALU decoder never looks at the main decoder's legality or at `illegal_c_insn_i`.

#### OP-IMM operator

f3: 000→0, 010→43, 011→44, 100→2, 110→3, 111→4.

**f3 = 001**, by A[31:27] (A[26:25] is ignored except where stated):

| A[31:27] | Operator |
|---|---|
| 00000 | 10 |
| 01001 | 50 |
| 00101 | 49 |
| 01101 | 51 |
| 00001 | **17 if A[26]=0** (even though the main decoder calls this encoding illegal here), else 44 |
| 01100 | by A[26:20]: 0000000→40, 0000001→41, 0000010→42, 0000100→38, 0000101→39; all others (including CRC) →44, not multicycle |
| others, including 00100 | 44 |

**f3 = 101:** if A[26]=1: operator 48, `alu_multicycle_o`=1, use_rs3_next=`instr_first_cycle_i`. If A[26]=0, by A[31:27] (A[24:20] ignored):

| A[31:27] | Operator |
|---|---|
| 00000 | 9 |
| 01000 | 8 |
| 01001 | 52 |
| 01100 | 13, multicycle=1 |
| 01101 | 15 |
| 00101 | 16 |
| others, including 00100 and 00001 | 44 |

#### OP operator, A[26] = 1

These set `alu_multicycle_o`=1 and use_rs3_next=`instr_first_cycle_i`:

| {A[26:25], f3} | Operator |
|---|---|
| 11, 001 | 46 (cmix) |
| 11, 101 | 45 (cmov) |
| 10, 001 | 47 (fsl) |
| 10, 101 | 48 (fsr) |

Any other f3 gives operator 44 and not multicycle. A[31:27] is ignored. No mult/div select is raised.

#### OP operator, A[26] = 0

Selected by A[31:25] and f3. An asterisk marks `alu_multicycle_o`=1.

| funct7 | f3 → operator |
|---|---|
| 0000000 | 000→0, 001→10, 010→43, 011→44, 100→2, 101→9, 110→3, 111→4 |
| 0100000 | 000→1, 101→8, 100→5, 110→6, 111→7 |
| 0110000 | 001→14\*, 101→13\* |
| 0000101 | 100→31, 101→32, 110→33, 111→34 |
| 0000100 | 100→35, 111→37 |
| 0100100 | 001→50, 100→36, 101→52, 111→55 |
| 0010000 | 010→22, 100→23, 110→24 |
| 0010100 | 001→49, 101→16 |
| 0110100 | 001→51, 101→15 |
| 0000001 | all f3 → 0; `mult_sel_o`=1 for f3 0xx; `div_sel_o`=1 for f3 1xx |

All other combinations give 44, with no multicycle and no mult/div select. Note that 0010100/101 (gorc) and 0110100/101 (grev) produce operators 16 and 15 here although the main decoder marks them illegal.

## Timing

- All outputs are combinational (zero latency) functions of the current inputs. `rf_raddr_a_o` also depends on the rs3 register.
- rs3 sequence: in a first cycle with an rs3 instruction on `instr_rdata_alu_i`, `rf_raddr_a_o` shows I[19:15]. After the clock edge, if `instr_first_cycle_i` = 0, it shows I[31:27].
- The register reloads on every edge. Any cycle with `instr_first_cycle_i` = 0 therefore clears it at the next edge, so rs3 is selected for only the one following cycle unless another first-cycle rs3 decode re-arms it.
- While reset is asserted the register is 0. Combinational decoding continues normally during reset.
- There are no handshakes.

## Submodules

None.

## Use in the design

`design/ibex_id_stage.v` (module `ibex_id_stage`) instantiates it as `decoder_i`, passing through all four parameters.

**Inputs:**
- `clk_i`, `rst_ni`, `instr_rdata_i`, `instr_rdata_alu_i` and `illegal_c_insn_i` come from the same-named ID-stage ports.
- `instr_first_cycle_i` is driven by the ID stage's `instr_first_cycle`.
- `branch_taken_i` is driven by its `branch_taken`.

**Outputs:**
- `icache_inval_o`, `rf_raddr_a_o`, `rf_raddr_b_o`, `csr_access_o`, `csr_op_o` and `csr_addr_o` connect directly to ID-stage signals of the same name.
- `rf_waddr_o` goes to `rf_waddr_id_o`, and `mult_sel_o`/`div_sel_o` go to `mult_sel_ex_o`/`div_sel_ex_o`.
- The rest feed internal ID-stage signals (for example `illegal_insn_dec`, `jump_set_dec`, `rf_we_dec`, `lsu_req_dec`, `mult_en_dec`) used by the controller, operand multiplexers, EX block and LSU. The ID stage also derives CSR pipeline-flush logic from `csr_addr_o` and `csr_op_o`.

---

## Files

Edit: `ibex_decoder.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_decoder`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `branch_taken_i` | in | 1 |  |
| `instr_first_cycle_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_rdata_alu_i` | in | 32 |  |
| `illegal_c_insn_i` | in | 1 |  |
| `illegal_insn_o` | out | 1 | |
| `ebrk_insn_o` | out | 1 | |
| `mret_insn_o` | out | 1 | |
| `dret_insn_o` | out | 1 | |
| `ecall_insn_o` | out | 1 | |
| `wfi_insn_o` | out | 1 | |
| `jump_set_o` | out | 1 | |
| `icache_inval_o` | out | 1 | |
| `imm_a_mux_sel_o` | out | 1 | |
| `imm_b_mux_sel_o` | out | 3 | |
| `bt_a_mux_sel_o` | out | 2 | |
| `bt_b_mux_sel_o` | out | 3 | |
| `imm_i_type_o` | out | 32 | |
| `imm_s_type_o` | out | 32 | |
| `imm_b_type_o` | out | 32 | |
| `imm_u_type_o` | out | 32 | |
| `imm_j_type_o` | out | 32 | |
| `zimm_rs1_type_o` | out | 32 | |
| `rf_wdata_sel_o` | out | 1 | |
| `rf_we_o` | out | 1 | |
| `rf_raddr_a_o` | out | 5 | |
| `rf_raddr_b_o` | out | 5 | |
| `rf_waddr_o` | out | 5 | |
| `rf_ren_a_o` | out | 1 | |
| `rf_ren_b_o` | out | 1 | |
| `alu_operator_o` | out | 7 | |
| `alu_op_a_mux_sel_o` | out | 2 | |
| `alu_op_b_mux_sel_o` | out | 1 | |
| `alu_multicycle_o` | out | 1 | |
| `mult_en_o` | out | 1 | |
| `div_en_o` | out | 1 | |
| `mult_sel_o` | out | 1 | |
| `div_sel_o` | out | 1 | |
| `multdiv_operator_o` | out | 2 | |
| `multdiv_signed_mode_o` | out | 2 | |
| `csr_access_o` | out | 1 | |
| `csr_op_o` | out | 2 | |
| `csr_addr_o` | out | 12 | |
| `data_req_o` | out | 1 | |
| `data_we_o` | out | 1 | |
| `data_type_o` | out | 2 | |
| `data_sign_extension_o` | out | 1 | |
| `jump_in_dec_o` | out | 1 | |
| `branch_in_dec_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_decoder.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
