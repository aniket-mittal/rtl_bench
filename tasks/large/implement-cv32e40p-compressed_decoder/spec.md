# Implement `cv32e40p_compressed_decoder` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_compressed_decoder`, removed. `cv32e40p_compressed_decoder.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_compressed_decoder` is used.

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`).

Graded at parameter values: `FPU = 0`, `ZFINX = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cv32e40p_compressed_decoder` specification

## Purpose

This is a purely combinational RV32C decompressor in the instruction fetch stage of cv32e40p. It takes an aligned 32-bit fetch word. If the word holds a 16-bit compressed instruction, the module expands it to the equivalent 32-bit RISC-V instruction. Otherwise it passes the word through unchanged. It also flags whether the instruction is compressed and whether the compressed encoding is illegal.

It has no clock, reset, state, latency or handshake. All outputs depend only on the current `instr_i` and the parameters.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `FPU` | Floating-point unit present | 0 |
| `ZFINX` | Floating-point values held in the integer register file | 0 |

The compressed FP loads and stores are supported only when `FPU` equals 1 **and** `ZFINX` equals 0. At the graded values they are all illegal.

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Input | `instr_i` | in | Aligned instruction word. A compressed instruction occupies bits [15:0]. |
| Outputs | `instr_o` | out | Expanded or passed-through 32-bit instruction |
| | `is_compressed_o` | out | The input is a 16-bit instruction |
| | `illegal_instr_o` | out | Illegal or unsupported compressed encoding |

## Behaviour

### General rules

- `is_compressed_o` is 1 exactly when `instr_i[1:0]` is not binary 11. It is independent of legality.
- By default, `illegal_instr_o` = 0 and `instr_o` = 32'h00000000. Where a case below says "illegal, no expansion", `illegal_instr_o` = 1 and `instr_o` stays all zeros. Some illegal cases **still drive an expansion**, and these are marked explicitly.
- When `instr_i[1:0]` = 11, `instr_o` = `instr_i` (all 32 bits) and `illegal_instr_o` = 0, whatever the other bits are.
- When the instruction is compressed, `instr_i[31:16]` has no effect on any output.

### Notation

Below, `iN` means `instr_i[N]` and `i[a:b]` means `instr_i[a:b]`. Concatenations in braces are listed MSB first.

- `rs1p` = {01, i[9:7]} (registers x8 to x15).
- `rs2p` = {01, i[4:2]}. This is also used as rd' in quadrant 00.
- `rd` = i[11:7] (full 5-bit register).
- `rs2` = i[6:2].
- `imm6s` = {i12, i[6:2]}, **sign-extended** to 12 bits.

The 32-bit output formats are:

- **I-type:** {imm[11:0], rs1, funct3, rd, opcode}
- **S-type:** {imm[11:5], rs2, rs1, funct3, imm[4:0], opcode}
- **R-type:** {funct7, rs2, rs1, funct3, rd, opcode}
- **U-type:** {bits[31:12], rd, opcode}

Opcodes are: LOAD 0x03, LOAD_FP 0x07, OPIMM 0x13, STORE 0x23, STORE_FP 0x27, OP 0x33, LUI 0x37, BRANCH 0x63, JALR 0x67, JAL 0x6F.

The cases are selected by quadrant `i[1:0]` and then by `i[15:13]`.

### Quadrant 00

| i[15:13] | Instruction | Expansion | Illegal |
|---|---|---|---|
| 000 | c.addi4spn | I: imm = {00, i[10:7], i[12:11], i5, i6, 00}, rs1 = 2, f3 = 000, rd = `rs2p`, OPIMM | When i[12:5] = 0. **The expansion is still driven.** |
| 001 | c.fld (FP) | I: imm = {0000, i[6:5], i[12:10], 000}, rs1 = `rs1p`, f3 = 011, rd = `rs2p`, LOAD_FP | If FP is unsupported: illegal, no expansion |
| 010 | c.lw | I: imm = {00000, i5, i[12:10], i6, 00}, rs1 = `rs1p`, f3 = 010, rd = `rs2p`, LOAD | Never |
| 011 | c.flw (FP) | Same as c.lw but with LOAD_FP | If FP is unsupported: illegal, no expansion |
| 100 | reserved | none | Always illegal, no expansion |
| 101 | c.fsd (FP) | S: imm[11:5] = {0000, i[6:5], i12}, rs2 = `rs2p`, rs1 = `rs1p`, f3 = 011, imm[4:0] = {i[11:10], 000}, STORE_FP | If FP is unsupported: illegal, no expansion |
| 110 | c.sw | S: imm[11:5] = {00000, i5, i12}, rs2 = `rs2p`, rs1 = `rs1p`, f3 = 010, imm[4:0] = {i[11:10], i6, 00}, STORE | Never |
| 111 | c.fsw (FP) | Same as c.sw but with STORE_FP | If FP is unsupported: illegal, no expansion |

### Quadrant 01

**000 (c.addi / c.nop):** I-type with imm = `imm6s`, rs1 = `rd`, f3 = 000, rd = `rd`, OPIMM. Never illegal, including rd = 0 or a zero immediate.

**001 (c.jal) and 101 (c.j):** a JAL with these output bits. Never illegal.

| `instr_o` bits | Value |
|---|---|
| [31] | i12 |
| [30:21] | {i8, i[10:9], i6, i7, i2, i11, i[5:3]} |
| [20:12] | i12 replicated 9 times |
| [11:7] | {0000, NOT i15}: x1 for 001, x0 for 101 |
| [6:0] | JAL |

**010 (c.li):** I-type with imm = `imm6s`, rs1 = 0, f3 = 000, rd = `rd`, OPIMM. Never illegal, including rd = 0.

**011 (c.addi16sp / c.lui),** checked in this priority order:

1. If {i12, i[6:2]} = 0: illegal, no expansion. This applies for any rd, including 2 and 0.
2. Else if `rd` = 2: I-type with imm[11:0] = {i12, i12, i12, i[4:3], i5, i2, i6, 0000}, rs1 = 2, f3 = 000, rd = 2, OPIMM.
3. Else (including rd = 0): U-type LUI. `instr_o[31:17]` is i12 replicated 15 times, `instr_o[16:12]` = i[6:2], rd = `rd`, opcode LUI.

**100 (ALU operations),** selected by i[11:10]:

| i[11:10] | Instruction | Expansion | Illegal |
|---|---|---|---|
| 00 / 01 | c.srli / c.srai | I-like: [31] = 0, [30] = i10, [29:25] = 00000, [24:20] = i[6:2], rs1 = `rs1p`, f3 = 101, rd = `rs1p`, OPIMM | When i12 = 1. **The expansion is still driven**, identical to the i12 = 0 form. A zero shift amount is legal. |
| 10 | c.andi | I: imm = `imm6s`, rs1 = `rs1p`, f3 = 111, rd = `rs1p`, OPIMM | Never |
| 11 | register-register | See below | See below |

For i[11:10] = 11, decode {i12, i[6:5]}. All legal cases are R-type with rs2 = `rs2p`, rs1 = `rs1p`, rd = `rs1p`, opcode OP.

| {i12, i[6:5]} | Instruction | funct7 | funct3 |
|---|---|---|---|
| 000 | c.sub | 0100000 | 000 |
| 001 | c.xor | 0000000 | 100 |
| 010 | c.or | 0000000 | 110 |
| 011 | c.and | 0000000 | 111 |
| 100 to 111 | c.subw, c.addw, reserved | none | Illegal, no expansion |

**110 (c.beqz) and 111 (c.bnez):** a branch with these output bits. Never illegal.

| `instr_o` bits | Value |
|---|---|
| [31:28] | i12 replicated 4 times |
| [27:26] | i[6:5] |
| [25] | i2 |
| [24:20] | 00000 (rs2 = x0) |
| [19:15] | `rs1p` |
| [14:12] | {00, i13}: BEQ = 000, BNE = 001 |
| [11:8] | {i[11:10], i[4:3]} |
| [7] | i12 |
| [6:0] | BRANCH |

### Quadrant 10

| i[15:13] | Instruction | Expansion | Illegal |
|---|---|---|---|
| 000 | c.slli | R-like: funct7 = 0000000, [24:20] = i[6:2], rs1 = `rd`, f3 = 001, rd = `rd`, OPIMM | When i12 = 1. **The expansion is still driven.** rd = 0 or shamt = 0 is legal. |
| 001 | c.fldsp (FP) | I: imm = {000, i[4:2], i12, i[6:5], 000}, rs1 = 2, f3 = 011, rd = `rd`, LOAD_FP | If FP is unsupported: illegal, no expansion |
| 010 | c.lwsp | I: imm = {0000, i[3:2], i12, i[6:4], 00}, rs1 = 2, f3 = 010, rd = `rd`, LOAD | When `rd` = 0. **The expansion is still driven.** |
| 011 | c.flwsp (FP) | Same as c.lwsp but with LOAD_FP. There is no rd = 0 check. | If FP is unsupported: illegal, no expansion |
| 100 | jr / mv / ebreak / jalr / add | See below | See below |
| 101 | c.fsdsp (FP) | S: imm[11:5] = {000, i[9:7], i12}, rs2 = i[6:2], rs1 = 2, f3 = 011, imm[4:0] = {i[11:10], 000}, STORE_FP | If FP is unsupported: illegal, no expansion |
| 110 | c.swsp | S: imm[11:5] = {0000, i[8:7], i12}, rs2 = i[6:2], rs1 = 2, f3 = 010, imm[4:0] = {i[11:9], 00}, STORE | Never |
| 111 | c.fswsp (FP) | Same as c.swsp but with STORE_FP | If FP is unsupported: illegal, no expansion |

For i[15:13] = 100:

| i12 | `rs2` | `rd` | Expansion | Illegal |
|---|---|---|---|---|
| 0 | 0 | not 0 | c.jr: I-type with imm = 0, rs1 = `rd`, f3 = 000, rd = x0, JALR | No |
| 0 | 0 | 0 | Same expansion as c.jr, with rs1 = 0 (value 32'h00000067) | **Yes, expansion still driven** |
| 0 | not 0 | any | c.mv: R-type with funct7 = 0, rs2 = `rs2`, rs1 = x0, f3 = 000, rd = `rd`, OP | No |
| 1 | 0 | 0 | c.ebreak: 32'h00100073 | No |
| 1 | 0 | not 0 | c.jalr: I-type with imm = 0, rs1 = `rd`, f3 = 000, rd = x1, JALR | No |
| 1 | not 0 | any | c.add: R-type with funct7 = 0, rs2 = `rs2`, rs1 = `rd`, f3 = 000, rd = `rd`, OP | No |

## Timing

All outputs are combinational with zero latency. No latches may be inferred, so every output must be assigned for every input.

## Corner cases

- The all-zero halfword (quadrant 00, funct3 000, zero immediate) is illegal, but `instr_o` is non-zero: it is the addi4spn expansion with rd = {01, i[4:2]} = x8, giving 32'h00010413.
- Hint encodings (for example writes to x0 or zero shift amounts) are legal and expand normally, except for the illegal cases listed above.
- At the graded parameters, quadrant 00 with funct3 001, 011, 100, 101 or 111, and quadrant 10 with funct3 001, 011, 101 or 111, all give `instr_o` = 0 and `illegal_instr_o` = 1.

## Submodules

None.

## Where it is used

It is instantiated once, as `compressed_decoder_i`, in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`). `FPU` and `ZFINX` are forwarded from the IF stage's parameters.

| Port | Connected to |
|---|---|
| `instr_i` | `instr_aligned`, the aligned instruction word in the IF stage |
| `instr_o` | `instr_decompressed` |
| `is_compressed_o` | `instr_compressed_int` |
| `illegal_instr_o` | `illegal_c_insn` |

The IF stage consumes these three outputs on its side. Any pipeline registering happens there, not in this module.

---

## Files

Edit: `cv32e40p_compressed_decoder.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_compressed_decoder`

| port | dir | width | note |
|---|---|---|---|
| `instr_i` | in | 32 |  |
| `instr_o` | out | 32 | |
| `is_compressed_o` | out | 1 | |
| `illegal_instr_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_compressed_decoder.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
