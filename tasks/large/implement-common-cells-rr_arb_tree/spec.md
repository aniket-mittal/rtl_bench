# Implement `cc_rr_arb_tree_7180A_13301` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_rr_arb_tree_7180A_13301`, removed. `cc_rr_arb_tree_7180A_13301.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_rr_arb_tree_7180A_13301` is used and which submodules you can instantiate (`cc_lzc`).

It is instantiated in `design/cc_stream_xbar.v` (module `cc_stream_xbar`).

Graded at parameter values: `data_t_DataWidth = 1`, `NumIn = 1`, `DataWidth = 32`, `ExtPrio = 1'b0`, `AxiVldRdy = 1'b1`, `LockIn = 1'b1`, `FairArb = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Specification: `cc_rr_arb_tree_7180A_13301`

### Purpose

This is an N-to-1 round-robin arbiter with a payload multiplexer, built as a binary tree. It takes `NumIn` requesters, each with a payload. It forwards one request, its payload and its index downstream, and routes the downstream grant back to the selected input. In the design it is the per-output arbiter of a stream crossbar. It is the sv2v conversion of `cc_rr_arb_tree` (source `src/cc_rr_arb_tree.sv`), with the payload type flattened to a vector of `data_t_DataWidth` bits.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `data_t_DataWidth` | Payload width in bits per input | 1 |
| `NumIn` | Number of requesters (at least 1) | 1 |
| `DataWidth` | Leftover from the original type parameter; has no effect | 32 |
| `ExtPrio` | 1: priority comes directly from `rr_i`. 0: internal priority register | 0 |
| `AxiVldRdy` | 1: valid/ready style, so an input grant does not depend on that input's request. 0: an input grant also requires its request | 1 |
| `LockIn` | 1: freeze the request vector while the output is stalled (internal priority only) | 1 |
| `FairArb` | 1: priority jumps to the next requesting input. 0: priority simply increments (internal priority only) | 1 |
| `IdxWidth` (localparam) | ceil(log2(`NumIn`)) if `NumIn` > 1, else 1 | 1 |

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and control | `clk_i` | Rising-edge clock |
| | `rst_ni` | Asynchronous reset, active low |
| | `clr_i` | Synchronous clear, active high |
| Priority | `rr_i` | External priority value; used only when `ExtPrio`=1 and `NumIn`>1 |
| Upstream | `req_i` | One request bit per input |
| | `gnt_o` | One grant bit per input |
| | `data_i` | Packed payloads; input k occupies the `data_t_DataWidth` bits starting at bit k·`data_t_DataWidth` |
| Downstream | `req_o` | Request or valid to the consumer |
| | `gnt_i` | Grant or ready from the consumer |
| | `data_o` | Selected payload |
| | `idx_o` | Index of the selected input |

### Behaviour: `NumIn` = 1 (the graded configuration)

The module is purely combinational and has no state. `clk_i`, `rst_ni`, `clr_i` and `rr_i` have no effect on any output, including during reset.

| Output | Function |
|---|---|
| `req_o` | `req_i[0]` |
| `gnt_o[0]` | `gnt_i` AND (`AxiVldRdy` OR `req_i[0]`). With `AxiVldRdy`=1 this is simply `gnt_i`, even when there is no request |
| `data_o` | `data_i` (the single payload) |
| `idx_o` | constant 0 |

`ExtPrio`, `LockIn` and `FairArb` have no effect when `NumIn` = 1.

### Behaviour: `NumIn` > 1 (general case, needed to keep the module correct as parameterised)

Let L = ceil(log2(`NumIn`)). Let R be the effective request vector and P the effective priority value (both defined under "Priority and lock state").

#### Arbitration tree

The tree is a complete binary tree with L levels of 2-way decisions. The root is level 0, and level v has 2^v nodes. The decision at level v uses bit P[L−1−v], so the root uses the MSB and the leaf-pair level uses bit 0. Each node produces a request, a select bit `sel` (0 = left/lower child, 1 = right/upper child), an index and a payload.

**Leaf-level node l** (level L−1) covers inputs 2l and 2l+1. There are three cases:

| Case | Node request | `sel` | Node index | Node payload |
|---|---|---|---|---|
| Both inputs exist (2l < `NumIn`−1) | R[2l] OR R[2l+1] | (NOT R[2l]) OR (R[2l+1] AND P[0]) | `sel` | payload of input 2l+`sel` |
| Only input 2l exists (2l = `NumIn`−1) | R[2l] | none | 0 | payload of input 2l |
| Neither exists (2l > `NumIn`−1) | 0 | none | 0 | all zeros |

**Internal node** (higher levels), with left child A and right child B:
- request = req(A) OR req(B)
- `sel` = (NOT req(A)) OR (req(B) AND P[L−1−v])
- the payload is that of the chosen child
- the index is `sel` placed at bit L−1−v, above the chosen child's lower L−1−v index bits

**Root outputs:** `req_o` is the root request, which equals the OR of all bits of R. `data_o` is the root payload and `idx_o` is the root index.

**When both children of a node are idle, `sel` = 1.** So with no requests, `idx_o` and `data_o` follow the all-right path until it reaches a single-input or empty leaf node. For example:
- `NumIn`=2: `idx_o`=1, `data_o` = input 1.
- `NumIn`=3: `idx_o`=2, `data_o` = input 2.
- `NumIn`=5: `idx_o`=6, `data_o`=0.

#### Grant distribution

The root receives `gnt_i`, regardless of `req_o`. Each internal node passes its grant to child A only if `sel`=0, and to child B only if `sel`=1.

- **Two-input leaf node:** `gnt_o[2l+s]`, for s in {0,1}, is the node grant AND (`sel` = s) AND (`AxiVldRdy` OR R[2l+s]).
- **Single-input leaf node:** `gnt_o[2l]` is the node grant AND (`AxiVldRdy` OR R[2l]).
- **Empty node:** its grant goes nowhere.

With `AxiVldRdy`=1 and no requests, `gnt_i`=1 can therefore still raise one `gnt_o` bit (the one on the idle path), or none if that path ends in an empty node.

The grant qualification uses R (possibly locked), not raw `req_i`. Payloads are always taken live from `data_i` and are never latched.

#### Priority and lock state

**`ExtPrio`=1:** P = `rr_i` and R = `req_i`, both combinational. There are no registers, and `LockIn` and `FairArb` are ignored.

**`ExtPrio`=0:** P is the register `rr_q` (width `IdxWidth`). All registers reset asynchronously to 0 when `rst_ni`=0. Otherwise, on the rising clock edge, `clr_i`=1 loads 0 with priority over any other update.

| Register | Present when | Next value (when not reset or cleared) |
|---|---|---|
| `lock_q` (1 bit) | `LockIn`=1 | `req_o` AND NOT `gnt_i` |
| `req_q` (`NumIn` bits) | `LockIn`=1 | R (loaded every cycle) |
| `rr_q` | always | updated only if `gnt_i` AND `req_o`; otherwise holds |

R = `req_q` if `LockIn`=1 and `lock_q`=1; otherwise R = `req_i`.

**`rr_q` update with `FairArb`=1:** the new value is the smallest index i > `rr_q` with R[i]=1. If there is none, it is the smallest index i ≤ `rr_q` with R[i]=1. Note that this is computed from the old `rr_q` and R, and is not simply the current winner `idx_o`.

**`rr_q` update with `FairArb`=0:** the new value is 0 if `rr_q` = `NumIn`−1, else `rr_q`+1.

### Timing

- All outputs are combinational (zero latency) from the inputs and the current state. State changes are visible from the next cycle.
- A transfer happens in a cycle with `req_o` AND `gnt_i`. The priority advances at the end of that cycle.
- With `LockIn`, a cycle with `req_o`=1 and `gnt_i`=0 makes the next cycle use the same request vector. The lock persists while `gnt_i` stays 0, because R, and hence `req_o`, stays unchanged. The first cycle with `gnt_i`=1 still uses the locked vector, and the lock releases after that edge.

### Corner cases

- While locked, changes on `req_i` are ignored, including a requester withdrawing its request (illegal upstream, but it must be reproduced). `req_o`, `idx_o` and the grants keep following `req_q`. `data_o` follows the current `data_i`.
- `clr_i` affects only the registers, at the clock edge. It does not gate any output in the same cycle.
- During reset with `ExtPrio`=0 and `NumIn`>1, the state reads as zero, so R = `req_i` and P = 0.
- With `ExtPrio`=1, any `rr_i` value is legal, including values ≥ `NumIn`. Only its bits are used, as described in the tree.
- The original contains no functional logic beyond the above; its assertions need not be reproduced.

### Submodules

These are needed only for `NumIn`>1, `ExtPrio`=0 and `FairArb`=1. The original uses two instances of `cc_lzc` with `Width`=`NumIn` and `Mode`=0 (trailing-zero count, giving the index of the lowest set bit). Ports are `in_i`, `cnt_o` and `empty_o`.

| Instance | `in_i` | Outputs used |
|---|---|---|
| Upper | R masked to indices i > `rr_q` (bit 0 is always 0) | `cnt_o` and `empty_o` |
| Lower | R masked to indices i ≤ `rr_q` (bit 0 is always R[0]) | `cnt_o` only |

The next priority is the lower count if the upper instance reports empty, else the upper count. The `NumIn`=1 case instantiates nothing.

### Where it is used

`design/cc_stream_xbar.v`, module `cc_stream_xbar`, instantiates one arbiter (`i_rr_arb_tree`) per crossbar output j.

**Parameters:**
- `data_t_DataWidth` = the crossbar's `DataWidth`
- `NumIn` = `NumInp`
- `ExtPrio`, `AxiVldRdy` and `LockIn` are passed through from the crossbar
- `DataWidth` and `FairArb` are left at their defaults

**Ports:**

| Port | Connection |
|---|---|
| `clk_i`, `rst_ni` | crossbar clock and reset |
| `clr_i` | `clr_arb_i` OR `clr_i` |
| `rr_i` | the j-th `IdxWidth` slice of the crossbar's `rr_i` |
| `req_i` / `gnt_o` | the `NumInp`-bit slices for output j of `out_valid` / `out_ready` |
| `data_i` | the corresponding slice of `out_data` |
| `req_o` / `gnt_i` | `arb_valid` / `arb_ready`, the valid/ready input side of a `cc_spill_register_08AA0_8E89D` |
| `data_o`, `idx_o` | the data (upper) and index (lower) fields of the word fed into that spill register |

The spill register is bypassed when `OutSpillReg` is 0. Its outputs drive the crossbar's `valid_o`, `data_o` and `idx_o`, and it takes `ready_i`.

---

## Files

Edit: `cc_rr_arb_tree_7180A_13301.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_lzc.v`, `design/cc_spill_register_08AA0_8E89D.v`, `design/cc_spill_register_flushable_2BB01_DDEE2.v`, `design/cc_stream_demux.v`, `design/cc_stream_xbar.v`.

## Interface of `cc_rr_arb_tree_7180A_13301`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `rr_i` | in | 1 |  |
| `req_i` | in | 1 |  |
| `data_i` | in | 1 |  |
| `gnt_i` | in | 1 |  |
| `gnt_o` | out | 1 | |
| `req_o` | out | 1 | |
| `data_o` | out | 1 | |
| `idx_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_rr_arb_tree_7180A_13301.v design/cc_lzc.v design/cc_spill_register_08AA0_8E89D.v design/cc_spill_register_flushable_2BB01_DDEE2.v design/cc_stream_demux.v design/cc_stream_xbar.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
