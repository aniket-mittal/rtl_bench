# Implement `serv_compdec` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_compdec`, removed. `serv_compdec.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_compdec` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

## Purpose

`serv_compdec` is the RISC-V compressed-instruction (RVC) expander of the SERV core. It sits on the instruction-fetch return path. It takes the 32-bit word from the instruction bus and, if it holds a 16-bit compressed instruction in its low half, produces the equivalent 32-bit instruction. Otherwise it passes the word through unchanged. It also registers a flag saying whether the last acknowledged instruction was expanded.

## Parameters

None. The module has no parameters.

## Ports

| Port | Direction | Meaning |
|---|---|---|
| `i_clk` | in | Clock. Only `o_iscomp` uses it (rising edge). |
| `i_instr` | in | Raw instruction word from the instruction bus. |
| `i_ack` | in | Instruction-bus acknowledge. It is the load enable for `o_iscomp`. |
| `o_instr` | out | Expanded or passed-through instruction (combinational). |
| `o_iscomp` | out | Registered "instruction was compressed/expanded" flag. |

There is no reset port.

## Behaviour

### Definitions

- `i[n]` means bit n of `i_instr`.
- Concatenations `{…}` are listed MSB first.
- `N×b` means bit b replicated N times.
- `rd'` = `{01, i[9:7]}` (5 bits, x8–x15).
- `rs2'` = `{01, i[4:2]}`.
- `R` = `i[11:7]` (full 5-bit register field).
- `imm6s` = `{7×i[12], i[6:2]}` (12 bits).

Opcodes (7 bits): LOAD 0x03, OP_IMM 0x13, STORE 0x23, OP 0x33, LUI 0x37, BRANCH 0x63, JALR 0x67, JAL 0x6F.

### Pass-through ("not expanded") condition

Define `pass` as true when either:

- `i[1:0] = 11` (a normal 32-bit instruction), or
- `i[1:0] = 00` and `i[15:14] = 10` (unsupported C0 group, `i[13]` either value).

When `pass` is true, `o_instr = i_instr`, all 32 bits.

In every other case `o_instr` is the expansion below. This includes reserved, illegal, hint and floating-point encodings, such as an all-zero low half. No other illegality checks exist.

Expansions depend only on `i[15:0]`. `i[31:16]` has no effect when `pass` is false.

### Quadrant `i[1:0] = 00` (selected by `i[15:14]` only; `i[13]` ignored)

| `i[15:14]` | Meaning | `o_instr` |
|---|---|---|
| 00 | addi4spn | `{00, i[10:7], i[12:11], i[5], i[6], 00, 00010, 000, rs2', OP_IMM}` |
| 01 | lw | `{00000, i[5], i[12:10], i[6], 00, rd', 010, rs2', LOAD}` |
| 10 | unsupported | pass-through |
| 11 | sw | `{00000, i[5], i[12], rs2', rd', 010, i[11:10], i[6], 00, STORE}` |

Here `rd'` (`{01, i[9:7]}`) is the base register rs1'.

### Quadrant `i[1:0] = 01` (selected by `i[15:13]`)

| `i[15:13]` | Meaning | `o_instr` |
|---|---|---|
| 000 | addi / nop | `{imm6s, R, 000, R, OP_IMM}` |
| 001, 101 | jal, j | `{i[12], i[8], i[10:9], i[6], i[7], i[2], i[11], i[5:3], 9×i[12], 0000, ~i[15], JAL}`. So rd is x1 for 001 and x0 for 101. |
| 010 | li | `{imm6s, 00000, 000, R, OP_IMM}` |
| 011, `R ≠ 2` (includes R = 0) | lui | `{15×i[12], i[6:2], R, LUI}` |
| 011, `R = 2` | addi16sp | `{3×i[12], i[4:3], i[5], i[2], i[6], 0000, 00010, 000, 00010, OP_IMM}` |
| 100 | ALU group | see below |
| 110, 111 | beqz, bnez | `{4×i[12], i[6:5], i[2], 00000, rd', 00, i[13], i[11:10], i[4:3], i[12], BRANCH}` |

ALU group (`i[15:13] = 100`), selected by `i[11:10]`:

| `i[11:10]` | Meaning | `o_instr` |
|---|---|---|
| 00, 01 | srli, srai | `{0, i[10], 00000, i[6:2], rd', 101, rd', OP_IMM}`. `i[12]` is ignored. |
| 10 | andi | `{imm6s, rd', 111, rd', OP_IMM}` |
| 11 | register-register | `{f7, rs2', rd', f3, rd', OP}`. `i[12]` is ignored. |

For the register-register case, `i[6:5]` selects:

| `i[6:5]` | Operation | f7 | f3 |
|---|---|---|---|
| 00 | sub | 0100000 | 000 |
| 01 | xor | 0000000 | 100 |
| 10 | or | 0000000 | 110 |
| 11 | and | 0000000 | 111 |

### Quadrant `i[1:0] = 10` (selected by `i[15:14]` only; `i[13]` ignored)

| `i[15:14]` | Meaning | `o_instr` |
|---|---|---|
| 00 | slli | `{0000000, i[6:2], R, 001, R, OP_IMM}`. `i[12]` is ignored. |
| 01 | lwsp | `{0000, i[3:2], i[12], i[6:4], 00, 00010, 010, R, LOAD}` |
| 10 | jr / mv / ebreak / jalr / add | see below |
| 11 | swsp | `{0000, i[8:7], i[12], i[6:2], 00010, 010, i[11:9], 00, STORE}` |

For `i[15:14] = 10`, in this order of decision:

| `i[12]` | `i[6:2]` | `R` | Meaning | `o_instr` |
|---|---|---|---|---|
| 0 | ≠ 0 | any | mv | `{0000000, i[6:2], 00000, 000, R, OP}` |
| 0 | = 0 | any (including 0) | jr | `{12 zeros, R, 000, 00000, JALR}` |
| 1 | ≠ 0 | any | add | `{0000000, i[6:2], R, 000, R, OP}` |
| 1 | = 0 | = 0 | ebreak | constant `0x00100073` |
| 1 | = 0 | ≠ 0 | jalr | `{12 zeros, R, 000, 00001, JALR}` |

### `o_iscomp` (the only state)

- It is a single flip-flop.
- On a rising edge of `i_clk` with `i_ack = 1`, it loads `NOT pass`, evaluated from the `i_instr` present at that edge.
- With `i_ack = 0`, it holds its value.
- It has no reset and no initialisation. Its value is undefined until the first acknowledged edge. Do not add a reset or an initial value.

## Timing

- `o_instr` is purely combinational from `i_instr`, with zero latency. It does not depend on `i_ack`, the clock or any state.
- `o_iscomp` reflects an acknowledged instruction from the cycle after the `i_ack` edge, and holds until the next acknowledged edge.
- There is no other handshake. Back-to-back `i_ack` cycles each update the flag.

## Corner cases

- `i_instr[15:0] = 0x0000` is not passed through. It expands as addi4spn with a zero immediate, giving `0x00010413`, and sets `o_iscomp` on ack.
- "`o_iscomp` = 1" corresponds exactly to `NOT pass`. For C0 with `i[15:14] = 10` it loads 0, even though `i[1:0] ≠ 11`.
- The "≠ 0" and "= 2" register tests use the full 5-bit fields shown. RV32E register range is not checked here.
- Any reset applied elsewhere in the system has no effect on this module.

## Submodules

None.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it as `compdec`, inside the generate branch that enables compressed-instruction support.

| Port | Connected to |
|---|---|
| `i_clk` | `clk` |
| `i_instr` | `wb_ibus_rdt` (instruction-bus read data) |
| `i_ack` | `wb_ibus_ack` |
| `o_instr` | `i_wb_rdt` (the instruction word consumed downstream) |
| `o_iscomp` | `iscomp` |

In the alternative branch (`gen_no_compressed`), the module is absent: `i_wb_rdt` is `wb_ibus_rdt` directly and `iscomp` is tied to 0.

---

## Files

Edit: `serv_compdec.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_compdec`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_instr` | in | 32 |  |
| `i_ack` | in | 1 |  |
| `o_instr` | out | 32 | |
| `o_iscomp` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_compdec.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
