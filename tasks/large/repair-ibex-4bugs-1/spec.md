# Ibex RV32IMC two-stage CPU core (`ibex_core`, default configuration)

## 1. Overview and architecture

Ibex is a single-issue, in-order RV32 core with two stages: instruction fetch (IF) and instruction decode/execute (ID/EX). It supports machine and user modes, interrupts, NMI and external debug. The register file and memories are outside the core.

| Block | Role |
|---|---|
| `ibex_if_stage` | Selects the next PC, fetches through the prefetch buffer and fetch FIFO, expands compressed instructions, holds the IF/ID register |
| `ibex_id_stage` | Decoder, operand and immediate muxes, multicycle sequencing, stalls |
| `ibex_controller` (in ID) | Main FSM: boot, exceptions, interrupts, sleep, debug, PC redirects |
| `ibex_ex_block` | ALU (also the address and branch adder) and the multiplier/divider |
| `ibex_load_store_unit` | Data bus protocol, misaligned splitting, load alignment and extension |
| `ibex_wb_stage` | In this configuration only a combinational register-file write mux and retirement pulse |
| `ibex_cs_registers` | CSRs, privilege level, interrupt masking, performance counters |

## 2. Parameters in effect

| Parameter | Value and effect |
|---|---|
| BaseIsa = 0 | Plain RV32I; all CHERIoT logic is inactive |
| RV32E = 0 | 32 registers |
| RV32M = 2 | "Fast" multicycle multiplier/divider |
| RV32B = 0 | No bit-manipulation instructions |
| RV32ZC = 3 | C (Zca) plus Zcb and Zcmp |
| BranchTargetALU = 0, WritebackStage = 0 | Targets use the main ALU; two-stage pipeline with no forwarding or load hazards |
| ICache = 0, BranchPredictor = 0 | Prefetch buffer only |
| PMPEnable = 0, DbgTriggerEn = 0 | No PMP, no hardware triggers |
| MHPMCounterNum = 0 | Only `mcycle` and `minstret` count |
| SecureIbex, DummyInstructions, RegFileECC, MemECC, ResetAll = 0 | No security hardening or ECC |
| DmHaltAddr / DmExceptionAddr | 0x1A110800 / 0x1A110808 |

## 3. Interface

Reset `rst_ni` is asynchronous and active low. Some datapath registers (fetch addresses, FIFO data, the IF/ID instruction fields and PC) have no reset.

### 3.1 Control inputs
- `boot_addr_i`: bits 31:8 give the boot region. The first fetch is at {boot[31:8], 0x80}, and `mtvec` is initialised to {boot[31:8], 0x01}.
- `hart_id_i`: read through `mhartid`.
- `fetch_enable_i`: only bit 0 is used. When 0, no new instruction requests are made and ID accepts no new instruction.
- `mcounteren_writable_i`: `mcounteren` is writable only when this equals 4'b0101.
- `cheriot_enable_i`: expected to be 4'b1010 (off). Its only effect in this build is on the legality of the CSRs 0xBC1, 0xBC2 and 0xBC4.

### 3.2 Instruction bus
- `instr_req_o` with `instr_addr_o` (always word aligned) is held, with a stable address, until a cycle with `instr_gnt_i`. This holds even if a redirect occurs meanwhile; that response is later discarded.
- Each granted request gets exactly one `instr_rvalid_i` later, in order, with `instr_rdata_i` and `instr_err_i`.
- At most two requests may be outstanding.

### 3.3 Data bus
- `data_req_o`, `data_addr_o` (word aligned), `data_we_o`, `data_be_o` and `data_wdata_o` are held until `data_gnt_i`.
- Each grant is answered by one later `data_rvalid_i` (for loads and stores), with `data_rdata_i` and `data_err_i`.
- `data_tag_o` is 0; `data_tag_i` is ignored.

### 3.4 Register file
- `rf_raddr_a_o` and `rf_raddr_b_o` are the rs1 and rs2 fields. Read data returns combinationally on `rf_rdata_a_ecc_i` / `rf_rdata_b_ecc_i`.
- `rf_we_wb_o`, `rf_waddr_wb_o` (rd) and `rf_wdata_wb_ecc_o` write the result. The external file discards writes to x0.
- Write data is the ID result (ALU, multdiv or CSR read data) or the load data.
- Capability ports are unused; `rf_wcap_ecc_wb_o` is 0.

### 3.5 Interrupts, debug and status
- `irq_software_i`, `irq_timer_i`, `irq_external_i`, `irq_fast_i[14:0]` and `irq_nm_i` are level-sensitive.
- `debug_req_i` requests debug entry.
- `irq_pending_o` is the OR of (`mip` AND `mie`), regardless of `mstatus.MIE`. It does not include NMI.
- `core_busy_o` is 4'b0101 while the controller, prefetcher or LSU is busy, else 4'b1010.
- `crash_dump_o`, MSB first, is: ID PC, IF PC, last LSU address, `mepc`, `mtval`.
- `double_fault_seen_o` pulses for a double fault (section 8).
- All alert outputs, `dummy_instr_*`, all `ic_*` outputs and `ic_scr_key_req_o` are 0.

## 4. Instruction fetch

### 4.1 Prefetch buffer and FIFO
- A new request is issued when fetching is enabled, fewer than two responses are outstanding, and either the FIFO has room (counting outstanding responses) or a redirect occurs this cycle.
- After the first request following a redirect, addresses advance by 4.
- A redirect clears the FIFO, restarts at the target, and marks all outstanding or pending older requests so their responses are dropped.
- The FIFO holds three words and can pass an incoming word straight through in the same cycle.
- It outputs one instruction at a halfword-aligned PC. An instruction is compressed if its low two bits are not 11. A 32-bit instruction at PC[1]=1 joins the upper half of one word with the lower half of the next, and is valid only when both are present. A compressed instruction there needs only the first word.
- The PC advances by 2 or 4 on consumption. A word is popped once its upper half is used.
- A bus error travels with its word. `err_plus2` is flagged when only the second half of a straddling 32-bit instruction faulted. An error in the unused following word does not affect a compressed instruction.

### 4.2 IF/ID register and PC selection
A new instruction loads into ID when it is valid, ID is ready and no PC redirect is happening. ID valid clears when ID finishes or flushes. Redirect target bit 0 is forced to 0.

| Source | Target |
|---|---|
| Boot | {boot[31:8], 0x80} |
| Jump or branch | ALU adder result |
| Exception | {mtvec[31:8], 0x00} |
| Interrupt | {mtvec[31:8], 0x00} + 4 × cause number (NMI is 31, offset 0x7C) |
| Debug entry | DmHaltAddr |
| Exception in debug mode | DmExceptionAddr |
| `mret` / `dret` | `mepc` / `depc` |

## 5. Compressed instructions

Standard RV32C instructions expand to their 32-bit equivalents.

**Illegal encodings** include:
- the all-zero or zero-immediate `c.addi4spn`
- `c.lui` or `c.addi16sp` with zero immediate
- compressed shifts with shamt[5]=1
- `c.lwsp` with rd=x0
- `c.jr` with rs1=x0
- floating-point forms

**Zcb:** `c.lbu`, `c.lhu`, `c.lh`, `c.sb`, `c.sh`, `c.zext.b`, `c.not` and `c.mul` are legal. `c.sext.b`, `c.sext.h` and `c.zext.h` expand to bit-manipulation instructions and so are illegal here.

**Zcmp** instructions expand into a sequence of ordinary instructions. The fetch word is held until the last one is accepted.

| Instruction | Micro-operation sequence |
|---|---|
| `cm.push` | `sw` of each listed register at sp−4, sp−8, …, highest-numbered register first and ra last; then sp = sp − adjustment |
| `cm.pop` | `lw` of each listed register from sp+adj−4 downward, highest first; then sp = sp + adj |
| `cm.popretz` | As `cm.pop`, then a0 = 0, then `jalr x0, ra` |
| `cm.popret` | As `cm.pop`, then `jalr x0, ra` |
| `cm.mvsa01` | Move a0 to r1s', then a1 to r2s' (illegal if the two are equal) |
| `cm.mva01s` | Move r1s' to a0, then r2s' to a1 |

- The register list field values are: 4 = {ra}; 5 adds s0; 6 adds s1; 7 to 14 add s2 up to s9; 15 means ra and s0–s11. Values below 4 are illegal.
- The base adjustment is 16 for lists 4–7, 32 for 8–11, 48 for 12–14 and 64 for 15, plus 16 × spimm.
- s-register codes 0 and 1 map to x8 and x9; codes 2–7 map to x18–x23.

Each micro-operation is tagged as expanding, committed or last:
- Debug entry is deferred while a non-last micro-operation is tagged expanding or committed.
- Interrupts are blocked only for committed ones. These are the final stack adjust of the popret forms, the following a0 clear, and the first move of the double moves. The `cm.pop` stack adjust is also committed until it is accepted.
- An exception, interrupt or debug redirect resets the sequencer.
- Only the last micro-operation counts as a retired instruction.

## 6. Decode and execution

### 6.1 Legality
- RV32I, M, `fence`, `fence.i`, Zicsr, `ecall`, `ebreak`, `mret`, `dret` and `wfi` are supported.
- Illegal cases include:
  - unknown opcodes or funct fields
  - load funct3 011, 110 or 111
  - store funct3 of 011 and above
  - branch funct3 010 or 011
  - `jalr` with funct3 ≠ 0
  - SYSTEM funct3=0 instructions with nonzero rs1 or rd
  - `dret` outside debug mode
  - `mret` in U-mode
  - `wfi` in U-mode when `mstatus.TW`=1
  - illegal CSR accesses
- An illegal instruction writes no register and makes no memory access.
- `fence` is a no-op. `fence.i` jumps to the next instruction, refetching it.

### 6.2 ALU
- Add/subtract, signed and unsigned comparisons, XOR/OR/AND, and shifts SLL/SRL/SRA by operand B[4:0].
- LUI is 0 + U-immediate; AUIPC is PC + U-immediate.

### 6.3 Multiply and divide
- MUL returns the low 32 bits. MULH (signed × signed), MULHSU (signed rs1 × unsigned rs2) and MULHU return the high 32 bits.
- One 17×17 signed MAC is used over successive cycles (low×low, low×high, high×low, and high×high for the MULH forms).
- Division is restoring long division on magnitudes. Signed quotient is negated if operand signs differ; remainder takes the dividend's sign.
- Divide by zero gives quotient all ones and remainder equal to the dividend. Signed overflow (−2³¹ / −1) gives quotient −2³¹ and remainder 0.
- Divider states: idle, absolute A, absolute B, 31 compare cycles, last, sign change, finish. Two 34-bit intermediate registers in ID hold partial values.

### 6.4 Cycles in ID

| Instruction | Cycles |
|---|---|
| ALU, CSR, untaken branch, `fence` | 1 |
| Taken branch | 2 (compare, then compute target and redirect), plus refetch |
| `jal`, `jalr` | 2 (redirect in the first; write PC+2 or PC+4 to rd in the second), plus refetch |
| `fence.i` | 2, plus refetch |
| MUL | 3 |
| MULH, MULHSU, MULHU | 4 |
| DIV, REM | 37; 2 when the divisor is zero |
| Aligned load or store | At least 2: request, then until response |
| Misaligned split access | At least 3 |

A redirect is issued only once per instruction. The ID FSM has a first-cycle state and a multicycle state, and returns to the first when the operation completes. The register write and completion happen in the final cycle. The LSU request is raised only in the first cycle.

## 7. Load/store unit

- The address is rs1 + immediate. Misaligned accesses are done in hardware with no misaligned exception. A word at offset ≠ 0, or a halfword at offset 3, becomes two accesses, lower word first, then address + 4.
- Byte enables:

| Size, offset 0/1/2/3 | First access | Second access |
|---|---|---|
| Word | 1111 / 1110 / 1100 / 1000 | – / 0001 / 0011 / 0111 |
| Half | 0011 / 0110 / 1100 / 1000 | offset 3 only: 0001 |
| Byte | 0001 / 0010 / 0100 / 1000 | – |

- Store data is rotated left by 8 × offset bits.
- Load data is reassembled from the saved first word and the second response, then sign- or zero-extended.
- FSM states:
  - Idle.
  - Waiting for the first grant of a split access.
  - Waiting for the first response of a split access, with the second request already driven. Response plus grant returns to idle; response without grant goes to waiting for grant; grant without response goes to waiting for the first response with both granted.
  - Waiting for a (single or second) grant.
  - Both granted, waiting for the first response, then idle.
- The final response is seen in idle. Load data is written only then, and only if neither part had an error.
- A bus error on either part raises a load or store fault after the whole transaction finishes. The recorded address is the first access's byte address if the first part failed. It is the second word's aligned address if only the second failed.

## 8. Controller, exceptions, interrupts and debug

### 8.1 FSM

| State | Behaviour and exits |
|---|---|
| RESET | Set boot PC, no request → BOOT_SET |
| BOOT_SET | Set boot PC again, request → FIRST_FETCH |
| FIRST_FETCH | → DECODE when ID is ready; pending interrupt → IRQ_TAKEN; debug request → DBG_TAKEN_IF (debug wins) |
| DECODE | Normal execution. Exceptions, `mret`, `dret`, `wfi` and flushing CSR writes hold the instruction → FLUSH. Debug or interrupt stops new fetch acceptance and is taken once ID is empty (debug first) |
| FLUSH | Flush ID and act on the cause → DECODE, WAIT_SLEEP, DBG_TAKEN_IF or DBG_TAKEN_ID |
| IRQ_TAKEN | If still valid, redirect and save state → DECODE |
| DBG_TAKEN_IF | Enter debug, `depc` = IF PC → DECODE |
| DBG_TAKEN_ID | Debug entry from `ebreak` → DECODE |
| WAIT_SLEEP | Not busy, no requests → SLEEP |
| SLEEP | Wake → FIRST_FETCH on NMI, `irq_pending_o`, `debug_req_i`, debug mode or single-step; `mstatus.MIE` is not needed |

CSR set/clear/write operations flush the pipeline after executing, except those to `mscratch` and `mepc`.

### 8.2 Synchronous exceptions
Priority: fetch fault, illegal instruction, `ecall`, `ebreak`, store fault, load fault.

| Exception | mcause | mtval |
|---|---|---|
| Instruction access fault | 1 | PC, or PC+2 if only the second half faulted |
| Illegal instruction | 2 | The 32-bit instruction, or the original 16 bits zero-extended |
| Breakpoint | 3 | 0 |
| Load / store access fault | 5 / 7 | LSU recorded address |
| `ecall` from U / M | 8 / 11 | 0 |

Outside debug mode, entry does the following: `mepc` = faulting (ID) PC; MPIE = MIE; MIE = 0; MPP = old privilege; privilege = M; `mcause` and `mtval` are written; MPIE/MPP, `mepc` and `mcause` previous values are saved to a one-deep stack. In debug mode these CSRs are not changed.

A synchronous exception sets `cpuctrlsts` bit 6. If it was already set, bit 7 is set and `double_fault_seen_o` pulses.

### 8.3 Interrupts
- Taken only outside debug mode, without single-step, and not already in NMI mode.
- NMI ignores enables. Others need `mie` and either `mstatus.MIE`=1 or U-mode.
- Priority: NMI; fast interrupts (lowest index first); external; software; timer.
- `mcause` is 0x8000_0000 plus: 31 for NMI, 16+i for fast i, 11 external, 3 software, 7 timer.
- `mepc` = IF PC (the next unexecuted instruction), `mtval` = 0, and status is updated as for exceptions.

### 8.4 Returns
- `mret`: privilege = MPP, MIE = MPIE, MPRV cleared if MPP ≠ M, `cpuctrlsts` bit 6 cleared. Normally MPIE = 1 and MPP = U. In NMI mode, MPIE, MPP, `mepc` and `mcause` are instead restored from the stack, and NMI mode ends.
- `dret`: jump to `depc`, privilege = `dcsr.prv`, leave debug mode.

### 8.5 Debug
- Causes recorded in `dcsr`: `ebreak` = 1, halt request = 3, step = 4 (in that priority).
- Entry saves `depc`, `dcsr.cause` and `dcsr.prv`, and switches to M-mode.
- `ebreak` enters debug if `dcsr.ebreakm` (in M) or `ebreaku` (in U) is set, with `depc` = the `ebreak` PC. In debug mode, `ebreak` jumps to DmHaltAddr without saving anything.
- With `dcsr.step`, one instruction executes outside debug mode and debug is then re-entered. This also applies if that instruction traps.

## 9. CSRs

Access is illegal if the CSR is unimplemented, the privilege is below address bits 9:8, a write targets a read-only address (bits 11:10 = 11), or a debug CSR is accessed outside debug mode. CSRRS/CSRRC (and immediate forms) with a zero rs1/uimm field do not write. The CSR write happens in the cycle the instruction completes.

| Address | CSR | Reset and writable behaviour |
|---|---|---|
| 300 | mstatus | MIE(3)=0, MPIE(7)=1, MPP(12:11)=0, MPRV(17)=0, TW(21)=0. MPP values other than 00/11 become 00 |
| 301 | misa | 0x40101104; writes ignored |
| 304 / 344 | mie / mip | Bits 3, 7, 11, 30:16. `mie` resets 0; `mip` mirrors the inputs |
| 305 | mtvec | Reset 1, then loaded at boot. Writes keep bits 31:8; low byte is 0x01 (vectored) |
| 306 | mcounteren | 0; bits 0 and 2 |
| 320 | mcountinhibit | 0; bits 0 and 2 |
| 323–33F | mhpmevent | Read 0 |
| 340 / 341 | mscratch / mepc | 0; `mepc` bit 0 is 0 |
| 342 / 343 | mcause / mtval | 0. `mcause` keeps interrupt/internal flags and bits 4:0 |
| 30A, 31A, 310 | menvcfg(h), mstatush | Read 0 |
| 7B0 | dcsr | 0x40000003. Writable: ebreakm(15), bit 13, ebreaku(12), step(2), prv (00/11, else 00). Version is 4; cause is hardware-only; other bits are 0 |
| 7B1–7B3 | depc, dscratch0/1 | 0 |
| 7C0 / 7C1 | cpuctrlsts / secureseed | Only `cpuctrlsts` bits 7 and 6 are writable; others read 0 |
| B00/B80, B02/B82 | mcycle(h), minstret(h) | 64-bit, reset 0, writable |
| B03–B1F, B83–B9F | mhpmcounters | Read 0 |
| C00, C02–C1F, C80, C82–C9F | User counter views | Read-only; illegal in U-mode unless the `mcounteren` bit is set |
| F11–F15 | mvendorid, marchid, mimpid, mhartid, mconfigptr | 0, 22, 0, `hart_id_i`, 0 |
| BC1, BC2, BC4 | CHERIoT CSRs | Illegal unless `cheriot_enable_i`=0101, when they read 0 |

PMP, `mseccfg` and trigger CSRs are illegal.

- Privilege resets to M. The load/store privilege (MPRV) has no effect without PMP.
- `mcycle` increments every cycle unless inhibited.
- `minstret` increments when an instruction completes, excluding `ecall`, `ebreak`, illegal instructions, fetch faults, faulting loads/stores, non-final Zcmp micro-operations and writes to `minstret(h)`.

## Bugs

This copy of the design has **4 independent bugs**, in different places. Each one on its own makes `ibex_core` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `instr_addr_o`, `data_be_o`, `data_addr_o`, `data_wdata_o`, `data_tag_o`, `dummy_instr_id_o`, `dummy_instr_wb_o`, `rf_raddr_a_o`, `rf_raddr_b_o`, `rf_waddr_wb_o`, `rf_we_wb_o`, `rf_wdata_wb_ecc_o`, `crash_dump_o`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `ibex_alu.v`, `ibex_branch_predict.v`, `ibex_cheriot_ex.v`, `ibex_compressed_decoder.v`, `ibex_controller.v`, `ibex_core.v`, `ibex_counter.v`, `ibex_cs_registers.v`, `ibex_csr.v`, `ibex_decoder.v`, `ibex_dummy_instr.v`, `ibex_ex_block.v`, `ibex_fetch_fifo.v`, `ibex_id_stage.v`, `ibex_if_stage.v`, `ibex_load_store_unit.v`, `ibex_multdiv_fast.v`, `ibex_multdiv_slow.v`, `ibex_pmp.v`, `ibex_prefetch_buffer.v`, `ibex_wb_stage.v`, `prim_buf.v`, `prim_secded_inv_39_32_dec.v`, `prim_secded_inv_39_32_enc.v`, `prim_secded_inv_64_57_dec.v`, `prim_secded_inv_64_57_enc.v`. Only these files are graded.

## Interface of `ibex_core`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `hart_id_i` | in | 32 |  |
| `boot_addr_i` | in | 32 |  |
| `cheriot_enable_i` | in | 4 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_err_i` | in | 1 |  |
| `data_gnt_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_rdata_i` | in | 32 |  |
| `data_tag_i` | in | 1 |  |
| `data_err_i` | in | 1 |  |
| `rf_rdata_a_ecc_i` | in | 32 |  |
| `rf_rdata_b_ecc_i` | in | 32 |  |
| `rf_rcap_a_ecc_i` | in | 35 |  |
| `rf_rcap_b_ecc_i` | in | 35 |  |
| `ic_tag_rdata_i` | in | 44 |  |
| `ic_data_rdata_i` | in | 128 |  |
| `ic_scr_key_valid_i` | in | 1 |  |
| `irq_software_i` | in | 1 |  |
| `irq_timer_i` | in | 1 |  |
| `irq_external_i` | in | 1 |  |
| `irq_fast_i` | in | 15 |  |
| `irq_nm_i` | in | 1 |  |
| `debug_req_i` | in | 1 |  |
| `fetch_enable_i` | in | 4 |  |
| `mcounteren_writable_i` | in | 4 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `data_req_o` | out | 1 | |
| `data_we_o` | out | 1 | |
| `data_be_o` | out | 4 | |
| `data_addr_o` | out | 32 | |
| `data_wdata_o` | out | 32 | |
| `data_tag_o` | out | 1 | |
| `dummy_instr_id_o` | out | 1 | |
| `dummy_instr_wb_o` | out | 1 | |
| `rf_raddr_a_o` | out | 5 | |
| `rf_raddr_b_o` | out | 5 | |
| `rf_waddr_wb_o` | out | 5 | |
| `rf_we_wb_o` | out | 1 | |
| `rf_wdata_wb_ecc_o` | out | 32 | |
| `rf_wcap_ecc_wb_o` | out | 35 | |
| `ic_tag_req_o` | out | 2 | |
| `ic_tag_write_o` | out | 1 | |
| `ic_tag_addr_o` | out | 8 | |
| `ic_tag_wdata_o` | out | 22 | |
| `ic_data_req_o` | out | 2 | |
| `ic_data_write_o` | out | 1 | |
| `ic_data_addr_o` | out | 8 | |
| `ic_data_wdata_o` | out | 64 | |
| `ic_scr_key_req_o` | out | 1 | |
| `irq_pending_o` | out | 1 | |
| `crash_dump_o` | out | 160 | |
| `double_fault_seen_o` | out | 1 | |
| `alert_minor_o` | out | 1 | |
| `alert_major_internal_o` | out | 1 | |
| `alert_major_bus_o` | out | 1 | |
| `core_busy_o` | out | 4 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_alu.v ibex_branch_predict.v ibex_cheriot_ex.v ibex_compressed_decoder.v ibex_controller.v ibex_core.v ibex_counter.v ibex_cs_registers.v ibex_csr.v ibex_decoder.v ibex_dummy_instr.v ibex_ex_block.v ibex_fetch_fifo.v ibex_id_stage.v ibex_if_stage.v ibex_load_store_unit.v ibex_multdiv_fast.v ibex_multdiv_slow.v ibex_pmp.v ibex_prefetch_buffer.v ibex_wb_stage.v prim_buf.v prim_secded_inv_39_32_dec.v prim_secded_inv_39_32_enc.v prim_secded_inv_64_57_dec.v prim_secded_inv_64_57_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
