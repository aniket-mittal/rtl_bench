# SERV bit-serial RV32I CPU with SRAM register file (`serv_rf_top`)

## 1. Overview and architecture

SERV executes RV32I with a **1-bit datapath**. Operands are processed LSB first, one bit per clock, so one pass over a word ("count") takes 32 cycles. All GPRs and four CSRs live in a 2-bit-wide synchronous SRAM.

| Module | Role |
|---|---|
| `serv_rf_top` | Connects the core, the RF RAM interface and the RAM |
| `serv_top` | CPU core wiring |
| `serv_state` | Bit counter, instruction sequencing, bus and RF requests, trap detection |
| `serv_decode` | Instruction fields to control signals |
| `serv_immdec` | Register addresses and serial immediate |
| `serv_ctrl` | Program counter, PC+4, PC-relative adder, U-type and link results |
| `serv_alu` | Serial add/subtract, compare, boolean operations |
| `serv_bufreg` | Serial adder plus 32-bit register: memory address, jump/branch offset or target, shift operand |
| `serv_bufreg2` | 32-bit data register: store data, load data, shift-amount down-counter, operand-B selection |
| `serv_mem_if` | Load sign/zero extension, byte selects, misalignment detection |
| `serv_rf_if` | Maps rd, rs1, rs2, CSR and trap accesses onto two serial read and two serial write ports |
| `serv_csr` | `mstatus`, `mie`, `mcause` bits, timer interrupt detection, CSR modify logic |
| `serv_rf_ram_if` | Converts the serial ports to 2-bit SRAM accesses |
| `serv_rf_ram` | 576 × 2-bit SRAM |

Data flow: a fetched instruction is captured by decode and immdec, and the RF is asked to read. rs1 and rs2 then stream bit by bit through ALU, bufreg, bufreg2 and CSR logic. Results stream back to the RF while the PC is updated serially.

## 2. Parameters in effect

| Parameter | Default | Effect |
|---|---|---|
| `RESET_PC` | 0 | First fetch address |
| `COMPRESSED`, `ALIGN` | 0, 0 | No compressed decoder or aligner; PC step is always 4; a taken jump or branch to a target with bit 1 set traps |
| `MDU` | 0 | No multiply/divide extension; `o_mdu_valid` is constantly 0; `i_ext_rd` and `i_ext_ready` have no effect |
| `PRE_REGISTER` | 1 | Instruction fields are registered on fetch acknowledge; control signals are decoded combinationally from them |
| `RESET_STRATEGY` | "MINI" | Only essential flip-flops are reset |
| `DEBUG` | 0 | No debug module |
| `WITH_CSR` | 1 | CSRs, traps and timer interrupt present |
| `W` | 1 | Bit-serial datapath |
| `RF_WIDTH`, `RF_L2D` | 2, 10 | SRAM data and address widths |

## 3. Top-level interface

All logic is clocked on the rising edge of `clk`. `i_rst` is a synchronous, active-high reset; it also combinationally masks `o_ibus_cyc`.

### Instruction bus
| Port | Meaning |
|---|---|
| `o_ibus_cyc` | Fetch request; held until acknowledged |
| `o_ibus_adr` | PC; valid while `o_ibus_cyc` is high (it rotates during execution) |
| `i_ibus_ack` | One-cycle acknowledge, only during a request |
| `i_ibus_rdt` | Instruction, sampled in the acknowledge cycle; bits 1:0 are ignored |

`o_ibus_cyc` drops on the cycle after the acknowledge.

### Data bus
| Port | Meaning |
|---|---|
| `o_dbus_cyc` | Access request, held until acknowledged |
| `o_dbus_adr` | Word address (bits 1:0 zero) |
| `o_dbus_we` | 1 for store. It follows instruction bit 5 at all times, and is meaningful only with `o_dbus_cyc` |
| `o_dbus_sel` | Byte lane enables |
| `o_dbus_dat` | Store data, already moved to the addressed byte lanes; unselected lanes are don't-care |
| `i_dbus_ack` | One-cycle acknowledge, only during a request |
| `i_dbus_rdt` | Read word, sampled in the acknowledge cycle |

Byte selects, with `a` = address bits 1:0:

- Byte: only lane `a`.
- Halfword: lanes 1:0 when a=0, lanes 3:2 when a=2.
- Word: all four.

(In detail: lane 0 is selected when a=0; lane 1 when a=1, or word, or half with a[1]=0; lane 2 when a=2 or word; lane 3 when a=3, or word, or half with a[1]=1.)

### Interrupt and extension
- `i_timer_irq`: machine timer interrupt level.
- `o_ext_rs1`: the bufreg 32-bit contents.
- `o_ext_rs2`: equal to `o_dbus_dat`.
- `o_ext_funct3`: funct3 of the current instruction.
- `o_mdu_valid`: always 0.

## 4. Programmer-visible state

| State | Location | Reset |
|---|---|---|
| PC | `serv_ctrl` | `RESET_PC` |
| x0 | reads always 0; writes with rd=0 suppressed | — |
| x1–x31 | SRAM registers 1–31 | not reset |
| `mscratch` (0x340) | SRAM register 32 | not reset |
| `mtvec` (0x305) | SRAM register 33 | not reset |
| `mepc` (0x341) | SRAM register 34 | not reset |
| `mtval` (0x343) | SRAM register 35 | not reset |
| `mstatus` (0x300) | MIE (bit 3) and an internal MPIE | not reset |
| `mie` (0x304) | MTIE (bit 7) only | 0 |
| `mcause` (0x342) | bit 31 and bits 3:0 | not reset |

CSR read values and writability:

- `mstatus`: reads MIE in bit 3, ones in bits 11 and 12, zero elsewhere. MPIE is not software accessible.
- `mie`: MTIE is write-only; `mie` reads as 0. Every CSR instruction addressing it assigns MTIE from bit 7 of the computed new value, which is computed with an old value of 0.
- `mcause`: reads the interrupt flag in bit 31 and the code in bits 3:0, zero elsewhere. Writes update those same bits. The 4-bit code is a right-shifting register during bits 0–3, with the new bit entering at position 3.

CSR address decoding uses only instruction bits 20, 21, 22 and 26:

- RF-resident CSR: bit 20 set, or bit 26 set with bit 21 clear.
- `mstatus`: bits 26, 22 and 20 clear.
- `mie`: bit 22 set, bits 26 and 20 clear.
- `mcause`: bit 21 set, bit 20 clear.

The `mstatus` and `mie` selects are intended only for their listed addresses.

## 5. Sequencing (`serv_state`)

### Bit counter
A 3-bit counter (bit index 4:2) plus a 4-bit one-hot ring (index 1:0) form a 0–31 count. A pulse on RF ready inserts the one-hot bit, and counting runs in the following 32 cycles. It stops after bit 31 ("count done"). The count is enabled while the ring is non-zero. The byte count is index bits 4:3.

### One-stage and two-stage instructions
- **Two-stage:** loads, stores, MISC-MEM, branches, JAL, JALR, shifts (OP/OP-IMM with funct3 001 or 101), and SLT/SLTI/SLTU/SLTIU.
- **One-stage:** everything else (LUI, AUIPC, add/sub, logic operations, SYSTEM).

The first pass of a two-stage instruction is **init**. An "init done" flag toggles on at the end of init and clears at the end of the second pass. A pending new interrupt suppresses init. The PC updates, and rd may be written, only in non-init passes.

States in order: fetch → RF read wait → [init → wait] → execute (or trap) → fetch.

### RF requests
- **Read request** (which also arms writing): on instruction acknowledge, or in the last init cycle if a misalignment trap is pending.
- **Write request** (starts the second pass without new reads):

| Instruction | When requested |
|---|---|
| Branch/JAL/JALR | last init cycle, if no trap is pending |
| SLT family | last init cycle |
| Left shift | last init cycle |
| Right shift | last init cycle if amount is 0; otherwise in the N-th cycle after init (N = amount), when the shift counter signals done |
| Load/store/MISC-MEM | the data acknowledge cycle |

`o_dbus_cyc` is high when not counting, init is done, the instruction is a memory-class one, and the address is not misaligned.

### Latency
Let T be the instruction acknowledge cycle.

| Case | Counting passes | Next `o_ibus_cyc` |
|---|---|---|
| One-stage | T+3 to T+34 | T+35 |
| Branch, jump, SLT, left shift | T+3 to T+34, then T+35 to T+66 | T+67 |
| Right shift by N | second pass starts at T+35+N | T+67+N |
| Load/store (ack in cycle A, request from T+35) | second pass A+1 to A+32 | A+33 |
| Misalignment trap | trap pass T+37 to T+68 | T+69 |

### Reset
While `i_rst` is high, the counter, init-done flag, jump flag, trap flag, RF interface counter, read gate and grant pipeline are cleared, the PC is loaded with `RESET_PC`, the new-interrupt flag and MTIE are cleared, and the fetch request flag is set. `o_ibus_cyc` therefore rises as soon as reset is released.

## 6. Instruction semantics

Standard RV32I results are intended. The notes below describe how they are produced.

### Immediates (`serv_immdec`)
The immediate is emitted LSB first according to I, S, B, U or J format and sign-extended from instruction bit 31; bit 31 of the count always yields the sign. CSR immediates (the rs1 field) are zero-extended. For B and J formats, bit 0 of the stream is not meaningful and is cleared by bufreg. For U format, `serv_ctrl` forces bits 11:0 to zero.

The same shift registers hold rd, rs1 and rs2 addresses. A field shifts only when the instruction does not need it as an address: the rd field shifts only for instructions without rd.

### ALU
- Operand B is rs2 when instruction bit 5 is set (OP, BRANCH), otherwise the immediate.
- Subtraction inverts B with an initial carry of 1. It applies to SUB, SLT family and branches. ADDI never subtracts.
- Equality (BEQ/BNE): all difference bits are zero, accumulated from bit 0.
- Less-than: evaluated at bit 31 from the final carry and the operand signs. Signed for SLT, SLTI, BLT, BGE; unsigned for SLTU, SLTIU, BLTU, BGEU.
- SLT result: the flag held from init is emitted at bit 0 of the second pass; other bits are 0.
- funct3 100/110/111 give XOR/OR/AND. For shifts, the ALU output is the bufreg stream.

### Branches and jumps
A branch is taken if unconditional, or if the compare result XOR funct3 bit 0 is true. This is latched as the jump flag at the end of init.

- During init, bufreg captures the immediate (branch, JAL; bit 0 cleared) or rs1 + immediate (JALR).
- In the second pass, the target is that value plus PC (branch, JAL) or plus 0 (JALR), with bit 0 forced to 0.
- JAL and JALR write PC+4 to rd.

LUI writes the U immediate; AUIPC writes PC plus the U immediate. Both are one-stage.

### Shifts
- During the first 8 init cycles, bufreg2 shifts operand B into its top byte. At bit 7, bit 5 of that byte is forced to 0, leaving the 5-bit amount in a 6-bit down-counter. "Done" is the borrow into bit 5.
- bufreg captures rs1 during init.
- **Right shifts:** the counter decrements at the last init cycle and every cycle after. bufreg shifts every cycle after init, including the N waiting cycles, and fills with bit 31 for SRA/SRAI (instruction bit 30) or 0 otherwise.
- **Left shifts:** the counter decrements during the second pass. bufreg is held, outputting 0, for the first N bits, then shifts out rs1 from bit 0.

### Loads and stores
- Address = rs1 + immediate, accumulated in bufreg during init. Bits 1:0 are captured at count bits 0 and 1 and held.
- **Store:** during init, rs2 shifts into bufreg2 only for the first (4 − a) bytes, which places rs2 byte 0 at lane `a`.
- **Load:** the acknowledge loads `i_dbus_rdt` into bufreg2. In the second pass the stream is taken from lane `a`, and the register shifts during the first (4 − a) bytes. rd receives data for the first 1, 2 or 4 bytes (funct3 bits 1:0 = 00, 01, 10). Above that it receives the last data bit (sign) if funct3 bit 2 is 0, else 0.

**MISC-MEM** (FENCE, FENCE.I) is not treated as a no-op. It performs a data-bus read with the width and address implied by its fields, and writes no register.

### SYSTEM
- **CSRRW/S/C and immediate forms** (funct3 non-zero): one-stage. rd gets the old value. The new value is the source (write), old OR source (set) or old AND NOT source (clear). The source is rs1, or the zero-extended immediate when funct3 bit 2 is set. RF-resident CSRs are rewritten through write port 1.
- **funct3 = 000:** if instruction bit 21 is set, it is MRET. Otherwise it is ECALL (bit 20 clear) or EBREAK (bit 20 set).

No illegal-instruction detection exists.

## 7. Traps, interrupts and MRET

**Misalignment** is judged in the last init cycle:

- A taken jump or branch whose address has bit 1 set.
- A memory-class access that is a halfword with a[0]=1, or a word with a≠0.

No bus access or rd write occurs. A sticky flag marks the following pass as a trap; it clears on the next instruction acknowledge.

**Timer interrupt:** at each instruction acknowledge, the condition (`i_timer_irq` AND MIE AND MTIE) is sampled. A new interrupt is flagged only when the sample is true and the previous sample was false. The just-fetched instruction is replaced by a one-pass trap.

**Trap pass** (ECALL, EBREAK, interrupt, misalignment):

| Action | Detail |
|---|---|
| `mepc` | PC of the current instruction (write port 1) |
| `mtval` (write port 0) | Misaligned load/store: the full address. Misaligned jump/branch: the target. EBREAK: PC. ECALL: 0. Interrupt: not meaningful |
| PC | `mtvec` with bits 1:0 forced to 0 |
| MPIE, MIE | at count done, MPIE takes MIE and MIE clears |
| `mcause` bit 31 | 1 only for the interrupt |
| `mcause` code | timer 7, ECALL 11, EBREAK 3, load misaligned 4, store misaligned 6, jump misaligned 0 |

**MRET:** one pass. The PC is loaded from `mepc` with bits 1:0 cleared, and MIE is restored from MPIE.

## 8. Register file path

### Port mapping (`serv_rf_if`)
RF register numbers are 6 bits.

| Port | Normal use | Special use |
|---|---|---|
| Read 0 | rs1 | — |
| Read 1 | rs2 | CSR instruction: the addressed RF CSR. Trap: `mtvec` (33). MRET: `mepc` (34). These select bits are ORed together |
| Write 0 | rd, enabled during non-init counting if the instruction has rd and rd≠0 | Trap: `mtval` |
| Write 1 | CSR new value, for RF CSR instructions | Trap: `mepc` |

The rd data is whichever of ALU, CSR or memory result is enabled, ORed with the `serv_ctrl` result (U-type or link).

### SRAM interface (`serv_rf_ram_if`)
The SRAM address is {register number, 4-bit pair index}. A 5-bit counter is loaded with 0 on a read request or 2 on a write request, and otherwise increments freely.

**Reads:**

- For a request in cycle T, the read enable is high from T+1 until the counter reaches 31.
- Even counter values address read port 0; odd values address port 1.
- Ready pulses in T+2, so count bit 0 is T+3, with both operand bit 0s valid. Each 2-bit word is then serialized LSB first.

**Writes:**

- For a write request, ready is asserted combinationally in the request cycle, so count bit 0 is the next cycle.
- Serial write bits are collected in pairs. Port 0 pair k is written during count cycle 2k+2, and port 1 pair k during 2k+3. The last pair therefore lands one and two cycles after count done.
- Write enables are sampled at every second bit.
- Writes trail the reads, so rd may equal rs1 or rs2.

**SRAM:** writes and reads are synchronous, with one-cycle read latency. Read data is undefined if the read was not enabled. Any read of register 0 returns zero.

## Bugs

This copy of the design has **2 independent bugs**, in different places. Each one on its own makes `serv_rf_top` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `o_ibus_adr`, `o_ibus_cyc`, `o_dbus_adr`, `o_dbus_dat`, `o_dbus_sel`, `o_dbus_we`, `o_dbus_cyc`, `o_ext_rs1`, `o_ext_rs2`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `serv_aligner.v`, `serv_alu.v`, `serv_bufreg.v`, `serv_bufreg2.v`, `serv_compdec.v`, `serv_csr.v`, `serv_ctrl.v`, `serv_debug.v`, `serv_decode.v`, `serv_immdec.v`, `serv_mem_if.v`, `serv_rf_if.v`, `serv_rf_ram.v`, `serv_rf_ram_if.v`, `serv_rf_top.v`, `serv_state.v`, `serv_top.v`. Only these files are graded.

## Interface of `serv_rf_top`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_timer_irq` | in | 1 |  |
| `i_ibus_rdt` | in | 32 |  |
| `i_ibus_ack` | in | 1 |  |
| `i_dbus_rdt` | in | 32 |  |
| `i_dbus_ack` | in | 1 |  |
| `i_ext_rd` | in | 32 |  |
| `i_ext_ready` | in | 1 |  |
| `o_ibus_adr` | out | 32 | |
| `o_ibus_cyc` | out | 1 | |
| `o_dbus_adr` | out | 32 | |
| `o_dbus_dat` | out | 32 | |
| `o_dbus_sel` | out | 4 | |
| `o_dbus_we` | out | 1 | |
| `o_dbus_cyc` | out | 1 | |
| `o_ext_rs1` | out | 32 | |
| `o_ext_rs2` | out | 32 | |
| `o_ext_funct3` | out | 3 | |
| `o_mdu_valid` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_aligner.v serv_alu.v serv_bufreg.v serv_bufreg2.v serv_compdec.v serv_csr.v serv_ctrl.v serv_debug.v serv_decode.v serv_immdec.v serv_mem_if.v serv_rf_if.v serv_rf_ram.v serv_rf_ram_if.v serv_rf_top.v serv_state.v serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
