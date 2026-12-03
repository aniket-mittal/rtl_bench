# Implement `serv_compdec` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_compdec`, removed. `serv_compdec.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_compdec` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

## Purpose

`serv_compdec` is the compressed-instruction (RISC-V "C" extension, RV32) expander on the SERV core's instruction fetch path. It turns a 16-bit compressed instruction on the fetch data bus into the equivalent 32-bit instruction, passes other words through, and records whether the last acknowledged fetch was expanded.

## Parameters

None.

## Ports

| Port | Dir | Meaning |
|---|---|---|
| `i_clk` | in | Clock, rising edge active |
| `i_instr` | in | Fetched instruction word; a compressed instruction occupies bits [15:0] |
| `i_ack` | in | Fetch acknowledge; qualifies the update of `o_iscomp` |
| `o_instr` | out | Expanded or passed-through 32-bit instruction |
| `o_iscomp` | out (reg) | Registered "was compressed" indication |

## Behaviour and timing contract

- **`o_instr`** is purely combinational in `i_instr`, with zero latency. It does not depend on `i_ack`, `i_clk` or any history. It is driven by the decode below in every cycle, whether or not `i_ack` is high.
- **Passthrough cases:** `o_instr` = `i_instr` (all 32 bits) when either:
  - `i_instr[1:0]` = 11, or
  - `i_instr[1:0]` = 00 and `i_instr[15:14]` = 10.
- **All other inputs** are expanded as tabulated below. `i_instr[31:16]` then has no effect.
- **`o_iscomp`** changes only on a rising edge of `i_clk` where `i_ack` = 1. It then takes 0 if the `i_instr` sampled at that edge is a passthrough case, and 1 otherwise. The new value is visible after the edge (one cycle latency). With `i_ack` = 0 it holds. Back-to-back acknowledges update it on every edge.
- There is **no reset** and no defined initial value. `o_iscomp` is meaningful only after the first acknowledged edge. There are no handshakes, stalls or flushes beyond this.

## Port encodings: expansion

Notation: b[n] means `i_instr[n]`. R2 = b[6:2], RD = b[11:7]. P = 8 + b[9:7] and Q = 8 + b[4:2] (5-bit register numbers). S6 is the 6-bit value {b[12], b[6:2]}, sign-extended to the target width.

Outputs are standard RV32I formats. Opcodes: LOAD 0x03, OP-IMM 0x13, STORE 0x23, OP 0x33, LUI 0x37, BRANCH 0x63, JALR 0x67, JAL 0x6F. Immediate bits not listed are 0. For S, B and J formats, the immediate bits are scattered in the standard RV32I positions.

### Quadrant `i_instr[1:0]` = 00 (selected by b[15:14] only; b[13] is ignored)

| b[15:14] | Result | Fields | Immediate |
|---|---|---|---|
| 00 | addi (OP-IMM, f3=000) | rd=Q, rs1=2 | imm[9:6]=b[10:7], imm[5:4]=b[12:11], imm[3]=b[5], imm[2]=b[6] |
| 01 | lw (LOAD, f3=010) | rd=Q, rs1=P | imm[6]=b[5], imm[5:3]=b[12:10], imm[2]=b[6] |
| 11 | sw (STORE, f3=010) | rs2=Q, rs1=P | same as lw |
| 10 | passthrough | | |

### Quadrant 01 (selected by b[15:13])

| b[15:13] | Result | Fields | Immediate |
|---|---|---|---|
| 000 | addi (OP-IMM, f3=000) | rd=rs1=RD | S6, 12-bit |
| 001 | jal (JAL) | rd=1 | J immediate J, below |
| 101 | jal (JAL) | rd=0 | J immediate J, below |
| 010 | addi (OP-IMM, f3=000) | rd=RD, rs1=0 | S6, 12-bit |
| 011, RD≠2 | lui (LUI) | rd=RD | instr[31:12] = S6 sign-extended to 20 bits |
| 011, RD=2 | addi (OP-IMM, f3=000) | rd=rs1=2 | 12-bit: imm[11:9]=b[12], imm[8:7]=b[4:3], imm[6]=b[5], imm[5]=b[2], imm[4]=b[6] |
| 110 / 111 | beq / bne (BRANCH, f3=000 / 001) | rs1=P, rs2=0 | imm[12:8]=b[12], imm[7:6]=b[6:5], imm[5]=b[2], imm[4:3]=b[11:10], imm[2:1]=b[4:3], imm[0]=0 |
| 100 | ALU group, below | rd=rs1=P | |

J immediate (21-bit): imm[20:11]=b[12], imm[10]=b[8], imm[9:8]=b[10:9], imm[7]=b[6], imm[6]=b[7], imm[5]=b[2], imm[4]=b[11], imm[3:1]=b[5:3], imm[0]=0.

ALU group (b[15:13]=100):

| b[11:10] | b[6:5] | Result |
|---|---|---|
| 00 or 01 | any | OP-IMM, f3=101; instr[31]=0, instr[30]=b[10] (srli/srai), instr[29:25]=0, shamt instr[24:20]=R2 |
| 10 | any | andi: OP-IMM, f3=111, imm = S6 (12-bit) |
| 11 | 00 | sub: OP, f3=000, f7=0x20, rs2=Q |
| 11 | 01 | xor: OP, f3=100, f7=0, rs2=Q |
| 11 | 10 | or: OP, f3=110, f7=0, rs2=Q |
| 11 | 11 | and: OP, f3=111, f7=0, rs2=Q |

### Quadrant 10 (selected by b[15:14] only; b[13] is ignored)

| Condition | Result |
|---|---|
| b[15:14]=00 | slli: OP-IMM, f3=001, rd=rs1=RD, shamt=R2, instr[31:25]=0 |
| b[15:14]=01 | lw: LOAD, f3=010, rd=RD, rs1=2; imm[7:6]=b[3:2], imm[5]=b[12], imm[4:2]=b[6:4] |
| b[15:14]=11 | sw: STORE, f3=010, rs2=R2, rs1=2; imm[7:6]=b[8:7], imm[5]=b[12], imm[4:2]=b[11:9] |
| b[15:14]=10, b[12]=0, R2≠0 | add: OP, f3=000, f7=0, rd=RD, rs1=0, rs2=R2 |
| b[15:14]=10, b[12]=0, R2=0 | jalr: JALR, f3=000, rd=0, rs1=RD, imm=0 |
| b[15:14]=10, b[12]=1, R2≠0 | add: OP, f3=000, f7=0, rd=rs1=RD, rs2=R2 |
| b[15:14]=10, b[12]=1, R2=0, RD=0 | ebreak: exactly 0x00100073 |
| b[15:14]=10, b[12]=1, R2=0, RD≠0 | jalr: JALR, f3=000, rd=1, rs1=RD, imm=0 |

## Corner cases

- Reserved, hint, floating-point and RV64-only encodings are **not** detected. They expand by the tables above and set `o_iscomp` to 1 when acknowledged. The only passthrough cases are the two listed.
- Zero immediates and x0 registers get no special treatment, except in the explicit RD=2, RD=0 and R2=0 conditions. For example, `i_instr[15:0]` = 0 gives `o_instr` = 0x00010413.
- For shifts, b[12] is ignored (instr[25] stays 0). In the sub/xor/or/and rows, b[12] is also ignored.
- RD=0 with b[15:13]=011 in quadrant 01 gives lui with rd=0.
- RD=0 with b[12]=0 and R2=0 in the quadrant 10 jalr row gives jalr x0, 0(x0).

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it as `compdec`, in the generate branch with compressed support enabled. `i_clk` is the core clock `clk`, `i_instr` is the instruction bus read data `wb_ibus_rdt`, and `i_ack` is `wb_ibus_ack`. `o_instr` drives `i_wb_rdt` and `o_iscomp` drives `iscomp`. When compressed support is disabled, the module is absent: the read data is wired straight through and `iscomp` is 0.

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
