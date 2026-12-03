# Implement `cv32e40p_ff_one` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_ff_one`, removed. `cv32e40p_ff_one.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_ff_one` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_alu.v` (module `cv32e40p_alu`).

Graded at parameter values: `LEN = 32` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_ff_one` is a "find first one" unit. It reports the position of the least-significant set bit of an input vector (a count of trailing zeros) and flags when the vector has no set bits. The ALU uses it for its bit-search operations.

## Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `LEN` | 32 | Width of the input vector in bits. The width of `first_one_o` is $clog2(`LEN`), which is 5 for `LEN` = 32. Grading uses `LEN` = 32. |

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Data in | `in_i` | input | Vector to search. Bit 0 is the least significant and has the highest priority. |
| Results | `first_one_o` | output | Unsigned bit index of the lowest-numbered 1 in `in_i`. |
| Status | `no_ones_o` | output | 1 when `in_i` contains no 1 bits. |

There is no clock, reset, enable or handshake port.

## Behaviour and timing contract

- Both outputs are purely combinational functions of the current value of `in_i`. Latency is zero cycles.
- No output depends on history. There is nothing to reset, stall, flush or kill. Back-to-back input changes are fully independent.
- Both outputs are always driven with a defined function of `in_i`. There is no "invalid" or "idle" condition. Any reset applied elsewhere in the design affects these outputs only through its effect on `in_i`.

## Port encodings and function

**`no_ones_o`** is 1 if and only if `in_i` equals 0. Otherwise it is 0.

**`first_one_o`**:

| Condition on `in_i` | `first_one_o` (`LEN` = 32) |
|---|---|
| Nonzero | The smallest index n in 0..31 such that `in_i[n]` = 1, meaning all bits below n are 0 |
| All zeros | 31 (binary 11111) |

- The index is an unsigned binary number: 0 means bit 0 and 31 means bit 31.
- When several bits are set, the lowest index wins. Bits above the first 1 have no effect on either output.
- The all-zero value of 31 is part of the required contract. It is **not** 0 and not a don't-care, and it is compared by both simulation and formal equivalence checking.

## Corner cases

| `in_i` | `first_one_o` | `no_ones_o` |
|---|---|---|
| `0x00000000` | 31 | 1 |
| `0x80000000` | 31 | 0 |
| `0x00000001` | 0 | 0 |
| `0xFFFFFFFF` | 0 | 0 |
| `0xFFFFFFFE` | 1 | 0 |
| `0x00010000` | 16 | 0 |
| `0xC0000000` | 30 | 0 |

An all-zero input and an input with only bit 31 set give the same `first_one_o`. Only `no_ones_o` tells them apart.

Random 32-bit inputs mostly produce small indices and almost never produce zero. The high indices and the all-zero case still have to be exact for formal equivalence.

## Where it is used

It is instantiated once, as `ff_one_i`, in `design/cv32e40p_alu.v` (module `cv32e40p_alu`), with the default `LEN` of 32.

**Input:** `in_i` is driven by the ALU signal `ff_input`. The ALU derives this from its operands according to `operator_i`, including bit-reversed forms where a search from the most-significant end is needed. See that file for the exact selection.

**Outputs:** `first_one_o` connects to `ff1_result` and `no_ones_o` to `ff_no_one`. The ALU uses them as follows in its bit-operation result:

| `operator_i` value | Use of the results |
|---|---|
| `7'b0110110` (find first one) | 32 if `ff_no_one`, otherwise `ff1_result` |
| `7'b0110111` (find last one) | 32 if `ff_no_one`, otherwise 31 − `ff1_result` |
| `7'b0110101` (count leading bits) | If `ff_no_one`: 31 when `operand_a_i[31]` is 1, otherwise 0. If not `ff_no_one`: `ff1_result` − 1, in 5 bits |

These substitutions and offsets are done in the ALU, not in this module. The module itself always follows the table under "Port encodings and function".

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
