# Implement `serv_aligner` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_aligner`, removed. `serv_aligner.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_aligner` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

## Purpose

`serv_aligner` sits on SERV's instruction-fetch bus, between the core and instruction memory. It lets the core fetch a 32-bit instruction word starting at a halfword boundary (`i_ibus_adr[1]` = 1), as happens with compressed instructions. Memory supplies 32-bit words, so such a fetch takes two memory acknowledges:

1. The first returns the word containing the instruction's lower half. It is not acknowledged to the core.
2. The second reads the address 4 higher. The core is then acknowledged with a word assembled from both reads.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock/reset | `clk` | in | Rising-edge clock |
| | `rst` | in | Synchronous, active-high reset |
| Core side | `i_ibus_adr` | in | Fetch byte address from the core |
| | `i_ibus_cyc` | in | Core's fetch request |
| | `o_ibus_rdt` | out | Instruction word to the core |
| | `o_ibus_ack` | out | Fetch acknowledge to the core |
| Memory side | `o_wb_ibus_adr` | out | Address to memory |
| | `o_wb_ibus_cyc` | out | Request to memory |
| | `i_wb_ibus_rdt` | in | Read data from memory |
| | `i_wb_ibus_ack` | in | Acknowledge from memory |

## Behaviour and timing contract

### History that affects the outputs

A **crossing edge** is a rising edge of `clk` at which `rst` = 0, `i_wb_ibus_ack` = 1 and `i_ibus_adr[1]` = 1.

In any cycle, the aligner is **completing a split fetch** if an odd number of crossing edges has occurred since the most recent rising edge with `rst` = 1. Otherwise (an even number, including zero) it is not. So each crossing edge flips this condition, and a reset edge clears it. Nothing else changes it.

The **saved halfword** is the value `i_wb_ibus_rdt[31:16]` had at the most recent rising edge where `i_wb_ibus_ack` = 1. This applies to every such edge, whatever the values of `rst`, `i_ibus_cyc` and `i_ibus_adr`. At edges without `i_wb_ibus_ack`, it is unchanged. Reset does not clear it.

### Outputs

| Output | Not completing a split fetch | Completing a split fetch |
|---|---|---|
| `o_wb_ibus_adr` | `i_ibus_adr` | `i_ibus_adr` + 4 |
| `o_wb_ibus_cyc` | `i_ibus_cyc` | `i_ibus_cyc` |
| `o_ibus_ack` | `i_wb_ibus_ack` AND NOT `i_ibus_adr[1]` | `i_wb_ibus_ack` |
| `o_ibus_rdt` | `i_wb_ibus_rdt` | bits [31:16] = current `i_wb_ibus_rdt[15:0]`; bits [15:0] = saved halfword |

### Timing

- All outputs respond combinationally, in the same cycle, to the current inputs shown in the table. There is no added latency on request, address, acknowledge or data.
- The split-fetch condition and the saved halfword change only at rising edges. An acknowledge therefore affects them from the following cycle. In the acknowledge cycle itself, outputs use the earlier history.
- An aligned fetch completes on one memory acknowledge. A halfword-offset fetch completes on the second: the first has `o_ibus_ack` = 0, and the second has `o_ibus_ack` = 1.
- Any number of cycles may separate the two acknowledges. Back-to-back acknowledges in consecutive cycles are also valid.
- No output is registered, held or forced to zero when idle.

### Reset

- Reset is synchronous. In a cycle where `rst` is first asserted, outputs still reflect the earlier history. From the cycle after a reset edge, the aligner is not completing a split fetch.
- `rst` does not directly gate any output. During reset, all outputs still follow the table.
- If a reset edge also satisfies the other crossing-edge conditions, reset wins. The saved halfword is still updated by that acknowledge.

## Port encodings and arithmetic

- There are no opcodes or command fields.
- Only `i_ibus_adr[1]` influences the acknowledge and split-fetch behaviour. `i_ibus_adr[0]` has no control effect.
- The +4 is an unsigned 32-bit addition that wraps modulo 2^32 (for example, 0xFFFFFFFE becomes 0x00000002). Bits [1:0] pass through unchanged. The address is not forced to word alignment.

## Corner cases

- `i_ibus_cyc` affects only `o_wb_ibus_cyc`. A memory acknowledge with `i_ibus_cyc` = 0 still passes to `o_ibus_ack` as tabulated, updates the saved halfword, and can form a crossing edge.
- The address is not latched or checked for stability between the two reads. `o_wb_ibus_adr` always derives from the current `i_ibus_adr`.
- While completing a split fetch, `o_ibus_ack` follows `i_wb_ibus_ack` even if `i_ibus_adr[1]` is now 0. An acknowledge with `i_ibus_adr[1]` = 0 does not end the condition: the next cycle is still completing a split fetch. It does replace the saved halfword.
- Deasserting `i_ibus_cyc` does not abort a split fetch. Only a further crossing edge or reset ends it.
- The saved halfword is only visible while completing a split fetch, which always follows at least one acknowledge.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it as `align`, in the generate branch used when instruction alignment support is enabled. Otherwise the bus signals are wired straight through.

| Aligner port | Connection in `serv_top` |
|---|---|
| `rst` | `i_rst` |
| `i_ibus_adr`, `i_ibus_cyc` | `wb_ibus_adr`, `wb_ibus_cyc`, the core's fetch address and request |
| `o_ibus_rdt`, `o_ibus_ack` | `wb_ibus_rdt`, `wb_ibus_ack`, consumed by the core, including the compressed-instruction decoder when enabled |
| `o_wb_ibus_adr`, `o_wb_ibus_cyc` | top-level `o_ibus_adr`, `o_ibus_cyc` |
| `i_wb_ibus_rdt`, `i_wb_ibus_ack` | top-level `i_ibus_rdt`, `i_ibus_ack`, driven by the external instruction bus or arbiter |

---

## Files

Edit: `serv_aligner.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_aligner`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `i_ibus_adr` | in | 32 |  |
| `i_ibus_cyc` | in | 1 |  |
| `i_wb_ibus_rdt` | in | 32 |  |
| `i_wb_ibus_ack` | in | 1 |  |
| `o_ibus_rdt` | out | 32 | |
| `o_ibus_ack` | out | 1 | |
| `o_wb_ibus_adr` | out | 32 | |
| `o_wb_ibus_cyc` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
