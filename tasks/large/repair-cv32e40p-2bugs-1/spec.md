# CV32E40P (RI5CY) core, default configuration: functional specification

## 1. Purpose and configuration

`cv32e40p_core` is a single-issue, in-order, 4-stage (IF, ID, EX, WB) RISC-V RV32IMC core with Zicsr and Zifencei. It runs in machine mode only and supports interrupts and external debug.

| Parameter | Default | Effect |
|---|---|---|
| COREV_PULP | 0 | No PULP/Xpulp instructions, hardware loops or post-increment accesses |
| COREV_CLUSTER | 0 | No event-load sleep. WFI is the only sleep mechanism |
| FPU, ZFINX | 0 | No floating point. The APU interface is inactive |
| FPU_ADDMUL_LAT, FPU_OTHERS_LAT | 0 | Unused |
| NUM_MHPMCOUNTERS | 1 | `mcycle`, `minstret` and `mhpmcounter3` exist |

Fixed internally: no PMP, no user mode, no atomics, one debug address-match trigger, and no bus error inputs. The data and fetch error paths are tied off. Much of the datapath contains PULP logic (vector ALU, dot product, bit manipulation, hardware loops) that RV32IMC decoding never uses.

## 2. Architecture

| Block | Role |
|---|---|
| sleep unit and clock gate | Latches fetch enable and gates the core clock |
| IF stage | Next-PC selection, prefetch buffer (controller, 2-entry FIFO, OBI adapter), aligner, compressed decoder, IF/ID registers |
| ID stage | Decoder, register file, immediates, operand forwarding, jump target, controller FSM, interrupt controller, ID/EX registers |
| EX stage | ALU with serial divider, multiplier, result multiplexing, WB bookkeeping for loads |
| load/store unit | Data bus transactions, byte lanes, misaligned splitting, load extension |
| CS registers | CSRs, trap state, debug CSRs, trigger, performance counters |

Instructions flow IF → ID → EX. ALU, multiply, divide and CSR results are written from EX through register file write port B, and are also forwarded to ID. Load data is written from WB through port A.

## 3. Top-level interface

### 3.1 Clock, reset and static inputs

- `clk_i` is the clock. `rst_ni` is an asynchronous, active-low reset.
- `scan_cg_en_i` forces the clock gate open.
- `pulp_clock_en_i` has no effect in this configuration.
- `boot_addr_i` is the reset fetch address. Bits [1:0] are ignored.
- `mtvec_addr_i[31:8]` initialises the `mtvec` base when the boot PC is set.
- `dm_halt_addr_i` and `dm_exception_addr_i` are the debug entry and debug-mode exception addresses, used word aligned.
- `hart_id_i` is read through `mhartid`.
- `fetch_enable_i` starts execution. Once seen high on the free-running clock it is latched until reset, and later deassertion has no effect.

### 3.2 Instruction and data buses (OBI-style)

- A request is `*_req_o` with its address. It is accepted in a cycle where `*_gnt_i` is high.
- Each accepted request, reads and writes alike, gets exactly one `*_rvalid_i` pulse in a later cycle. Responses arrive in request order. There is no response back-pressure.
- At most two transactions are outstanding on each bus.

**Instruction bus.** `instr_addr_o` is always word aligned. Once `instr_req_o` is raised without a grant, request and address are held unchanged until granted, even if a branch redirects meanwhile.

**Data bus.** `data_req_o`, `data_addr_o`, `data_we_o`, `data_be_o` and `data_wdata_o` come directly from the instruction currently in EX. `data_we_o` is 1 for stores. `data_addr_o` carries the byte address, including its low bits, except for the second half of a misaligned access, which is word aligned. `data_rdata_i` is sampled with `data_rvalid_i`.

### 3.3 Other ports

| Port | Meaning |
|---|---|
| `irq_i[31:0]` | Level-sensitive interrupt lines. Only bits 3, 7, 11 and 31:16 are used |
| `irq_ack_o`, `irq_id_o` | Pulse and cause number in the cycle an interrupt is taken |
| `debug_req_i` | Halt request. A pulse is remembered until debug mode is entered |
| `debug_havereset_o`, `debug_running_o`, `debug_halted_o` | One-hot debug status |
| `core_sleep_o` | High when fetch has been enabled and the core clock is gated |
| `apu_req_o`, `apu_busy_o`, `apu_operands_o`, `apu_op_o`, `apu_flags_o` | Constantly 0. All APU inputs are ignored |

## 4. Reset, clocking and sleep

After reset all pipeline valids and enables are 0, the controller is in RESET, and debug status is "have reset".

The core clock runs when the latched fetch enable is set and either a wake condition holds or the registered busy flag is set. Busy is the OR of fetch busy, controller busy, LSU busy and APU busy. `core_sleep_o` is high when fetch is enabled but the clock is not running. The wake condition is any of:

- an unregistered `irq_i` bit with its `mie` bit set (global `mstatus.MIE` is not required)
- a pending debug request
- being in debug mode

Boot sequence: RESET waits for the latched fetch enable. BOOT_SET then redirects the PC to the boot address and loads the `mtvec` base. FIRST_FETCH follows, then DECODE.

## 5. Instruction fetch

### 5.1 PC sources

| Source | Target |
|---|---|
| Boot | `boot_addr_i`, word aligned |
| Jump (ID) | JAL: PC + J immediate. JALR: rs1 + I immediate |
| Taken branch (EX) | PC + B immediate |
| Exception | {mtvec[31:8], 8'h00} |
| Interrupt | Base + 4 × cause if `mtvec` mode is 1, base if mode is 0 |
| MRET / DRET | `mepc` / `depc` |
| FENCE.I | PC of that instruction + 4 |
| Debug entry / debug exception | `dm_halt_addr_i` / `dm_exception_addr_i` |

Bit 0 of every redirect target is cleared.

### 5.2 Prefetcher

- Sequential fetch addresses advance by 4.
- A new transaction is issued only while FIFO occupancy plus outstanding transactions is below 2.
- A redirect issues the new aligned target as soon as possible and empties the FIFO. If it cannot be issued immediately, the target is remembered.
- Responses belonging to transactions outstanding at the redirect are counted and discarded.
- An incoming response bypasses an empty FIFO. It is stored if the FIFO is non-empty or the consumer does not take it.

### 5.3 Aligner and decompression

The aligner assembles 16- and 32-bit instructions at any halfword alignment and maintains the IF PC, advancing it by 2 or 4. It has four states:

| State | Meaning and behaviour |
|---|---|
| ALIGNED | Instruction starts at the low half. A 32-bit one stays aligned; a 16-bit one goes to MISALIGNED |
| MISALIGNED | Instruction starts in the saved upper half. A 32-bit one joins that half with the low half of the new word and stays. A 16-bit one goes to HALF_PENDING without consuming the new word |
| HALF_PENDING | Processes the held word from its low half, moving to ALIGNED or MISALIGNED |
| BRANCH_MISALIGNED | Entered after a redirect to address bit 1 = 1. A 16-bit instruction in the upper half is issued, then ALIGNED. For a 32-bit one nothing is issued; the half is saved, then MISALIGNED |

A redirect has priority and loads the PC and state.

16-bit instructions are expanded to their RV32C 32-bit equivalents. These are illegal:

- the all-zero word, and C.ADDI4SPN with zero immediate
- all compressed floating-point loads and stores
- C.LUI/C.ADDI16SP with zero immediate
- compressed shifts with instruction bit 12 set
- C.LWSP with rd = x0, and C.JR with rs1 = x0
- the RV64-only and reserved arithmetic encodings

HINT encodings execute without architectural effect.

The IF/ID registers load when an aligned instruction is valid and IF advances (fetch valid, ID ready, no halt). Otherwise a clear from ID invalidates them.

## 6. Decode, hazards and pipeline control

ID is ready when EX is ready and there is no misaligned, load-use or JALR stall. An instruction moves to EX when ID is ready and not halted. When EX is ready but nothing new enters, write enables, memory request, branch flag and multiplier enable are cleared, leaving a harmless bubble. When the controller is not decoding, or the instruction is illegal, its side effects are suppressed.

- **Forwarding:** each source register may take the EX result or the WB (load) data. EX has priority. x0 is never forwarded.
- **Load-use stall:** applies while a load in EX (or one waiting in WB for its response) targets a source of the ID instruction, or while a load in EX has the same destination as the ID instruction's ALU write.
- **JALR stall:** JALR reads rs1 straight from the register file for its target. It stalls while any pending write in EX, WB or the forward path targets rs1.
- **Register file:** x1–x31 reset to 0 and x0 is always 0. If both write ports hit the same register, port B (EX result) wins.

**Jumps** redirect from ID, once only per instruction. **Conditional branches** are predicted not taken, resolve in EX, and if taken redirect from EX and kill the younger instructions. JAL and JALR write the link address, PC + 2 for compressed forms and PC + 4 otherwise.

## 7. Execution

### 7.1 ALU

The ALU performs ADD/SUB, AND/OR/XOR, SLL/SRL/SRA (shift amount is the low 5 bits), SLT/SLTU, and the six branch comparisons. It completes in one cycle.

### 7.2 Multiply

MUL returns the low 32 bits of the product in one cycle. MULH, MULHSU and MULHU return the high 32 bits with signed×signed, signed×unsigned and unsigned×unsigned operands. They take 5 EX cycles, built from four 16×16 partial products with a saved accumulator and carry. The result is held until EX can advance.

### 7.3 Divide

DIV, DIVU, REM and REMU use a serial restoring divider with states IDLE (load), DIVIDE and FINISH. The latency is N + 3 cycles, where N depends on the divisor:

| Divisor | N |
|---|---|
| Unsigned operation, or non-negative divisor | Leading-zero count (32 for zero) |
| Negative divisor in a signed operation | Leading-one count − 1 (31 for −1) |

Signed division truncates toward zero and the remainder takes the dividend's sign. Division by zero gives quotient all ones and remainder equal to the dividend. The overflow case −2³¹ / −1 gives quotient −2³¹ and remainder 0. FINISH holds the result until EX is ready.

### 7.4 EX handshake

EX is ready when ALU/divider, multiplier, LSU and WB are all ready. A branch in EX also makes EX ready. EX is valid when an ALU, multiply, CSR or memory operation is present and all of those units are ready.

## 8. Load/store unit

The address is rs1 + immediate. Access sizes are byte, halfword and word. A word access with address bits [1:0] ≠ 0, or a halfword at offset 3, is misaligned and is split into two transactions. The second uses the first address + 4, word aligned. ID stalls while the first part is issued.

| Size / offset | Byte enables (first access; second if split) |
|---|---|
| Byte at offset k | Bit k only |
| Half at 0 / 1 / 2 | 0011 / 0110 / 1100 |
| Half at 3 | 1000; 0001 |
| Word at 0 | 1111 |
| Word at 1 | 1110; 0001 |
| Word at 2 | 1100; 0011 |
| Word at 3 | 1000; 0111 |

Store data is rotated left by the byte offset so that each byte appears on its lane. For loads, size, offset, sign mode and write flag are captured when the request is accepted. In a split load the first response is saved and merged with the second, which supplies the upper bytes. LB and LH sign-extend; LBU and LHU zero-extend. After a response, the extended data is held until the next load response.

WB is ready when nothing is outstanding or a response arrives. A new memory instruction leaves EX when:

- 0 outstanding: its request is granted
- 1 outstanding: the old response arrives and the new request is granted
- 2 outstanding: a response arrives

With no memory instruction in EX, the LSU never blocks EX.

## 9. CSRs

CSR instructions read the old value into rd and apply write, set or clear with rs1 or the zero-extended 5-bit immediate. The decoder suppresses the write for set/clear with a zero source. Writes to status-affecting CSRs flush the pipeline.

| Address | Name | Reset | Writable content |
|---|---|---|---|
| 0x300 | mstatus | 0x00001800 | MIE (3), MPIE (7). MPP reads 11 |
| 0x301 | misa | 0x40001104 | Read-only |
| 0x304 | mie | 0 | Mask 0xFFFF0888 |
| 0x305 | mtvec | 0x00000001 | Base [31:8], mode bit 0. Base reloaded at boot |
| 0x340 | mscratch | 0 | All bits |
| 0x341 | mepc | 0 | Bit 0 forced to 0 |
| 0x342 | mcause | 0 | Bit 31 and bits [4:0] |
| 0x343 | mtval | 0 | Reads 0 |
| 0x344 | mip | 0 | Read-only: `irq_i` registered and masked |
| 0xF11 / F12 / F13 / F14 | mvendorid / marchid / mimpid / mhartid | 0x602 / 4 / 0 / hart_id | Read-only |
| 0x7A1 | tdata1 | 0x28001040 | Bit 2 (execute match), debug mode only |
| 0x7A2 | tdata2 | 0 | Match address, debug mode only |
| 0x7A4 | tinfo | 4 | Read-only. Other trigger CSRs read 0 |
| 0x7B0 | dcsr | 0x40000003 | ebreakm (15), stepie (11), step (2). Cause in [8:6]; prv stays 11 |
| 0x7B1 | dpc | 0 | Bit 0 forced to 0 |
| 0x7B2, 0x7B3 | dscratch0/1 | 0 | All bits |

A write to `mie` is bypassed combinationally to the interrupt logic in the same cycle.

### Performance counters

- Counters are 64-bit and reset to 0: `mcycle` (0xB00), `minstret` (0xB02), `mhpmcounter3` (0xB03). High halves are at 0xB80 + n, and read aliases at 0xC00/0xC80 + n. Unimplemented counters read 0.
- `mcountinhibit` (0x320) implements bits 0, 2 and 3 and resets to 0xD (all inhibited).
- `mhpmevent3` (0x323) implements bits [15:0]. Counter 3 increments by one in any cycle where any selected event is active.
- Event bits: 0 cycle, 1 retired instruction, 2 load stall, 3 jump-register stall, 4 fetch miss, 5 load, 6 store, 7 jump, 8 branch, 9 taken branch, 10 compressed. Bits 11–15 never fire.
- Retirement excludes illegal instructions, EBREAK and ECALL. Events are registered, adding one cycle of delay.
- A CSR write to a counter overrides its increment.

## 10. Controller

| State | Function and exits |
|---|---|
| RESET | Idle until fetch enable → BOOT_SET |
| BOOT_SET | Set boot PC → FIRST_FETCH, or DBG_TAKEN_IF if debug is pending |
| FIRST_FETCH | Take an enabled interrupt if not debugging (saves IF PC) → DECODE |
| DECODE | Normal execution |
| FLUSH_EX | Halt IF/ID until EX is valid; record the exception → FLUSH_WB |
| FLUSH_WB | Redirect or act on the special instruction → DECODE or another state below |
| XRET_JUMP | Jump to `mepc` or `depc` → DECODE |
| WAIT_SLEEP → SLEEP | Drop controller busy. On wake → FIRST_FETCH, or DBG_TAKEN_IF if debug is pending |
| DBG_WAIT_BRANCH | Let a stepped branch resolve and redirect → DBG_FLUSH |
| DBG_FLUSH | Drain EX → DBG_TAKEN_ID (already in debug mode, trigger, debug EBREAK, or halt request) or DBG_TAKEN_IF (step) |
| DBG_TAKEN_ID / DBG_TAKEN_IF | Enter debug mode at the halt address → DECODE |

States for event loads and hardware loops are unreachable.

**DECODE priority:**

1. Taken branch in EX.
2. With a valid ID instruction, a debug request or trigger match while not in debug mode → DBG_FLUSH.
3. An enabled interrupt while not in debug mode: taken immediately, saving the ID PC; the ID instruction does not execute.
4. The instruction itself. Illegal, ECALL, EBREAK (exception case), WFI, FENCE/FENCE.I, MRET, DRET and status CSR accesses halt fetch and go to FLUSH_EX once ID is ready.

**Special instructions in FLUSH_WB:**

- MRET restores `mstatus` (not in debug mode) → XRET_JUMP.
- DRET → XRET_JUMP, which leaves debug mode.
- WFI → WAIT_SLEEP, or debug entry if a request is pending. WFI is a no-op in debug mode, during single step, with a pending debug request or trigger match.
- FENCE and FENCE.I refetch from PC + 4.

## 11. Exceptions and interrupts

| Cause | mcause |
|---|---|
| Illegal instruction (including illegal CSR access) | 2 |
| Breakpoint (EBREAK) | 3 |
| ECALL from M-mode | 11 |
| Interrupt n | 0x80000000 + n |

Trap entry sets `mepc` to the faulting or interrupted PC, writes `mcause`, copies MIE to MPIE and clears MIE. Exceptions vector to the `mtvec` base. MRET sets MIE = MPIE and MPIE = 1.

An interrupt is requested when a registered pending bit, its `mie` bit and `mstatus.MIE` are all set. During single step it also requires `dcsr.stepie`. Priority from highest: 31 down to 16, then 11 (external), 3 (software), 7 (timer).

## 12. Debug

Debug entry from running code saves the PC to `dpc` and writes `dcsr.cause`; `mstatus`, `mepc` and `mcause` are untouched.

| Entry | Cause | Saved PC |
|---|---|---|
| EBREAK with `ebreakm` | 1 | EBREAK itself |
| Trigger: execute enabled and ID PC equals `tdata2` | 2 | Matched instruction, which is not executed |
| Halt request | 3 | Next instruction to execute |
| Single step | 4 | Instruction following the stepped one, or its trap/return target |

Within debug mode:

- Interrupts and further debug requests are ignored.
- EBREAK re-enters the halt address without updating `dpc` or `dcsr`.
- Illegal instructions and ECALL jump to the debug exception address without updating CSRs.
- MRET also goes to the debug exception address.
- DRET resumes at `dpc`.

With `dcsr.step` set outside debug mode, exactly one instruction executes (including any exception redirect or return) before debug mode is re-entered.

Debug status starts as "have reset", becomes "running" when the controller heads to FIRST_FETCH, and "halted" while in debug mode. After DRET it returns to "running".

## 13. Nominal timing (zero-wait memory)

| Operation | Cycles |
|---|---|
| ALU, CSR (non-flushing), MUL, aligned load/store | 1 |
| Load followed by a dependent instruction | +1 |
| Misaligned load/store | 2 |
| MULH family | 5 |
| Divide/remainder | 3 to 35 |
| Jump | 2 |
| Branch not taken / taken | 1 / 3 |

Bus wait states stretch these through the grant and response handshakes. Misaligned instruction targets that straddle a word need an extra fetch.

## Bugs

This copy of the design has **2 independent bugs**, in different places. Each one on its own makes `cv32e40p_core` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `instr_req_o`, `instr_addr_o`, `data_addr_o`, `debug_havereset_o`, `debug_running_o`, `debug_halted_o`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `cv32e40p_aligner.v`, `cv32e40p_alu.v`, `cv32e40p_alu_div.v`, `cv32e40p_apu_disp.v`, `cv32e40p_clock_gate.v`, `cv32e40p_compressed_decoder.v`, `cv32e40p_controller.v`, `cv32e40p_core.v`, `cv32e40p_cs_registers.v`, `cv32e40p_decoder.v`, `cv32e40p_ex_stage.v`, `cv32e40p_ff_one.v`, `cv32e40p_fifo.v`, `cv32e40p_hwloop_regs.v`, `cv32e40p_id_stage.v`, `cv32e40p_if_stage.v`, `cv32e40p_int_controller.v`, `cv32e40p_load_store_unit.v`, `cv32e40p_mult.v`, `cv32e40p_obi_interface.v`, `cv32e40p_popcnt.v`, `cv32e40p_prefetch_buffer.v`, `cv32e40p_prefetch_controller.v`, `cv32e40p_register_file.v`, `cv32e40p_sleep_unit.v`. Only these files are graded.

## Interface of `cv32e40p_core`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `pulp_clock_en_i` | in | 1 |  |
| `scan_cg_en_i` | in | 1 |  |
| `boot_addr_i` | in | 32 |  |
| `mtvec_addr_i` | in | 32 |  |
| `dm_halt_addr_i` | in | 32 |  |
| `hart_id_i` | in | 32 |  |
| `dm_exception_addr_i` | in | 32 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `data_gnt_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_rdata_i` | in | 32 |  |
| `apu_gnt_i` | in | 1 |  |
| `apu_rvalid_i` | in | 1 |  |
| `apu_result_i` | in | 32 |  |
| `apu_flags_i` | in | 5 |  |
| `irq_i` | in | 32 |  |
| `debug_req_i` | in | 1 |  |
| `fetch_enable_i` | in | 1 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `data_req_o` | out | 1 | |
| `data_we_o` | out | 1 | |
| `data_be_o` | out | 4 | |
| `data_addr_o` | out | 32 | |
| `data_wdata_o` | out | 32 | |
| `apu_busy_o` | out | 1 | |
| `apu_req_o` | out | 1 | |
| `apu_operands_o` | out | 96 | |
| `apu_op_o` | out | 6 | |
| `apu_flags_o` | out | 15 | |
| `irq_ack_o` | out | 1 | |
| `irq_id_o` | out | 5 | |
| `debug_havereset_o` | out | 1 | |
| `debug_running_o` | out | 1 | |
| `debug_halted_o` | out | 1 | |
| `core_sleep_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_aligner.v cv32e40p_alu.v cv32e40p_alu_div.v cv32e40p_apu_disp.v cv32e40p_clock_gate.v cv32e40p_compressed_decoder.v cv32e40p_controller.v cv32e40p_core.v cv32e40p_cs_registers.v cv32e40p_decoder.v cv32e40p_ex_stage.v cv32e40p_ff_one.v cv32e40p_fifo.v cv32e40p_hwloop_regs.v cv32e40p_id_stage.v cv32e40p_if_stage.v cv32e40p_int_controller.v cv32e40p_load_store_unit.v cv32e40p_mult.v cv32e40p_obi_interface.v cv32e40p_popcnt.v cv32e40p_prefetch_buffer.v cv32e40p_prefetch_controller.v cv32e40p_register_file.v cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
