# Implement `serv_top` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_top`, removed. `serv_top.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_top` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_rf_top.v` (module `serv_rf_top`).

Graded at parameter values: `WITH_CSR = 1`, `W = 1`, `B = 0`, `PRE_REGISTER = 1`, `RESET_STRATEGY = "MINI"`, `RESET_PC = 0`, `DEBUG = 1'b0`, `MDU = 1'b0`, `COMPRESSED = 1'b0`, `ALIGN = 1'b0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_top` is the core of SERV, a bit-serial RV32I + Zicsr machine-mode CPU. It fetches over an instruction bus, accesses data over a data bus, and streams register and CSR values to and from an external register file, W bits per cycle, LSB first.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| WITH_CSR | 1: CSRs, traps and timer interrupt present; register addresses are 6 bits |
| W, B | datapath width 1; B = W−1 |
| PRE_REGISTER | 1: instruction fields are captured at the edge where `i_ibus_ack`=1 |
| RESET_STRATEGY | "MINI": only essential control state and the fetch address are reset |
| RESET_PC | first fetch address (0) |
| DEBUG, MDU, COMPRESSED, ALIGN | all 0: no tracing, no multiply/divide, no compressed support or realignment |

## Ports

| Group | Ports |
|---|---|
| Clock, reset, interrupt | `clk` (rising edge), `i_rst` (synchronous, active high), `i_timer_irq` |
| Register file control | `o_rf_rreq`, `o_rf_wreq` request a read or write transfer; `i_rf_ready` starts a pass |
| Register file data | read addresses `o_rreg0/1`, serial read data `i_rdata0/1`; write addresses `o_wreg0/1`, enables `o_wen0/1`, serial data `o_wdata0/1` |
| Instruction bus | `o_ibus_adr`, `o_ibus_cyc`, `i_ibus_rdt`, `i_ibus_ack` |
| Data bus | `o_dbus_adr`, `o_dbus_dat`, `o_dbus_sel`, `o_dbus_we`, `o_dbus_cyc`, `i_dbus_rdt`, `i_dbus_ack` |
| Extension | `o_ext_funct3`, `o_ext_rs1`, `o_ext_rs2`, `o_mdu_valid`, `i_ext_ready`, `i_ext_rd` |
| `rvfi_*` | exist only when RISCV_FORMAL is defined; driven only with DEBUG=1 |

## Behaviour and timing contract

### Instruction capture
At every edge with `i_ibus_ack`=1, whether or not `o_ibus_cyc` is high, `i_ibus_rdt[31:2]` becomes the current instruction. Bits 1:0 are ignored. `o_rf_rreq` is combinationally 1 in that cycle. Instruction-derived outputs change after that edge and hold until the next acknowledge.

### Passes
A single `i_rf_ready` pulse in cycle t, while idle, starts a pass of exactly 32 consecutive active cycles, t+1 to t+32. These process bits 0 to 31.

- One-pass instructions (LUI, AUIPC, non-shift and non-compare arithmetic/logic, CSR, FENCE, ECALL, EBREAK, MRET) write results and update the fetch address in that pass.
- Two-pass instructions (JAL, JALR, branches, loads, stores, shifts, SLT/SLTU/SLTI/SLTIU) use the first pass to take in operands and form the address or comparison. It makes no register writes and does not advance the fetch address. The second pass, started by another `i_rf_ready`, completes the instruction.
- A trap taken immediately (interrupt, ECALL, EBREAK) uses one pass.

### Requests after a first pass
- **SLT-type and branches:** `o_rf_wreq` pulses for one cycle, the cycle after the first pass ends.
- **Left shifts:** `o_rf_wreq` is high in idle cycles after the first pass, once the shift amount has been counted down.
- **Right shifts:** `o_rf_wreq` is asserted once the serial amount countdown has completed.
- **Loads and stores:** if aligned, `o_dbus_cyc`=1 in idle cycles after the first pass until `i_dbus_ack`. It is 0 during passes. `o_rf_wreq` follows `i_dbus_ack` combinationally for a current load/store with no pending misalignment trap.
- **Misaligned load/store, or taken jump/branch to a target with bit 1 set:** there is no data request and no `o_rf_wreq`. Instead, `o_rf_rreq` pulses the cycle after the first pass, and the next pass is the trap pass.

### Fetch
`o_ibus_cyc` is 0 whenever `i_rst`=1. It is 1 from the first cycle after reset and falls after the edge that samples `i_ibus_ack`. It rises again after the last cycle of a pass that updated the fetch address.

`o_ibus_adr` is RESET_PC after a reset edge. During each active cycle of an address-updating pass, it shifts right by one at the edge, and the next-address bit enters at bit 31. After 32 cycles it holds the new address. Otherwise it holds. Intermediate values are visible and compared.

### Extra `i_rf_ready` pulses
Random stimulus pulses `i_rf_ready` during passes. A pulse in cycle t makes cycles t+1, t+5, t+9, … active. Pulses at other offsets modulo 4 add their own such series, which overlap into the same pass. The bit index is shared: its group of four advances after each fourth cycle of any series (t+4, t+8, …). The position within the group is set by each series' own offset. A series ends when it completes its fourth cycle in the group for bits 28–31. Other series continue. A pulse in an already represented offset adds nothing.

### Data bus and extension outputs
- `o_ext_rs1` is the 32-bit serially assembled first operand or effective address. New bits enter at bit 31 while it is being shifted. `o_dbus_adr` is the same value with bits 1:0 forced to 0.
- `o_dbus_dat` and `o_ext_rs2` are always identical. This word takes in the second operand (register or immediate, as the instruction selects) serially from the top during first passes. It also serves as the shift-amount countdown. An edge with `i_dbus_ack`=1 loads it with `i_dbus_rdt`, even if no request is outstanding. Load results are then taken from it.
- `o_dbus_we` equals bit 5 of the current instruction, for any opcode.
- `o_ext_funct3` equals bits 14:12 of the current instruction.
- `o_mdu_valid` is always 0. `i_ext_ready` and `i_ext_rd` have no effect.

### Register file outputs
Register addresses are combinational from the current instruction and trap status. Write data and enables are combinational and may depend on the current `i_rdata0/1`. Both enables are 0 outside active cycles.

### Reset and interrupt
Reset aborts passes and pending requests and restarts fetching at RESET_PC. Data words and captured instruction fields need not be cleared. `i_rf_ready` and the acknowledges still act combinationally as described.

`i_timer_irq` is evaluated at instruction acknowledges, gated by mstatus.MIE and mie.MTIE. A new interrupt is taken on a rising occurrence of that enabled condition as seen at successive acknowledges, not repeatedly while it stays true.

## Port encodings

Register file addresses: general registers are {0, 5-bit number}. CSR slots are 32 (mscratch, CSR 0x340), 33 (mtvec, 0x305), 34 (mepc, 0x341) and 35 (mtval, 0x343). mstatus (0x300), mie (0x304) and mcause (0x342) are held within the core.

| Port | Normal | Trap pass | MRET |
|---|---|---|---|
| `o_rreg0` | instruction bits 19:15, zero-extended | same | same |
| `o_rreg1` | CSR slot for register-file CSR accesses, else bits 24:20 | 33 | 34 |
| `o_wreg0` | destination field | 35 | destination field |
| `o_wreg1` | CSR slot | 34 | CSR slot |

- In normal active cycles, `o_wen0` is set only for a result-producing instruction with a nonzero destination. `o_wen1` is set only for accesses to a register-file CSR.
- In active trap cycles both are 1. `o_wdata0` is the mtval bit (faulting address or PC) and `o_wdata1` is the mepc bit (current instruction address).
- Otherwise `o_wdata0` is the result bit and `o_wdata1` the new CSR bit. Results and CSR operations follow RV32I/Zicsr.

`o_dbus_sel` is combinational from instruction bits 13:12 and a = `o_ext_rs1[1:0]`. Let word = bit 13 and half = bit 12.

| Bit | Set when |
|---|---|
| 0 | a=0 |
| 1 | a=1, or word, or (half and a[1]=0) |
| 2 | a=2, or word |
| 3 | a=3, or word, or (half and a[1]=1) |

Load size and sign follow funct3. Misalignment means a[0] with half or word, or a[1] with word.

## Corner cases

- Illegal or reserved encodings raise no illegal-instruction trap. They follow the original's partial field decoding.
- Acknowledges are honoured even when unsolicited, including during passes.
- Back-to-back instructions need no gap beyond the handshakes above.

## Where it is used

`design/serv_rf_top.v` (module `serv_rf_top`) instantiates it as `cpu`. The register-file RAM interface there drives `i_rf_ready` and `i_rdata0/1` and consumes the register file outputs. Clock, reset, timer interrupt and instruction/data bus responses come through the wrapper from the surrounding system.

---

## Files

Edit: `serv_top.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`.

## Interface of `serv_top`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_timer_irq` | in | 1 |  |
| `i_rf_ready` | in | 1 |  |
| `i_rdata0` | in | 1 |  |
| `i_rdata1` | in | 1 |  |
| `i_ibus_rdt` | in | 32 |  |
| `i_ibus_ack` | in | 1 |  |
| `i_dbus_rdt` | in | 32 |  |
| `i_dbus_ack` | in | 1 |  |
| `i_ext_ready` | in | 1 |  |
| `i_ext_rd` | in | 32 |  |
| `o_rf_rreq` | out | 1 | |
| `o_rf_wreq` | out | 1 | |
| `o_wreg0` | out | 6 | |
| `o_wreg1` | out | 6 | |
| `o_wen0` | out | 1 | |
| `o_wen1` | out | 1 | |
| `o_wdata0` | out | 1 | |
| `o_wdata1` | out | 1 | |
| `o_rreg0` | out | 6 | |
| `o_rreg1` | out | 6 | |
| `o_ibus_adr` | out | 32 | |
| `o_ibus_cyc` | out | 1 | |
| `o_dbus_adr` | out | 32 | |
| `o_dbus_dat` | out | 32 | |
| `o_dbus_sel` | out | 4 | |
| `o_dbus_we` | out | 1 | |
| `o_dbus_cyc` | out | 1 | |
| `o_ext_funct3` | out | 3 | |
| `o_ext_rs1` | out | 32 | |
| `o_ext_rs2` | out | 32 | |
| `o_mdu_valid` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_top.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
