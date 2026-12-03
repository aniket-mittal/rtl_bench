# Implement `picorv32_axi_adapter` in picorv32

This folder holds a large design, YosysHQ/picorv32 (https://github.com/YosysHQ/picorv32), with the body of one module, `picorv32_axi_adapter`, removed. `picorv32_axi_adapter.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `picorv32_axi_adapter` is used. You may instantiate modules from `design/`.

It is instantiated in `design/picorv32.v` (module `picorv32_axi`).

## Purpose

`picorv32_axi_adapter` bridges the PicoRV32 native memory interface (a valid/ready request with address, write data and byte strobes) to an AXI4-Lite master. A native request with nonzero `mem_wstrb` is a write (AW, W and B channels). A request with `mem_wstrb` equal to 0 is a read (AR and R channels).

## Parameters

The module has no parameters.

## Ports

- `clk`, `resetn`: clock (rising edge) and synchronous, active-low reset.
- `mem_valid`, `mem_instr`, `mem_addr`, `mem_wdata`, `mem_wstrb`: native request from the core. `mem_instr` marks an instruction fetch.
- `mem_ready`, `mem_rdata`: native completion and read data.
- `mem_axi_aw*`: write address channel.
- `mem_axi_w*`: write data channel.
- `mem_axi_bvalid`, `mem_axi_bready`: write response channel.
- `mem_axi_ar*`: read address channel.
- `mem_axi_rvalid`, `mem_axi_rready`, `mem_axi_rdata`: read data channel.

## Behaviour and timing contract

### Purely combinational outputs

These have zero latency, are never gated by `resetn`, and are driven even when nothing is valid.

| Output | Value |
|---|---|
| `mem_axi_awaddr`, `mem_axi_araddr` | `mem_addr` |
| `mem_axi_wdata` | `mem_wdata` |
| `mem_axi_wstrb` | `mem_wstrb` |
| `mem_axi_awprot` | always 3'b000 |
| `mem_axi_arprot` | 3'b100 if `mem_instr` is 1, else 3'b000 (regardless of read/write or valid) |
| `mem_ready` | `mem_axi_bvalid` OR `mem_axi_rvalid` (regardless of `mem_valid`, `mem_wstrb` or reset) |
| `mem_rdata` | `mem_axi_rdata` |
| `mem_axi_bready` | `mem_valid` AND (`mem_wstrb` != 0) |
| `mem_axi_rready` | `mem_valid` AND (`mem_wstrb` == 0) |

### Address and data valids

Each of these is its combinational request condition, further forced to 0 while that channel is "already accepted".

| Output | Request condition |
|---|---|
| `mem_axi_awvalid` | `mem_valid` AND (`mem_wstrb` != 0) |
| `mem_axi_wvalid` | `mem_valid` AND (`mem_wstrb` != 0) |
| `mem_axi_arvalid` | `mem_valid` AND (`mem_wstrb` == 0) |

The "already accepted" status changes only at rising edges. It is tracked independently for AW, W and AR. It is defined by these port events:

- **Handshake edge** (per channel): a rising edge with `resetn` = 1 where that channel's valid output and its ready input are both 1.
- **Completion edge**: a rising edge with `resetn` = 1, `mem_valid` = 1 and `mem_ready` = 1.
- **Release edge**: a rising edge with `resetn` = 1 where either `mem_valid` = 0, or the most recent *earlier* rising edge that had `resetn` = 1 was a completion edge. Any intervening reset edges are skipped when finding that earlier edge.

A channel is "already accepted" in a cycle if it had a handshake edge in the past and there has been no release edge for it at or after that handshake edge. Consequently:

- After a handshake, the valid drops in the next cycle. It stays low while the request is held, until a release.
- Release has priority. A handshake on a release edge is not remembered, so the valid may stay high in the next cycle.
- A completion does not release at its own edge. It releases at the next edge with `resetn` = 1. In the cycle right after completion, an accepted channel is therefore still suppressed, even if `mem_valid` stays high with a new request. From the following cycle it can assert again.
- That next edge releases regardless of the values of `mem_valid`, `mem_ready` or the ready inputs at that edge.
- Completion edges on consecutive cycles make each following edge a release edge.

### Reset

Reset is not uniform across the channels.

- A rising edge with `resetn` = 0 clears the "already accepted" status of **AW only**.
- The status of **W and AR is retained unchanged through reset**.
- The memory of whether the last `resetn` = 1 edge was a completion edge is also retained through reset. It takes effect at the first edge after reset is released.
- No handshakes or completions are recorded on reset edges.
- No output is forced to a value during reset. The valids still follow their request conditions and the current status.

At power-up, take all three channels as not accepted, with no prior completion.

## Port encodings

- `mem_wstrb`: 4'b0000 means read. All 15 other values mean write and are passed through unchanged, including non-contiguous patterns.
- `prot`: bit 2 is the instruction-access flag; bits 1:0 are always 0.

## Corner cases

- The adapter does not require AW or W to have been accepted before `mem_axi_bvalid` completes a request, nor AR before `mem_axi_rvalid`.
- `mem_axi_rvalid` during a write, or `mem_axi_bvalid` during a read, still raises `mem_ready` and counts toward a completion edge.
- `mem_axi_bvalid` and `mem_axi_rvalid` together simply give `mem_ready` = 1.
- Changing `mem_wstrb` or `mem_addr` while `mem_valid` stays high releases nothing. For example, after AR is accepted, switching to a write can assert AW and W (if they are not already accepted). Switching back keeps AR suppressed.
- AW and W may be accepted on the same edge or on different edges, in either order.
- `mem_valid` = 0 forces all valids and `bready`/`rready` to 0 immediately. It releases all channels only at an edge with `resetn` = 1.

## Where it is used

`design/picorv32.v`, module `picorv32_axi`, instantiates it as the bridge between the `picorv32` core and the top-level AXI4-Lite ports. The core drives `mem_valid`, `mem_instr`, `mem_addr`, `mem_wdata` and `mem_wstrb`. The AXI ready, valid and `mem_axi_rdata` inputs come from the top-level ports of `picorv32_axi`, as do `clk` and `resetn`.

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
