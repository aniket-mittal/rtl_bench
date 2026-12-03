# Implement `mor1kx_execute_alu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_execute_alu`, removed. `mor1kx_execute_alu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_execute_alu` is used and which submodules you can instantiate (`pfpu32_top`).

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `FEATURE_FPU = "NONE"`, `OPTION_SHIFTER = "BARREL"`, `CALCULATE_BRANCH_DEST = "FALSE"` (the defaults in the header). The module only has to be correct at these values.

## `mor1kx_execute_alu` specification

### Purpose

This is the execute-stage ALU of the mor1kx OpenRISC CPU. It provides:

- an adder/subtractor
- integer compare, which generates flag set/clear
- logic operations (also used to pass data for mtspr/mfspr)
- conditional move, movhi, find-first/last-one and a shifter
- a multi-cycle multiplier and a serial divider
- carry and overflow set/clear generation
- a "result valid" signal that stalls the pipeline for multi-cycle operations

### Parameters and graded values

| Parameter | Graded value | Meaning and effect |
|---|---|---|
| OPTION_OPERAND_WIDTH | 32 | Datapath width |
| FEATURE_OVERFLOW | "ENABLED" | If "NONE", both overflow outputs are 0 |
| FEATURE_CARRY_FLAG | "ENABLED" | If "NONE", both carry outputs are 0 |
| FEATURE_MULTIPLIER | "THREESTAGE" | Multiplier implementation (other options: PIPELINED, SERIAL, SIMULATION, NONE) |
| FEATURE_DIVIDER | "SERIAL" | Divider implementation (other options: SIMULATION, NONE) |
| FEATURE_ADDC | "ENABLED" | Has no effect inside this module |
| FEATURE_SRA | "ENABLED" | Enables arithmetic right shift |
| FEATURE_ROR | "NONE" | Rotate right is disabled |
| FEATURE_EXT | "NONE" | Sign/zero extension is disabled, so the extension result is constant 0 |
| FEATURE_CMOV | "ENABLED" | Conditional move (if disabled, its result is 0) |
| FEATURE_FFL1 | "ENABLED" | Combinational ff1/fl1 ("REGISTERED" is another option; any other value than "NONE" is combinational) |
| FEATURE_CUST1..8 | "NONE" | Unused |
| FEATURE_FPU | "NONE" | No FPU |
| OPTION_SHIFTER | "BARREL" | Combinational shifter ("SERIAL" is another option) |
| CALCULATE_BRANCH_DEST | "FALSE" | See the operand selection below |

Only the graded configuration needs to be reproduced. Other variants are optional.

### Ports

- **Clock and reset:** `clk` (rising edge) and `rst` (active high). Reset affects only the divider control registers.
- **Pipeline control:**
  - `decode_valid_i` marks that a new instruction is entering execute. It starts or restarts the multi-cycle operations.
  - `padv_decode_i`, `padv_execute_i` and `pipeline_flush_i` are unused in the graded configuration.
- **Opcodes:** `opc_alu_i` is the primary ALU opcode. `opc_alu_secondary_i` is the secondary opcode (compare condition, shift type, ff1/fl1 select).
- **Immediates:**
  - `immediate_i` and `immediate_sel_i` are the execute-stage immediate and its select.
  - `imm16_i` and `immjbr_upper_i` are used only for branch destination calculation, so they are unused here.
  - `decode_immediate_i`, `decode_immediate_sel_i`, `decode_rfa_i`, `decode_rfb_i` and `decode_op_mul_i` are used only by the PIPELINED multiplier, so they are unused here.
- **Operation strobes:**
  - Used: `op_alu_i`, `op_add_i`, `op_mul_i`, `op_mul_signed_i`, `op_mul_unsigned_i`, `op_div_i`, `op_div_signed_i`, `op_div_unsigned_i`, `op_shift_i`, `op_ffl1_i`, `op_setflag_i`, `op_mtspr_i`, `op_mfspr_i`, `op_movhi_i`, `op_ext_i`.
  - Unused here: `op_jbr_i`, `op_jr_i`, `pc_execute_i`.
- **FPU:** `op_fpu_i` and `fpu_round_mode_i` are unused. `fpcsr_o` and `fpcsr_set_o` are the FPU status outputs.
- **Adder control:** `adder_do_sub_i` and `adder_do_carry_i`.
- **Operands and flags:** `rfa_i`, `rfb_i`, `flag_i`, `carry_i`.
- **Outputs:**
  - `flag_set_o`, `flag_clear_o`, `carry_set_o`, `carry_clear_o`, `overflow_set_o`, `overflow_clear_o`
  - `alu_result_o`, `alu_valid_o`
  - `mul_result_o` (multiplier output)
  - `adder_result_o` (raw adder output)

### Behaviour

The numeric opcode values below are the usual ones. Use the macros from `mor1kx-defines.v`, which are authoritative. All outputs are combinational functions of the current inputs and the internal registers.

#### Operands

- A = `rfa_i`.
- B = `immediate_i` if `immediate_sel_i`, else `rfb_i`.
- When CALCULATE_BRANCH_DEST = "TRUE" (not graded), jumps and branches substitute the PC and a sign-extended {`immjbr_upper_i`, `imm16_i`, 00} offset.

#### Adder

- Bm = ~B if `adder_do_sub_i`, else B.
- cin = `adder_do_sub_i` OR (`adder_do_carry_i` AND `carry_i`).
- {cout, S} = A + Bm + cin, evaluated to 33 bits.
- `adder_result_o` = S.
- Signed adder overflow V: A[31] equals Bm[31], and S[31] differs from A[31].
- Unsigned adder overflow is cout, used as is, including for subtraction.

#### Compare and flag

- eq = (A == B).
- lts = S[31] XOR V.
- ltu = NOT cout.

lts and ltu always come from the adder output, whatever `adder_do_sub_i` and the carry controls are. Do not replace them with direct magnitude comparators.

The condition c is selected by the full `opc_alu_secondary_i`:

| Macro (`OR1K_COMP_OPC_*`) | Usual value | c |
|---|---|---|
| EQ | 0x0 | eq |
| NE | 0x1 | !eq |
| GTU | 0x2 | !(eq or ltu) |
| GEU | 0x3 | !ltu |
| LTU | 0x4 | ltu |
| LEU | 0x5 | eq or ltu |
| GTS | 0xA | !(eq or lts) |
| GES | 0xB | !lts |
| LTS | 0xC | lts |
| LES | 0xD | eq or lts |
| any other | | 0 |

- `flag_set_o` = `op_setflag_i` AND c.
- `flag_clear_o` = `op_setflag_i` AND NOT c.

An unlisted code with `op_setflag_i` high therefore asserts clear.

#### Logic unit

A 4-bit truth table L is indexed per bit by {A[i], B[i]}, with A[i] as the index MSB. L is chosen in this order, later rules overriding earlier ones:

1. From `opc_alu_i`: AND (0x3) gives 1000, OR (0x4) gives 1110, XOR (0x5) gives 0110, anything else gives 0000.
2. If `op_alu_i` is 0, L = 0000.
3. If `op_mfspr_i` or `op_mtspr_i`, L = 1110 (OR), regardless of `op_alu_i` and `opc_alu_i`.

The logic result bit i is L[{A[i], B[i]}]. "Logic active" means L ≠ 0. It does not depend on whether the result is nonzero.

#### Conditional move

- It is active when `op_alu_i` is high and `opc_alu_i` equals `OR1K_ALU_OPC_CMOV` (0xE).
- Its value is A if `flag_i`, else B.

#### Shifter (barrel, always valid)

- The shift amount is B[4:0].
- The shift type is the low `OR1K_ALU_OPC_SECONDARY_WIDTH` bits of `opc_alu_secondary_i`, compared with the `OR1K_ALU_OPC_SECONDARY_SHRT_*` macros.
- SLL (usually 0): logical left shift of A.
- SRA (usually 2): arithmetic right shift of A, filling with A[31].
- SRL (usually 1), ROR (usually 3, disabled here) and **every other code**: logical right shift of A.
- If ROR were enabled, it would rotate right.

#### Find first / last one (combinational, always valid)

This operates on A. The result is a value from 0 to 32, zero-extended.

- If `opc_alu_secondary_i[2]` = 1 (fl1): the index of the highest set bit plus 1.
- If it is 0 (ff1): the index of the lowest set bit plus 1.
- If A = 0, the result is 0 in both cases.

#### Extension

With FEATURE_EXT = "NONE", the extension result is constant 0. Drive it with a constant.

#### Three-stage multiplier

None of these registers has a reset, and `rst` is ignored. Please keep these names, inside a generate block labelled `threestagemultiply`, to help equivalence matching.

| Register | Width | Update on each rising edge |
|---|---|---|
| `mul_opa`, `mul_opb` | 32 | Load A and B (B includes the immediate selection) when `op_mul_i`, else hold. `decode_valid_i` does not matter. |
| `mul_result1` | 32 | Always loads the low 32 bits of `mul_opa` × `mul_opb`. |
| `mul_result2` | 32 | Always loads `mul_result1`. |
| `mul_valid_shr` | 3 | If `decode_valid_i`: load {0, 0, `op_mul_i`}. Otherwise, if bit 2 is set: hold. Otherwise: shift left by one, inserting 0. |

- The multiplier result M is `mul_result2`, and `mul_result_o` = M.
- Multiplier valid = `mul_valid_shr[2]` AND NOT `decode_valid_i`.
- Signed multiply overflow MV = M[31] XOR A[31] XOR B[31]. It uses the current A and B and the current M, whether or not M is valid. A zero product with differing operand signs therefore reports overflow.
- Unsigned multiply overflow is always 0.

#### Serial divider

The divider uses `rfa_i` and `rfb_i` directly, **never the immediate**. Keep the register names below.

**Control registers** are `div_count` (6 bits) and `div_done` (1 bit). Their clocked process uses sensitivity "posedge clk" followed by the `` `OR_ASYNC_RST `` macro from the defines. Priority, highest first:

1. `rst`: `div_done` = 0, `div_count` = 0.
2. `decode_valid_i` and `op_div_i`: `div_done` = 0, `div_count` = 32.
3. `div_count` == 1: `div_done` = 1, and the count holds.
4. `div_done` is 0: `div_count` decrements by 1.
5. Otherwise both hold.

After reset with no divide started, the count wraps from 0 to 63, counts down to 1, and then sets done.

**Datapath registers** are `div_n`, `div_d`, `div_r` (32 bits each), `div_neg` and `div_by_zero_r`. They are clocked on `clk` only, with **no reset**, and `rst` does not gate them.

- **Load**, when `decode_valid_i` and `op_div_i`:
  - `div_r` = 0.
  - `div_by_zero_r` = (`rfb_i` == 0).
  - If `op_div_signed_i`: `div_n` and `div_d` take the two's-complement magnitude of `rfa_i` and `rfb_i` respectively (negated only if that operand's bit 31 is set). `div_neg` = `rfa_i[31]` XOR `rfb_i[31]`.
  - If not signed: `div_n` = `rfa_i`, `div_d` = `rfb_i`, `div_neg` = 0.
  - `op_div_unsigned_i` plays no part in loading.
- **Step**, otherwise, when the current `div_done` is 0:
  - Let T = {`div_r[30:0]`, `div_n[31]`}.
  - Let D = T − `div_d`, computed in 33 bits with both operands zero-extended.
  - If D[32] = 0 (no borrow): `div_r` = D[31:0], and `div_n` = {`div_n[30:0]`, 1}.
  - Otherwise: `div_r` = T, and `div_n` = {`div_n[30:0]`, 0}.
- Otherwise they hold.

**Outputs:**

- Quotient Q = two's complement of `div_n` if `div_neg`, else `div_n`.
- Divider valid = `div_done` AND NOT `decode_valid_i`.
- The divide-by-zero indication Z is the `div_by_zero_r` register. It persists until the next divide load.

#### `alu_result_o` (first matching condition wins)

1. Logic active: the logic result.
2. CMOV active: the cmov value.
3. `op_movhi_i`: `immediate_i`.
4. `op_ext_i`: the extension result (0).
5. `op_mul_i`: M.
6. (FPU arithmetic valid, which never occurs with no FPU.)
7. `op_shift_i`: the shifter result.
8. `op_div_i`: Q.
9. `op_ffl1_i`: the ff1/fl1 result.
10. Otherwise: S.

Results are shown even when not yet valid.

#### Overflow and carry

None of these is qualified by a valid signal, `op_mul_i` or `op_div_i`. The terms within each output are ORed, so multiple strobes can assert both set and clear.

| Output | Terms |
|---|---|
| `overflow_set_o` | (`op_add_i` & V), (`op_mul_signed_i` & MV), (`op_div_signed_i` & Z) |
| `overflow_clear_o` | (`op_add_i` & !V), (`op_mul_signed_i` & !MV), (`op_div_signed_i` & !Z) |
| `carry_set_o` | (`op_add_i` & cout), (`op_div_unsigned_i` & Z) |
| `carry_clear_o` | (`op_add_i` & !cout), (`op_mul_unsigned_i`), (`op_div_unsigned_i` & !Z) |

All are forced to 0 if the corresponding FEATURE parameter is "NONE".

#### Valid and FPU outputs

- `alu_valid_o` = NOT ( (`op_div_i` & !divider valid) OR (`op_mul_i` & !multiplier valid) ). Shift, ff1/fl1 and FPU never stall in this configuration.
- `fpcsr_o` is all zeros and `fpcsr_set_o` = 0.

### Timing

- **Multiply:** let edge 0 be an edge with `decode_valid_i` and `op_mul_i` high. After it, `mul_valid_shr` is 001. After edge 2 it is 100, so valid is high in the third cycle (if `decode_valid_i` is low) and stays high until a later `decode_valid_i` edge reloads it. With stable operands and `op_mul_i` held, the operands are captured at edge 0, `mul_result1` at edge 1 and M at edge 2.
- **Divide:** operands load at edge 0. 32 steps occur on edges 1 to 32, and `div_done` is set on edge 32. Q is then stable and valid until the next load or reset.
- A new `decode_valid_i` with the relevant op restarts an operation at any time. In any cycle where `decode_valid_i` is high, both multi-cycle valids read 0.
- A `decode_valid_i` without `op_div_i` does not disturb the divider.
- A `decode_valid_i` without `op_mul_i` clears `mul_valid_shr`.

### Corner cases

- Divide by zero with an unsigned divide yields all ones. With a signed divide, that value is negated if `div_neg` is set.
- `rst` during a divide clears done and count immediately (per the reset style). The datapath keeps stepping, or loads if `decode_valid_i` and `op_div_i` are high.
- Conflicting or multiple op strobes are legal inputs. Follow the priorities and OR terms above exactly.

### Submodules

None in the graded configuration. `pfpu32_top` is instantiated only when FEATURE_FPU ≠ "NONE". In that case it drives the FPU result, valid, compare and `fpcsr_o` paths. Formal-only helper code (under `FORMAL`) is not required.

### Where it is used

- **`design/mor1kx_cpu_cappuccino.v` (`mor1kx_cpu_cappuccino`):**
  - The op, operand, immediate and adder-control inputs come from the decode-to-execute stage signals (`execute_*_o`).
  - The `decode_*` inputs come from the decode outputs, and `decode_valid_i` is `decode_valid_o`.
  - `padv_decode_i` and `padv_execute_i` are `padv_decode_o` and `padv_execute_o`.
  - `flag_i`, `carry_i` and `fpu_round_mode_i` come from ctrl (`ctrl_flag_o`, `ctrl_carry_o`, `ctrl_fpu_round_mode_o`).
  - `pc_execute_i` is `pc_decode_to_execute`.
  - All the listed parameters are passed down.
- **`design/mor1kx_cpu_espresso.v` (`mor1kx_cpu_espresso`) and `design/mor1kx_cpu_prontoespresso.v` (`mor1kx_cpu_prontoespresso`):**
  - The inputs come straight from decode (`decode_*_o`).
  - Both `rfa_i`/`rfb_i` and `decode_rfa_i`/`decode_rfb_i` are `rfa_o`/`rfb_o`.
  - `decode_valid_i` is `padv_decode_o`.
  - `flag_i` and `carry_i` are `flag_o` and `carry_o`.
  - `pc_execute_i` is `spr_ppc_o`.
  - `fpu_round_mode_i` is tied to 0.
  - `pipeline_flush_i` is `pipeline_flush_o`.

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
