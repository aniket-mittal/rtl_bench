# Implement `ibex_alu` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_alu`, removed. `ibex_alu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_alu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`).

Graded at parameter values: `RV32B = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_alu` is the integer ALU of the Ibex execute stage. It performs addition and subtraction, comparisons, logic operations, shifts and a subset of the RISC-V bit-manipulation operations. It also lends its adder to the multiplier/divider. Some operations take two cycles, using an intermediate value that is stored **outside** this module.

## Parameters

- `RV32B`: bit-manipulation level (0 none, 1 balanced, 2 OTEarlGrey, 3 full). Grading uses **1**, and everything below describes that value.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Operation | `operator_i` | Operation code |
| Operands | `operand_a_i`, `operand_b_i` | 32-bit operands |
| Sequencing | `instr_first_cycle_i` | 1 in the first cycle of an instruction, 0 in later cycles |
| Adder sharing | `multdiv_sel_i`, `multdiv_operand_a_i`, `multdiv_operand_b_i` | When selected, the 33-bit multiplier/divider operands drive the adder |
| Intermediate value | `imd_val_q_i`, `imd_val_d_o`, `imd_val_we_o` | Externally stored value, write data and write enables. Word 0 is bits [63:32], with enable `imd_val_we_o[0]`. Word 1 is bits [31:0], with enable `imd_val_we_o[1]` |
| Results | `result_o`, `adder_result_o`, `adder_result_ext_o`, `comparison_result_o`, `is_equal_result_o` | Described below |

## Behaviour and timing contract

The module has no clock, no reset and no state. **Every output is a combinational function of the current inputs**, with zero latency. There are no handshakes, stalls or flushes. History matters only through `imd_val_q_i`, which is simply an input; the module must not store anything itself.

Below, a = `operand_a_i`, b = `operand_b_i`, and Q = `imd_val_q_i[63:32]`. `imd_val_q_i[31:0]` affects no output.

### Adder (always active)

`adder_result_ext_o` is a 34-bit unsigned value. The first matching row applies.

| Condition | `adder_result_ext_o` |
|---|---|
| `multdiv_sel_i` = 1 | `multdiv_operand_a_i` + `multdiv_operand_b_i`, both zero-extended |
| `operator_i` is 1, 25–34, 43 or 44 (subtract) | Bit 0 = 0; bits [33:1] = a + ~b + 1 (~b is the 32-bit inverse; the sum is taken in 33 bits, zero-extended operands) |
| `operator_i` is 22, 23 or 24 | Bit 0 = 1; bits [33:1] = A + b in 33 bits, where A is the low 32 bits of a shifted left by 1, 2 or 3 respectively |
| anything else, including undefined codes | Bit 0 = 1; bits [33:1] = a + b in 33 bits |

`adder_result_o` = `adder_result_ext_o[32:1]`.

### Comparison (always active)

- `is_equal_result_o` = 1 iff `adder_result_o` == 0. This holds for every operator and also when `multdiv_sel_i` = 1.
- Define "ge" as follows. If a[31] == b[31], ge = NOT `adder_result_o[31]`. Otherwise ge = NOT a[31] for signed codes (25, 27, 31, 33, 43), and a[31] for all other codes.
- `comparison_result_o` is:
  - for 29: `is_equal_result_o`
  - for 30: its inverse
  - for 27, 28, 33, 34: ge
  - for 25, 26, 31, 32, 43, 44: NOT ge
  - for every other code: `is_equal_result_o`

`multdiv_sel_i` affects only the adder outputs and whatever derives from them (comparisons, min/max, and adder results on `result_o`). It does not affect logic, shift or other operations, nor the intermediate-value outputs.

## Port encodings

### Shift amount

Let s = b[4:0] and s' = (32 − s) mod 32.

- For all codes except 47 and 48, the amount n is s when `instr_first_cycle_i` = 1, else s'. This applies even to ordinary single-cycle shifts, single-bit operations and reversals.
- For funnel codes 47 and 48, let p = `instr_first_cycle_i` XOR b[5]. Then n = s if p = 1, else s'.

### `result_o` by `operator_i`

| Code(s) | `result_o` |
|---|---|
| 0, 1, 22, 23, 24 (ADD, SUB, SH1/2/3ADD) | `adder_result_o` |
| 2, 3, 4 (XOR, OR, AND) | a ^ b, a \| b, a & b |
| 5, 6, 7 (XNOR, ORN, ANDN) | a ^ ~b, a \| ~b, a & ~b |
| 8 (SRA) | a arithmetic right shift by n |
| 9, 11, 12 (SRL, SRO, SLO) | a **logical right** shift by n (11 and 12 behave identically to 9 here) |
| 10 (SLL) | a << n |
| 25–30, 43, 44 (LT, LTU, GE, GEU, EQ, NE, SLT, SLTU) | zero-extended `comparison_result_o` |
| 31–34 (MIN, MINU, MAX, MAXU) | a if `comparison_result_o`, else b |
| 35 (PACK) | {b[15:0], a[15:0]} |
| 36 (PACKU) | {b[31:16], a[31:16]} |
| 37 (PACKH) | {16'b0, b[7:0], a[7:0]} |
| 38, 39 (SEXTB, SEXTH) | a[7:0], a[15:0] sign-extended |
| 40, 41, 42 (CLZ, CTZ, CPOP) | leading zeros, trailing zeros (32 if a = 0), number of ones in a |
| 49, 50, 51 (BSET, BCLR, BINV) | a \| (1<<n), a & ~(1<<n), a ^ (1<<n) |
| 52 (BEXT) | zero-extended a[n] |
| 15 (GREV) | Start from a. If n[0], reverse the bit order within each byte. If n[3], reverse the order of the four bytes. Other bits of n are ignored |
| 16 (GORC) | Start from a. If n[0], each byte becomes 0xFF if nonzero, else 0x00. If n[3], then reverse the byte order (a swap, **not** an OR) |
| 55 (BFP) | off = b[20:16]; len = b[27:24], with 0 meaning 16; M = 2^len − 1. Result = (a & ~(M<<off)) \| ((b & M)<<off), truncated to 32 bits. Independent of `instr_first_cycle_i` |
| 13, 14, 47, 48, 45, 46 | Two-cycle operations, below |
| 17–21, 53, 54, 56–64, 65–127 | 0 (shuffle, crossbar, compress/decompress, carry-less multiply, CRC, undefined) |

### Two-cycle operations

The formulas depend only on current inputs, so `result_o` is driven by them in both cycles.

**Rotates and funnel shifts.** Define the current partial shift T:

| Code | When selector = 1 | When selector = 0 | Selector |
|---|---|---|---|
| 14 (ROL), 47 (FSL) | a << s | a >> s' (logical) | ROL: `instr_first_cycle_i`; FSL: p |
| 13 (ROR), 48 (FSR) | a >> s (logical) | a << s' | ROR: `instr_first_cycle_i`; FSR: p |

- If n ≠ 0: `result_o` = Q \| T.
- If n = 0: `result_o` = a when the code is 47 or 48 and b[5] = 1; otherwise Q.
- `imd_val_d_o` = {T, 32'b0}.

**45 (CMOV).** `result_o` = a if b == 0, else Q. `imd_val_d_o` = {a, 32'b0}.

**46 (CMIX).** T = a & b in the first cycle, a & ~b otherwise. `result_o` = Q \| T. `imd_val_d_o` = {T, 32'b0}.

### Intermediate-value outputs

- `imd_val_we_o` = 2'b01 only when `operator_i` is 13, 14, 45, 46, 47 or 48 **and** `instr_first_cycle_i` = 1. Otherwise it is 2'b00. It is never 2'b10 or 2'b11.
- For every code other than those six (including 53, 54, 59–64 and undefined codes), `imd_val_d_o` = {a, 32'b0}.

## Corner cases

- s = 0 gives s' = 0.
- Back-to-back or changing operators need no special handling.
- `instr_first_cycle_i` = 0 may occur with any operator and any `imd_val_q_i`; the formulas still apply.
- With `multdiv_sel_i` = 1, comparisons still use a[31] and b[31] together with the multdiv-driven `adder_result_o[31]`.

## Where it is used

`design/ibex_ex_block.v` (module `ibex_ex_block`) instantiates it:

- `operator_i`, `operand_a_i`, `operand_b_i` and `instr_first_cycle_i` come from the block's `alu_*` inputs.
- `multdiv_operand_a_i`, `multdiv_operand_b_i` and `multdiv_sel_i` come from the multiplier/divider logic.
- `imd_val_q_i` is `alu_imd_val_q`, taken from the execute stage's intermediate-value storage. `imd_val_d_o` and `imd_val_we_o` feed back to that storage.
- The adder and equality outputs are also consumed by the multiplier/divider.

---

## Files

Edit: `ibex_alu.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_alu`

| port | dir | width | note |
|---|---|---|---|
| `operator_i` | in | 7 |  |
| `operand_a_i` | in | 32 |  |
| `operand_b_i` | in | 32 |  |
| `instr_first_cycle_i` | in | 1 |  |
| `multdiv_operand_a_i` | in | 33 |  |
| `multdiv_operand_b_i` | in | 33 |  |
| `multdiv_sel_i` | in | 1 |  |
| `imd_val_q_i` | in | 64 |  |
| `imd_val_d_o` | out | 64 | |
| `imd_val_we_o` | out | 2 | |
| `adder_result_o` | out | 32 | |
| `adder_result_ext_o` | out | 34 | |
| `result_o` | out | 32 | |
| `comparison_result_o` | out | 1 | |
| `is_equal_result_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
