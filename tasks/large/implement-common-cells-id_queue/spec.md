# Implement `cc_id_queue` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_id_queue`, removed. `cc_id_queue.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_id_queue` is used and which submodules you can instantiate (`cc_lzc`, `cc_onehot_to_bin`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `IdWidth = 1`, `Capacity = 1`, `FullBw = 1'b0`, `CutOupPopInpGnt = 1'b0`, `NumCmpPorts = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cc_id_queue` is a queue that keeps FIFO order **per ID**. Elements (32-bit data, each tagged with an ID) are pushed through the input port. The output port looks up, and optionally pops, the oldest element with a given ID. A set of "exists" ports checks combinationally whether any stored element matches a masked data pattern, regardless of ID.

Internally it has two tables:

- A **linked-data table** with `Capacity` slots. Each slot holds the data, a `next` slot index and a `free` flag.
- A **head/tail table** with min(2^`IdWidth`, `Capacity`) entries. Each entry holds an ID, the `head` and `tail` slot indices of that ID's list, and a `free` flag.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `IdWidth` | ID width in bits | 1 |
| `Capacity` | Number of data slots | 1 |
| `FullBw` | 0: at most one of push or output lookup is served per cycle. 1: both may be served in the same cycle | 0 |
| `CutOupPopInpGnt` | Only relevant with `FullBw`=1: when set, a same-cycle pop does not raise `inp_gnt_o` while full | 0 |
| `NumCmpPorts` | Number of independent exists-lookup ports | 1 |

Derived widths: the slot index and head/tail index widths are ceil(log2(n)), with a minimum of 1. At the graded values there is **one** data slot and **one** head/tail entry, and all indices are 1 bit wide.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and control | `clk_i` | Clock, rising edge |
| | `rst_ni` | Asynchronous reset, active low |
| | `clr_i` | Synchronous clear, active high |
| Push | `inp_id_i`, `inp_data_i` | ID and data to enqueue |
| | `inp_req_i` | Push request |
| | `inp_gnt_o` | Queue can accept data; a push happens when `inp_req_i` and `inp_gnt_o` are both high |
| Exists lookup | `exists_data_i`, `exists_mask_i` | Per port k, a 32-bit pattern and bit mask at bits [32k+31:32k] |
| | `exists_req_i` | Per-port lookup request |
| | `exists_o` | Per-port match result |
| | `exists_gnt_o` | Per-port grant |
| Output | `oup_id_i` | ID to look up |
| | `oup_pop_i` | Also remove the returned element |
| | `oup_req_i` | Lookup request |
| | `oup_data_o`, `oup_data_valid_o` | Returned data and whether an element of that ID was found |
| | `oup_gnt_o` | Output request served |
| Status | `full_o`, `empty_o` | Occupancy flags |

## Submodules

The original reuses these modules from the read-only design files:

- **`cc_lzc`**, with `Mode` = 0 (trailing-zero count, i.e. the index of the lowest set bit). It is used twice:
  - `Width` = head/tail table size, `in_i` = vector of head/tail `free` flags, `cnt_o` = first free head/tail entry.
  - `Width` = `Capacity`, `in_i` = vector of slot `free` flags, `cnt_o` = first free slot.
  - `empty_o` is left unconnected in both.
  - At width 1 the count is expected to be the inverse of the single input bit; check this in its source.
- **`cc_onehot_to_bin`**, with `OnehotWidth` = head/tail table size. `onehot_i` is the per-entry ID match vector and `bin_o` is the matched index (0 when nothing matches, and always 0 at width 1). With `FullBw`=0 only one instance is needed. With `FullBw`=1 a second instance serves the output-side match.

A direct implementation specialised to one slot is also acceptable if it reproduces the behaviour below.

## State

For formal equivalence, keep the register names and bit layout below (fields listed MSB first).

| Register | Width at graded values | Fields | Value on reset or clear |
|---|---|---|---|
| `head_tail_q` (the one head/tail entry; "HT") | 4 | `id` [3], `head` [2], `tail` [1], `free` [0] | id=0, head=0, tail=0, free=1 |
| `linked_data_q` (the one data slot; "LD") | 34 | `data` [33:2], `next` [1], `free` [0] | data=0, next=0, free=1 |

Both registers update as follows, in priority order:

1. `rst_ni` low (asynchronous): load the reset value.
2. Otherwise, at a rising clock edge with `clr_i` high: load the same value (synchronous clear).
3. Otherwise: load the next state defined below. Any case not listed holds the current value.

`clr_i` does **not** gate any combinational output. During a clear cycle, grants and data still reflect the current state and inputs.

## Behaviour (graded configuration)

All outputs are **combinational** functions of the current inputs and current register values. None is registered.

### Status and push grant

- `full_o` = NOT LD.free.
- `empty_o` = LD.free.
- `inp_gnt_o` = LD.free. It does not depend on `inp_req_i`, and a same-cycle pop does not raise it (`FullBw`=0).

### Operation selection (mutually exclusive)

- **Push (P)**: `inp_req_i` AND LD.free. Push has priority over output.
- **Output (O)**: NOT P, AND `oup_req_i`. This includes the case where `inp_req_i` is high but the queue is full.
- **Idle**: otherwise. The state holds.

An ID **match** against a given ID means HT.free = 0 AND HT.id equals that ID.

### Output port

| Condition | `oup_gnt_o` | `oup_data_valid_o` | `oup_data_o` |
|---|---|---|---|
| P or idle | 0 | 0 | 0 |
| O, no match on `oup_id_i` | 1 | 0 | 0 |
| O, match on `oup_id_i` | 1 | 1 | LD.data (the slot addressed by HT.head, which is 0 in all reachable states) |

`oup_pop_i` has no effect on the outputs in the same cycle. It has no effect at all unless the operation is O with a match.

### Next state on push (P)

LD becomes: data = `inp_data_i`, next = 0, free = 0.

HT:

| Current HT | Next HT |
|---|---|
| free = 1 (the normal case, whatever the stored id) | id = `inp_id_i`, head = 0, tail = 0, free = 0 |
| free = 0 and id = `inp_id_i` (unreachable: append to existing list) | tail = 0; other fields held |
| free = 0 and id ≠ `inp_id_i` (unreachable: no free entry, the write index falls out of range) | held |

### Next state on output with match and `oup_pop_i` = 1

- If HT.head = 0, LD becomes: data = 0, next = 0, free = 1. If HT.head = 1 (unreachable), LD is held.
- If HT.head equals HT.tail, HT becomes: id = 0, head = 0, tail = 0, free = 1.
- Otherwise (unreachable), only HT.head changes. It takes the `next` field of the slot addressed by the old head. For head = 0, tail = 1, that is the current LD.next. For head = 1, tail = 0, the slot is out of range, so the value is don't-care.

Output without pop, and output with no match, leave all state unchanged.

### Exists lookup (each port k)

- `exists_gnt_o[k]` = `exists_req_i[k]`.
- `exists_o[k]` = `exists_req_i[k]` AND NOT LD.free AND ((LD.data AND mask_k) == (data_k AND mask_k)).

This is independent of IDs, of push and output activity, and of `clr_i`. It sees only the registered contents: data being pushed this cycle is not visible, and data being popped this cycle is still visible.

## Timing

- Push: accepted in the same cycle (`inp_req_i` and `inp_gnt_o`). From the next cycle the element is visible, `full_o`=1, `empty_o`=0 and `inp_gnt_o`=0.
- Pop: data is returned in the same cycle as the request. From the next cycle `empty_o`=1 and `inp_gnt_o`=1.
- Because `FullBw`=0, a full queue cannot pop and push in one cycle. The refill takes at least one further cycle.

## Corner cases

- Empty queue with `inp_req_i` and `oup_req_i` both high: only the push happens and `oup_gnt_o`=0.
- Full queue with both high: the output request is served, optionally popping. The push is refused.
- Empty queue with only `oup_req_i`: `oup_gnt_o`=1, `oup_data_valid_o`=0, `oup_data_o`=0.
- Mask of all zeros: `exists_o` is 1 whenever requested and the slot is occupied.
- Reset asserted mid-cycle: the registers clear immediately and the combinational outputs follow. Inputs can still produce grants during reset; for example, `oup_gnt_o` can be high if `oup_req_i` is high and no push is selected.

## General behaviour (other parameter values, for context)

- A push of a new ID allocates the lowest free head/tail entry and the lowest free slot, setting head = tail = that slot.
- A push of an existing ID writes the lowest free slot, links it from the old tail's `next`, and updates `tail`.
- A pop frees the head slot and advances `head` through `next`, or frees the head/tail entry if it was the last element.
- With `FullBw`=1, output and push are processed in the same cycle. A slot or entry freed by the pop is reused by the push. While full, `inp_gnt_o` is also high during a pop, unless `CutOupPopInpGnt` is set.

You are not graded on these other configurations.

## Where it is used

`cc_id_queue` (originally `src/cc_id_queue.sv`) is the top module of this design configuration and is not instantiated by any other module in it. All its inputs are therefore free primary inputs, with no protocol assumptions. In grading, every input, including reset, is randomised.

---

## Files

Edit: `cc_id_queue.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_lzc.v`, `design/cc_onehot_to_bin.v`.

## Interface of `cc_id_queue`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `inp_id_i` | in | 1 |  |
| `inp_data_i` | in | 32 |  |
| `inp_req_i` | in | 1 |  |
| `exists_data_i` | in | 32 |  |
| `exists_mask_i` | in | 32 |  |
| `exists_req_i` | in | 1 |  |
| `oup_id_i` | in | 1 |  |
| `oup_pop_i` | in | 1 |  |
| `oup_req_i` | in | 1 |  |
| `inp_gnt_o` | out | 1 | |
| `exists_o` | out | 1 | |
| `exists_gnt_o` | out | 1 | |
| `oup_data_o` | out | 32 | |
| `oup_data_valid_o` | out | 1 | |
| `oup_gnt_o` | out | 1 | |
| `full_o` | out | 1 | |
| `empty_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_id_queue.v design/cc_lzc.v design/cc_onehot_to_bin.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
