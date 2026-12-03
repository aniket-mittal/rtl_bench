# Implement `serv_rf_top` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_rf_top`, removed. `serv_rf_top.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_rf_top` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `RESET_PC = 0`, `COMPRESSED = 1'b0`, `ALIGN = 1'b0`, `MDU = 1'b0`, `PRE_REGISTER = 1`, `RESET_STRATEGY = "MINI"`, `DEBUG = 1'b0`, `WITH_CSR = 1`, `W = 1`, `RF_WIDTH = 2`, `RF_L2D = 10` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_rf_top` is the top level of the SERV bit-serial RISC-V processor, complete with its integrated register file. It executes RV32I, plus the machine-mode CSR, trap and timer-interrupt support selected by `WITH_CSR`. It processes one bit per clock (`W`=1) and has separate instruction and data bus masters and an extension/MDU port.

Externally, the register file is invisible. It holds x0–x31 and four extra 32-bit CSR words, accessed `RF_WIDTH` bits at a time. The module adds no behaviour, gating or latency of its own beyond what the SERV core and register file facilities already in the design provide. Their existing definitions are the authority for exact cycle timing. Every parameter and port must be honoured consistently across them.

## Parameters

| Name | Meaning (graded value) |
|---|---|
| `RESET_PC` | First fetch address after reset (0) |
| `COMPRESSED` | Compressed instruction support and 16-bit-aligned jumps (0) |
| `ALIGN` | Split misaligned instruction fetches (0) |
| `MDU` | Multiply/divide extension (0) |
| `PRE_REGISTER` | Decoder registering choice (1) |
| `RESET_STRATEGY` | "MINI": reset only what is needed to restart at `RESET_PC` |
| `DEBUG` | Debug option (0) |
| `WITH_CSR` | Include CSRs, traps and interrupts (1) |
| `W` | Datapath bits per cycle (1) |
| `RF_WIDTH` | Register-file storage word width (2) |
| `RF_L2D` | Register-file storage address width (10). Capacity needed is 36×32 bits, or 576 two-bit words |

## Ports

- **Control:** `clk` (rising edge), `i_rst` (synchronous, active high), `i_timer_irq` (machine timer interrupt, level).
- **Instruction bus:** `o_ibus_cyc` (request), `o_ibus_adr` (address), `i_ibus_rdt` (instruction), `i_ibus_ack`.
- **Data bus:** `o_dbus_cyc`, `o_dbus_we`, `o_dbus_adr`, `o_dbus_dat`, `o_dbus_sel`, `i_dbus_rdt`, `i_dbus_ack`.
- **Extension:** `o_ext_rs1`, `o_ext_rs2`, `o_ext_funct3`, `i_ext_rd`, `i_ext_ready`, `o_mdu_valid`.
- **`rvfi_*`:** present only when `RISCV_FORMAL` is defined. They carry the core's standard RVFI retirement trace.

## Behaviour and timing contract

**Fetch**
- `o_ibus_cyc` is forced low combinationally while `i_rst` is 1. After reset is released it is high, requesting `RESET_PC`.
- It stays high until a rising edge with `i_ibus_ack`=1, and is then low while the instruction executes.
- `o_ibus_adr` is registered. It is meaningful while `o_ibus_cyc` is high and stable while waiting. During execution it changes serially as the next PC is formed.
- The instruction is captured from `i_ibus_rdt` on an acknowledged edge. Acknowledge is not required to coincide with a request: random or repeated acknowledges still act on the core exactly as in the standard SERV core, and must not be filtered.

**Execution**
- Register operands are fetched after the instruction acknowledge, followed by a 32-cycle bit-serial pass, so latency is several tens of cycles.
- Loads, stores, shifts, set-less-than, branches and jumps need a preparatory 32-cycle pass before completion. Shifts add time that depends on the shift amount.
- The next fetch is requested when execution finishes.

**Data bus**
- `o_dbus_cyc` rises only for aligned loads and stores, after address and store data have been formed. It remains high until `i_dbus_ack`.
- Load data is taken from `i_dbus_rdt` on the acknowledge. The register write follows serially.
- `o_dbus_adr`, `o_dbus_dat`, `o_dbus_sel` and `o_dbus_we` are meaningful during `o_dbus_cyc`. At other times they are not zeroed. They reflect whatever the core's serial operand handling and the last captured instruction produce, and are still compared every cycle.

**Extension**
- `o_ext_rs1` and `o_ext_rs2` expose the core's current 32-bit first-operand/address value and second-operand/store-data value. `o_ext_rs2` equals `o_dbus_dat`.
- `o_ext_funct3` follows the captured instruction's funct3.
- With `MDU`=0, `o_mdu_valid` is always 0.

**Reset**
- Reset aborts any instruction or data transaction, and execution restarts at `RESET_PC`.
- Register-file contents are not cleared. Data-path outputs have no guaranteed zero value.
- Reset may arrive in any cycle and may be a single cycle long.

## Port encodings

Instructions arrive as standard 32-bit RISC-V words. Bits [1:0] are not used for decoding when `COMPRESSED`=0.

| Major opcode, bits [6:0] | Operation |
|---|---|
| 0x37 / 0x17 | LUI / AUIPC |
| 0x6F / 0x67 | JAL / JALR |
| 0x63 | Branch |
| 0x03 / 0x23 | Load / store |
| 0x13 / 0x33 | ALU immediate / register |
| 0x0F | FENCE (no architectural effect) |
| 0x73 | ECALL, EBREAK, MRET, CSR access |

`o_dbus_we` is 1 for stores. `o_dbus_adr` is the effective address (rs1+imm, modulo 2^32) with bits [1:0] zero. With a = effective address bits [1:0] and size = funct3[1:0]:

| Size | `o_dbus_sel` |
|---|---|
| byte (00) | only bit a set |
| half (01) | 0011 if a=0; 1100 if a=2 |
| word (10) | 1111 if a=0 |

Store data is positioned in the selected byte lanes. Loads are sign-extended when funct3[2]=0 and zero-extended when it is 1.

CSRs: mstatus 0x300, mie 0x304, mtvec 0x305, mscratch 0x340, mepc 0x341, mcause 0x342, mtval 0x343. Trap causes: misaligned jump target 0, EBREAK 3, misaligned load 4, misaligned store 6, ECALL 11, timer interrupt 0x80000007.

## Corner cases

- Illegal or reserved encodings are not detected as such. They behave according to SERV's partial decoding, including for `o_dbus_sel` at misaligned or reserved sizes.
- Misaligned loads and stores trap without a data-bus request. Traps redirect fetch to mtvec.
- `i_timer_irq` takes effect only when enabled by mstatus.MIE and mie.MTIE. It is evaluated at instruction acknowledges, and a new interrupt requires the enabled condition to go from inactive to active between such evaluations.
- Reads of x0 return zero.
- With `MDU`=0, `i_ext_rd` and `i_ext_ready` have no architectural role. Connect them to the core's extension interface regardless.

## Where it is used

This is the top module of this design configuration. Nothing else in the design instantiates it. Its ports connect directly to the external memories or bus fabric, the timer, and the optional extension unit.

---

## Files

Edit: `serv_rf_top.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_state.v`, `design/serv_top.v`.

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

    iverilog -g2012 -s tb -o sim public_tb.v serv_rf_top.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
