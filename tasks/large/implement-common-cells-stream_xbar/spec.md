# Implement `cc_stream_xbar` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_stream_xbar`, removed. `cc_stream_xbar.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_stream_xbar` is used and which submodules you can instantiate (`cc_rr_arb_tree_7180A_13301`, `cc_spill_register_08AA0_8E89D`, `cc_stream_demux`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `NumInp = 1`, `NumOut = 1`, `DataWidth = 1`, `OutSpillReg = 1'b0`, `ExtPrio = 1'b0`, `AxiVldRdy = 1'b1`, `LockIn = 1'b1`, `AxiVldMask = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cc_stream_xbar` specification

### Purpose

`cc_stream_xbar` is a fully connected valid/ready stream crossbar. Each of `NumInp` input streams selects one of `NumOut` outputs. Each output arbitrates round-robin among the inputs targeting it and forwards the winner's payload and input index, optionally through a spill register. It is built entirely from existing common_cells submodules and has no state or arbitration logic of its own.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `NumInp` | Number of input streams (> 0) | 1 |
| `NumOut` | Number of output streams (> 0) | 1 |
| `DataWidth` | Payload width in bits | 1 |
| `OutSpillReg` | 1 inserts a spill register on each output; 0 leaves it bypassed | 0 |
| `ExtPrio` | 1 makes the arbiters take priority from `rr_i` | 0 |
| `AxiVldRdy` | Strict AXI-style valid/ready; passed to the arbiters | 1 |
| `LockIn` | Arbiter holds its decision until granted; passed to the arbiters | 1 |
| `AxiVldMask` | Payload bits covered by stability assertions; no effect on logic | 1 |

The derived `SelWidth` and `IdxWidth` are both 1 in the graded configuration.

### Ports

All vectors are flat. Element k of a per-port field of width W occupies bits [k·W + W − 1 : k·W].

**Control**
- `clk_i`: rising-edge clock.
- `rst_ni`: asynchronous, active-low reset.
- `clr_i`: synchronous, active-high clear for arbiters and spill registers.
- `clr_arb_i`: synchronous clear for the arbiters only.
- `rr_i`: one `IdxWidth` external priority value per output, used only if `ExtPrio` is 1.

**Input side** (one element per input)
- `data_i`: payload.
- `sel_i`: target output number, `SelWidth` bits.
- `valid_i`: input offers a transfer.
- `ready_o`: input's transfer is accepted.

**Output side** (one element per output)
- `data_o`: payload.
- `idx_o`: number of the source input.
- `valid_o`: output offers a transfer.
- `ready_i`: downstream accepts.

### Structure and submodules

Reuse the three modules below. This reproduces the original behaviour, including for unusual encodings.

**1. `cc_stream_demux`, one per input i**
- Parameter: `NumOup` = `NumOut`.
- `inp_valid_i` = `valid_i[i]`.
- `inp_ready_o` drives `ready_o[i]`.
- `oup_sel_i` = element i of `sel_i`.
- `oup_valid_o` is a `NumOut`-bit vector of requests from input i, one per output.
- `oup_ready_i` is a `NumOut`-bit vector of grants returned to input i.

**2. Crossing wires**
- Request bit i at output j equals demux i's `oup_valid_o[j]`.
- Demux i's `oup_ready_i[j]` equals grant bit i from arbiter j.
- Every output's arbiter receives all of `data_i`, with input i in element i.

**3. `cc_rr_arb_tree_7180A_13301`, one per output j** (the sv2v-specialised name of `cc_rr_arb_tree`)

Parameters: `data_t_DataWidth` = `DataWidth`, `NumIn` = `NumInp`, and `ExtPrio`, `AxiVldRdy`, `LockIn` passed through.

| Arbiter port | Connection |
|---|---|
| `clk_i`, `rst_ni` | same-named top ports |
| `clr_i` | `clr_arb_i` OR `clr_i` |
| `rr_i` | element j of `rr_i` |
| `req_i` | the `NumInp` request bits for output j |
| `gnt_o` | the `NumInp` grant bits for output j |
| `data_i` | all `NumInp` payloads (`data_i`) |
| `req_o` | spill register j `valid_i` |
| `gnt_i` | spill register j `ready_o` |
| `data_o`, `idx_o` | data and index fields of the word entering spill register j |

**4. `cc_spill_register_08AA0_8E89D`, one per output j** (the sv2v-specialised name of `cc_spill_register`)

Parameters: `data_t_DataWidth` = `DataWidth`, `data_t_IdxWidth` = `IdxWidth`, `Bypass` = NOT `OutSpillReg`.

- The payload word is `DataWidth` + `IdxWidth` bits. Data is in the upper `DataWidth` bits and index in the lower `IdxWidth` bits.
- `clk_i` and `rst_ni` connect to the top ports.
- `clr_i` connects to top `clr_i` only, **not** `clr_arb_i`.
- `valid_i`, `ready_o` and `data_i` face arbiter j as described above.
- `valid_o` drives `valid_o[j]`, and `ready_i` comes from `ready_i[j]`.
- The upper field of its `data_o` drives element j of `data_o`, and the lower field drives element j of `idx_o`.

`data_o` and `idx_o` are declared `reg` in the header, so drive them from combinational procedural logic (or per-output procedural blocks). The other outputs are wires driven by the submodules.

### Behaviour in the graded configuration (1×1, no spill register)

The top module declares no registers. With one arbiter input and a bypassed spill register, the path is expected to be purely combinational. These expectations rest on the usual common_cells behaviour of the submodules; confirm them against the read-only sources.

| Output | `sel_i` = 0 (the only legal value) |
|---|---|
| `valid_o` | `valid_i` |
| `ready_o` | `ready_i` |
| `data_o` | `data_i`, regardless of `valid_i` |
| `idx_o` | constant 0 |

- `clk_i`, `rst_ni`, `clr_i`, `clr_arb_i` and `rr_i` are expected to have no visible effect. They must still be connected as above.
- `data_o` and `idx_o` do not depend on `sel_i`, `valid_i` or `ready_i`.
- Reset does not gate any output: during reset the same combinational relations hold.

### Timing

- With `OutSpillReg` = 0 there is zero latency. A transfer completes in any cycle where `valid_o[j]` and `ready_i[j]` are both high, and the corresponding input sees `ready_o` high in that same cycle.
- With `OutSpillReg` = 1, outputs pass through the spill register, and its latency and buffering apply.
- For `NumInp` > 1, arbitration priority and lock-in state live inside the arbiters.

### Corner cases

- **Out-of-range select** (`sel_i` ≥ `NumOut`, so `sel_i` = 1 in the graded configuration): this is illegal, but the random test drives it. The top module must not mask, clamp or decode `sel_i` itself. Pass it straight to `cc_stream_demux`, whose indexing determines `valid_o` and `ready_o`. In that case do not assume the table above applies to those two outputs. `data_o` and `idx_o` are unaffected.
- **Protocol violations** (valid withdrawn, or data or select changing while stalled) need no special handling. Outputs follow the submodules.
- **Assertions** are not required for equivalence.
- **`AxiVldMask`** is not passed to any submodule.

### Where it is used

`cc_stream_xbar` is the top module of this design configuration. No module in the configuration instantiates it, so all its ports are primary I/O, driven in grading by unconstrained random stimulus. Reset is asserted for the first two cycles and then in about 2% of cycles.

---

## Files

Edit: `cc_stream_xbar.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_lzc.v`, `design/cc_rr_arb_tree_7180A_13301.v`, `design/cc_spill_register_08AA0_8E89D.v`, `design/cc_spill_register_flushable_2BB01_DDEE2.v`, `design/cc_stream_demux.v`.

## Interface of `cc_stream_xbar`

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

    iverilog -g2012 -s tb -o sim public_tb.v cc_stream_xbar.v design/cc_lzc.v design/cc_rr_arb_tree_7180A_13301.v design/cc_spill_register_08AA0_8E89D.v design/cc_spill_register_flushable_2BB01_DDEE2.v design/cc_stream_demux.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
