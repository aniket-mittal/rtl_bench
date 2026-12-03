# PicoRV32: Size-Optimized RV32I CPU Core (Functional Specification, Default Configuration)

## 1. Purpose and architecture

`picorv32` is a small, multi-cycle, non-pipelined RV32I processor with a single shared instruction/data memory port. It executes one instruction at a time, overlapping only the fetch of the next instruction with the execution of the current one. The design lives in `picorv32.v`.

The top module has these cooperating blocks:

| Block | Role |
|---|---|
| Memory interface | Four-state FSM that runs instruction fetches, prefetches, loads and stores on the native bus. It also does byte-lane steering and drives the look-ahead outputs. |
| Instruction decoder | Two stages. The first captures coarse class and register indices as the instruction word arrives. The second, one cycle later, resolves the exact instruction and immediate. |
| Main FSM | One-hot CPU states that sequence operand read, execute, shift, load, store and register write-back. |
| ALU | Combinational add/subtract, comparisons and logic operations. |
| Register file | 32 × 32-bit, two combinational read ports, one synchronous write port. |
| Counters | 64-bit cycle and retired-instruction counters. |

The main FSM asks the memory interface for work through four internal request flags: prefetch, instruction read, data read and data write. The memory interface reports completion with a single "memory done" pulse, which clears all four flags. Requests that the FSM raises explicitly in that same cycle (new instruction read, data read or data write) take precedence over the clear.

The file also holds the multiplier and divider co-processors, a sample external register file, and AXI4-Lite and Wishbone wrappers. None of these is part of `picorv32` as configured.

## 2. Parameters in effect

| Parameter | Default | Effect |
|---|---|---|
| ENABLE_COUNTERS, ENABLE_COUNTERS64 | 1, 1 | RDCYCLE[H], RDTIME[H], RDINSTRET[H] supported with 64-bit counters |
| ENABLE_REGS_16_31 | 1 | Full x0–x31 |
| ENABLE_REGS_DUALPORT | 1 | rs1 and rs2 read in the same cycle; the separate rs2-load state is never used |
| LATCHED_MEM_RDATA | 0 | Read data is valid only in the transfer cycle and is captured internally |
| TWO_STAGE_SHIFT | 1 | Serial shifter steps by 4, then by 1 |
| BARREL_SHIFTER, TWO_CYCLE_COMPARE, TWO_CYCLE_ALU | 0 | Serial shifts; single-cycle ALU and compare |
| COMPRESSED_ISA | 0 | 32-bit instructions only, 4-byte aligned |
| CATCH_MISALIGN, CATCH_ILLINSN | 1 | Misaligned accesses and illegal instructions trap |
| ENABLE_PCPI, ENABLE_MUL, ENABLE_FAST_MUL, ENABLE_DIV | 0 | No co-processor; M-extension and unknown opcodes are illegal |
| ENABLE_IRQ | 0 | No interrupts; all custom IRQ instructions are illegal (the IRQ sub-options have no effect) |
| ENABLE_TRACE | 0 | Trace port inactive |
| REGS_INIT_ZERO | 0 | Registers are not initialised |
| PROGADDR_RESET | 0x00000000 | First fetch address |
| STACKADDR | 0xFFFFFFFF | This value means x2 is not initialised at reset |

## 3. Interface

### 3.1 Clock, reset, trap

- `clk`: all state updates on the rising edge.
- `resetn`: synchronous, active-low reset.
- `trap`: registered. It goes high one cycle after the CPU enters its trap state and stays high until reset.

### 3.2 Native memory interface

| Signal | Dir | Meaning |
|---|---|---|
| `mem_valid` | out | A transfer is requested |
| `mem_instr` | out | 1 for instruction fetch or prefetch, 0 for load or store |
| `mem_ready` | in | Slave completes the transfer in this cycle |
| `mem_addr` | out | Word-aligned address (bits 1:0 are zero) |
| `mem_wdata` | out | Write data, lane-replicated |
| `mem_wstrb` | out | Byte write enables; 0000 means read |
| `mem_rdata` | in | Read data, sampled when `mem_valid` and `mem_ready` are both high |

Handshake rules:

- A transfer happens on a rising edge with both `mem_valid` and `mem_ready` high.
- Until then, `mem_valid` stays high and `mem_addr`, `mem_wdata`, `mem_wstrb` and `mem_instr` stay stable.
- `mem_ready` may arrive in the first cycle of `mem_valid` or any number of cycles later.
- `mem_valid` drops in the cycle after the transfer, so back-to-back requests have at least one idle cycle.
- `mem_ready` while `mem_valid` is low has no effect.

### 3.3 Look-ahead interface

These combinational outputs announce a transfer one cycle before `mem_valid` rises.

- `mem_la_read` is high when not in reset, the memory FSM is idle, and an instruction read, prefetch or data read is requested.
- `mem_la_write` is high when not in reset, the memory FSM is idle, and a data write is requested.
- `mem_la_addr` is the word-aligned next PC for instruction fetch or prefetch. Otherwise it is the word-aligned data address held in operand register 1.
- `mem_la_wdata` and `mem_la_wstrb` follow the current access size and address (section 6.4). `mem_la_wstrb` is not gated by `mem_la_write`.

On the edge ending a look-ahead cycle, `mem_addr` is loaded from `mem_la_addr`. `mem_wstrb` is loaded with the look-ahead strobes for a write, or zero for a read. `mem_wdata` is loaded only for writes.

### 3.4 Other ports

| Ports | Behaviour with defaults |
|---|---|
| `pcpi_valid` | Always 0 |
| `pcpi_insn` | Undefined / don't care |
| `pcpi_rs1`, `pcpi_rs2` | Continuously mirror internal operand registers 1 and 2 |
| `pcpi_wr`, `pcpi_rd`, `pcpi_wait`, `pcpi_ready` | Ignored |
| `irq` | Ignored |
| `eoi` | 0 |
| `trace_valid` | 0 |
| `trace_data` | Undefined |

## 4. Programmer-visible state and reset

| State | Reset behaviour |
|---|---|
| PC (current and next) | PROGADDR_RESET |
| x1–x31 | Not reset (undefined until written) |
| x0 | Always reads 0; writes are discarded |
| Cycle counter (64 bit) | 0; increments every clock while `resetn` is high, including while trapped |
| Instruction counter (64 bit) | 0; increments once each time a decoded instruction is launched from the fetch state |

During reset the CPU state is set to fetch and the memory FSM to idle. All memory request flags, `mem_valid`, `pcpi_valid`, `trap`, `eoi`, `trace_valid` and the pending write-back/branch flags are cleared. The look-ahead strobes are low. The decoder's branch, compare, register/immediate ALU and fence indicators are also cleared. Register writes are blocked while `resetn` is low.

## 5. Memory interface operation

| State | Meaning | Behaviour |
|---|---|---|
| 0, idle | No transfer | On a prefetch, instruction-read or data-read request: raise `mem_valid`, clear `mem_wstrb`, set `mem_instr` (1 for prefetch or instruction read), go to 1. On a write request: raise `mem_valid`, `mem_instr`=0, go to 2. |
| 1, read | Waiting for read data | On transfer: drop `mem_valid`. Go to 0 if an instruction read or data read is requested; otherwise (pure prefetch) go to 3. |
| 2, write | Waiting for write acceptance | On transfer: drop `mem_valid`, go to 0. |
| 3, prefetched | Instruction word held | When an instruction read is requested, go to 0. No new bus transfer is needed. |

"Memory done" is asserted, only while out of reset, in either of two cases:

- a transfer occurs in a non-idle state while an instruction read, data read or data write is requested;
- the FSM is in state 3 and an instruction read is requested.

A pure prefetch completing therefore does not signal done until the CPU converts it into an instruction read.

Every transferred read word is saved internally. When done comes from state 3, the decoder uses this saved word instead of the live bus.

While `trap` is high or in reset, the memory FSM issues nothing. Reset returns it to idle and drops `mem_valid`. Under trap alone, an outstanding `mem_valid` drops once `mem_ready` is seen.

## 6. Instruction decode and semantics

### 6.1 Decode stages

- **Stage 1** happens on the edge where an instruction read completes. It records LUI, AUIPC, JAL and JALR (funct3 000); the classes branch, load, store, ALU-immediate and ALU-register (from the opcode); the rd, rs1 and rs2 fields; and the sign-extended J-immediate. It also raises a one-cycle decoder trigger.
- **Stage 2** happens during a real (not "pseudo") trigger cycle. It resolves the exact instruction from funct3/funct7 and selects the immediate: J, U (upper 20 bits, low 12 zero), I (sign-extended; JALR, loads, ALU-immediate), B (sign-extended, bit 0 zero) or S (sign-extended).

A "pseudo" trigger is raised after a load or store finishes. It launches the already-decoded prefetched instruction without re-running stage 2.

### 6.2 Supported instructions

| Group | Instructions and conditions |
|---|---|
| Upper/jump | LUI, AUIPC, JAL, JALR |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU (funct3 000, 001, 100, 101, 110, 111) |
| Load | LB, LH, LW, LBU, LHU (funct3 000, 001, 010, 100, 101) |
| Store | SB, SH, SW (funct3 000, 001, 010) |
| ALU immediate | ADDI, SLTI, SLTIU, XORI, ORI, ANDI; SLLI and SRLI require funct7 0000000, SRAI requires 0100000 |
| ALU register | ADD, SLL, SLT, SLTU, XOR, SRL, OR, AND with funct7 0000000; SUB and SRA with 0100000 |
| Counters (opcode 1110011, rs1=0, funct3 010) | CSR 0xC00 or 0xC01: cycle low; 0xC80 or 0xC81: cycle high; 0xC02: instret low; 0xC82: instret high |
| Fence | Opcode 0001111 with funct3 000; no operation (normally rd=x0) |
| ECALL/EBREAK | Opcode 1110011 with bits 31:21 and 19:7 zero; causes trap |

Anything else is illegal and traps.

### 6.3 Arithmetic

- Add and subtract wrap modulo 2^32.
- SLT, SLTI, BLT and BGE compare signed. SLTU, SLTIU, BLTU and BGEU compare unsigned. SLTIU compares against the sign-extended immediate treated as unsigned. Set instructions produce 0 or 1.
- Shift amount is rs2 bits 4:0 for register forms, or the rs2 field for immediate forms. SRA and SRAI replicate the sign bit.
- JAL and JALR write the instruction address plus 4 to rd. The JAL target is PC + J-immediate. The JALR target is (rs1 + I-immediate) with bit 0 cleared, and rs1 is read before rd is written.
- Branch target is PC + B-immediate. Branches write no register.
- AUIPC yields PC + U-immediate.

### 6.4 Loads and stores

The effective address is rs1 plus the sign-extended immediate. The ordering is little-endian.

| Size | Write data | Strobes | Read lane |
|---|---|---|---|
| Word | rs2 | 1111 | full word |
| Half | rs2[15:0] in both halves | 0011 if address bit 1 = 0, else 1100 | half selected by address bit 1 |
| Byte | rs2[7:0] in all four lanes | one-hot, selected by address bits 1:0 | byte selected by address bits 1:0 |

LB and LH sign-extend the selected lane. LBU and LHU zero-extend it, and LW returns the word.

## 7. Main FSM

### 7.1 Fetch

The fetch state does the following:

1. **Write-back of the previous instruction.** If a branch/jump is flagged, rd receives old PC + 4 and the PC becomes the target. The target is the registered ALU result with bit 0 cleared for JALR, or PC + immediate for a taken branch; for JAL it was already placed in next PC. Otherwise, if a store-to-register is flagged, rd receives either the registered ALU result (ALU operations) or the result register (loads, counter reads, shifts). The PC advances to next PC.
2. It clears those flags and captures the new rd index.
3. It requests an instruction read while no decoder trigger is present.
4. On a decoder trigger, next PC becomes PC + 4 and the instruction counter increments.
   - **JAL:** next PC becomes PC + J-immediate, the branch flag is set, a new instruction read starts, and the CPU stays in fetch. The link register is written in the following cycle.
   - **All others:** go to operand load. A prefetch of the next sequential instruction is started, except for JALR.

### 7.2 Operand load (ld_rs1)

| Instruction | Action | Next state |
|---|---|---|
| Illegal, ECALL, EBREAK | none | trap |
| Counter read | selected counter half goes to the result register; register write flagged | fetch |
| LUI, AUIPC, JAL class | op1 = 0 (LUI) or PC; op2 = immediate; prefetch promoted to instruction read | exec |
| Loads | op1 = rs1; promote to instruction read | ldmem |
| Immediate shifts | op1 = rs1; shift count = rs2 field | shift |
| JALR, other ALU-immediate | op1 = rs1; op2 = immediate; if a prefetch is active, promote to instruction read | exec |
| Stores | op1 = rs1; op2 = rs2; promote to instruction read | stmem |
| Register shifts | op1 = rs1; count = rs2[4:0] | shift |
| Branches, register ALU, fence | op1 = rs1; op2 = rs2; if a prefetch is active, promote to instruction read, except as noted below | exec |

For this last group the promotion happens in this cycle, because the ALU is single-cycle. For branches, the in-flight sequential fetch may then complete while in exec.

### 7.3 Execute

- **Non-branch:** flag a register write from the ALU result (a branch/jump too for JALR) and return to fetch.
- **Branch:** no register write. The taken/not-taken condition sets the branch flags. The CPU stays in exec until memory done for the outstanding sequential fetch, then goes to fetch.
  - If taken, the decoder trigger from that sequential fetch is suppressed, so the wrong-path word is never executed. A fresh instruction read is requested, which then uses the branch target.

JALR starts no prefetch; its target fetch begins after it returns to fetch.

### 7.4 Shift

Each cycle:

- If the remaining count is 0, copy op1 to the result register, promote any prefetch to an instruction read, and return to fetch.
- Else if the count is at least 4, shift by 4 and subtract 4.
- Otherwise shift by 1 and subtract 1.

A register write is flagged throughout. The state lasts floor(n/4) + (n mod 4) + 1 cycles.

### 7.5 Load and store (ldmem, stmem)

Both states first wait for the outstanding next-instruction fetch to complete (prefetch flag clear, or memory done). Then, if the data request is not yet raised, they:

- set the access size,
- replace op1 with the effective address,
- raise the data read or write request.

Loads also record the extension type.

When the data transfer completes (memory done with no prefetch pending), a load places the extended data in the result register. Both then return to fetch with a pseudo decoder trigger, so the prefetched instruction launches immediately. The load's register write occurs in that fetch cycle. Stores write no register.

### 7.6 Trap

The trap state is terminal: `trap` is held high and only reset leaves it.

## 8. Exceptions

| Cause | Detection |
|---|---|
| Illegal instruction, ECALL, EBREAK | In operand load |
| Misaligned word access (address bits 1:0 ≠ 00) | While a data request is active |
| Misaligned halfword access (address bit 0 = 1) | While a data request is active |
| Misaligned instruction address (PC bits 1:0 ≠ 00) | While an instruction read is requested |

Every cause sends the CPU to the trap state. A misalignment check overrides any other state transition in that cycle. Byte accesses are never misaligned.

## 9. Timing summary

After `resetn` rises, the CPU raises the instruction-read request on the first edge. The look-ahead read is visible in the following cycle, and `mem_valid` with address PROGADDR_RESET rises one edge later.

Typical cycles per instruction, assuming memory that responds in the first `mem_valid` cycle:

| Instruction | Cycles |
|---|---|
| JAL | 3 |
| ALU immediate or register | 3 |
| Branch not taken | 3 |
| Branch taken | 5 |
| Load, store | 5 |
| JALR | 6 |
| Shifts | about 4–15, depending on shift amount |

Memory wait states add to these figures wherever execution depends on a fetch or data transfer.

## Bugs

This copy of the design has **2 independent bugs**, in different places. Each one on its own makes `picorv32` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `mem_instr`, `mem_addr`, `mem_la_addr`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `picorv32.v`. Only these files are graded.

## Interface of `picorv32`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `resetn` | in | 1 | reset, active low |
| `mem_ready` | in | 1 |  |
| `mem_rdata` | in | 32 |  |
| `pcpi_wr` | in | 1 |  |
| `pcpi_rd` | in | 32 |  |
| `pcpi_wait` | in | 1 |  |
| `pcpi_ready` | in | 1 |  |
| `irq` | in | 32 |  |
| `trap` | out | 1 | |
| `mem_valid` | out | 1 | |
| `mem_instr` | out | 1 | |
| `mem_addr` | out | 32 | |
| `mem_wdata` | out | 32 | |
| `mem_wstrb` | out | 4 | |
| `mem_la_read` | out | 1 | |
| `mem_la_write` | out | 1 | |
| `mem_la_addr` | out | 32 | |
| `mem_la_wdata` | out | 32 | |
| `mem_la_wstrb` | out | 4 | |
| `pcpi_valid` | out | 1 | |
| `pcpi_insn` | out | 32 | |
| `pcpi_rs1` | out | 32 | |
| `pcpi_rs2` | out | 32 | |
| `eoi` | out | 32 | |
| `trace_valid` | out | 1 | |
| `trace_data` | out | 36 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v picorv32.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
