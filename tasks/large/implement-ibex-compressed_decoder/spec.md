# Implement `ibex_compressed_decoder` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_compressed_decoder`, removed. `ibex_compressed_decoder.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_compressed_decoder` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_if_stage.v` (module `ibex_if_stage`).

Graded at parameter values: `RV32ZC = 3`, `ResetAll = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_compressed_decoder` sits in the instruction fetch stage. It converts 16-bit RISC-V compressed instructions (Zca, Zcb, Zcmp) into 32-bit equivalents, passes 32-bit instructions through, and flags illegal compressed encodings. Zcmp instructions are expanded into a sequence of 32-bit instructions, one at a time, while the same compressed instruction is held at the input.

## Parameters

| Parameter | Meaning |
|---|---|
| `RV32ZC` | Compressed extension set. Graded value 3 enables Zca, Zcb and Zcmp. |
| `ResetAll` | Whether all storage is reset. Graded value 0. It makes no difference to the behaviour below. |

## Ports

- **Clock and reset:** `clk_i` (rising edge), `rst_ni` (asynchronous, active low).
- **Input side:** `instr_i` is the fetched word. `valid_i` means it is valid. `id_in_ready_i` means the consumer takes `instr_o` this cycle. `flush_expanded_i` abandons any unfinished expansion.
- **Output side:** `instr_o` is the 32-bit instruction. `is_compressed_o` marks a 16-bit input. `gets_expanded_o` is the expansion status. `illegal_instr_o` marks an illegal compressed encoding.

## Behaviour and timing contract, at the ports

- All outputs respond in the same cycle (zero latency). The only history dependence is progress through a Zcmp sequence, which changes at rising edges or on reset.
- `is_compressed_o` = (`instr_i[1:0]` ≠ 3), independent of everything else.
- `instr_o` and `illegal_instr_o` do not depend on `valid_i`, `id_in_ready_i` or `flush_expanded_i` in the current cycle.
- `gets_expanded_o` is 0 whenever `valid_i` = 0. Otherwise it is 0 except for legal or reserved-list Zcmp cases described below.
- When `instr_i[1:0]` = 3, `instr_o` = `instr_i` and `illegal_instr_o` = 0.
- "Passthrough" below means `instr_o` = `instr_i` (all 32 bits).
- Low `rst_ni` immediately discards any unfinished sequence. Outputs remain combinational during reset and behave as with no sequence pending.
- A rising edge with `flush_expanded_i` = 1 leaves no sequence pending. This overrides any start or advance in that cycle but does not alter that cycle's outputs.
- Non-Zcmp inputs, including illegal ones and 32-bit words, never disturb a pending sequence (absent flush or reset).

## Port encodings

`gets_expanded_o`: 0 = not expanded; 1 = expanding; 2 = expanding, and this and the following instruction must commit atomically; 3 = last instruction of the expansion.

Notation: `i[...]` = `instr_i` bits; rd = `i[11:7]`; rs2 = `i[6:2]`; rs1' = {01,`i[9:7]`}; rd'/rs2' = {01,`i[4:2]`}; s6 = sign-extended {`i[12]`,`i[6:2]`}. Outputs are standard RV32 encodings (LOAD 0x03, STORE 0x23, OP-IMM 0x13, OP 0x33, LUI 0x37, BRANCH 0x63, JALR 0x67, JAL 0x6F). Any case not marked illegal has `illegal_instr_o` = 0.

### Quadrant `i[1:0]` = 0

| `i[15:13]` | Result |
|---|---|
| 0 | addi rd', x2, uimm; uimm[9:6]=`i[10:7]`, [5:4]=`i[12:11]`, [3]=`i[5]`, [2]=`i[6]`, others 0. Illegal if `i[12:5]`=0 (`instr_o` is still this addi). |
| 2 | lw rd', uimm(rs1'); uimm[6]=`i[5]`, [5:3]=`i[12:10]`, [2]=`i[6]` |
| 6 | sw rs2', same uimm (rs1') |
| 4 | by `i[12:10]`: 0 = lbu rd', uimm(rs1'), uimm={`i[5]`,`i[6]`}. 1 = lhu (`i[6]`=0) or lh (`i[6]`=1), uimm={`i[5]`,0}. 2 = sb rs2', {`i[5]`,`i[6]`}(rs1'). 3 with `i[6]`=0 = sh rs2', {`i[5]`,0}(rs1'). 3 with `i[6]`=1, and 4–7: illegal, passthrough. |
| 1,3,5,7 | illegal, passthrough |

### Quadrant `i[1:0]` = 1

| `i[15:13]` | Result |
|---|---|
| 0 | addi rd, rd, s6 |
| 1 / 5 | jal x1 / jal x0, offset sign-extended from: [11]=`i[12]`, [10]=`i[8]`, [9:8]=`i[10:9]`, [7]=`i[6]`, [6]=`i[7]`, [5]=`i[2]`, [4]=`i[11]`, [3:1]=`i[5:3]`, [0]=0 |
| 2 | addi rd, x0, s6 |
| 3 | If rd≠2: lui rd, with 20-bit immediate s6. If rd=2: addi x2, x2, imm sign-extended from [9]=`i[12]`, [8:7]=`i[4:3]`, [6]=`i[5]`, [5]=`i[2]`, [4]=`i[6]`, [3:0]=0. Illegal if {`i[12]`,`i[6:2]`}=0 (`instr_o` still as above). |
| 6 / 7 | beq / bne rs1', x0, offset sign-extended from [8]=`i[12]`, [7:6]=`i[6:5]`, [5]=`i[2]`, [4:3]=`i[11:10]`, [2:1]=`i[4:3]`, [0]=0 |

For `i[15:13]` = 4 (destination and first source are both rs1'):

- `i[11:10]` = 0 / 1: srli / srai with shamt `i[6:2]`. If `i[12]`=1 it is illegal, and `instr_o` is still that shift with instruction bit 25 = 0.
- `i[11:10]` = 2: andi with s6.
- `i[11:10]` = 3, {`i[12]`,`i[6:5]`} = 0,1,2,3: sub, xor, or, and, with second source rs2'. Values 4,5: illegal, passthrough. Value 6: mul with rs2'.
- Value 7, by `i[4:2]`: 0 = andi 255; 1 = sext.b (OP-IMM, imm 0x604, funct3 1); 2 = zext.h (OP, funct7 0x04, rs2 0, funct3 4); 3 = sext.h (OP-IMM, imm 0x605, funct3 1); 5 = xori −1; 4,6,7 = illegal, passthrough.

### Quadrant `i[1:0]` = 2

| `i[15:13]` | Result |
|---|---|
| 0 | slli rd, rd, `i[6:2]`. Illegal if `i[12]`=1 (`instr_o` still this slli, bit 25 = 0). |
| 2 | lw rd, uimm(x2); uimm[7:6]=`i[3:2]`, [5]=`i[12]`, [4:2]=`i[6:4]`. Illegal if rd=0 (same `instr_o`). |
| 4, `i[12]`=0 | rs2≠0: add rd, x0, rs2. rs2=0: jalr x0, 0(rd); illegal if rd=0 (same `instr_o`). |
| 4, `i[12]`=1 | rs2≠0: add rd, rd, rs2. Else rd=0: ebreak (0x00100073). Else jalr x1, 0(rd). |
| 6 | sw rs2, uimm(x2); uimm[7:6]=`i[8:7]`, [5]=`i[12]`, [4:2]=`i[11:9]` |
| 5 | Zcmp, below |
| 1,3,7 | illegal, passthrough |

### Zcmp (`i[1:0]`=2, `i[15:13]`=5)

| Family | Match |
|---|---|
| push | `i[12:8]` = 11000 |
| pop family | `i[12:8]` = 11010 (pop), 11100 (popretz), 11110 (popret) |
| move pair | `i[12:10]` = 011 and `i[6:5]` = 01 (mvsa01) or 11 (mva01s) |

All other Zcmp-space encodings are illegal, passthrough, `gets_expanded_o`=0, and leave any pending sequence untouched.

**Stack fields:** rlist=`i[7:4]`, spimm=`i[3:2]`. adj = base + 16·spimm, where base is 16 for rlist 4–7, 32 for 8–11, 48 for 12–14, 64 for 15, and 0 for 0–3. Register count N = rlist−3 for rlist 4–14, and 13 for rlist 15. The register set is the last N entries of the ordered list x27, x26, …, x18, x9, x8, x1, transferred in that order (highest first, x1 last).

**Sequences:**

- **push:** for k=1..N, sw (k-th register), −4k(x2); then addi x2, x2, −adj.
- **pop:** for k=1..N, lw (k-th register), (adj−4k)(x2); then addi x2, x2, +adj.
- **popretz:** pop, then addi x10, x0, 0, then jalr x0, 0(x1).
- **popret:** pop, then jalr x0, 0(x1).
- **move pair:** with r(f) mapping a 3-bit field f: 0→x8, 1→x9, 2..7→x18..x23.
  - mvsa01: addi r(`i[9:7]`), x10, 0; then addi r(`i[4:2]`), x11, 0.
  - mva01s: addi x10, r(`i[9:7]`), 0; then addi x11, r(`i[4:2]`), 0.

**Progress:**

- With nothing pending, a Zcmp input shows the first instruction of its sequence. The sequence starts (the second instruction becomes pending) only at an edge with `valid_i` and `id_in_ready_i` both 1. Otherwise nothing is pending afterwards.
- Once pending, an instruction is consumed at any edge where `id_in_ready_i`=1 and a matching-family input is present, **regardless of `valid_i`**. With `id_in_ready_i`=0 it stays pending. After the last one is consumed, nothing is pending.

**`gets_expanded_o` (before the `valid_i` gating):**

| Instruction shown | Value |
|---|---|
| Register stores and loads, including the first | 1 |
| push's final addi | 1, or 3 if `id_in_ready_i` |
| pop-family addi to x2 | 2; but 3 if `id_in_ready_i` and current `i[12:8]`=11010 |
| addi x10, x0, 0 | 2 |
| return jalr | 1, or 3 if `id_in_ready_i` |
| first move | 2 |
| second move | 1, or 3 if `id_in_ready_i` |

## Corner cases

- **Reserved rlist 0–3 with nothing pending:** `illegal_instr_o`=1, `gets_expanded_o`=1 (if valid), and nothing starts. For push, `instr_o` = sw x0, −4(x2). For pop-family, it is lw x0, off(x2), with off = 4·((4·spimm−1) mod 32), so spimm=0 gives 124.
- **Input changing mid-sequence, same family:**
  - Register stores and loads keep the register list, order and offsets of the instruction present in the starting cycle. The current rlist and spimm are ignored.
  - The addi to x2 uses the **current** rlist and spimm (reserved rlist gives base 0).
  - What follows a pop-family addi is chosen by the current `i[12:8]` in the cycle it is consumed: pop ends, popretz goes to the x10 clear then return, popret goes to return.
  - A pending x10 clear or return proceeds under any pop-family encoding.
  - A pending second move takes its form (`i[6:5]`) and register field from the current input.
  - No pending continuation is ever illegal, even with a reserved current rlist.
- **Different Zcmp family while a sequence is pending:** that cycle gives passthrough, `illegal_instr_o`=0 and `gets_expanded_o`=1 (if valid). At the next edge the pending sequence is dropped, regardless of `valid_i` and `id_in_ready_i`. Nothing new starts until the following cycle.
- **Back-to-back:** a new sequence can start in the cycle right after the previous last instruction is consumed.
- A single-register push or pop goes straight from its first transfer to the addi.

## Where it is used

It is instantiated once, in `design/ibex_if_stage.v` (module `ibex_if_stage`):

| Port | Driven by |
|---|---|
| `valid_i` | `fetch_valid & ~fetch_err` |
| `id_in_ready_i` | `id_in_ready_i & ~pc_set_i` |
| `instr_i` | `if_instr_rdata` |
| `flush_expanded_i` | `flush_expanded` |
| `clk_i`, `rst_ni` | stage clock and reset |

Its outputs feed the stage's instruction output path, where dummy-instruction insertion, if enabled, can override them.

---

## Files

Edit: `ibex_compressed_decoder.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_compressed_decoder`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `valid_i` | in | 1 |  |
| `id_in_ready_i` | in | 1 |  |
| `instr_i` | in | 32 |  |
| `flush_expanded_i` | in | 1 |  |
| `instr_o` | out | 32 | |
| `is_compressed_o` | out | 1 | |
| `gets_expanded_o` | out | 2 | |
| `illegal_instr_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_compressed_decoder.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
