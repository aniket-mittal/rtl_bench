# Implement `picorv32_axi` in picorv32

This folder holds a large design, YosysHQ/picorv32 (https://github.com/YosysHQ/picorv32), with the body of one module, `picorv32_axi`, removed. `picorv32_axi.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `picorv32_axi` is used and which submodules you can instantiate (`picorv32`, `picorv32_axi_adapter`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `ENABLE_COUNTERS = 1'b1`, `ENABLE_COUNTERS64 = 1'b1`, `ENABLE_REGS_16_31 = 1'b1`, `ENABLE_REGS_DUALPORT = 1'b1`, `TWO_STAGE_SHIFT = 1'b1`, `BARREL_SHIFTER = 1'b0`, `TWO_CYCLE_COMPARE = 1'b0`, `TWO_CYCLE_ALU = 1'b0`, `COMPRESSED_ISA = 1'b0`, `CATCH_MISALIGN = 1'b1`, `CATCH_ILLINSN = 1'b1`, `ENABLE_PCPI = 1'b0`, `ENABLE_MUL = 1'b1`, `ENABLE_FAST_MUL = 1'b0`, `ENABLE_DIV = 1'b1`, `ENABLE_IRQ = 1'b0`, `ENABLE_IRQ_QREGS = 1'b1`, `ENABLE_IRQ_TIMER = 1'b1`, `ENABLE_TRACE = 1'b0`, `REGS_INIT_ZERO = 1'b0`, `MASKED_IRQ = 0`, `LATCHED_IRQ = 32'b11111111111111111111111111111111`, `PROGADDR_RESET = 0`, `PROGADDR_IRQ = 16`, `STACKADDR = 32'b11111111111111111111111111111111` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`picorv32_axi` is the top-level wrapper that gives the PicoRV32 RISC-V core an AXI4-Lite master memory interface. It is purely structural. It contains one CPU core and one bus adapter, which converts the core's simple valid/ready memory interface into AXI4-Lite channels. The wrapper adds no logic, registers, state machines or output modifications of its own.

## Submodules

Both already exist in the read-only design files. Reuse them; do not reimplement the core or the adapter.

| Module | Suggested instance name | Role |
|---|---|---|
| `picorv32` | `picorv32_core` | CPU core with the native memory interface, PCPI, IRQ, trace and optional RVFI |
| `picorv32_axi_adapter` (no parameters to set) | `axi_adapter` | Bridge from the native memory interface to AXI4-Lite |

Using these instance names helps the formal equivalence check match internal state.

### Internal nets between core and adapter

Declare these and connect each to the identically named port on **both** instances:

| Net | Width | Direction | Meaning |
|---|---|---|---|
| `mem_valid` | 1 | core → adapter | Memory request active |
| `mem_instr` | 1 | core → adapter | Request is an instruction fetch |
| `mem_addr` | 32 | core → adapter | Address |
| `mem_wdata` | 32 | core → adapter | Write data |
| `mem_wstrb` | 4 | core → adapter | Byte write strobes; all zero means read |
| `mem_ready` | 1 | adapter → core | Request completes |
| `mem_rdata` | 32 | adapter → core | Read data |

### Core connections

- `clk` and `resetn` connect straight from the top-level ports, with no gating, inversion or synchronisation.
- `trap`, all `pcpi_*` ports, `irq`, `eoi`, `trace_valid` and `trace_data` connect directly to the identically named top-level ports.
- The seven internal memory nets connect as listed above.
- The core's look-ahead memory outputs (the `mem_la_*` group) are left unconnected.
- Under `ifdef RISCV_FORMAL`, every `rvfi_*` top-level port connects to the identically named core port. These connections must sit inside the same conditional.

### Adapter connections

- `clk` and `resetn` are the same top-level signals the core receives.
- Every `mem_axi_*` port connects to the identically named top-level port.
- The seven internal memory nets connect as listed above.

## Parameters

Pass **every** parameter of the wrapper to the `picorv32` instance, by the same name. Do not rely on the core's own defaults, which may differ. Pass the parameters through symbolically rather than hard-coding the values. The core has other parameters or ports only to the extent defined in its source; the wrapper overrides only those listed here.

| Parameter | Meaning | Graded value |
|---|---|---|
| `ENABLE_COUNTERS` | Cycle and instruction counter instructions | 1 |
| `ENABLE_COUNTERS64` | 64-bit counters, including the upper-half reads | 1 |
| `ENABLE_REGS_16_31` | Full 32-register file | 1 |
| `ENABLE_REGS_DUALPORT` | Two register-file read ports | 1 |
| `TWO_STAGE_SHIFT` | Shifter that uses coarse then fine steps | 1 |
| `BARREL_SHIFTER` | Barrel shifter | 0 |
| `TWO_CYCLE_COMPARE` | Extra pipeline stage for compares | 0 |
| `TWO_CYCLE_ALU` | Extra pipeline stage for the ALU | 0 |
| `COMPRESSED_ISA` | Compressed (C) instructions | 0 |
| `CATCH_MISALIGN` | Detect misaligned accesses | 1 |
| `CATCH_ILLINSN` | Detect illegal instructions | 1 |
| `ENABLE_PCPI` | External coprocessor interface | 0 |
| `ENABLE_MUL` | Internal iterative multiplier | 1 |
| `ENABLE_FAST_MUL` | Fast multiplier | 0 |
| `ENABLE_DIV` | Internal divider | 1 |
| `ENABLE_IRQ` | Interrupt support | 0 |
| `ENABLE_IRQ_QREGS` | IRQ shadow registers | 1 |
| `ENABLE_IRQ_TIMER` | IRQ timer | 1 |
| `ENABLE_TRACE` | Execution trace | 0 |
| `REGS_INIT_ZERO` | Zero-initialise the register file | 0 |
| `MASKED_IRQ` | Permanently masked IRQ bits | 0 |
| `LATCHED_IRQ` | IRQ bits that are latched | all ones (32 bits) |
| `PROGADDR_RESET` | Reset program counter | 0 |
| `PROGADDR_IRQ` | IRQ handler address | 16 |
| `STACKADDR` | Initial stack pointer; all ones means not initialised | all ones (32 bits) |

## Ports

| Group | Ports | Meaning | Source or sink |
|---|---|---|---|
| Clock and reset | `clk`, `resetn` | Rising-edge clock; active-low reset | Both instances |
| Status | `trap` | Core has trapped | Driven by core |
| AXI write address | `mem_axi_awvalid`, `mem_axi_awready`, `mem_axi_awaddr`, `mem_axi_awprot` | Write address handshake, address and protection bits | Adapter |
| AXI write data | `mem_axi_wvalid`, `mem_axi_wready`, `mem_axi_wdata`, `mem_axi_wstrb` | Write data handshake, data and byte strobes | Adapter |
| AXI write response | `mem_axi_bvalid`, `mem_axi_bready` | Write response handshake (no response code) | Adapter |
| AXI read address | `mem_axi_arvalid`, `mem_axi_arready`, `mem_axi_araddr`, `mem_axi_arprot` | Read address handshake, address and protection bits | Adapter |
| AXI read data | `mem_axi_rvalid`, `mem_axi_rready`, `mem_axi_rdata` | Read data handshake and data (no response code) | Adapter |
| PCPI outputs | `pcpi_valid`, `pcpi_insn`, `pcpi_rs1`, `pcpi_rs2` | Coprocessor request, instruction and operands | Driven by core |
| PCPI inputs | `pcpi_wr`, `pcpi_rd`, `pcpi_wait`, `pcpi_ready` | Coprocessor response | Into core |
| Interrupts | `irq` (in), `eoi` (out) | Interrupt requests and end-of-interrupt flags | Core |
| Trace | `trace_valid`, `trace_data` | Execution trace | Driven by core |
| Formal (conditional) | `rvfi_*` | RISC-V formal interface | Driven by core |

## Behaviour and timing

Every output's value, reset behaviour and latency is exactly that of the submodule output driving it. The wrapper adds zero cycles and no combinational terms.

- Do not tie off any output or input because of a parameter value. For example, connect the PCPI, `eoi` and trace signals even though `ENABLE_PCPI`, `ENABLE_IRQ` and `ENABLE_TRACE` are 0. The core determines what they do. In particular, the internal multiply and divide units remain enabled.
- The adapter sits in a loop with the core: the core's request signals feed the adapter, and the adapter's `mem_ready` and `mem_rdata` return to the core. Any combinational paths through this loop come from the submodules. Add no pipeline registers.
- For orientation, the adapter maps requests with nonzero `mem_wstrb` onto the AW, W and B channels, and requests with zero `mem_wstrb` onto the AR and R channels. It tracks which address and data handshakes have already been accepted. Its source in the design files is authoritative for the exact timing.

## Corner cases

- Random or protocol-violating inputs need no special handling in the wrapper. Examples include `mem_axi_rvalid` or `mem_axi_bvalid` with no outstanding request, ready signals toggling arbitrarily, reset during a transfer, and random PCPI or IRQ inputs. Connecting the submodules faithfully reproduces the original response to all of them.
- Do not add extra reset logic or initial values.
- Leave the header's macro definitions, parameter list and port list unchanged. Only the module body needs to be written.

## Where it is used

`picorv32_axi` is the top module of this design configuration, and no other module in this configuration instantiates it. All of its inputs are therefore primary inputs, driven during grading by random stimulus (including `resetn`). All of its outputs are primary outputs and are compared every cycle.

---

## Files

Edit: `picorv32_axi.v`. Only these files are graded.
Read-only (restored before grading): `design/picorv32.v`.

## Interface of `picorv32_axi`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `resetn` | in | 1 | reset, active low |
| `mem_axi_awready` | in | 1 |  |
| `mem_axi_wready` | in | 1 |  |
| `mem_axi_bvalid` | in | 1 |  |
| `mem_axi_arready` | in | 1 |  |
| `mem_axi_rvalid` | in | 1 |  |
| `mem_axi_rdata` | in | 32 |  |
| `pcpi_wr` | in | 1 |  |
| `pcpi_rd` | in | 32 |  |
| `pcpi_wait` | in | 1 |  |
| `pcpi_ready` | in | 1 |  |
| `irq` | in | 32 |  |
| `trap` | out | 1 | |
| `mem_axi_awvalid` | out | 1 | |
| `mem_axi_awaddr` | out | 32 | |
| `mem_axi_awprot` | out | 3 | |
| `mem_axi_wvalid` | out | 1 | |
| `mem_axi_wdata` | out | 32 | |
| `mem_axi_wstrb` | out | 4 | |
| `mem_axi_bready` | out | 1 | |
| `mem_axi_arvalid` | out | 1 | |
| `mem_axi_araddr` | out | 32 | |
| `mem_axi_arprot` | out | 3 | |
| `mem_axi_rready` | out | 1 | |
| `pcpi_valid` | out | 1 | |
| `pcpi_insn` | out | 32 | |
| `pcpi_rs1` | out | 32 | |
| `pcpi_rs2` | out | 32 | |
| `eoi` | out | 32 | |
| `trace_valid` | out | 1 | |
| `trace_data` | out | 36 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v picorv32_axi.v design/picorv32.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
