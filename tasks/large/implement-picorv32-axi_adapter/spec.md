# Implement `picorv32_axi_adapter` in picorv32

This folder holds a large design, YosysHQ/picorv32 (https://github.com/YosysHQ/picorv32), with the body of one module, `picorv32_axi_adapter`, removed. `picorv32_axi_adapter.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `picorv32_axi_adapter` is used.

It is instantiated in `design/picorv32.v` (module `picorv32_axi`).

## `picorv32_axi_adapter` specification

### Purpose

This module bridges the PicoRV32 native memory interface (a single valid/ready channel) to an AXI4-Lite master. A native request with any byte strobe set is a **write** (AW, W and B channels). A request with all strobes zero is a **read** (AR and R channels). The module keeps a few flags so that each address or write-data handshake is not offered again once accepted during the current transfer.

### Parameters

None.

### Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `resetn` | Rising-edge clock; synchronous, active-low reset |
| AXI write address | `mem_axi_awvalid`, `mem_axi_awready`, `mem_axi_awaddr`, `mem_axi_awprot` | AW channel (master) |
| AXI write data | `mem_axi_wvalid`, `mem_axi_wready`, `mem_axi_wdata`, `mem_axi_wstrb` | W channel |
| AXI write response | `mem_axi_bvalid`, `mem_axi_bready` | B channel (there is no response code) |
| AXI read address | `mem_axi_arvalid`, `mem_axi_arready`, `mem_axi_araddr`, `mem_axi_arprot` | AR channel |
| AXI read data | `mem_axi_rvalid`, `mem_axi_rready`, `mem_axi_rdata` | R channel (there is no response code) |
| Native request | `mem_valid`, `mem_instr`, `mem_addr`, `mem_wdata`, `mem_wstrb` | Request from the core; `mem_instr` marks an instruction fetch |
| Native response | `mem_ready`, `mem_rdata` | Completion and read data back to the core |

### Behaviour

#### Definitions

- `is_write`: true when at least one of the 4 bits of `mem_wstrb` is 1.
- `is_read`: true when `mem_wstrb` equals 0. It is exactly the complement of `is_write`.

All 15 non-zero strobe patterns count as writes, including non-contiguous ones.

#### State

There are four 1-bit registers, all clocked on the rising edge of `clk`:

- `ack_aw`: the AW handshake has already happened.
- `ack_ar`: the AR handshake has already happened.
- `ack_w`: the W handshake has already happened.
- `xfer_done`: a delayed copy of "native transfer completed".

The register names are internal and your choice. Their behaviour must match what follows.

#### Outputs

All outputs are purely combinational functions of the current inputs and the current register values. None is registered, and **none is gated by `resetn`**.

| Output | Value |
|---|---|
| `mem_axi_awvalid` | `mem_valid` AND `is_write` AND NOT `ack_aw` |
| `mem_axi_awaddr` | `mem_addr`, all 32 bits unmodified (no alignment masking), always driven |
| `mem_axi_awprot` | constant 3'b000 |
| `mem_axi_wvalid` | `mem_valid` AND `is_write` AND NOT `ack_w` |
| `mem_axi_wdata` | `mem_wdata`, always |
| `mem_axi_wstrb` | `mem_wstrb`, always |
| `mem_axi_bready` | `mem_valid` AND `is_write` |
| `mem_axi_arvalid` | `mem_valid` AND `is_read` AND NOT `ack_ar` |
| `mem_axi_araddr` | `mem_addr`, all 32 bits, always |
| `mem_axi_arprot` | 3'b100 if `mem_instr` is 1, otherwise 3'b000. This is independent of `mem_valid` and `mem_wstrb` |
| `mem_axi_rready` | `mem_valid` AND `is_read` |
| `mem_ready` | `mem_axi_bvalid` OR `mem_axi_rvalid` |
| `mem_rdata` | `mem_axi_rdata`, always |

`mem_ready` is **not** qualified by `mem_valid`, by the transfer direction, by the ack flags or by reset. `bready` and `rready` do not depend on the ack flags.

#### Register updates when `resetn` is 0 (at the clock edge)

- `ack_aw` is cleared to 0.
- `ack_ar`, `ack_w` and `xfer_done` **are not reset and are not updated**. They hold their previous values for as long as reset is asserted, whatever the other inputs do.

This asymmetry is intentional in the reference and must be reproduced. Do not add resets or initial values to the other three registers.

#### Register updates when `resetn` is 1 (at the clock edge)

All right-hand sides use the values present before the edge.

**`xfer_done`** loads `mem_valid` AND `mem_ready`, where `mem_ready` is the combinational value defined above.

**Each ack flag** (`ack_aw`, `ack_ar`, `ack_w`) follows this priority:

1. **Clear (highest):** if the current (old) `xfer_done` is 1, or `mem_valid` is 0, the flag becomes 0.
2. **Set:** otherwise, if its channel's ready and this module's corresponding valid output are both 1, the flag becomes 1.
   - `ack_aw`: `mem_axi_awready` AND `mem_axi_awvalid`
   - `ack_ar`: `mem_axi_arready` AND `mem_axi_arvalid`
   - `ack_w`: `mem_axi_wready` AND `mem_axi_wvalid`
3. **Hold:** otherwise the flag keeps its value.

The clear condition applies to all three flags together and overrides a handshake in the same cycle.

### Timing

- A request raises the relevant valid outputs in the same cycle, provided the corresponding ack flags are 0.
- After an address or data handshake at an edge (with no clear condition), that valid output is low from the next cycle on. It stays low until the flag is cleared.
- AW and W are tracked independently. They may be accepted in either order or in the same cycle.
- Completion is zero-latency: `mem_ready` and `mem_rdata` follow the B/R inputs combinationally.
- The flags are **not** cleared at the edge where `mem_valid` and `mem_ready` are both 1. That edge only sets `xfer_done`. The clear happens at the following non-reset edge, when the old `xfer_done` is 1, or earlier if `mem_valid` is 0.
- So if `mem_valid` stays high for a back-to-back request, in the first cycle after completion the old flags still suppress the valid outputs. In the cycle after that they are cleared.

### Corner cases

- In the cycle where `xfer_done` is 1, valid outputs whose flag is still 0 are asserted normally, and a handshake may occur. The flag nevertheless ends up 0 after the edge.
- `xfer_done` stays 1 on consecutive cycles if `mem_valid` and `mem_ready` remain high, which keeps the flags cleared.
- If `mem_wstrb` changes while `mem_valid` stays high, the direction of the outputs switches immediately. The flags of the other direction keep whatever they held, subject only to the rules above.
- `mem_axi_bvalid` completes a read, and `mem_axi_rvalid` completes a write. Both also set `xfer_done` if `mem_valid` is 1.
- With `mem_valid` 0, all of awvalid, arvalid, wvalid, bready and rready are 0. `mem_ready`, the address, data, strobe and prot outputs still follow their inputs.
- A reset in the middle of a transfer clears only `ack_aw`. After reset is released, a retained `ack_ar`, `ack_w` or `xfer_done` takes effect until the normal rules change it.

### Submodules

None. The module instantiates nothing.

### Where it is used

`design/picorv32.v`, module `picorv32_axi`, instantiates it once as `axi_adapter`. Every port is connected to a signal of the same name:

- `clk` and `resetn` are the wrapper's clock and reset, also fed to the CPU core `picorv32_core` (module `picorv32`).
- The `mem_axi_*` ports connect to the wrapper's AXI4-Lite master signals of the same names.
- The native signals `mem_valid`, `mem_instr`, `mem_addr`, `mem_wdata`, `mem_wstrb`, `mem_ready` and `mem_rdata` are the wrapper's internal link to the core's native memory interface. The core drives the request signals and consumes `mem_ready` and `mem_rdata`.

Grading drives all inputs randomly, so do not rely on the core or the AXI slave following any protocol.

---

## Files

Edit: `picorv32_axi_adapter.v`. Only these files are graded.
Read-only (restored before grading): `design/picorv32.v`.

## Interface of `picorv32_axi_adapter`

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
| `mem_valid` | in | 1 |  |
| `mem_instr` | in | 1 |  |
| `mem_addr` | in | 32 |  |
| `mem_wdata` | in | 32 |  |
| `mem_wstrb` | in | 4 |  |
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
| `mem_ready` | out | 1 | |
| `mem_rdata` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v picorv32_axi_adapter.v design/picorv32.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
