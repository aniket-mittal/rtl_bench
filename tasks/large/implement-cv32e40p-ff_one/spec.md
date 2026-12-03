# Implement `cv32e40p_ff_one` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_ff_one`, removed. `cv32e40p_ff_one.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_ff_one` is used.

It is instantiated in `design/cv32e40p_alu.v` (module `cv32e40p_alu`).

Graded at parameter values: `LEN = 32` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cv32e40p_ff_one` specification

### Purpose

A purely combinational "find first one" unit. It reports the position of the least-significant set bit of the input vector and flags when the vector has no set bits. In the core, the ALU uses it for bit-scan operations (find-first-one, find-last-one, count-leading-bits).

### Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `LEN` | Width of the input vector. The output index has `$clog2(LEN)` bits. | 32 (so `first_one_o` is 5 bits) |

### Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Data in | `in_i` | input | Vector to scan. Bit 0 is the highest priority. |
| Results | `first_one_o` | output | Unsigned bit index of the lowest-numbered set bit of `in_i`. |
| Results | `no_ones_o` | output | High when `in_i` contains no set bit. |

There is no clock, reset or handshake.

### Behaviour

Both outputs are functions of the current `in_i` only. The module has no registers, latches or state.

**`no_ones_o`**
- It is 1 if and only if all `LEN` bits of `in_i` are 0 (the inverse of the OR-reduction of `in_i`).

**`first_one_o`**
- If `in_i` is nonzero, it is the smallest index `n` in 0 … 31 such that `in_i[n]` = 1. Bits above `n` have no effect.
- **If `in_i` is all zeros, it is 31 (binary `11111`, that is `LEN-1`), not 0.** This value is checked by both simulation and formal equivalence, so it must be reproduced exactly.

Equivalently, `first_one_o` is a priority encoder with bit 0 highest, bit 31 lowest, and a default result of 31.

| `in_i` | `first_one_o` | `no_ones_o` |
|---|---|---|
| `0x00000000` | 31 | 1 |
| `0x00000001` | 0 | 0 |
| `0xFFFFFFFF` | 0 | 0 |
| `0x00000002` | 1 | 0 |
| `0x00000006` | 1 | 0 |
| `0x00010000` | 16 | 0 |
| `0xC0000000` | 30 | 0 |
| `0x80000000` | 31 | 0 |

`in_i` = `0x80000000` and `in_i` = 0 give the same `first_one_o`. Only `no_ones_o` distinguishes them.

### Implementation note

The original is structured as a balanced binary tree with `$clog2(LEN)` levels:
- Each leaf covers an adjacent pair of input bits.
- Each node reports whether any bit below it is set.
- Each node forwards the index from its lower-numbered child if that child contains a one, and otherwise the index from its higher-numbered child.

This is why an all-zero input falls through to index 31. Any logically equivalent combinational structure is acceptable. A tree gives logarithmic depth. All encodings of `in_i` are legal.

### Timing

Latency is zero cycles. Outputs follow `in_i` combinationally, and no earlier input affects them.

### Submodules

None. The module instantiates no other modules.

### Where it is used

It is instantiated once, as `ff_one_i`, in `design/cv32e40p_alu.v` (module `cv32e40p_alu`), with the default `LEN` of 32.

| Port | Connection in the ALU |
|---|---|
| `in_i` | `ff_input`, a 32-bit value the ALU prepares from its operands according to the operation. The selection logic is in that file. |
| `first_one_o` | `ff1_result` (5 bits) |
| `no_ones_o` | `ff_no_one` |

The ALU uses the results as follows:
- `fl1_result` is 31 − `ff1_result`.
- `clb_result` is `ff1_result` − 1, in 5-bit arithmetic.
- For operator value `7'b0110110` (find first one), the bit-operation result is 32 if `ff_no_one` is set, and otherwise `ff1_result` zero-extended to 6 bits.
- For `7'b0110111` (find last one), the result is 32 if `ff_no_one` is set, and otherwise `fl1_result`.
- For `7'b0110101` (count leading bits), the result is `clb_result` when `ff_no_one` is clear. When it is set, the result is 31 if `operand_a_i[31]` is 1, and 0 otherwise.

These ALU-level overrides are not part of this module. The module itself must still output 31 for a zero input.

---

## Files

Edit: `cv32e40p_ff_one.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_ff_one`

| port | dir | width | note |
|---|---|---|---|
| `in_i` | in | 32 |  |
| `first_one_o` | out | 5 | |
| `no_ones_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_ff_one.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
