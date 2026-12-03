# Implement `ibex_decoder` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_decoder`, removed. `ibex_decoder.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_decoder` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_id_stage.v` (module `ibex_id_stage`).

Graded at parameter values: `RV32E = 1'b0`, `RV32M = 1`, `RV32B = 1`, `BranchTargetALU = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_decoder` is the RISC-V (RV32IMC with bit-manipulation) instruction decoder of the Ibex ID stage. From a 32-bit, already-decompressed instruction it produces register-file addresses and enables, immediates, operand selects, the ALU operator, multiply/divide, CSR and load/store controls, and flags for illegal and special instructions.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `RV32E` | 1 = 16-register base ISA. Accesses to x16–x31 would then be illegal. | 0, so there is no register-range check |
| `RV32M` | Multiply/divide option; 0 = none, nonzero = present | 1 |
| `RV32B` | Bit-manipulation option: 0 none, 1 balanced, 2 OTEarlGrey, 3 full | 1 |
| `BranchTargetALU` | 1 = a separate branch-target adder exists | 1 |

Everything below applies to the graded values.

## Ports

- **Clock and reset:** `clk_i` (rising edge); `rst_ni` (asynchronous, active low).
- **Instruction inputs:** `instr_rdata_i` and `instr_rdata_alu_i` are nominally identical copies, but are tested **independently**. `illegal_c_insn_i` means compressed decoding failed. `instr_first_cycle_i` marks the first execution cycle. `branch_taken_i` is the branch decision.
- **Exceptions and special:** `illegal_insn_o`, `ebrk_insn_o`, `mret_insn_o`, `dret_insn_o`, `ecall_insn_o`, `wfi_insn_o`, `icache_inval_o`.
- **Control flow:** `jump_in_dec_o`, `jump_set_o`, `branch_in_dec_o`.
- **Immediates and selects:** `imm_*_type_o`, `zimm_rs1_type_o`, `imm_a_mux_sel_o`, `imm_b_mux_sel_o`, `bt_a_mux_sel_o`, `bt_b_mux_sel_o`.
- **Register file:** `rf_raddr_a_o`, `rf_raddr_b_o`, `rf_waddr_o`, `rf_ren_a_o`, `rf_ren_b_o`, `rf_we_o`, `rf_wdata_sel_o` (0 execute result, 1 CSR).
- **ALU:** `alu_operator_o`, `alu_op_a_mux_sel_o`, `alu_op_b_mux_sel_o`, `alu_multicycle_o`.
- **Multiply/divide:** `mult_en_o`, `div_en_o`, `mult_sel_o`, `div_sel_o`, `multdiv_operator_o`, `multdiv_signed_mode_o`.
- **CSR:** `csr_access_o`, `csr_op_o`, `csr_addr_o`.
- **Load/store:** `data_req_o`, `data_we_o`, `data_type_o`, `data_sign_extension_o`.

## Behaviour and timing contract

All outputs are zero-latency combinational functions of the current inputs. The only history dependence is in `rf_raddr_a_o`. There are no handshakes, stalls or flushes. Reset does not gate any other output.

### Which instruction word drives what

- **From `instr_rdata_alu_i`:** `alu_operator_o`, `alu_op_a_mux_sel_o`, `alu_op_b_mux_sel_o`, `imm_a_mux_sel_o`, `imm_b_mux_sel_o`, `bt_a_mux_sel_o`, `bt_b_mux_sel_o`, `alu_multicycle_o`, `mult_sel_o`, `div_sel_o`. These are **never** affected by illegality or `illegal_c_insn_i`.
- **From `instr_rdata_i`:** all other decode outputs, including `illegal_insn_o`.

### Register addresses and immediates (always driven)

- `rf_raddr_b_o` = bits [24:20], `rf_waddr_o` = [11:7], `csr_addr_o` = [31:20], all of `instr_rdata_i`.
- `zimm_rs1_type_o` is bits [19:15], zero-extended. This stays bits [19:15] even when `rf_raddr_a_o` shows rs3.
- `imm_i/s/b/u/j_type_o` are the standard RISC-V I, S, B, U and J immediates of `instr_rdata_i`. I, S, B and J are sign-extended from bit 31; B and J have LSB 0; U has the low 12 bits 0.

### `rf_raddr_a_o` (third source register)

A **ternary** `instr_rdata_alu_i` is either:
- opcode 0x13, bits [14:12]=101 and bit 26=1; or
- opcode 0x33, bit 26=1 and bits [13:12]=01.

`rf_raddr_a_o` = `instr_rdata_i[31:27]` only when all of these hold:
- `instr_first_cycle_i` is 0 now;
- at the most recent rising edge of `clk_i`, `instr_first_cycle_i` was 1 and `instr_rdata_alu_i` was ternary;
- `rst_ni` was high at that edge and has not been low since.

Otherwise it is `instr_rdata_i[19:15]`. Every rising edge re-evaluates this, so a following edge with `instr_first_cycle_i`=0 ends it. Illegality and `illegal_c_insn_i` do not matter.

## Port encodings: outputs following `instr_rdata_i`

Unless listed, these are 0: `jump_in_dec_o`, `jump_set_o`, `branch_in_dec_o`, `icache_inval_o`, `rf_we_o`, `rf_ren_a_o`, `rf_ren_b_o`, `rf_wdata_sel_o`, `csr_access_o`, `csr_op_o`, `data_*`, `multdiv_*` and the special flags. "f3" means bits [14:12].

| Opcode [6:0] | Outputs set | Illegal when |
|---|---|---|
| 0x6F JAL | `jump_in_dec_o`, `rf_we_o`; `jump_set_o`=`instr_first_cycle_i` | never |
| 0x67 JALR | as JAL, plus `rf_ren_a_o` | f3≠000 |
| 0x63 branch | `branch_in_dec_o`, both ren | f3=010 or 011 |
| 0x23 store | both ren, `data_req_o`, `data_we_o`, `data_type_o` | bit 14=1, or [13:12]=11 |
| 0x03 load | `rf_ren_a_o`, `data_req_o`, `data_type_o`, `data_sign_extension_o`=not bit 14 | [13:12]=11, or f3=110 |
| 0x37, 0x17 | `rf_we_o` | never |
| 0x13 OP-IMM | `rf_ren_a_o`, `rf_we_o` | see below |
| 0x33 OP | both ren, `rf_we_o` | see below |
| 0x0F f3=000 (FENCE) | nothing | never |
| 0x0F f3=001 (FENCE.I) | `jump_in_dec_o`; `jump_set_o`=`icache_inval_o`=`instr_first_cycle_i` | never |
| 0x0F other f3 | nothing | always |
| 0x73 f3=000 | by [31:20]: 0x000 `ecall_insn_o`, 0x001 `ebrk_insn_o`, 0x302 `mret_insn_o`, 0x7B2 `dret_insn_o`, 0x105 `wfi_insn_o` | any other [31:20], or [19:15]≠0, or [11:7]≠0 |
| 0x73 f3≠000 (CSR) | `csr_access_o`, `rf_we_o`, `rf_wdata_sel_o`=1, `rf_ren_a_o`=not bit 14, `csr_op_o` | [13:12]=00 |
| any other 7-bit value | nothing | always |

- `data_type_o`: [13:12]=00 gives 2 (byte), 01 gives 1 (half), 10 or 11 give 0 (word).
- `csr_op_o`: from [13:12], 01 gives 1 (write), 10 gives 2 (set), 11 gives 3 (clear), 00 gives 0 (read). Set or clear with [19:15]=0 gives 0.

**OP-IMM legality**
- f3 = 000, 010, 011, 100, 110, 111: legal.
- f3=001, by [31:27]:
  - 00000: legal only if [26:25]=00.
  - 01001, 00101, 01101: legal.
  - 01100: legal only if [26:20] is 0000000, 0000001, 0000010, 0000100 or 0000101.
  - All others: illegal.
- f3=101: bit 26=1 is legal. With bit 26=0, by [31:27]:
  - 00000, 01000: legal only if bit 25=0.
  - 01100, 01001: legal.
  - 01101: legal only if [24:20]=11000.
  - 00101: legal only if [24:20]=00111.
  - All others: illegal.

**OP legality:** bit 26=1 with [13:12]=01 is legal. Otherwise only these [31:25] / f3 pairs are legal:

| [31:25] | legal f3 |
|---|---|
| 0000000, 0000001 | all |
| 0100000 | 000, 100, 101, 110, 111 |
| 0010000 | 010, 100, 110 |
| 0110000 | 001, 101 |
| 0000101 | 100, 101, 110, 111 |
| 0000100 | 100, 111 |
| 0100100 | 001, 100, 101, 111 |
| 0010100 | 001 |
| 0110100 | 001 |

**Multiply/divide:** only for opcode 0x33 with [31:25]=0000001, by f3 = 000 to 111:
- `multdiv_operator_o` = 0, 1, 1, 1, 2, 2, 3, 3 (0 MULL, 1 MULH, 2 DIV, 3 REM).
- `multdiv_signed_mode_o` = 0, 3, 1, 0, 3, 0, 3, 0.

## Port encodings: outputs following `instr_rdata_alu_i`

**Select values**
- Operand A (`alu_op_a_mux_sel_o`, `bt_a_mux_sel_o`): 0 register A, 2 current PC, 3 immediate.
- `alu_op_b_mux_sel_o`: 0 register B, 1 immediate.
- `imm_a_mux_sel_o`: 0 zimm, 1 zero.
- `imm_b_mux_sel_o`, `bt_b_mux_sel_o`: 0 I, 1 S, 2 B, 3 U, 4 J, 5 PC increment.

**Defaults** (apply unless overridden):

| Output | Default |
|---|---|
| `alu_operator_o` | 44 |
| `alu_op_a_mux_sel_o` | 3 |
| `alu_op_b_mux_sel_o` | 1 |
| `imm_a_mux_sel_o` | 1 |
| `imm_b_mux_sel_o` | 0 |
| `bt_a_mux_sel_o` | 2 |
| `bt_b_mux_sel_o` | 0 |
| `alu_multicycle_o`, `mult_sel_o`, `div_sel_o` | 0 |

Overrides by opcode, using `op_a`, `op_b`, `imm_b`, `bt_a`, `bt_b` and `oper` for the corresponding outputs:

| Opcode | Overrides |
|---|---|
| 0x6F | `bt_a`=2, `bt_b`=4, `op_a`=2, `op_b`=1, `imm_b`=5, `oper`=0 (both cycles) |
| 0x67 (any f3) | `bt_a`=0, `bt_b`=0, `op_a`=2, `op_b`=1, `imm_b`=5, `oper`=0 (both cycles) |
| 0x63 | `bt_a`=2; `bt_b`=2 if `branch_taken_i` else 5; if `instr_first_cycle_i`, `op_a`=0 and `op_b`=0 (else defaults); `oper` for f3 000/001/100/101/110/111 = 29/30/25/27/26/28, else 44 |
| 0x23 | `op_a`=0, `oper`=0; bit 14=0: `op_b`=1, `imm_b`=1; bit 14=1: `op_b`=0, `imm_b`=0 |
| 0x03 | `op_a`=0, `op_b`=1, `imm_b`=0, `oper`=0 |
| 0x37 | `op_a`=3, `op_b`=1, `imm_b`=3, `oper`=0 |
| 0x17 | `op_a`=2, `op_b`=1, `imm_b`=3, `oper`=0 |
| 0x13 | `op_a`=0, `op_b`=1, `imm_b`=0, `oper` below |
| 0x33 | `op_a`=0, `op_b`=0, `oper` below |
| 0x0F f3=000 | `oper`=0, `op_a`=0, `op_b`=1 |
| 0x0F f3=001 | `bt_a`=2, `bt_b`=5 |
| 0x73 f3=000 | `op_a`=0, `op_b`=1 |
| 0x73 f3≠000 | `imm_a`=0; `op_a`=3 if bit 14 else 0; `op_b`=1 |
| others | defaults |

**OP-IMM `oper`**
- f3 000/010/011/100/110/111 = 0/43/44/2/3/4.
- f3=001, by [31:27]:
  - 00000: 10 (any [26:25]).
  - 01001: 50. 00101: 49. 01101: 51.
  - 00001 with bit 26=0: 17 (even though illegal).
  - 01100: [26:20] = 0000000/0000001/0000010/0000100/0000101 gives 40/41/42/38/39.
  - Anything else: 44.
- f3=101:
  - Bit 26=1: 48 with `alu_multicycle_o`=1.
  - Otherwise by [31:27]: 00000: 9. 01000: 8. 01001: 52. 01100: 13 with multicycle. 01101: 15. 00101: 16 (15 and 16 for any [25:20]). Others: 44.

**OP `oper` with bit 26=1** ([31:27] ignored): `alu_multicycle_o`=1 for the four cases below. Anything else gives 44, not multicycle.

| bit 25, f3 | `oper` |
|---|---|
| 1, 001 | 46 |
| 1, 101 | 45 |
| 0, 001 | 47 |
| 0, 101 | 48 |

**OP `oper` with bit 26=0** (f3:value; unlisted pairs give 44):

| [31:25] | f3:`oper` |
|---|---|
| 0000000 | 000:0, 001:10, 010:43, 011:44, 100:2, 101:9, 110:3, 111:4 |
| 0100000 | 000:1, 101:8, 100:5, 110:6, 111:7 |
| 0110000 | 001:14, 101:13 (both multicycle) |
| 0000101 | 100:31, 101:32, 110:33, 111:34 |
| 0000100 | 100:35, 111:37 |
| 0100100 | 001:50, 100:36, 101:52, 111:55 |
| 0010000 | 010:22, 100:23, 110:24 |
| 0010100 | 001:49, 101:16 |
| 0110100 | 001:51, 101:15 |
| 0000001 | all f3: 0; `mult_sel_o`=1 if f3[2]=0, `div_sel_o`=1 if f3[2]=1 |

## Corner cases

- `illegal_insn_o` = 1 if `instr_rdata_i` is illegal per the rules above **or** `illegal_c_insn_i`=1.
- When `illegal_insn_o`=1, these are forced to 0: `rf_we_o`, `data_req_o`, `data_we_o`, `jump_in_dec_o`, `jump_set_o`, `branch_in_dec_o`, `csr_access_o`, `mult_en_o`, `div_en_o`.
- These are **not** forced: `icache_inval_o`, both ren, `data_type_o`, `data_sign_extension_o`, `rf_wdata_sel_o`, `csr_op_o`, `multdiv_*`, the special flags (for example `ecall_insn_o` with nonzero rd stays 1), and everything following `instr_rdata_alu_i`.
- `mult_en_o` = `mult_sel_o` AND NOT `illegal_insn_o`, and `div_en_o` likewise. The select comes from one word and legality from the other.
- Some encodings are illegal yet still produce a specific `alu_operator_o` (for example OP grev/gorc give 15/16). Follow the two sets of tables independently.
- `rf_we_o` is not suppressed for rd = x0.

## Where it is used

It is instantiated once, in `design/ibex_id_stage.v` (module `ibex_id_stage`), with that module's parameters passed through.

- `clk_i`, `rst_ni`, `instr_rdata_i`, `instr_rdata_alu_i` and `illegal_c_insn_i` connect to the ID stage's same-named inputs.
- `instr_first_cycle_i` is driven by the ID stage's `instr_first_cycle`, and `branch_taken_i` by its `branch_taken`.
- The outputs feed the ID stage's operand and immediate multiplexers, register file, execute block, load/store unit, CSR logic and controller. `csr_addr_o` and `csr_op_o` are also used there to decide on pipeline flushes.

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
