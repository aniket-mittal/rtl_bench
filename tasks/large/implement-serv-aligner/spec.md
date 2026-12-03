# Implement `serv_aligner` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_aligner`, removed. `serv_aligner.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_aligner` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

## Purpose

`serv_aligner` sits on the SERV instruction-fetch path, between the core's instruction bus and the external (memory-side) instruction bus. It lets the core fetch a 32-bit instruction word starting at a halfword-aligned address (address bit 1 set), as happens when compressed instructions are in use. The memory side returns 32-bit words, so such a fetch takes two memory transactions:

1. The first returns the word at the requested address. Its upper halfword is saved.
2. The second reads the address plus 4. Its lower halfword is joined with the saved halfword and returned to the core.

Fetches with address bit 1 clear pass straight through.

## Parameters

None. The module has no parameters.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk` | Clock. All state updates on the rising edge. |
| | `rst` | Synchronous, active-high reset. |
| Core side | `i_ibus_adr` | Fetch address from the core. Only bit 1 affects control. All 32 bits feed the memory address. |
| | `i_ibus_cyc` | Fetch request (bus cycle active) from the core. |
| | `o_ibus_rdt` | Instruction word returned to the core. |
| | `o_ibus_ack` | Acknowledge to the core: `o_ibus_rdt` holds the complete requested word. |
| Memory side | `o_wb_ibus_adr` | Fetch address to memory. |
| | `o_wb_ibus_cyc` | Fetch request to memory. |
| | `i_wb_ibus_rdt` | Read data from memory. |
| | `i_wb_ibus_ack` | Acknowledge from memory. |

## Behaviour

### State

There are two registers. Using these names is recommended, as it helps the formal equivalence check match state.

**`ctrl_misal` (1 bit)** indicates that the second transaction of a misaligned fetch is in progress. At each rising edge of `clk`, in priority order:

1. If `rst` is 1, it becomes 0.
2. Otherwise, if `i_wb_ibus_ack` is 1 and `i_ibus_adr[1]` is 1, it inverts.
3. Otherwise, it holds.

**`lower_hw` (16 bits)** is the saved halfword. At each rising edge of `clk`:

- If `i_wb_ibus_ack` is 1, it loads `i_wb_ibus_rdt[31:16]`.
- Otherwise, it holds.

It has **no reset and no initial value**. It loads on every acknowledged edge, regardless of `rst`, `ctrl_misal`, `i_ibus_adr` or `i_ibus_cyc`. This includes edges where reset is asserted.

Neither register's update depends on `i_ibus_cyc`.

### Outputs

All four outputs are purely combinational functions of the current inputs and current register values. None is registered, and `rst` does not gate any of them directly.

| Output | When `ctrl_misal` = 0 | When `ctrl_misal` = 1 |
|---|---|---|
| `o_wb_ibus_adr` | `i_ibus_adr` | `i_ibus_adr` + 4, modulo 2^32 |
| `o_ibus_rdt` | `i_wb_ibus_rdt` | bits [31:16] = `i_wb_ibus_rdt[15:0]`; bits [15:0] = `lower_hw` |
| `o_ibus_ack` | `i_wb_ibus_ack` AND NOT `i_ibus_adr[1]` | `i_wb_ibus_ack` |

`o_wb_ibus_cyc` always equals `i_ibus_cyc`.

The address addition is a full 32-bit add of the constant 4 with carry propagation. Bits [1:0] are unchanged and are not forced to zero. The carry out of bit 31 is discarded.

## Timing

**Aligned fetch** (`i_ibus_adr[1]` = 0, `ctrl_misal` = 0): there is zero added latency. The memory acknowledge and data reach the core in the same cycle. `ctrl_misal` stays 0, and `lower_hw` still captures the upper halfword.

**Misaligned fetch** (`i_ibus_adr[1]` = 1, starting with `ctrl_misal` = 0):

1. While waiting, the memory address equals `i_ibus_adr`.
2. In the cycle of the first memory acknowledge, `o_ibus_ack` is 0, so the core sees nothing. At the closing edge, `lower_hw` captures the upper halfword and `ctrl_misal` becomes 1.
3. From the next cycle, the memory address is `i_ibus_adr` + 4. `o_wb_ibus_cyc` still just follows `i_ibus_cyc`; the module does not drop or pulse it between the two transactions.
4. In the cycle of the second acknowledge, `o_ibus_ack` is 1 and `o_ibus_rdt` is the joined word, using the `lower_hw` value held before this edge. At the closing edge, `ctrl_misal` returns to 0 if `i_ibus_adr[1]` is still 1. `lower_hw` also loads the new upper halfword.

Each cycle in which `i_wb_ibus_ack` is high counts as a separate acknowledge. Two consecutive high cycles with `i_ibus_adr[1]` = 1 therefore complete both phases back to back.

## Corner cases

These all follow from the rules above and must be preserved, since every input is randomized each cycle:

- An acknowledge while `i_ibus_cyc` = 0 is treated like any other. It updates both registers as described and can assert `o_ibus_ack`.
- If `i_ibus_adr[1]` is 0 while `ctrl_misal` = 1 (the address changed mid-sequence), `ctrl_misal` stays 1, even through acknowledges. The memory address remains `i_ibus_adr` + 4, the data remains the joined form, and `o_ibus_ack` follows `i_wb_ibus_ack`. It clears only on reset, or on an acknowledged edge with `i_ibus_adr[1]` = 1.
- `i_ibus_adr[0]` has no effect on control. It only passes through the address path.
- During a cycle with `rst` = 1, the outputs still reflect the current `ctrl_misal`. The clear takes effect after the edge.
- If reset coincides with a misaligned acknowledge, reset wins for `ctrl_misal`, while `lower_hw` still loads.

## Submodules

None.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it as `align`, in the generate branch that enables alignment support (the alternative branch, `gen_no_align`, wires the two buses straight through).

| Port | Connected to in `serv_top` |
|---|---|
| `clk` | `clk` |
| `rst` | `i_rst` |
| `i_ibus_adr` | `wb_ibus_adr` (core-internal fetch address) |
| `i_ibus_cyc` | `wb_ibus_cyc` (core-internal fetch request) |
| `o_ibus_rdt` | `wb_ibus_rdt` (core-internal instruction data; feeds `serv_compdec` when `COMPRESSED` is enabled, otherwise used directly) |
| `o_ibus_ack` | `wb_ibus_ack` (core-internal fetch acknowledge; also goes to `serv_compdec` when present) |
| `o_wb_ibus_adr` | top-level output `o_ibus_adr` |
| `o_wb_ibus_cyc` | top-level output `o_ibus_cyc` |
| `i_wb_ibus_rdt` | top-level input `i_ibus_rdt` |
| `i_wb_ibus_ack` | top-level input `i_ibus_ack` |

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
