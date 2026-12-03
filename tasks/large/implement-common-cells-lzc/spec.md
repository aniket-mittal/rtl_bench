# Implement `cc_lzc` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_lzc`, removed. `cc_lzc.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_lzc` is used.

It is instantiated in `design/cc_id_queue.v` (module `cc_id_queue`).

Graded at parameter values: `Width = 1`, `Mode = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cc_lzc` is a purely combinational zero counter / priority encoder. It counts the trailing zeros (`Mode` = 0) or leading zeros (`Mode` = 1) of the input vector and flags an all-zero input. In the design it is used to find the index of a free slot in a bit vector. It has no clock, reset or state.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `Width` | Number of bits in `in_i` (at least 1). | 1 |
| `Mode` | 0 selects trailing-zero count (search from bit 0 upward). 1 selects leading-zero count (search from bit `Width-1` downward). | 1'b0 |

The derived localparam `CntWidth`, already in the header, is ceil(log2(`Width`)) for `Width` > 1, and 1 otherwise. At `Width` = 1 it is 1.

## Ports

- **Input:** `in_i` is the vector to be examined.
- **Outputs:**
  - `cnt_o` is the zero count, as an unsigned number.
  - `empty_o` indicates that `in_i` contains no set bit.

## Behaviour

Both outputs are combinational functions of `in_i` only.

### Degenerate case, `Width` = 1 (the graded configuration)

| `in_i[0]` | `cnt_o[0]` | `empty_o` |
|---|---|---|
| 0 | 1 | 1 |
| 1 | 0 | 0 |

So both `cnt_o` and `empty_o` equal the logical inverse of `in_i[0]`. `Mode` has no effect.

Note that for an all-zero input, `cnt_o` is **1** here. This does not follow the general-width rule below, which would suggest `Width-1` = 0. Do not tie `cnt_o` to zero.

### General case, `Width` > 1 (used by other instantiations; keep the module correct for it)

First define a search vector `v` of `Width` bits:

- `Mode` = 0: `v[i]` = `in_i[i]`.
- `Mode` = 1: `v[i]` = `in_i[Width-1-i]` (bit-reversed).

Then:

| Condition | `cnt_o` | `empty_o` |
|---|---|---|
| At least one bit of `in_i` is set | Smallest index `i` with `v[i]` = 1. This is the number of trailing zeros (`Mode` 0) or leading zeros (`Mode` 1) of `in_i`. Higher-priority bits are the lower indices of `v`; all later bits are ignored. | 0 |
| `in_i` is all zeros | `Width-1`, in both modes, including non-power-of-two widths | 1 |

`cnt_o` is `CntWidth` bits wide, and every value above fits in it. It never exceeds `Width-1` when `Width` > 1.

A balanced binary selection tree gives logarithmic depth, but any logically equivalent implementation is acceptable. Elaboration must be clean for `Width` = 1 as well as larger widths. Use a generate branch so that no zero-width or out-of-range selects are elaborated when `Width` = 1.

## Timing

There is zero latency: the outputs follow `in_i` in the same cycle. There are no handshakes, and nothing carries over between cycles. Clock and reset do not apply.

## Corner cases

- `Width` = 1: `cnt_o` = `empty_o` = NOT `in_i[0]`.
- `Width` > 1, all zeros: `empty_o` = 1 and `cnt_o` = `Width-1`. This is the same `cnt_o` as when only `v[Width-1]` is set, so `empty_o` is what distinguishes the two.
- `Width` > 1, all ones: `cnt_o` = 0 and `empty_o` = 0.
- There are no illegal or unused input encodings.

## Submodules

None. The module is self-contained.

## Where it is used

`design/cc_id_queue.v` (module `cc_id_queue`) has two instances, both with `Mode` = 0 and with `empty_o` left unconnected:

| Instance | `Width` | `in_i` | `cnt_o` |
|---|---|---|---|
| `i_ht_free_lzc` | `HtCapacity` | `head_tail_free`, a vector of free head/tail table entries | `head_tail_free_idx`, the lowest-indexed free entry |
| `i_ld_free_lzc` | `Capacity` | `linked_data_free`, one free bit per linked-data entry | `linked_data_free_idx`, the lowest-indexed free entry |

The parent derives its full and empty conditions directly from the free vectors, not from `empty_o`.

---

## Files

Edit: `cc_lzc.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_id_queue.v`, `design/cc_onehot_to_bin.v`.

## Interface of `cc_lzc`

| port | dir | width | note |
|---|---|---|---|
| `in_i` | in | 1 |  |
| `cnt_o` | out | 1 | |
| `empty_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_lzc.v design/cc_id_queue.v design/cc_onehot_to_bin.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
