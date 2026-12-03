# Implement `cv32e40p_compressed_decoder` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_compressed_decoder`, removed. `cv32e40p_compressed_decoder.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_compressed_decoder` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`).

Graded at parameter values: `FPU = 0`, `ZFINX = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_compressed_decoder` expands a 16-bit RISC-V compressed (RVC) instruction into its 32-bit equivalent for the instruction fetch stage. It passes non-compressed instructions through unchanged and flags compressed encodings that are illegal in this configuration.

## Parameters

| Name | Meaning |
|---|---|
| `FPU` | 1 enables floating-point support. Graded at 0. |
| `ZFINX` | 1 means floating-point operands use the integer registers. Graded at 0. |

Compressed floating-point loads and stores are expanded only when `FPU`=1 and `ZFINX`=0 (standard RV32 C.FLW/FSW/FLD/FSD and their stack-pointer forms, opcodes 0x07/0x27). At the graded values they are all illegal.

## Ports

| Port | Direction | Meaning |
|---|---|---|
| `instr_i` | in | Fetched instruction word. A compressed instruction occupies bits [15:0]. |
| `instr_o` | out | Expanded or passed-through 32-bit instruction. |
| `is_compressed_o` | out | 1 when `instr_i[1:0]` is not 2'b11. |
| `illegal_instr_o` | out | 1 when a compressed encoding is illegal or unsupported. |

## Behaviour and timing contract

The block is purely combinational. There is no clock, reset, handshake or history. All outputs depend only on the current `instr_i`, with zero cycles of latency.

- `is_compressed_o` is 1 for `instr_i[1:0]` = 00, 01 or 10, whether or not the instruction is legal.
- If `instr_i[1:0]` = 11, then `instr_o` = `instr_i` (all 32 bits) and `illegal_instr_o` = 0. No legality check is made.
- Otherwise `instr_i[31:16]` has no effect on any output.
- `illegal_instr_o` is 0 unless stated below. Some illegal cases still produce a nonzero expansion; the others give `instr_o` = 0. Both must match exactly.

## Port encodings

Notation: `i` means `instr_i`; braces mean concatenation, MSB first. R = i[11:7], S = i[6:2], R' = {2'b01, i[9:7]}, T' = {2'b01, i[4:2]}, N = {i[12], i[6:2]}. `sext` means sign extension to the immediate field width. Outputs use standard RV32I formats.

Major opcodes: LOAD 0x03, OP-IMM 0x13, STORE 0x23, OP 0x33, LUI 0x37, BRANCH 0x63, JALR 0x67, JAL 0x6F.

funct3 values: ADD/ADDI/SUB 000, SLLI 001, LW/SW 010, XOR 100, SRLI/SRAI 101, OR 110, AND/ANDI 111, BEQ 000, BNE 001, JALR 000. funct7 is 0100000 for SUB and SRAI, and 0 for ADD, XOR, OR, AND, SLLI and SRLI.

### Quadrant `i[1:0]` = 00

| i[15:13] | `instr_o` | Illegal when |
|---|---|---|
| 000 | ADDI T', x2, zero-extended {i[10:7], i[12:11], i[5], i[6], 2'b00} | i[12:5] = 0 (`instr_o` is still this ADDI) |
| 010 | LW T', off(R'); off = zero-extended {i[5], i[12:10], i[6], 2'b00} | never |
| 110 | SW T', off(R'); same off as LW | never |
| 001, 011, 100, 101, 111 | 0 | always |

### Quadrant 01

| i[15:13] | Condition | `instr_o` |
|---|---|---|
| 000 | any | ADDI R, R, sext(N) |
| 001 / 101 | any | JAL x1 (for 001) or x0 (for 101); signed byte offset {i[12], i[8], i[10:9], i[6], i[7], i[2], i[11], i[5:3], 1'b0} |
| 010 | any | ADDI R, x0, sext(N) |
| 011 | N = 0 (any R) | 0, **illegal** |
| 011 | N ≠ 0, R = 2 | ADDI x2, x2, sext({i[12], i[4:3], i[5], i[2], i[6], 4'b0000}) |
| 011 | N ≠ 0, R ≠ 2 (including 0) | LUI R; 20-bit U immediate = sext(N) |
| 100, i[11:10] = 00 / 01 | any | SRLI / SRAI R', R', shamt S. **Illegal if i[12] = 1**; `instr_o` is unchanged by i[12] (bit 25 stays 0) |
| 100, i[11:10] = 10 | any | ANDI R', R', sext(N) |
| 100, i[11:10] = 11 | i[12] = 0; i[6:5] = 00, 01, 10, 11 | SUB, XOR, OR, AND respectively: R', R', T' |
| 100, i[11:10] = 11 | i[12] = 1 | 0, **illegal** |
| 110 / 111 | any | BEQ (110) or BNE (111) R', x0; signed byte offset {i[12], i[6:5], i[2], i[11:10], i[4:3], 1'b0} |

All quadrant 01 cases not marked illegal are legal, including hint encodings (R = 0 or zero immediate).

### Quadrant 10

| i[15:13] | Condition | `instr_o` | Illegal |
|---|---|---|---|
| 000 | any | SLLI R, R, shamt S (bit 25 = 0) | if i[12] = 1 |
| 010 | any | LW R, off(x2); off = zero-extended {i[3:2], i[12], i[6:4], 2'b00} | if R = 0 |
| 100 | i[12]=0, S=0 | JALR x0, 0(R) | if R = 0 |
| 100 | i[12]=0, S≠0 | ADD R, x0, S | no |
| 100 | i[12]=1, S=0, R=0 | EBREAK, 0x00100073 | no |
| 100 | i[12]=1, S=0, R≠0 | JALR x1, 0(R) | no |
| 100 | i[12]=1, S≠0 | ADD R, R, S | no |
| 110 | any | SW S, off(x2); off = zero-extended {i[8:7], i[12:9], 2'b00} | no |
| 001, 011, 101, 111 | any | 0 | yes |

## Corner cases

- `instr_i[15:0]` = 0 gives `instr_o` = 0x00010413 (ADDI x8, x2, 0), with illegal and compressed both 1.
- Illegal quadrant 10 SLLI, LW and JALR cases keep their nonzero expansions as listed.
- Register fields equal to 0 are not otherwise special, except where a table says so.

## Where it is used

`design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`) instantiates it, forwarding `FPU` and `ZFINX`. `instr_i` is driven by `instr_aligned`, the stage's aligned fetch instruction. `instr_o`, `is_compressed_o` and `illegal_instr_o` drive `instr_decompressed`, `instr_compressed_int` and `illegal_c_insn`.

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
