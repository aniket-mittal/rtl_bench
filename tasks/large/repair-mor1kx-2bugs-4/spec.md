# mor1kx: OpenRISC 1000 CPU, Cappuccino pipeline, Wishbone buses

## 1. Purpose and architecture

`mor1kx` is a 32-bit, big-endian, in-order, single-issue OR1K processor with one architectural branch delay slot. The top level contains the CPU wrapper (`mor1kx_cpu`, selecting `mor1kx_cpu_cappuccino`) and two instances of the Wishbone bridge `mor1kx_bus_if_wb32`, one for instructions and one for data.

The pipeline stages are address, fetch, decode, execute, control/memory and writeback.

| Block | Role |
|---|---|
| `fetch_cappuccino` | Next-PC selection, instruction bus requests, instruction/PC registers for decode |
| `decode` | Combinational instruction decode, immediates, register addresses, illegal/syscall/trap detection |
| `decode_execute_cappuccino` | Decode-to-execute registers, branch resolution, link value, hazard bubbles |
| `branch_prediction` (simple) | Static prediction and mispredict detection |
| `execute_alu` | Adder, compare, logic, shift, multiply, divide, find-first/last, conditional move |
| `execute_ctrl_cappuccino` | Execute-to-control registers and stage valid signals |
| `lsu_cappuccino` with `store_buffer` | Loads, stores, atomics, alignment and bus errors |
| `ctrl_cappuccino` | Pipeline advance, exceptions, SPRs; contains PIC, tick timer and configuration registers |
| `wb_mux_cappuccino`, `rf_cappuccino` | Result selection, register file and operand bypassing |

## 2. Parameters in effect

| Area | Setting |
|---|---|
| Reset PC | 0x00000100 |
| Caches, MMUs | None |
| Timer, PIC | Enabled; PIC level-triggered, no non-maskable lines |
| Debug unit, performance counters, MAC, FPU | None |
| Syscall, trap, range exception, delay-slot exception bit (DSX), overflow, carry | Enabled |
| Multiplier / divider / shifter | Three-stage / serial / barrel |
| Add-with-carry, arithmetic right shift, conditional move, find first/last, atomics, msync | Enabled |
| Rotate, sign/zero extension, custom instructions | None (illegal) |
| Store buffer | Enabled, 256 entries |
| Branch predictor | Simple static |
| Register file | 32 × 32 bits, no shadow sets, not cleared on init |
| Multicore, execution traceport, D-cache snooping | None |
| Instruction bus / data bus | B3 read-bursting bridge / classic bridge, burst length 1 |

## 3. Interface

`clk` is the single rising-edge clock. `rst` is an active-high reset.

### 3.1 Instruction Wishbone master (`iwbm_*`)

Read only: `we` is 0, `sel` is 1111, `dat_o` is 0, `bte` is 00. `rty` is ignored.

The bridge has an idle state and a bursting state:
- A CPU read request while idle latches the word address and enters bursting on the next edge. `cyc` and `stb` are high only while bursting, except in the cycle immediately following an acknowledged beat on which the burst was flagged as finishing.
- While bursting, the address output is the latched word address (low bits 00), incremented after each ack. While idle it follows the CPU address.
- CTI is 000 when idle, 010 while bursting and continuing, and 111 when finishing. The burst is finishing when the CPU drops its request, or the CPU address differs from the burst address.
- An ack while finishing ends the burst. An error ends it immediately.
- The CPU sees an ack only if its request is active and, when bursting, its address matches the burst address. Read data is forced to 0 during an error.

Because the fetch unit drops its request after each word, a typical fetch is one accepted beat with CTI 010, followed by a terminating beat with CTI 111 whose data is discarded.

### 3.2 Data Wishbone master (`dwbm_*`)

Classic single cycles. `cyc` equals the LSU request. `stb` equals the request except in the cycle after any ack or error (and the first cycle out of reset), when it is forced low. Address, write enable, byte selects and write data pass straight from the LSU. CTI and BTE are 0. Ack, error and read data pass straight back. `rty` is ignored. The slave may take any number of cycles; the master holds its signals until ack or error.

### 3.3 Other ports

| Port | Behaviour |
|---|---|
| `irq_i[31:0]` | Level-sensitive, active-high interrupt lines into the PIC |
| `du_*` inputs | Ignored (no debug unit) |
| `du_dat_o`, `du_ack_o`, `du_stall_o` | Constant 0 |
| `traceport_exec_*` | Traceport disabled; constant 0 |
| `multicore_coreid_i`, `multicore_numcores_i` | Unused; the corresponding SPRs read 0 |
| `snoop_adr_i`, `snoop_en_i` | Ignored |

## 4. Programmer-visible state

### 4.1 General registers

r0–r31. Hardware does not force r0 to zero. Contents are undefined after reset. `l.jal` and `l.jalr` write r9.

### 4.2 Supervision register SR (16 bits, reset 0x8001)

| Bit | Name | Meaning |
|---|---|---|
| 0 | SM | Supervisor mode (reset 1) |
| 1 | TEE | Tick timer exception enable |
| 2 | IEE | Interrupt exception enable |
| 3–8 | DCE, ICE, DME, IME, LEE, CE | Features absent; not writable |
| 9 | F | Compare flag |
| 10 | CY | Carry |
| 11 | OV | Overflow |
| 12 | OVE | Overflow (range) exception enable |
| 13 | DSX | Last exception was in a delay slot |
| 14 | EPH | Stored when written; no other effect |
| 15 | FO | Fixed 1 |

SR is updated with this priority:
1. **Exception entry:** SM=1; TEE, IEE and OVE=0; DSX = whether the faulting instruction is in a delay slot.
2. **SPR write to SR:** takes effect only in supervisor mode. Writes SM, F, TEE, IEE, CY, OV, OVE, DSX and EPH.
3. **Control-stage advance:** F, CY and OV take the pending set (priority) or clear from the instruction there; F also takes the atomic-store result. If that instruction is `l.rfe`, SR[14:0] is loaded from ESR[14:0].

The flag and carry seen by execute are forwarded: a pending set in control gives 1, a pending clear gives 0, otherwise the SR bit.

### 4.3 SPR map

The address is the low 16 bits of (rA OR immediate). The group is taken from bits 14:11.

| Address | Register | Notes / reset |
|---|---|---|
| 0x0000 | VR | Version 0x10, updated-version-registers bit set |
| 0x0001 | UPR | Present bits: UPR itself, PIC, tick timer |
| 0x0002 | CPUCFGR | ORBIS32, AVR, EVBAR and ISR present; has delay slot |
| 0x0003–0x0008 | MMU/cache/debug/perf config | MMU, cache and debug/perf content 0 |
| 0x0009, 0x000A | VR2, AVR | VR2 low byte is the Cappuccino pipeline ID; AVR = architecture 1.1 rev 0 |
| 0x000B | EVBAR | Reset 0; only bits 31:13 writable |
| 0x0010 | NPC | Tracks execute-stage PC; reset 0x100 |
| 0x0011 | SR | See above |
| 0x0012 | PPC | Control-stage PC, captured on control advance; reset 0x100 |
| 0x0014 | FPCSR | Reads 0 |
| 0x0015–0x001C | ISR0–7 | Read 0 |
| 0x0020 | EPCR0 | Exception PC; writable |
| 0x0030 | EEAR0 | Exception effective address; reset 0; read only |
| 0x0040 | ESR0 | Saved SR; reset 0x8001; writable (same fields as SR) |
| 0x0080, 0x0081 | COREID, NUMCORES | Read 0 |
| 0x0400–0x05FF | GPR window | Reads 0, writes ignored |
| 0x4800 | PICMR | Interrupt mask, reset 0 |
| 0x4802 | PICSR | Combinationally PICMR AND `irq_i`; writes have no effect |
| 0x5000 | TTMR | Reset 0 |
| 0x5001 | TTCR | Reset 0 |

Accesses to absent groups or unimplemented registers complete immediately; reads give 0. All `l.mfspr`/`l.mtspr` accesses complete in one control-stage cycle. Only SR writes are qualified by SM.

### 4.4 Tick timer

TTMR fields: period [27:0], interrupt pending [28], interrupt enable [29], mode [31:30].

| Mode | TTCR behaviour |
|---|---|
| 00 | Holds |
| 01 | Counts; returns to 0 after a match |
| 10 | Counts; stops at a match |
| 11 | Counts continuously |

A match is TTCR[27:0] equal to TTMR[27:0]. On a match with IE set, IP is set and stays set until TTMR is rewritten. An SPR write to either register has priority over hardware updates.

## 5. Instruction semantics

### 5.1 Opcodes (bits 31:26, hex)

| Opcode | Instruction | Opcode | Instruction |
|---|---|---|---|
| 00 / 01 | j / jal | 27 / 28 | addi / addic |
| 03 / 04 | bnf / bf | 29 / 2A / 2B | andi / ori / xori |
| 05 / 06 | nop / movhi | 2C / 2D | muli / mfspr |
| 08 | sys, trap, msync | 2E / 2F | shift immediate / set-flag immediate |
| 09 | rfe | 30 | mtspr |
| 11 / 12 | jr / jalr | 33 / 35 / 36 / 37 | swa / sw / sb / sh |
| 1B | lwa | 38 | register ALU |
| 21–26 | lwz, lws, lbz, lbs, lhz, lhs | 39 | register set-flag |

- Register fields: rD = bits 25:21 (forced to 9 for jal/jalr), rA = 20:16, rB = 15:11.
- The 16-bit immediate is bits 15:0, except for stores and mtspr, where it is {25:21, 10:0}.
- andi, ori and mtspr zero-extend; movhi places the immediate in the upper half; other immediates (including xori, loads, stores and compares) sign-extend.
- Opcode 08 is selected by bits 25:23: 000 syscall, 010 trap, 100 msync. Other values are illegal.
- Register ALU function (bits 3:0): 0 add, 1 addc, 2 sub, 3 and, 4 or, 5 xor, 6 mul, 8 shift, 9 div, A divu, B mulu, E cmov, F ff1/fl1. C, D (extensions) and 7 are illegal.
- Shift type (bits 9:6): 0 sll, 1 srl, 2 sra; 3 (rotate) and others are illegal. The amount is the low 5 bits of operand B.
- MAC, 64-bit load/store, FPU, custom and all unlisted opcodes are illegal.
- Results are written to rD for jal, jalr, movhi, loads including lwa, addi through shift-immediate (including mfspr), and register ALU operations. Stores, compares and mtspr do not write.

### 5.2 Arithmetic and flags

- The adder computes A + B + carry-in; subtract and compare use A + NOT B + 1; addc and addic add CY.
- For add, addc, addi, addic and sub: CY is set or cleared from the raw adder carry-out (this also applies to subtract). OV is signed overflow of the adder inputs and result.
- Compare codes (bits 25:21): 0 eq, 1 ne, 2 gtu, 3 geu, 4 ltu, 5 leu, A gts, B ges, C lts, D les. Unsigned less-than is no carry-out; signed less-than is result sign XOR signed overflow. Every compare either sets or clears F.
- **Multiply** returns the low 32 bits. Signed multiply flags OV if the operands have equal signs and result bit 31 is 1, or differing signs and bit 31 is 0; otherwise it clears OV. Unsigned multiply always clears CY.
- **Divide** returns the quotient. Signed division divides magnitudes and negates if the operand signs differ. A zero divisor sets OV (signed) or CY (unsigned); otherwise that flag is cleared.
- **cmov** gives A if F, else B.
- **ff1** (bit 8 = 0) gives the 1-based position of the lowest set bit; **fl1** (bit 8 = 1) that of the highest; both give 0 for a zero input.
- sra fills with the sign bit.

### 5.3 Execution latency

All ALU operations take one execute cycle except:
- Multiply: operands are captured in the first execute cycle and the result is valid in the fourth.
- Divide: loaded in the first execute cycle, 32 iterations, valid 33 cycles after that first cycle.

## 6. Pipeline operation

### 6.1 Fetch

With no instruction cache, a two-state FSM is used:
- **IDLE → READ** when fetch may advance, no instruction ack/error/inserted-nop is being reported, and no exception or rfe redirect is pending (rfe in progress overrides this). The address is the fetch PC and the request is raised.
- **READ → IDLE** on bus ack or error, dropping the request. Ack, data and error are registered, so fetch sees them one cycle later.

A fetch completes on ack, error or an inserted nop. A nop is inserted (when no bus read is outstanding) on the first cycle of an exception/rfe redirect or during a mispredict stall.

Next-PC priority: reset vector; exception/rfe target (until fetch reports it taken); mispredict target; decode branch target; fetch PC + 4. The fetch PC updates when a fetch completes while fetch advances, and also during rfe.

Decode receives the instruction and its PC when a fetch completes and fetch advances, outside a mispredict stall. A bus error or flush substitutes a nop. A flush also marks the outstanding access to be discarded until it completes. Fetch-valid is set on such a completion, held while fetch is stalled, and cleared by flush.

"Exception taken" pulses for one cycle after a completed, advancing fetch during a redirect. A fetch bus error is held as a decode-stage exception until the redirect.

### 6.2 Branches

- j and jal are always taken in decode. The target is the PC plus the sign-extended 26-bit offset times 4.
- bf and bnf are predicted statically: backward (negative offset) taken, forward not taken.
- The prediction is checked in execute against the forwarded flag. On a mismatch, fetch redirects to the saved alternative: the branch target if it was predicted not taken, otherwise branch PC + 8. If the wrong-path address is being fetched after the delay slot, its result is suppressed.
- jr and jalr take rB in decode. They wait while an instruction in execute writes rB, or while a load/mfspr in control targets rA or rB of the jump. After such a wait the forwarded execute-stage rB is used.
- A taken target with nonzero bits 1:0 raises an alignment exception.
- The link value is jump PC + 8.

### 6.3 Hazards, forwarding and advance

A bubble (nop into execute, fetch held) is inserted when:
- a load or mfspr in execute writes a register named by rA or rB in decode;
- a register jump must wait (above);
- an atomic store is in execute;
- rfe is in decode. rfe itself is still passed forward so it reaches control.

Source operands in execute must reflect the newest older write, with priority: the instruction immediately ahead (control-stage ALU result), then the one before it (writeback result), then one retiring as the operand was read, then the register file. Forwarded values stay stable during multicycle stalls. Register file reads are started by fetch; writes occur from writeback.

Stage advance:
- Execute is **valid** unless the ALU is busy or control is stalled. Control stalls for a load/store awaiting completion, msync with writes outstanding, or an unacknowledged SPR access.
- Fetch advances when execute is valid and there is no bubble.
- Decode advances when fetch is valid, execute is valid and the pipeline is not halted for an exception or rfe.
- Execute advances after decode has advanced and execute is valid. It also advances once fetch becomes valid if execute finished a multicycle wait first. It is blocked by halt, a new exception, or rfe in control.
- Control advance is execute advance delayed one cycle.
- Control PC does not update for bubbles, and exceptions are not taken on a bubble's advance.

Writeback: the register write is enabled for one cycle after a normal instruction's control advance, or on completion of a load (LSU valid) or mfspr (SPR ack). A flush cancels it. The data is the SPR value, load value or ALU/link result, registered.

## 7. Load/store unit

### 7.1 Formats

| Size | Address rule | Byte selects by address[1:0] | Store data |
|---|---|---|---|
| Byte | any | 00→1000, 01→0100, 10→0010, 11→0001 | byte replicated ×4 |
| Half | bit 0 = 0 | bit1=0→1100, 1→0011 | halfword replicated ×2 |
| Word | bits 1:0 = 00 | 1111 | word |

Loads select the big-endian lane, then zero-extend (lbz, lhz) or sign-extend (lbs, lhs). A misaligned access makes no bus request and raises an alignment exception.

### 7.2 Bus FSM and ordering

- **IDLE:** writes have priority. A new or buffered store enters **WRITE**. Otherwise a pending, unfaulted load enters **READ** with the effective address and byte selects.
- **READ:** wait for ack or error. Data and ack are registered, so the load completes one cycle after bus ack. Completion is remembered until the next execute advance.
- **WRITE:** drains the store buffer in FIFO order, using word-aligned addresses. The request stays high across consecutive entries. After the last ack, or on error, it returns to IDLE and pulses write-done, unless another store is entering in that cycle.

A normal store completes as soon as it enters the buffer (its first control cycle). If the buffer is full it stays pending until space exists. Faulting or flushed stores are not buffered. Loads therefore never pass older stores. `l.msync` stalls while the FSM is in WRITE.

### 7.3 Atomics

- `l.lwa` loads a word and sets a reservation on its word address.
- The reservation is cleared by a pipeline flush, completion of any swa, or a normal store to the reserved word.
- `l.swa` goes through the buffer and waits for write-done. With a valid, matching reservation it writes and sets F. Otherwise it clears F; if the reservation is gone, the bus cycle is performed with write enable low.

## 8. Exceptions and rfe

### 8.1 Sources, priority and vectors

Highest priority first. The vector is EVBAR OR the offset.

| Source | Offset |
|---|---|
| ITLB miss / instruction page fault (unused here) | 0xA00 / 0x400 |
| Instruction bus error | 0x200 |
| Illegal instruction | 0x700 |
| Data alignment, jump-target alignment | 0x600 |
| System call | 0xC00 |
| DTLB miss / data page fault (unused) | 0x900 / 0x300 |
| Trap | 0xE00 |
| Data bus error (load or buffered store) | 0x200 |
| Range: OVE set and OV set or being set | 0xB00 |
| External interrupt: any PICSR bit and IEE | 0x800 |
| Tick timer: TTMR IP and TEE | 0x500 |

Interrupt, tick and range requests are suppressed during rfe; interrupt and tick are also suppressed while mtspr is in control. Exceptions are taken when the instruction is in control (on its advance, if not a bubble). Data-side and range faults can also be taken during a control stall, one cycle after detection.

### 8.2 Entry sequence

1. A one-cycle exception event flushes the pipeline, latches the vector, updates SR, ESR, EPCR and EEAR, and halts decode/execute.
2. Control holds the redirect to fetch until fetch reports it taken.
3. The redirect is then released and the halt cleared.

| Saved register | Value |
|---|---|
| ESR | Pre-exception SR, with CY and OV reflecting the pending set/clear of the control-stage instruction |
| EPCR, instruction bus error | PC of the last branch instruction that passed execute |
| EPCR, syscall | PC + 4; in a delay slot, the branch PC (PC − 4) |
| EPCR, buffered store error | PC recorded with the store buffer entry |
| EPCR, all others | Instruction PC, or PC − 4 in a delay slot |
| EEAR | Instruction PC for fetch-side faults (bus error, ITLB, page fault); otherwise the control-stage load/store address |

### 8.3 Return from exception

When rfe reaches control it flushes the pipeline, restores SR from ESR, halts decode/execute and redirects fetch to EPCR. The redirect persists until fetch reports it taken.

## 9. Reset

While `rst` is asserted, pipeline operation flags, exception flags, write enables, bus FSMs and store buffer pointers are cleared. Decode holds a nop, PCs are 0x100, and SR, ESR and the other SPRs take the values in section 4. Pure datapath registers and the register file are not initialised. After release, the first instruction fetch is from address 0x00000100 in supervisor mode, with interrupts and the timer disabled.

## Bugs

This copy of the design has **2 independent bugs**, in different places. Each one on its own makes `mor1kx` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `iwbm_adr_o`, `iwbm_stb_o`, `iwbm_cyc_o`, `iwbm_cti_o`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `mor1kx-defines.vh`, `mor1kx-sprs.vh`, `mor1kx.v`, `mor1kx_branch_prediction.v`, `mor1kx_branch_predictor_gshare.v`, `mor1kx_branch_predictor_saturation_counter.v`, `mor1kx_branch_predictor_simple.v`, `mor1kx_bus_if_wb32.v`, `mor1kx_cache_lru.v`, `mor1kx_cfgrs.v`, `mor1kx_cpu.v`, `mor1kx_cpu_cappuccino.v`, `mor1kx_cpu_espresso.v`, `mor1kx_cpu_prontoespresso.v`, `mor1kx_ctrl_cappuccino.v`, `mor1kx_ctrl_espresso.v`, `mor1kx_ctrl_prontoespresso.v`, `mor1kx_dcache.v`, `mor1kx_decode.v`, `mor1kx_decode_execute_cappuccino.v`, `mor1kx_dmmu.v`, `mor1kx_execute_alu.v`, `mor1kx_execute_ctrl_cappuccino.v`, `mor1kx_fetch_cappuccino.v`, `mor1kx_fetch_espresso.v`, `mor1kx_fetch_prontoespresso.v`, `mor1kx_fetch_tcm_prontoespresso.v`, `mor1kx_icache.v`, `mor1kx_immu.v`, `mor1kx_lsu_cappuccino.v`, `mor1kx_lsu_espresso.v`, `mor1kx_pcu.v`, `mor1kx_pic.v`, `mor1kx_rf_cappuccino.v`, `mor1kx_rf_espresso.v`, `mor1kx_simple_dpram_sclk.v`, `mor1kx_store_buffer.v`, `mor1kx_ticktimer.v`, `mor1kx_true_dpram_sclk.v`, `mor1kx_utils.vh`, `mor1kx_wb_mux_cappuccino.v`, `mor1kx_wb_mux_espresso.v`. Only these files are graded.

## Interface of `mor1kx`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `iwbm_err_i` | in | 1 |  |
| `iwbm_ack_i` | in | 1 |  |
| `iwbm_dat_i` | in | 32 |  |
| `iwbm_rty_i` | in | 1 |  |
| `dwbm_err_i` | in | 1 |  |
| `dwbm_ack_i` | in | 1 |  |
| `dwbm_dat_i` | in | 32 |  |
| `dwbm_rty_i` | in | 1 |  |
| `irq_i` | in | 32 |  |
| `du_addr_i` | in | 16 |  |
| `du_stb_i` | in | 1 |  |
| `du_dat_i` | in | 32 |  |
| `du_we_i` | in | 1 |  |
| `du_stall_i` | in | 1 |  |
| `multicore_coreid_i` | in | 32 |  |
| `multicore_numcores_i` | in | 32 |  |
| `snoop_adr_i` | in | 32 |  |
| `snoop_en_i` | in | 1 |  |
| `iwbm_adr_o` | out | 32 | |
| `iwbm_stb_o` | out | 1 | |
| `iwbm_cyc_o` | out | 1 | |
| `iwbm_sel_o` | out | 4 | |
| `iwbm_we_o` | out | 1 | |
| `iwbm_cti_o` | out | 3 | |
| `iwbm_bte_o` | out | 2 | |
| `iwbm_dat_o` | out | 32 | |
| `dwbm_adr_o` | out | 32 | |
| `dwbm_stb_o` | out | 1 | |
| `dwbm_cyc_o` | out | 1 | |
| `dwbm_sel_o` | out | 4 | |
| `dwbm_we_o` | out | 1 | |
| `dwbm_cti_o` | out | 3 | |
| `dwbm_bte_o` | out | 2 | |
| `dwbm_dat_o` | out | 32 | |
| `du_dat_o` | out | 32 | |
| `du_ack_o` | out | 1 | |
| `du_stall_o` | out | 1 | |
| `traceport_exec_valid_o` | out | 1 | |
| `traceport_exec_pc_o` | out | 32 | |
| `traceport_exec_jb_o` | out | 1 | |
| `traceport_exec_jal_o` | out | 1 | |
| `traceport_exec_jr_o` | out | 1 | |
| `traceport_exec_jbtarget_o` | out | 32 | |
| `traceport_exec_insn_o` | out | 32 | |
| `traceport_exec_wbdata_o` | out | 32 | |
| `traceport_exec_wbreg_o` | out | 5 | |
| `traceport_exec_wben_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx.v mor1kx_branch_prediction.v mor1kx_branch_predictor_gshare.v mor1kx_branch_predictor_saturation_counter.v mor1kx_branch_predictor_simple.v mor1kx_bus_if_wb32.v mor1kx_cache_lru.v mor1kx_cfgrs.v mor1kx_cpu.v mor1kx_cpu_cappuccino.v mor1kx_cpu_espresso.v mor1kx_cpu_prontoespresso.v mor1kx_ctrl_cappuccino.v mor1kx_ctrl_espresso.v mor1kx_ctrl_prontoespresso.v mor1kx_dcache.v mor1kx_decode.v mor1kx_decode_execute_cappuccino.v mor1kx_dmmu.v mor1kx_execute_alu.v mor1kx_execute_ctrl_cappuccino.v mor1kx_fetch_cappuccino.v mor1kx_fetch_espresso.v mor1kx_fetch_prontoespresso.v mor1kx_fetch_tcm_prontoespresso.v mor1kx_icache.v mor1kx_immu.v mor1kx_lsu_cappuccino.v mor1kx_lsu_espresso.v mor1kx_pcu.v mor1kx_pic.v mor1kx_rf_cappuccino.v mor1kx_rf_espresso.v mor1kx_simple_dpram_sclk.v mor1kx_store_buffer.v mor1kx_ticktimer.v mor1kx_true_dpram_sclk.v mor1kx_wb_mux_cappuccino.v mor1kx_wb_mux_espresso.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
