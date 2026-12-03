# Implement `cc_stream_omega_net` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_stream_omega_net`, removed. `cc_stream_omega_net.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_stream_omega_net` is used and which submodules you can instantiate (`cc_stream_xbar_C7377_AA1FF`, `cc_stream_xbar_D8B66_0C25E`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `NumInp = 1`, `NumOut = 1`, `Radix = 2`, `DataWidth = 1`, `SpillReg = 1'b0`, `ExtPrio = 1'b0`, `AxiVldRdy = 1'b1`, `LockIn = 1'b1`, `AxiVldMask = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cc_stream_omega_net` is a valid/ready stream interconnect. It routes each of `NumInp` input streams to one of `NumOut` output streams, chosen per input by `sel_i`. Large configurations use a multi-stage omega (perfect-shuffle) network of `Radix × Radix` crossbars. When `NumInp <= Radix` and `NumOut <= Radix`, the whole module is a single instance of the library stream crossbar (`cc_stream_xbar`). **The graded configuration is this degenerate case.**

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `NumInp` | Number of input streams | 1 |
| `NumOut` | Number of output streams | 1 |
| `Radix` | Port count of each switching element (power of two) | 2 |
| `DataWidth` | Payload width | 1 |
| `SpillReg` | Adds a spill register at each crossbar output | 0 |
| `ExtPrio` | Arbiter priority is taken from `rr_i` | 0 |
| `AxiVldRdy` | Strict AXI-style valid/ready rules (passed to the crossbar) | 1 |
| `LockIn` | Arbiter holds its decision until the handshake completes | 1 |
| `AxiVldMask` | Payload bits covered by stability assertions only; no effect on hardware | 1 |

The derived widths `SelWidth` and `IdxWidth` are both 1 in the graded configuration.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and control | `clk_i`, `rst_ni`, `clr_i`, `clr_arb_i` | Rising-edge clock, asynchronous active-low reset, synchronous active-high clear, synchronous arbiter-state clear |
| External priority | `rr_i` | Per-output priority index, meaningful only with `ExtPrio` = 1 |
| Input streams | `data_i`, `sel_i`, `valid_i`, `ready_o` | Per-input payload, destination output number, valid, ready |
| Output streams | `data_o`, `idx_o`, `valid_o`, `ready_i` | Per-output payload, source input number, valid, downstream ready |

Packed vectors place element 0 in the least significant bits.

## Submodules and required structure

In the graded configuration (and whenever both port counts are `<= Radix`), instantiate exactly one stream crossbar and nothing else. In the sv2v-converted design, the variant used here is named `cc_stream_xbar_C7377_AA1FF` (source module `cc_stream_xbar`).

| Crossbar parameter | Value |
|---|---|
| `payload_t_DataWidth` | `DataWidth` |
| `NumInp` | `NumInp` |
| `NumOut` | `NumOut` |
| `OutSpillReg` | `SpillReg` |
| `ExtPrio` | `ExtPrio` |
| `AxiVldRdy` | `AxiVldRdy` |
| `LockIn` | `LockIn` |

`AxiVldMask` is not passed down. Every crossbar port connects directly to the identically named top-level port: `clk_i`, `rst_ni`, `clr_i`, `clr_arb_i`, `rr_i`, `data_i`, `sel_i`, `valid_i`, `ready_o`, `data_o`, `idx_o`, `valid_o`, `ready_i`. Add no extra gating, registering or defaulting around it.

Reusing this instance is the required way to get equivalence, including for the illegal selection value described below. Do not replace it with hand-written assignments.

## Behaviour in the graded configuration

Note: the crossbar's source was not inspected while writing this section. The values below are the expected library behaviour. The instance and its connections above are authoritative, and the crossbar source in the read-only files settles any detail.

There is one input and one output, with no arbitration choice and no output register. The path is purely combinational.

| `sel_i` | `valid_o` | `ready_o` | `data_o` | `idx_o` |
|---|---|---|---|---|
| 0 (legal) | `valid_i` | `ready_i` | `data_i` | 0 |
| 1 (illegal: no output 1) | expected 0 | out-of-range select of the one-bit ready vector; determined by the crossbar's internal demultiplexer | expected `data_i` | expected 0 |

- `data_o` does not depend on `valid_i` or `ready_i`; it is not zeroed when idle.
- `idx_o` is constant 0, since there is only one source.
- `rr_i`, `clr_arb_i`, `clr_i`, `clk_i` and `rst_ni` are expected to have no observable effect, because a one-input arbiter and a bypassed spill register hold no state. They must still be connected to the instance.
- Reset forces no output value. During reset the outputs keep following the inputs combinationally.

## Timing

- Latency is zero cycles from input to output.
- A transfer occurs in a cycle where `valid_i` and `ready_o` are both high; with `sel_i` = 0 this is the same cycle as the output transfer (`valid_o` and `ready_i`).
- Nothing is remembered between cycles.

## Corner cases

- Random stimulus violates the stream protocol (valid withdrawn before ready, payload or select changing while stalled). The outputs simply follow the current inputs; `LockIn` and `AxiVldRdy` add no visible memory here.
- `sel_i` = 1 occurs in random stimulus and in formal checking. It is covered only by reusing the crossbar unchanged.
- `clr_i` or `clr_arb_i` asserted during an active transfer does not block or alter it.
- Simulation-only messages and assertions are not part of the graded behaviour.

## General multi-stage case (not graded)

This applies when either port count exceeds `Radix`.

- **Sizing:** `NumLanes` is `Radix` raised to ceil(clog2(max(`NumInp`, `NumOut`)) / clog2(`Radix`)). `NumLevels` is ceil(clog2(`NumLanes`) / clog2(`Radix`)). Each level has `NumLanes / Radix` crossbars of size `Radix × Radix`.
- **Internal payload:** from MSB to LSB, destination (clog2(`NumLanes`) bits, resized from `sel_i`), data (`DataWidth`), source index (`IdxWidth`).
- **Input mapping:** input n enters level-0 lane L = `NumLanes` − 1 − n. Lane L maps to router L mod `NumRouters`, port L / `NumRouters`, where `NumRouters = NumLanes / Radix`. Unused lanes have zero payload and valid.
- **Between levels:** output port k of router j forms lane L = `Radix`·j + k, which feeds the next level using the same router/port mapping. Valid and data travel forward; ready travels backward.
- **Routing:** level i selects with the clog2(`Radix`) destination bits starting at bit clog2(`Radix`)·(`NumLevels` − 1 − i).
- **Internal crossbars:** they use `OutSpillReg` = `SpillReg`, `ExtPrio` = 0, `rr_i` = 0, the given `AxiVldRdy` and `LockIn`, and common clock, reset and clear signals. Their `idx_o` is unused.
- **Outputs:** output n is last-level router n / `Radix`, port n mod `Radix`. It delivers the data and source-index fields. Unused last-level lanes have ready tied to 0.

## Where it is used

`cc_stream_omega_net` is the top module of this design configuration and has no instantiating parent. All its inputs, including reset, are driven directly by the verification environment.

---

## Files

Edit: `cc_stream_omega_net.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_lzc.v`, `design/cc_rr_arb_tree_4C80B_73486.v`, `design/cc_rr_arb_tree_4E5FA_D4979.v`, `design/cc_spill_register_35DD6_DA6AD.v`, `design/cc_spill_register_50665_B4A32.v`, `design/cc_spill_register_flushable_F3515_B5F0A.v`, `design/cc_spill_register_flushable_FD9DE_16571.v`, `design/cc_stream_demux.v`, `design/cc_stream_xbar_C7377_AA1FF.v`, `design/cc_stream_xbar_D8B66_0C25E.v`.

## Interface of `cc_stream_omega_net`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `clr_arb_i` | in | 1 |  |
| `rr_i` | in | 1 |  |
| `data_i` | in | 1 |  |
| `sel_i` | in | 1 |  |
| `valid_i` | in | 1 |  |
| `ready_i` | in | 1 |  |
| `ready_o` | out | 1 | |
| `data_o` | out | 1 | |
| `idx_o` | out | 1 | |
| `valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_stream_omega_net.v design/cc_lzc.v design/cc_rr_arb_tree_4C80B_73486.v design/cc_rr_arb_tree_4E5FA_D4979.v design/cc_spill_register_35DD6_DA6AD.v design/cc_spill_register_50665_B4A32.v design/cc_spill_register_flushable_F3515_B5F0A.v design/cc_spill_register_flushable_FD9DE_16571.v design/cc_stream_demux.v design/cc_stream_xbar_C7377_AA1FF.v design/cc_stream_xbar_D8B66_0C25E.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
