# Implement `picorv32_axi` in picorv32

This folder holds a large design, YosysHQ/picorv32 (https://github.com/YosysHQ/picorv32), with the body of one module, `picorv32_axi`, removed. `picorv32_axi.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `picorv32_axi` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `ENABLE_COUNTERS = 1'b1`, `ENABLE_COUNTERS64 = 1'b1`, `ENABLE_REGS_16_31 = 1'b1`, `ENABLE_REGS_DUALPORT = 1'b1`, `TWO_STAGE_SHIFT = 1'b1`, `BARREL_SHIFTER = 1'b0`, `TWO_CYCLE_COMPARE = 1'b0`, `TWO_CYCLE_ALU = 1'b0`, `COMPRESSED_ISA = 1'b0`, `CATCH_MISALIGN = 1'b1`, `CATCH_ILLINSN = 1'b1`, `ENABLE_PCPI = 1'b0`, `ENABLE_MUL = 1'b1`, `ENABLE_FAST_MUL = 1'b0`, `ENABLE_DIV = 1'b1`, `ENABLE_IRQ = 1'b0`, `ENABLE_IRQ_QREGS = 1'b1`, `ENABLE_IRQ_TIMER = 1'b1`, `ENABLE_TRACE = 1'b0`, `REGS_INIT_ZERO = 1'b0`, `MASKED_IRQ = 0`, `LATCHED_IRQ = 32'b11111111111111111111111111111111`, `PROGADDR_RESET = 0`, `PROGADDR_IRQ = 16`, `STACKADDR = 32'b11111111111111111111111111111111` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`picorv32_axi` is the top-level, AXI4-Lite-master version of the PicoRV32 RISC-V processor (RV32IM in the graded configuration). It fetches instructions and loads and stores data over a single AXI4-Lite port.

Instruction execution and cycle timing are those of the design's PicoRV32 processor with a native valid/ready memory interface, configured with the identically named parameters. This also covers `trap`, the `pcpi_*` outputs, `eoi` and the trace ports, which behave exactly as that processor's same-named ports. This specification defines how its memory accesses appear on AXI.

## Parameters

Every parameter has the same name, meaning and default as on the PicoRV32 processor, and applies to it unchanged. They select counters, register file options, shifter and ALU timing, compressed instructions, misalignment and illegal-instruction trapping, coprocessor, multiply and divide support, interrupts, tracing, register initialisation, and the reset, interrupt and stack addresses. All parameters must take effect. Grading uses the listed configuration, which matches the header defaults.

## Ports

| Group | Meaning |
|---|---|
| `clk`, `resetn` | Rising-edge clock; synchronous, active-low reset |
| `trap` | Processor has halted on a trap |
| `mem_axi_aw*` | Write address channel |
| `mem_axi_w*` | Write data and byte strobes |
| `mem_axi_b*` | Write response (no response code) |
| `mem_axi_ar*` | Read address channel |
| `mem_axi_r*` | Read data (no response code) |
| `pcpi_*` | Coprocessor interface |
| `irq`, `eoi` | Interrupt requests and end-of-interrupt |
| `trace_valid`, `trace_data` | Trace output |

## Behaviour and timing contract

### The processor's memory access

At any time the processor either has a memory request active or does not. It supplies an address, write data, four byte strobes and an instruction-fetch indication. Nonzero strobes mean a write; zero strobes mean a read.

- The processor's acknowledge is `mem_axi_bvalid` OR `mem_axi_rvalid`, combinationally.
- Its read data is `mem_axi_rdata`, combinationally.
- A request **completes** at a rising edge where it is active and the acknowledge is 1.

The acknowledge is **not** qualified by access type, by either ready output, or by whether any address or data handshake has occurred. `mem_axi_rvalid` completes a write, and `mem_axi_bvalid` completes a read, taking whatever is on `mem_axi_rdata`.

### AXI outputs

All of these follow the processor's current request combinationally.

| Output | Value |
|---|---|
| `mem_axi_awaddr`, `mem_axi_araddr` | Processor address, always, whatever the access type or activity |
| `mem_axi_wdata`, `mem_axi_wstrb` | Processor write data and strobes, always |
| `mem_axi_awprot` | Constant 3'b000 |
| `mem_axi_arprot` | 3'b100 when the instruction-fetch indication is 1, else 3'b000 (also when idle) |
| `mem_axi_bready` | Request active AND write |
| `mem_axi_rready` | Request active AND read |
| `mem_axi_awvalid` | Request active AND write AND AW not already accepted |
| `mem_axi_wvalid` | Request active AND write AND W not already accepted |
| `mem_axi_arvalid` | Request active AND read AND AR not already accepted |

No output depends combinationally on `mem_axi_awready`, `mem_axi_wready` or `mem_axi_arready`.

### "Already accepted"

This is tracked independently for AW, W and AR.

- A channel becomes accepted after a rising edge, with `resetn` = 1, where its valid and ready are both 1. Its valid is then low from the next cycle.
- It stays accepted until a **release edge**. A release edge is a rising edge with `resetn` = 1 where either:
  - no request is active in the cycle ending at that edge, or
  - a request completed at the previous rising edge that had `resetn` = 1.
- Release has priority: a handshake occurring on a release edge is not remembered.
- Release after completion is therefore one edge late. If a request is active in the cycle right after a completion, earlier acceptances (including one made on the completion edge) still suppress the valids during that cycle.
- Reset discards all acceptance history.

AW and W may be accepted in either order or together. A response may arrive in the same cycle as the address handshake, or before it.

### Reset

`resetn` takes effect at the clock edge. In the first cycle where it is low, outputs still reflect the pre-edge condition. After a reset edge no request is active, so all AXI valid and ready outputs are 0. `trap`, `pcpi_valid`, `eoi` and `trace_valid` take the processor's reset value, 0. Reset can abandon a transaction at any point.

## Port encodings

- **Protection:** 3'b100 marks an instruction read; 3'b000 marks data reads and is the only write value.
- **Strobes:** bit n enables byte lane `mem_axi_wdata[8n+7:8n]`. Values are generated by the processor for byte, halfword and word stores.
- **Instructions:** standard RV32I and M encodings (M: opcode 0110011, funct7 0000001), plus the processor's supported counter reads.

## Corner cases

- With `ENABLE_PCPI` = 0, the external `pcpi_wr`, `pcpi_rd`, `pcpi_wait` and `pcpi_ready` inputs do not serve instructions. Multiply and divide are still executed, and `pcpi_valid`, `pcpi_insn`, `pcpi_rs1` and `pcpi_rs2` remain live as on the processor.
- With `ENABLE_IRQ` = 0, `irq` has no effect and `eoi` is 0 after reset.
- With `ENABLE_TRACE` = 0, `trace_valid` is 0 and `trace_data` is never given a meaningful value.
- Responses arriving with no active request produce no AXI handshake, since both ready outputs are 0.
- Random read data can cause illegal instructions or misaligned accesses; the resulting trap behaviour is the processor's. A request still outstanding while trapped follows the same AXI rules.

## Where it is used

It is the top module of this design configuration; nothing else instantiates it.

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
