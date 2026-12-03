# Implement `mor1kx_execute_alu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_execute_alu`, removed. `mor1kx_execute_alu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_execute_alu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `FEATURE_FPU = "NONE"`, `OPTION_SHIFTER = "BARREL"`, `CALCULATE_BRANCH_DEST = "FALSE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_execute_alu` is the execute-stage arithmetic/logic unit of the mor1kx OpenRISC cores. It produces the integer result, a separate adder result and multiplier result, compare-flag, carry and overflow set/clear requests, and a "result valid" indication that stalls the pipeline during multiply and divide.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| OPTION_OPERAND_WIDTH | Data width (32) |
| FEATURE_OVERFLOW, FEATURE_CARRY_FLAG | If "NONE", the corresponding set/clear outputs are 0 ("ENABLED") |
| FEATURE_MULTIPLIER | Multiplier style ("THREESTAGE") |
| FEATURE_DIVIDER | Divider style ("SERIAL": one quotient bit per cycle) |
| FEATURE_ADDC | Add-with-carry support ("ENABLED"; carry use is controlled by `adder_do_carry_i`) |
| FEATURE_SRA, FEATURE_ROR | Arithmetic right shift ("ENABLED"), rotate ("NONE") |
| FEATURE_EXT | Sign/zero extension ("NONE": extension result is 0) |
| FEATURE_CMOV, FEATURE_FFL1 | Conditional move, find-first/last-one (both "ENABLED"; both combinational) |
| FEATURE_CUST1–8, FEATURE_FPU | "NONE" |
| OPTION_SHIFTER | "BARREL" (combinational) |
| CALCULATE_BRANCH_DEST | "FALSE" |

Only the graded configuration is specified here.

## Ports

- **Clock/reset:** `clk`, and `rst` (active high). Reset affects only divide completion timing.
- **Sequencing:** `decode_valid_i` marks the cycle in which a new instruction is being handed to execute. It starts multiply and divide timing.
- **Operation selects:** the `op_*_i` strobes, `opc_alu_i` and `opc_alu_secondary_i`.
- **Operands:** `rfa_i`, `rfb_i`, `immediate_i`, `immediate_sel_i`.
- **Adder control:** `adder_do_sub_i`, `adder_do_carry_i`, `carry_i`. `flag_i` is the current SR flag.
- **No effect in this configuration:** `padv_decode_i`, `padv_execute_i`, `pipeline_flush_i`, `imm16_i`, `decode_immediate_i`, `decode_immediate_sel_i`, `decode_op_mul_i`, `decode_rfa_i`, `decode_rfb_i`, `op_fpu_i`, `fpu_round_mode_i`, `op_jbr_i`, `op_jr_i`, `immjbr_upper_i`, `pc_execute_i`.
- **Outputs:** `alu_result_o`, `alu_valid_o`, `adder_result_o`, `mul_result_o`, and the flag, carry, overflow and FPCSR outputs.

## Behaviour and timing contract

Below, A = `rfa_i`, and B = `immediate_i` if `immediate_sel_i`, else `rfb_i`.

### Adder (combinational)

B' = ~B if `adder_do_sub_i`, else B. cin = `adder_do_sub_i` OR (`adder_do_carry_i` AND `carry_i`). The 33-bit unsigned sum A + B' + cin gives `adder_result_o` (low 32 bits) and carry-out C (bit 32). Signed overflow V = (A[31] == B'[31]) AND (A[31] != sum[31]). `adder_result_o` is always driven this way, whatever operation is selected.

### Compare flag (combinational)

- E = (A == B).
- U = NOT C.
- S = sum[31] XOR V.

U and S always come from the adder as currently controlled, even if `adder_do_sub_i` is 0. The condition is selected by the full `opc_alu_secondary_i`:

| Value | Compare | Condition |
|---|---|---|
| 0x0 | EQ | E |
| 0x1 | NE | !E |
| 0x2 | GTU | !(E or U) |
| 0x3 | GEU | !U |
| 0x4 | LTU | U |
| 0x5 | LEU | E or U |
| 0xA | GTS | !(E or S) |
| 0xB | GES | !S |
| 0xC | LTS | S |
| 0xD | LES | E or S |
| others | — | false |

(These are the `OR1K_COMP_OPC_*` macros.) `flag_set_o` = `op_setflag_i` AND condition. `flag_clear_o` = `op_setflag_i` AND NOT condition.

`fpcsr_o` is all zero and `fpcsr_set_o` is 0, always.

### `alu_result_o` (combinational selection; first match wins)

1. **Logic.** If `op_mfspr_i` or `op_mtspr_i`: A | B, regardless of `op_alu_i` and `opc_alu_i`. Otherwise, if `op_alu_i` and `opc_alu_i` is AND (0x3), OR (0x4) or XOR (0x5): that function of A and B. This selection wins even when the value is zero.
2. **Conditional move.** `op_alu_i` and `opc_alu_i` = 0xE: `flag_i` ? A : B.
3. `op_movhi_i`: `immediate_i`, regardless of `immediate_sel_i`.
4. `op_ext_i`: 0.
5. `op_mul_i`: `mul_result_o`.
6. `op_shift_i`: shift result.
7. `op_div_i`: current divide value (see below), whether or not it is complete.
8. `op_ffl1_i`: find-one result.
9. Otherwise, including when no strobe is set: `adder_result_o`.

`opc_alu_i` has no other effect.

### Shift

The amount is B[4:0]. The type is the low `OR1K_ALU_OPC_SECONDARY_WIDTH` bits of `opc_alu_secondary_i`, compared with the `OR1K_ALU_OPC_SECONDARY_SHRT_*` macros. Higher bits are ignored.

- SLL (0): logical left shift of A.
- SRA (2): arithmetic right shift of A.
- SRL (1), ROR (3, disabled) and every other type: logical right shift of A.

### Find one

- `opc_alu_secondary_i[2]` = 0: 1 + index of the lowest set bit of A.
- `opc_alu_secondary_i[2]` = 1: 1 + index of the highest set bit of A.
- A = 0 gives 0 in both cases.

### Multiply

Every rising edge with `op_mul_i` = 1 samples A and B. This is independent of `decode_valid_i` and `rst`. In the cycle after edge n, `mul_result_o` is the low 32 bits of the product of the sample taken at the latest such edge no later than edge n−2. A sample therefore first appears in the third cycle after the one presenting it. Otherwise the value holds. Reset and flush never clear it.

**Multiply ready.** Let L be the most recent edge with `decode_valid_i` = 1. Multiply is ready when `decode_valid_i` is currently 0, `op_mul_i` was 1 at L, and at least two more edges have occurred since L. So with L ending cycle 0, ready begins in cycle 3. It persists until the next `decode_valid_i`. `rst` does not affect it.

### Divide

A *divide load* is an edge with `decode_valid_i` and `op_div_i` both 1. It takes `rfa_i` and `rfb_i` (never the immediate), even if `rst` is 1.

**Finished status:**
- `rst` clears it. Reset follows the `OR_ASYNC_RST` convention of `mor1kx-defines.v`.
- A divide load with `rst` = 0 clears it. It becomes true after 32 further edges: with the load ending cycle 0, it is first true in cycle 33.
- After reset, if no divide load intervenes, it becomes true after 64 edges with `rst` = 0 (first true in the 65th cycle after the last reset edge).
- A later divide load with `rst` = 0 restarts the 32-edge timing, including during that 64-edge interval.
- Once true, it stays true until a divide load or reset.
- `decode_valid_i` without `op_div_i` does not clear it.

Divide ready = finished AND NOT `decode_valid_i`.

**Divide value.** At a load, if `op_div_signed_i` = 1, N and D are the two's-complement magnitudes of `rfa_i` and `rfb_i`, and the result is negated if their sign bits differ. Otherwise N and D are the raw values, with no negation.

The value is defined by a binary long-division bit sequence s:
- s0…s31 are the bits of N, MSB first.
- The partial remainder starts at 0.
- Step k (k = 0, 1, …) forms T = (2·remainder + s_k) mod 2^32.
- s_(k+32) is 1 if T ≥ D (unsigned), else 0.
- The new remainder is T − D·s_(k+32).

After K steps, the value is the 32-bit word s_K…s_(K+31) (s_K is the MSB), negated mod 2^32 if required. K restarts at 0 on every divide load. It advances on every other edge that ends a cycle in which finished is false, **including edges during reset**. It freezes while finished.

Consequences:
- An undisturbed divide shows partial values, then the truncated quotient at K = 32.
- A reset during or after a divide makes the value keep advancing beyond or toward K = 32 until finished again.
- D = 0 gives quotient bits of all ones before any negation.

### `alu_valid_o` (combinational)

It is 0 if (`op_div_i` and not divide ready) or (`op_mul_i` and not multiply ready). Otherwise it is 1. Both conditions apply if both strobes are set. Shift, find-one and all other operations never stall.

### Carry and overflow (combinational)

Let Z be whether `rfb_i` was 0 at the most recent divide load. Let M = A[31] XOR B[31] XOR `mul_result_o`[31], using the current A and B. M can be 1 for a zero product of operands with differing signs.

| Output | OR of these terms |
|---|---|
| `overflow_set_o` | `op_add_i`&V, `op_mul_signed_i`&M, `op_div_signed_i`&Z |
| `overflow_clear_o` | `op_add_i`&!V, `op_mul_signed_i`&!M, `op_div_signed_i`&!Z |
| `carry_set_o` | `op_add_i`&C, `op_div_unsigned_i`&Z |
| `carry_clear_o` | `op_add_i`&!C, `op_mul_unsigned_i`, `op_div_unsigned_i`&!Z |

These are not qualified by `op_mul_i`, `op_div_i`, ready status, `decode_valid_i` or `rst`. For subtraction, C is the raw carry-out (1 means no borrow).

## Corner cases

- Strobes may conflict arbitrarily. Set and clear of the same flag may then both be 1.
- Back-to-back loads restart multiply or divide timing. Multiply samples taken on non-load edges still change `mul_result_o`, without affecting readiness.
- No output is forced by `rst`. Combinational outputs keep following inputs during reset.
- Multiply and divide values before their first sample or load are unspecified.

## Where it is used

- `design/mor1kx_cpu_cappuccino.v` (`mor1kx_cpu_cappuccino`): operation strobes, opcodes, immediates and operands come from the decode-to-execute outputs (`execute_*_o`). `decode_valid_i` is `decode_valid_o`, the advance signals are `padv_*_o`, and `flag_i`/`carry_i` come from the control unit (`ctrl_flag_o`, `ctrl_carry_o`).
- `design/mor1kx_cpu_espresso.v` (`mor1kx_cpu_espresso`) and `design/mor1kx_cpu_prontoespresso.v` (`mor1kx_cpu_prontoespresso`): operations come directly from `decode_*_o`, and `decode_valid_i` is `padv_decode_o`. Both `rfa_i` and `decode_rfa_i` are `rfa_o` (likewise for B). `flag_i`/`carry_i` are `flag_o`/`carry_o`, and `fpu_round_mode_i` is tied to 0.

---

## Files

Edit: `mor1kx_execute_alu.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_execute_alu`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_decode_i` | in | 1 |  |
| `padv_execute_i` | in | 1 |  |
| `pipeline_flush_i` | in | 1 |  |
| `opc_alu_i` | in | 4 |  |
| `opc_alu_secondary_i` | in | 4 |  |
| `imm16_i` | in | 16 |  |
| `immediate_i` | in | 32 |  |
| `immediate_sel_i` | in | 1 |  |
| `decode_immediate_i` | in | 32 |  |
| `decode_immediate_sel_i` | in | 1 |  |
| `decode_valid_i` | in | 1 |  |
| `decode_op_mul_i` | in | 1 |  |
| `op_alu_i` | in | 1 |  |
| `op_add_i` | in | 1 |  |
| `op_mul_i` | in | 1 |  |
| `op_mul_signed_i` | in | 1 |  |
| `op_mul_unsigned_i` | in | 1 |  |
| `op_div_i` | in | 1 |  |
| `op_div_signed_i` | in | 1 |  |
| `op_div_unsigned_i` | in | 1 |  |
| `op_shift_i` | in | 1 |  |
| `op_ffl1_i` | in | 1 |  |
| `op_setflag_i` | in | 1 |  |
| `op_mtspr_i` | in | 1 |  |
| `op_mfspr_i` | in | 1 |  |
| `op_movhi_i` | in | 1 |  |
| `op_ext_i` | in | 1 |  |
| `op_fpu_i` | in | 8 |  |
| `fpu_round_mode_i` | in | 2 |  |
| `op_jbr_i` | in | 1 |  |
| `op_jr_i` | in | 1 |  |
| `immjbr_upper_i` | in | 10 |  |
| `pc_execute_i` | in | 32 |  |
| `adder_do_sub_i` | in | 1 |  |
| `adder_do_carry_i` | in | 1 |  |
| `decode_rfa_i` | in | 32 |  |
| `decode_rfb_i` | in | 32 |  |
| `rfa_i` | in | 32 |  |
| `rfb_i` | in | 32 |  |
| `flag_i` | in | 1 |  |
| `carry_i` | in | 1 |  |
| `flag_set_o` | out | 1 | |
| `flag_clear_o` | out | 1 | |
| `carry_set_o` | out | 1 | |
| `carry_clear_o` | out | 1 | |
| `overflow_set_o` | out | 1 | |
| `overflow_clear_o` | out | 1 | |
| `fpcsr_o` | out | 12 | |
| `fpcsr_set_o` | out | 1 | |
| `alu_result_o` | out | 32 | |
| `alu_valid_o` | out | 1 | |
| `mul_result_o` | out | 32 | |
| `adder_result_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_execute_alu.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
