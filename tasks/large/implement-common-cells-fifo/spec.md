# Implement `cc_fifo_599A2_361B4` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_fifo_599A2_361B4`, removed. `cc_fifo_599A2_361B4.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_fifo_599A2_361B4` is used.

It is instantiated in `design/cc_stream_fifo.v` (module `cc_stream_fifo`).

Graded at parameter values: `data_t_DataWidth = 9`, `FallThrough = 1'b1`, `DataWidth = 9`, `Depth = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cc_fifo_599A2_361B4` is a synchronous FIFO from common_cells (`cc_fifo`, converted by sv2v). It has full and empty flags, a fill count, an optional fall-through (zero-latency) path, a synchronous flush, and a synchronous clear that also zeroes storage. In this design it is the storage core of `cc_stream_fifo`.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `data_t_DataWidth` | 9 | Bit width of one data word (`data_i`, `data_o`, each storage entry). |
| `FallThrough` | 1 | When 1, a push into an empty FIFO is visible on the outputs in the same cycle. |
| `DataWidth` | 9 | Carried over from the original type default. The body does not need it. |
| `Depth` | 1 | Number of entries. |

With these values the derived `UsageWidth` is 1. The storage is exactly one 9-bit word, and the fill count is a single bit (0 or 1).

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk_i` | Rising-edge clock. |
| | `rst_ni` | Asynchronous, active-low reset. |
| Control | `clr_i` | Synchronous, active-high clear of the FIFO state **and** storage. |
| | `flush_i` | Synchronous, active-high flush of the FIFO state only. Storage is not cleared. |
| Status | `full_o` | FIFO is full. |
| | `empty_o` | No data is available to pop. |
| | `usage_o` | Registered fill count. |
| Write | `data_i`, `push_i` | Write data and push request. |
| Read | `data_o`, `pop_i` | Head or bypass data, and pop request. `data_o` is combinational, although declared `reg`. |

## Behaviour (graded configuration: Depth = 1, FallThrough = 1)

### State

| Register | Width | Reset value (`rst_ni` = 0, asynchronous) |
|---|---|---|
| `status_cnt_q` (fill count) | 1 | 0 |
| `mem_q` (the single stored word) | 9 | 0 |

The original also has 1-bit read and write pointers. With `Depth` = 1 they reset to 0 and can only ever be 0, so they have no observable effect and the single word is always the one addressed. Using the register names above is recommended, as it helps equivalence matching.

### Combinational outputs

These use the current state and current inputs. `clr_i` and `flush_i` have **no** combinational effect on any output.

| Output | Function |
|---|---|
| `usage_o` | `status_cnt_q` |
| `full_o` | 1 when `status_cnt_q` = 1. It does not depend on `pop_i`. |
| `empty_o` | 1 when `status_cnt_q` = 0 **and** `push_i` = 0. |
| `data_o` | `data_i` when `status_cnt_q` = 0 and `push_i` = 1. Otherwise `mem_q`. |

`data_o` does not depend on `pop_i`. When the FIFO is empty and there is no push, `data_o` still shows the stale contents of `mem_q`. It is not forced to zero.

### `status_cnt_q` update at the rising clock edge

In priority order:

1. `rst_ni` = 0: 0 (asynchronous).
2. Else if `clr_i` or `flush_i`: 0.
3. Else according to this table:

| `status_cnt_q` | `push_i` | `pop_i` | Next value | Note |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | idle |
| 0 | 0 | 1 | 0 | pop while empty is ignored |
| 0 | 1 | 0 | 1 | word is stored |
| 0 | 1 | 1 | 0 | fall-through: word passes straight through |
| 1 | 0 | 0 | 1 | hold |
| 1 | 1 | 0 | 1 | push while full is ignored |
| 1 | 0 | 1 | 0 | pop |
| 1 | 1 | 1 | 0 | pop happens, push is rejected because full |

### `mem_q` update at the rising clock edge

In priority order:

1. `rst_ni` = 0: 0 (asynchronous).
2. Else if `clr_i` = 1: 0.
3. Else if `push_i` = 1 and `status_cnt_q` = 0 (that is, a push while not full): load `data_i`.
4. Else: hold.

Points that are easy to get wrong:

- The write in rule 3 happens **even during a simultaneous push and pop on an empty FIFO**. The count stays 0, but `mem_q` captures `data_i`, and this is visible on `data_o` in later cycles.
- `flush_i` does **not** clear or block `mem_q`. A push with `flush_i` = 1, `clr_i` = 0 and count 0 still writes `data_i`, while the count stays 0.
- A pop never modifies `mem_q`.
- A push while full never overwrites `mem_q`, even if `pop_i` is also 1.

## Timing

- **Fall-through:** a push into an empty FIFO makes `empty_o` = 0 and `data_o` = `data_i` in the same cycle. If it is not popped in that cycle, the next cycle has `usage_o` = 1, `full_o` = 1, `empty_o` = 0 and `data_o` equal to the stored word.
- **Pop of a stored word:** in the following cycle `usage_o` = 0 and `full_o` = 0. `empty_o` = `~push_i`. A new push is accepted in that cycle at the earliest, not in the pop cycle.
- **Clear and flush:** they take effect on the next cycle. Outputs in the asserting cycle still reflect the old state and current inputs.
- **During reset:** `usage_o` = 0, `full_o` = 0, `empty_o` = `~push_i`, and `data_o` = `data_i` if `push_i`, else 0.

## General parameter behaviour (not graded, for completeness)

- Storage has max(`Depth`, 1) entries. The pointers are idx_width(`Depth`) bits, advance on each accepted push or pop, and wrap to 0 after the last entry. Both are cleared by reset, `clr_i` or `flush_i`.
- An accepted push is `push_i` & ~`full_o`. An accepted pop is `pop_i` & ~`empty_o`. The count increments, decrements, or holds when both occur.
- `full_o` means count = `Depth`. `empty_o` means count = 0, and is suppressed by `push_i` when `FallThrough` = 1.
- With `FallThrough` = 1, count 0 and `push_i`, `data_o` = `data_i`. If `pop_i` is also set, the count and pointers hold, while storage is still written.
- With `FallThrough` = 0, `data_o` is always the entry at the read pointer (for `Depth` > 0).
- With `Depth` = 0, `empty_o` = `~push_i`, `full_o` = `~pop_i`, and `data_o` follows `data_i`.

## Corner cases

- Illegal requests (push when full, pop when empty) must behave as in the tables above. The original's assertions are not part of the converted module and need not be reproduced.
- Reset overrides everything, and `clr_i` and `flush_i` override any push or pop for the count. `clr_i` together with `flush_i` behaves as `clr_i`.

## Submodules

None. All logic, including the flip-flops, is local to the module.

## Where it is used

`design/cc_stream_fifo.v` (module `cc_stream_fifo`) instantiates it as `fifo_i`:

- `data_t_DataWidth` and `DataWidth` are both set to the wrapper's `DataWidth`. `FallThrough` and `Depth` are passed through.
- `clk_i`, `rst_ni`, `clr_i`, `flush_i`, `data_i`, `data_o` and `usage_o` connect directly to the wrapper signals of the same names.
- `push_i` and `pop_i` are driven by the wrapper's internal `push` and `pop`. `full_o` and `empty_o` drive its internal `full` and `empty`.
- The definitions of those internal signals were not in the excerpt used for this specification. In a stream wrapper they are expected to form valid/ready handshakes, so check the file for the exact expressions. The module must not assume any such gating, because it is graded with unconstrained inputs.

---

## Files

Edit: `cc_fifo_599A2_361B4.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_fifo.v`, `design/cc_fifo_88853_0873C.v`, `design/cc_mem_to_banks_detailed.v`, `design/cc_stream_fifo.v`, `design/cc_stream_fifo_2084E_2BA2C.v`.

## Interface of `cc_fifo_599A2_361B4`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `flush_i` | in | 1 |  |
| `data_i` | in | 9 |  |
| `push_i` | in | 1 |  |
| `pop_i` | in | 1 |  |
| `full_o` | out | 1 | |
| `empty_o` | out | 1 | |
| `usage_o` | out | 1 | |
| `data_o` | out | 9 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_fifo_599A2_361B4.v design/cc_fifo.v design/cc_fifo_88853_0873C.v design/cc_mem_to_banks_detailed.v design/cc_stream_fifo.v design/cc_stream_fifo_2084E_2BA2C.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
