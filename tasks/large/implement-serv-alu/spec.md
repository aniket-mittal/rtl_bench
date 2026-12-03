# Implement `serv_alu` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_alu`, removed. `serv_alu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_alu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_alu` is the arithmetic and logic unit of the bit-serial SERV RISC-V core. At W = 1 it processes one operand bit per clock, least significant bit first. It performs add and subtract, equality and less-than comparison, set-less-than result generation, and bitwise XOR, OR and AND. It also ORs an external data stream into its result.

## Parameters

| Parameter | Meaning |
|---|---|
| `W` | Datapath width in bits per cycle. Graded at 1. |
| `B` | Most significant bit index, `W-1`. Graded at 0. |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock | `clk` | Rising-edge clock. There is no reset input. |
| State | `i_en` | The current cycle processes a bit of an operation. |
| State | `i_cnt0` | The current cycle is bit position 0. |
| State | `o_cmp` | Comparison result. |
| Control | `i_sub` | Selects subtraction (1) or addition (0). |
| Control | `i_bool_op` | Selects the bitwise function. |
| Control | `i_cmp_eq` | Selects equality (1) or less-than (0) on `o_cmp`. |
| Control | `i_cmp_sig` | Selects signed (1) or unsigned (0) less-than. |
| Control | `i_rd_sel` | Enables result sources onto `o_rd`; bits are independent. |
| Data | `i_rs1` | First operand bit. |
| Data | `i_op_b` | Second operand bit. |
| Data | `i_buf` | External bit ORed into the result. |
| Data | `o_rd` | Result bit. |

## Behaviour and timing contract

Both outputs are combinational (zero latency) functions of the current inputs and of two pieces of history defined below. Neither output is registered. `i_en` has no direct combinational effect on either output; it only affects how history advances at rising edges.

### History: carry-in

The carry-in used in a cycle is determined entirely by the immediately preceding rising edge:

- If `i_en` was 1 at that edge, the carry-in equals the adder carry-out of the cycle ending at that edge.
- If `i_en` was 0 at that edge, the carry-in equals the value `i_sub` had at that edge.

A disabled cycle therefore does not preserve a carry. It replaces it with `i_sub`. `i_cnt0` has no effect on the carry-in.

### History: previous compare

This is the value `o_cmp` had at the most recent rising edge where `i_en` was 1, under whatever controls applied then. It is unchanged across any number of disabled edges. It is captured on every enabled edge, regardless of `i_cmp_eq`, `i_rd_sel` or `i_cnt0`.

### Sum and carry-out

The adder adds three bits: `i_rs1`, (`i_op_b` XOR `i_sub`) and the carry-in. The **sum** is the low bit of this total and the **carry-out** is the high bit. The current `i_sub` always controls the operand inversion, even if it differs from the value that seeded the carry-in.

Multi-cycle effect: after at least one disabled edge with `i_sub` stable, successive enabled cycles present the bits of `i_rs1 + i_op_b`, or of `i_rs1 - i_op_b` in two's complement, LSB first. The final carry is discarded unless another enabled cycle follows.

### `o_cmp`

**Equality (`i_cmp_eq` = 1):** `o_cmp` is 1 exactly when the current sum is 0 AND (`i_cnt0` is 1 OR the previous compare is 1). With `i_sub` = 1, and `i_cnt0` marking the first enabled cycle, this accumulates "all difference bits so far are zero".

**Less-than (`i_cmp_eq` = 0):** let a = `i_rs1` AND `i_cmp_sig`, and b = `i_op_b` AND `i_cmp_sig`. Then `o_cmp` = a XOR (NOT b) XOR carry-out. Here b uses the raw `i_op_b`, not the version inverted by `i_sub`, while the carry-out comes from the adder as defined above. This formula applies for any `i_sub`, in every bit position, enabled or not. In a subtraction, its value in the MSB cycle is the signed or unsigned result of `i_rs1 < i_op_b`.

### `o_rd`

`o_rd` is the bitwise OR of:

- `i_buf` (always included);
- the sum, if `i_rd_sel[0]` = 1;
- the set-less-than bit, if `i_rd_sel[1]` = 1;
- the boolean result, if `i_rd_sel[2]` = 1.

The **set-less-than bit** is (previous compare AND `i_cnt0`). It is 0 whenever `i_cnt0` = 0. For W > 1, only bit 0 can be nonzero. In normal use, a compare runs over a whole word, and its final result then appears as bit 0 of the next word-length pass.

## Port encodings

| `i_bool_op` | Boolean result |
|---|---|
| 2'b00 | `i_rs1` XOR `i_op_b` |
| 2'b01 | 0 |
| 2'b10 | `i_rs1` OR `i_op_b` |
| 2'b11 | `i_rs1` AND `i_op_b` |

| `i_rd_sel` bit | Source enabled |
|---|---|
| bit 0 (value 3'b001) | add/subtract sum |
| bit 1 (value 3'b010) | set-less-than |
| bit 2 (value 3'b100) | boolean result |

## Corner cases

- `i_rd_sel` = 3'b000 gives `o_rd` = `i_buf`. Multiple set bits OR their sources together, with no priority.
- All control combinations are legal and follow the formulas above. `i_bool_op` and `i_sub` are not gated by `i_rd_sel`.
- `i_cnt0` takes effect whether or not `i_en` is 1, and may be asserted in any cycle or in consecutive cycles.
- Back-to-back enabled operations with no disabled edge between them carry both the carry and the previous compare across the boundary. `i_cnt0` does not restart the addition.
- With `i_cnt0` = 1, equality depends only on the current sum. The set-less-than bit still reflects the earlier enabled compare.
- Nothing is cleared or reset. Before the first rising edge the carry-in is undefined. Before the first enabled edge the previous compare is undefined. No particular initial value is required.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it once, as `alu`, passing `W`.

| Port | Connected signal in `serv_top` |
|---|---|
| `i_en`, `i_cnt0` | `cnt_en`, `cnt0` (core sequencing) |
| `i_sub`, `i_bool_op`, `i_cmp_eq`, `i_cmp_sig`, `i_rd_sel` | `alu_sub`, `alu_bool_op`, `alu_cmp_eq`, `alu_cmp_sig`, `alu_rd_sel` (instruction decode) |
| `i_rs1` | `rs1` (register file read data) |
| `i_op_b` | `op_b` (second operand: register or immediate) |
| `i_buf` | `bufreg_q` (buffer register output) |
| `o_cmp` | `alu_cmp` |
| `o_rd` | `alu_rd`, which feeds `i_alu_rd` of `serv_rf_if` |

---

## Files

Edit: `serv_alu.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_alu`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_en` | in | 1 |  |
| `i_cnt0` | in | 1 |  |
| `i_sub` | in | 1 |  |
| `i_bool_op` | in | 2 |  |
| `i_cmp_eq` | in | 1 |  |
| `i_cmp_sig` | in | 1 |  |
| `i_rd_sel` | in | 3 |  |
| `i_rs1` | in | 1 |  |
| `i_op_b` | in | 1 |  |
| `i_buf` | in | 1 |  |
| `o_cmp` | out | 1 | |
| `o_rd` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_alu.v design/serv_aligner.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
