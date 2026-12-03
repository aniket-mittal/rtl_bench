# Implement `ibex_alu` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_alu`, removed. `ibex_alu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_alu` is used.

It is instantiated in `design/ibex_ex_block.v` (module `ibex_ex_block`).

Graded at parameter values: `RV32B = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_alu` is the integer ALU of the Ibex RISC-V core, used in the execute block. It provides:

- a shared 33-bit adder, also borrowed by the multiplier/divider
- comparisons
- shifts
- bitwise logic
- the bit-manipulation (B extension) operations of the selected configuration
- the first/second-cycle data path for two-cycle bit-manipulation instructions, whose intermediate value is stored in registers **outside** this module

The module is **purely combinational**. It has no clock, no reset and no internal state, and every output is a function of the current inputs only.

## Parameters

`RV32B` selects the bit-manipulation level: 0 = none, 1 = balanced, 2 = OT Earl Grey, 3 = full. **It is graded at RV32B = 1**, and everything below describes that value. At this value, shuffle, crossbar permute, carry-less multiply, CRC, bit compress/decompress and shift-ones are **not** implemented (their exact output values are given below). Other parameter values need not be supported.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Control | `operator_i` | Operation code (table below) |
| | `instr_first_cycle_i` | 1 in the first cycle of an instruction. It affects shift amount, shift direction, CMIX operand inversion and intermediate write enables |
| Operands | `operand_a_i`, `operand_b_i` | ALU operands |
| Mult/div adder sharing | `multdiv_operand_a_i`, `multdiv_operand_b_i` | Raw 33-bit adder inputs supplied by the mult/div unit |
| | `multdiv_sel_i` | 1 = adder uses the mult/div inputs |
| Intermediate value | `imd_val_q_i` | Two stored 32-bit words. Word 0 is bits [63:32] and word 1 is bits [31:0]. Only word 0 matters here; [31:0] is unused |
| | `imd_val_d_o` | Next values of those words, same layout |
| | `imd_val_we_o` | Write enables: bit 0 for word 0, bit 1 for word 1 |
| Results | `adder_result_o` | 32-bit adder result |
| | `adder_result_ext_o` | Full 34-bit adder sum |
| | `result_o` | Selected ALU result |
| | `comparison_result_o` | Comparison/branch decision |
| | `is_equal_result_o` | 1 when the adder result is zero |

## Behaviour

### Operation encodings (decimal values of `operator_i`)

| Value | Op | Value | Op | Value | Op |
|---|---|---|---|---|---|
| 0 | ADD | 22 | SH1ADD | 44 | SLTU |
| 1 | SUB | 23 | SH2ADD | 45 | CMOV |
| 2 | XOR | 24 | SH3ADD | 46 | CMIX |
| 3 | OR | 25 | LT | 47 | FSL |
| 4 | AND | 26 | LTU | 48 | FSR |
| 5 | XNOR | 27 | GE | 49 | BSET |
| 6 | ORN | 28 | GEU | 50 | BCLR |
| 7 | ANDN | 29 | EQ | 51 | BINV |
| 8 | SRA | 30 | NE | 52 | BEXT |
| 9 | SRL | 31 | MIN | 53 | BCOMPRESS |
| 10 | SLL | 32 | MINU | 54 | BDECOMPRESS |
| 11 | SRO | 33 | MAX | 55 | BFP |
| 12 | SLO | 34 | MAXU | 56 | CLMUL |
| 13 | ROR | 35 | PACK | 57 | CLMULR |
| 14 | ROL | 36 | PACKU | 58 | CLMULH |
| 15 | GREV | 37 | PACKH | 59 | CRC32_B |
| 16 | GORC | 38 | SEXTB | 60 | CRC32C_B |
| 17 | SHFL | 39 | SEXTH | 61 | CRC32_H |
| 18 | UNSHFL | 40 | CLZ | 62 | CRC32C_H |
| 19 | XPERM_N | 41 | CTZ | 63 | CRC32_W |
| 20 | XPERM_B | 42 | CPOP | 64 | CRC32C_W |
| 21 | XPERM_H | 43 | SLT | 65–127 | unused |

### Adder (active for every operator)

The adder has two 33-bit inputs, A and B.

| Condition (in priority order) | A |
|---|---|
| `multdiv_sel_i` = 1 | `multdiv_operand_a_i` |
| op 22 / 23 / 24 | upper 32 bits = `operand_a_i` shifted left by 1 / 2 / 3 (truncated to 32 bits); bit 0 = 1 |
| otherwise | {`operand_a_i`, 1} |

| Condition (in priority order) | B |
|---|---|
| `multdiv_sel_i` = 1 | `multdiv_operand_b_i` |
| op in {1, 25–34, 43, 44} | {bitwise NOT of `operand_b_i`, 1} |
| otherwise | {`operand_b_i`, 0} |

- `adder_result_ext_o` is the 34-bit unsigned sum A + B (both zero-extended, so the carry lands in bit 33).
- `adder_result_o` is bits [32:1] of that sum.
- With the normal inputs, the LSB 1 on A together with the LSB 1 on inverted B produces the +1 needed for two's-complement subtraction.

### Comparison (active for every operator)

- `is_equal_result_o` = (`adder_result_o` == 0). This holds for any operator, including when `multdiv_sel_i` = 1.
- The comparison is **signed** for ops 25, 27, 31, 33 and 43, and unsigned for all others.
- "Greater-or-equal" (GE):
  - If `operand_a_i[31]` equals `operand_b_i[31]`, GE = NOT `adder_result_o[31]`.
  - Otherwise, GE = `operand_a_i[31]` XOR signed.
  - The sign bits always come from `operand_a_i` and `operand_b_i`, while the sum may come from the mult/div inputs.
- `comparison_result_o`:

| Op | Value |
|---|---|
| 29 | is-equal |
| 30 | NOT is-equal |
| 27, 28, 33, 34 | GE |
| 25, 26, 31, 32, 43, 44 | NOT GE |
| every other code | is-equal |

### Shift amount

This is used by shifts, rotates, funnel shifts, single-bit ops, GREV/GORC and BFP.

- "Funnel" means op 47 or 48.
- The swap flag S = `operand_b_i[5]` AND funnel. S is 0 for all other ops.
- Let n = `operand_b_i[4:0]` and c = (32 − n) mod 32.
- The 5-bit amount `amt` is:
  - for BFP (55): `operand_b_i[20:16]`, regardless of the cycle flag
  - otherwise, when `instr_first_cycle_i` = 1: c if S, else n
  - otherwise, when `instr_first_cycle_i` = 0: n if S, else c

This selection applies to **all** non-BFP operators, including single-cycle ones. For example, SLL, SRL, BSET, BEXT or GREV with `instr_first_cycle_i` = 0 use c.

### Shifter

**Direction is left for:**

| Op | Left when |
|---|---|
| SLL (10), BFP (55), BSET/BCLR/BINV (49–51) | always |
| ROL (14) | `instr_first_cycle_i` = 1 |
| ROR (13) | `instr_first_cycle_i` = 0 |
| FSL (47) | `instr_first_cycle_i` XOR S = 1 |
| FSR (48) | `instr_first_cycle_i` XOR S = 0 |

All other ops shift right, **including SLO (12)**.

**Shift result** (call it SR):

| Op | SR |
|---|---|
| BSET/BCLR/BINV | 1 << `amt` |
| BFP | M << `amt` (M is defined under BFP below), truncated to 32 bits |
| SRA (8) | arithmetic right shift of `operand_a_i` by `amt` |
| any other left case | `operand_a_i` << `amt` |
| any other right case | logical `operand_a_i` >> `amt` |

At RV32B = 1 no ones are ever shifted in, so SRO and SLO both give a logical right shift.

### Bitwise logic

- The second operand is NOT `operand_b_i` for ops 5, 6 and 7, and for op 46 when `instr_first_cycle_i` = 0. Otherwise it is `operand_b_i`.
- The function is OR for ops 3 and 6, AND for ops 4 and 7, and XOR otherwise.
- CMIX always uses the AND of `operand_a_i` with this (possibly inverted) second operand.

### Bit counting

- CLZ gives the number of leading zeros of `operand_a_i`, and CTZ the number of trailing zeros. Both give 32 for a zero input.
- CPOP gives the number of set bits in `operand_a_i`.
- Results are zero-extended to 32 bits.

### Min/max, pack, sign extension

- MIN/MINU/MAX/MAXU (31–34): `operand_a_i` if `comparison_result_o` is 1, else `operand_b_i`.
- PACK (35): {b[15:0], a[15:0]}.
- PACKU (36): {b[31:16], a[31:16]}.
- PACKH (37): {16 zeros, b[7:0], a[7:0]}.
- SEXTB (38): a[7:0] sign-extended.
- SEXTH (39): a[15:0] sign-extended.

Here a and b are `operand_a_i` and `operand_b_i`.

### Single-bit ops

| Op | Result |
|---|---|
| BSET | a OR SR |
| BCLR | a AND NOT SR |
| BINV | a XOR SR |
| BEXT | {31 zeros, SR[0]}, i.e. bit `amt` of a |

### GREV / GORC (balanced subset)

Start with `operand_a_i` and apply up to five stages in order, with swap distances 1, 2, 4, 8 and 16. Each stage exchanges adjacent groups of that many bits.

- Stages 1, 2 and 4 are **all** enabled by `amt[0]`.
- Stages 8 and 16 are **both** enabled by `amt[3]`.
- `amt` bits 1, 2 and 4 are ignored.
- A disabled stage passes its input through.
- In stages 1, 2 and 4, GORC (16) ORs the swapped value with the stage input; GREV (15) takes only the swapped value.
- Stages 8 and 16 are a **pure swap for both GREV and GORC** (no OR).

### BFP (55)

- The length L is `operand_b_i[27:24]`, with 0 meaning 16 (range 1–16).
- The offset is `operand_b_i[20:16]`.
- M is a mask with the low L bits set.
- Result = (`operand_a_i` AND NOT (M << offset)) OR ((`operand_b_i` AND M) << offset), truncated to 32 bits.

### Two-cycle operations and the intermediate-value outputs

Q is `imd_val_q_i[63:32]`.

| Op | Multicycle result | `imd_val_d_o` [63:32] | `imd_val_we_o` |
|---|---|---|---|
| CMOV (45) | `operand_a_i` if `operand_b_i` (all 32 bits) == 0, else Q | `operand_a_i` | 01 if first cycle, else 00 |
| CMIX (46) | Q OR (`operand_a_i` AND second logic operand) | that AND term | 01 if first cycle, else 00 |
| ROR, ROL, FSL, FSR (13, 14, 47, 48) | if `amt` == 0: `operand_a_i` when S = 1, else Q. If `amt` ≠ 0: Q OR SR | SR | 01 if first cycle, else 00 |
| **every other code**, including 53, 54, 59–64 and unused ones | 0 | `operand_a_i` | 00 |

- `imd_val_d_o[31:0]` is always 0.
- `imd_val_we_o[1]` is always 0.
- None of these three-column outputs depends on `multdiv_sel_i`.
- The multicycle result is computed in both cycles; it is not gated by the cycle flag.

### `result_o` selection

| Ops | `result_o` |
|---|---|
| 2–7 | bitwise logic result |
| 0, 1, 22–24 | `adder_result_o` |
| 8–12 | SR |
| 25–30, 43, 44 | `comparison_result_o`, zero-extended |
| 31–34 | min/max |
| 35–37 | pack |
| 38, 39 | sign extension |
| 40–42 | bit count |
| 13, 14, 45–48, 53, 54, 59–64 | multicycle result (so 53, 54 and 59–64 give 0) |
| 49–52 | single-bit result |
| 15, 16 | GREV/GORC |
| 55 | BFP |
| 17–21, 56–58 | 0 (unimplemented at this level) |
| 65–127 | 0 |

## Timing

- All outputs respond combinationally in the same cycle, with zero latency and no handshake.
- Two-cycle ops work through the external registers:
  1. In the first cycle (`instr_first_cycle_i` = 1), `imd_val_we_o[0]` asks for word 0 to be captured.
  2. In the second cycle (flag 0), the module combines `imd_val_q_i[63:32]` with the new partial result.
- For funnel shifts, the surrounding core changes `operand_a_i` between the two cycles. The ALU itself does not track this.

## Corner cases

- Inputs may be arbitrary every cycle. The cycle flag, Q and the operands need not be consistent with each other.
- For rotates and funnel shifts with `operand_b_i[4:0]` = 0, `amt` is 0 in both cycles. The special-case result above then applies, even in the first cycle. For ROL/ROR, S = 0, so the result is Q.
- `multdiv_sel_i` overrides only the adder inputs. Its effects propagate to both adder outputs, `is_equal_result_o`, `comparison_result_o`, and any `result_o` that depends on the adder or comparison (including min/max selection). It does not affect the shifter, logic or other units.
- SH1ADD–SH3ADD never invert B.
- `reset` has no relevance, since the module has none.

## Submodules

None. The original instantiates no other design modules.

## Where it is used

`design/ibex_ex_block.v`, module `ibex_ex_block`, instantiates it as `alu_i` and passes `RV32B` through.

| ALU port | Connected to in `ibex_ex_block` |
|---|---|
| `operator_i` | `alu_operator_i` |
| `operand_a_i`, `operand_b_i` | `alu_operand_a_i`, `alu_operand_b_i` |
| `instr_first_cycle_i` | `alu_instr_first_cycle_i` |
| `imd_val_q_i` | `alu_imd_val_q` |
| `imd_val_d_o`, `imd_val_we_o` | `alu_imd_val_d`, `alu_imd_val_we` |
| `multdiv_operand_a_i`, `multdiv_operand_b_i` | `multdiv_alu_operand_a`, `multdiv_alu_operand_b`, driven by the mult/div unit |
| `multdiv_sel_i` | `multdiv_sel` |
| `adder_result_o` | `alu_adder_result_ex_o` (also fed to the mult/div unit) |
| `adder_result_ext_o` | `alu_adder_result_ext` (fed to the mult/div unit) |
| `result_o` | `alu_result` |
| `comparison_result_o` | `alu_cmp_result` |
| `is_equal_result_o` | `alu_is_equal_result` (the mult/div unit's equal-to-zero input in the slow variant) |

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
