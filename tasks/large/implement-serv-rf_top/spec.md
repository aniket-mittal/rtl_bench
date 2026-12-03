# Implement `serv_rf_top` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_rf_top`, removed. `serv_rf_top.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_rf_top` is used and which submodules you can instantiate (`serv_rf_ram`, `serv_rf_ram_if`, `serv_top`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `RESET_PC = 0`, `COMPRESSED = 1'b0`, `ALIGN = 1'b0`, `MDU = 1'b0`, `PRE_REGISTER = 1`, `RESET_STRATEGY = "MINI"`, `DEBUG = 1'b0`, `WITH_CSR = 1`, `W = 1`, `RF_WIDTH = 2`, `RF_L2D = 10` (the defaults in the header). The module only has to be correct at these values.

## `serv_rf_top` specification

### Purpose

`serv_rf_top` is the top level of this SERV (bit-serial RISC-V) configuration. It joins the CPU core to its register file, which holds the GPRs and CSR registers in a synchronous RAM. It exposes the instruction bus, data bus, timer interrupt and extension/MDU interface.

The module is **purely structural**. It has three submodule instances and the nets between them. It has no logic, registers, state machines, muxes or tie-offs of its own. All cycle-by-cycle behaviour comes from the submodules, which exist in the read-only files and must be reused, not reimplemented.

| Module | Suggested instance name | Role |
|---|---|---|
| `serv_top` | `cpu` | The SERV CPU core |
| `serv_rf_ram_if` | `rf_ram_if` | Converts the core's serial register-file accesses (two read and two write streams) into word accesses on a single RAM |
| `serv_rf_ram` | `rf_ram` | The register-file storage RAM |

Use these instance names, so that internal state and memory match up readily in the formal equivalence check.

### Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `RESET_PC` | 0 | Address of the first instruction fetched after reset |
| `COMPRESSED` | 0 | Enables the compressed-instruction decoder and misaligned PC jumps |
| `ALIGN` | 0 | Enables two-transaction fetch for misaligned instruction addresses |
| `MDU` | 0 | Enables the multiply/divide extension interface |
| `PRE_REGISTER` | 1 | Registers before the decoder (1) or after it (0) |
| `RESET_STRATEGY` | "MINI" | "MINI" resets the minimum state needed to restart at `RESET_PC`; "NONE" applies no reset |
| `DEBUG` | 0 | Debug option of the core |
| `WITH_CSR` | 1 | Includes CSR support, adding 4 CSR registers to the register file |
| `W` | 1 | Datapath width in bits |
| `RF_WIDTH` | 2 | Register-file RAM data width (default `W*2`) |
| `RF_L2D` | 10 | RAM address width: ceil(log2((32 + 4·`WITH_CSR`)·32 / `RF_WIDTH`)) |

Define a local constant `CSR_REGS` = 4·`WITH_CSR` (4 here).

Parameter forwarding is as follows. Any submodule parameter not listed keeps its default.

| Instance | Submodule parameter ← value |
|---|---|
| `cpu` | `RESET_PC`, `PRE_REGISTER`, `RESET_STRATEGY`, `WITH_CSR`, `DEBUG`, `MDU`, `COMPRESSED`, `ALIGN`, `W`, each from the same-named top parameter |
| `rf_ram_if` | `width` ← `RF_WIDTH`; `reset_strategy` ← `RESET_STRATEGY`; `csr_regs` ← `CSR_REGS`; `W` ← `W` |
| `rf_ram` | `width` ← `RF_WIDTH`; `csr_regs` ← `CSR_REGS` |

### Ports

**Clock, reset, interrupt**
- `clk`: the single clock for all three instances.
- `i_rst`: synchronous reset input, passed unmodified to `cpu` and `rf_ram_if`. The RAM has no reset.
- `i_timer_irq`: timer interrupt request to the core.

**Instruction bus**
- `o_ibus_adr`: fetch address.
- `o_ibus_cyc`: fetch request.
- `i_ibus_rdt`: fetched instruction data.
- `i_ibus_ack`: fetch acknowledge.

**Data bus**
- `o_dbus_adr`: access address.
- `o_dbus_dat`: store data.
- `o_dbus_sel`: byte enables.
- `o_dbus_we`: write (1) or read (0).
- `o_dbus_cyc`: access request.
- `i_dbus_rdt`: load data.
- `i_dbus_ack`: access acknowledge.

**Extension / MDU**
- `o_ext_rs1`, `o_ext_rs2`: operands to the external unit.
- `o_ext_funct3`: operation selector.
- `i_ext_rd`: result from the external unit.
- `i_ext_ready`: result ready.
- `o_mdu_valid`: MDU request valid.

**RVFI** (present only when `RISCV_FORMAL` is defined): the `rvfi_*` outputs are the RISC-V formal trace interface produced by the core.

### Connections

#### External ports

Every external port other than `clk` and `i_rst` connects directly to the **same-named port of `cpu`**:

- `i_timer_irq`
- all `o_ibus_*` and `i_ibus_*` ports
- all `o_dbus_*` and `i_dbus_*` ports
- `o_ext_rs1`, `o_ext_rs2`, `o_ext_funct3`, `i_ext_rd`, `i_ext_ready`
- `o_mdu_valid`
- all `rvfi_*` ports, with these connections wrapped in the same `RISCV_FORMAL` conditional as the header

`clk` goes to `cpu.clk`, `rf_ram_if.i_clk` and `rf_ram.i_clk`. `i_rst` goes to `cpu.i_rst` and `rf_ram_if.i_rst`.

Do not gate, register, override or tie off any output, even for features disabled by the graded parameters (for example MDU).

#### Core ↔ RAM interface

The header uses `default_nettype none`, so declare every internal net explicitly with the correct width.

| Net purpose | Width (graded) | `cpu` port | `rf_ram_if` port | Driver |
|---|---|---|---|---|
| Read request | 1 | `o_rf_rreq` | `i_rreq` | cpu |
| Write request | 1 | `o_rf_wreq` | `i_wreq` | cpu |
| RF ready | 1 | `i_rf_ready` | `o_ready` | rf_ram_if |
| Write register 0 number | 5+`WITH_CSR` (6) | `o_wreg0` | `i_wreg0` | cpu |
| Write register 1 number | 6 | `o_wreg1` | `i_wreg1` | cpu |
| Write enable 0 | 1 | `o_wen0` | `i_wen0` | cpu |
| Write enable 1 | 1 | `o_wen1` | `i_wen1` | cpu |
| Write data 0 | `W` (1) | `o_wdata0` | `i_wdata0` | cpu |
| Write data 1 | `W` (1) | `o_wdata1` | `i_wdata1` | cpu |
| Read register 0 number | 6 | `o_rreg0` | `i_rreg0` | cpu |
| Read register 1 number | 6 | `o_rreg1` | `i_rreg1` | cpu |
| Read data 0 | `W` (1) | `i_rdata0` | `o_rdata0` | rf_ram_if |
| Read data 1 | `W` (1) | `i_rdata1` | `o_rdata1` | rf_ram_if |

#### RAM interface ↔ RAM

| Net purpose | Width (graded) | `rf_ram_if` port | `rf_ram` port | Driver |
|---|---|---|---|---|
| Write address | `RF_L2D` (10) | `o_waddr` | `i_waddr` | rf_ram_if |
| Write data | `RF_WIDTH` (2) | `o_wdata` | `i_wdata` | rf_ram_if |
| Write enable | 1 | `o_wen` | `i_wen` | rf_ram_if |
| Read address | `RF_L2D` (10) | `o_raddr` | `i_raddr` | rf_ram_if |
| Read enable | 1 | `o_ren` | `i_ren` | rf_ram_if |
| Read data | `RF_WIDTH` (2) | `i_rdata` | `o_rdata` | rf_ram |

### Behaviour and timing

- The wrapper adds **zero latency**. Each external output is exactly the corresponding `cpu` output, and each external input reaches `cpu` in the same cycle.
- Register-file handshake: the core raises a read or write request, `rf_ram_if` answers with ready, and register data is then streamed `W` bits at a time. `rf_ram_if` serialises this into `RF_WIDTH`-bit synchronous RAM accesses. All of this timing is internal to the reused modules.
- Bus and extension handshakes (`cyc`/`ack`, `o_mdu_valid`/`i_ext_ready`) are handled entirely by `cpu`.
- The wrapper itself has no registers and therefore no reset values.

### Corner cases

- Random or protocol-violating inputs (spurious `i_ibus_ack`, `i_dbus_ack` or `i_ext_ready`, and reset asserted mid-operation) need no special handling. Pass them straight through.
- Reset does not clear the register-file RAM. Do not add any clearing or initialisation logic. Register contents persist across reset, subject only to whatever writes the reused modules perform.
- Equivalence depends on exact parameter forwarding. In particular, `rf_ram_if` and `rf_ram` must both receive `RF_WIDTH` and `CSR_REGS`, and `rf_ram_if` must also receive `RESET_STRATEGY` and `W`.

### Where it is used

`serv_rf_top` is the top of this design configuration, and no module in the design instantiates it. Its parameters take the graded values listed above. Its inputs are driven directly by the verification environment: `clk` as the clock, and all other inputs, including `i_rst`, randomised every cycle. Reset is held for the first two cycles and then asserted about 2% of the time. All outputs are compared every cycle.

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
