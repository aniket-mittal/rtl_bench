# Implement `ibex_ex_block` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_ex_block`, removed. `ibex_ex_block.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_ex_block` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `RV32M = 1`, `RV32B = 1`, `BranchTargetALU = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose
`ibex_ex_block` is the execute stage of the core. It provides the integer and bit-manipulation ALU, an iterative multiply/divide unit that reuses the ALU adder, and a separate branch-target adder.

## Parameters
Graded values: `RV32M`=1 (slow iterative multiply/divide), `RV32B`=1 (balanced bit-manipulation), `BranchTargetALU`=1 (dedicated target adder).

## Ports
- **Clock/reset:** `clk_i`; `rst_ni`, asynchronous, active low.
- **ALU:** `alu_operator_i`, operands a and b (called a, b below), and `alu_instr_first_cycle_i` (first cycle of the instruction).
- **Branch target:** `bt_a_operand_i`, `bt_b_operand_i`.
- **Mul/div:** `multdiv_operator_i`; `mult_sel_i`/`div_sel_i` (select); `mult_en_i`/`div_en_i` (advance); `multdiv_signed_mode_i`; operands; `multdiv_ready_id_i` (consumer accepts the result); `data_ind_timing_i` (disables early exits).
- **Intermediate storage (held outside):** `imd_val_we_o`, `imd_val_d_o`, `imd_val_q_i`. Word 0 is bits [67:34] with enable bit 0. Word 1 is bits [33:0] with enable bit 1.
- **Results:** `alu_adder_result_ex_o`, `result_ex_o`, `branch_target_o`, `branch_decision_o`, `ex_valid_o`.

## Behaviour and timing contract
Let MD = `mult_sel_i | div_sel_i`. All outputs are combinational. Only mul/div history (and external `imd_val_q_i`) makes them depend on past cycles.

- `branch_target_o` = `bt_a_operand_i + bt_b_operand_i`, modulo 2^32, always.
- `branch_decision_o` is the comparison result (below), even when MD=1.
- `alu_adder_result_ex_o` is the ALU sum when MD=0, and the mul/div sum when MD=1.
- When MD=0: `result_ex_o` is the ALU result. `imd_val_we_o`[1]=0, and `imd_val_we_o`[0] is as listed for multicycle ops. Word 0 of `imd_val_d_o` is {2'b0, X} and word 1 is 0. X = a unless stated. `ex_valid_o` = NOT(OR of `imd_val_we_o`).
- When MD=1: the mul/div contract below applies.

## Port encodings

### Adder and comparison (MD=0)
The sum is a+b. It is a−b for operators 1, 25–34, 43 and 44. It is (a<<1, 2 or 3)+b for 22, 23 and 24.

E means the adder output is zero. G ("a ≥ b") is NOT sum[31] if a[31]=b[31]. Otherwise it is a[31] XOR s, where s=1 for signed operators 25, 27, 31, 33 and 43.

The comparison result is: 29: E; 30: !E; 27, 28, 33, 34: G; 25, 26, 31, 32, 43, 44: !G; all other operators: E. When MD=1 the same rule applies, with E taken from the mul/div sum and G using that sum's bit 31 and the ALU operands and operator.

### Shift amount n (5 bits)
F = `alu_instr_first_cycle_i`. For funnel ops (47 FSL, 48 FSR), let h=b[5]; otherwise h=0. n = b[4:0] if F XOR h is 1, else (32−b[4:0]) mod 32. This applies to every shift-based operator, including single-bit and GREV/GORC. BFP is the exception.

### ALU results
| op | result |
|---|---|
|0,1,22–24|adder|
|2,3,4|a^b, a\|b, a&b|
|5,6,7|a^~b, a\|~b, a&~b|
|8,9,10|arithmetic right, logical right, left shift of a by n|
|11,12|right, left shift of a by n, filling ones|
|13 ROR, 14 ROL, 47, 48|multicycle, below|
|15 GREV, 16 GORC|Apply stages k=0..4 in order (swap adjacent 2^k-bit groups) when c[k]=1. c[2:0] is n[0] replicated; c[4:3] is n[3] replicated. GREV replaces the value with the swapped value; GORC ORs the swapped value into it|
|25–30,43,44|zero-extended comparison result|
|31–34|comparison ? a : b|
|35,36,37|{b[15:0],a[15:0]}; {b[31:16],a[31:16]}; {16'b0,b[7:0],a[7:0]}|
|38,39|sign-extend a[7:0], a[15:0]|
|40,41,42|leading zeros, trailing zeros (32 if a=0), population count of a|
|45 CMOV, 46 CMIX|multicycle|
|49,50,51|a with bit n set, cleared, inverted|
|52|(a>>n)&1|
|55 BFP|len=b[27:24] (0 means 16), off=b[20:16], m=2^len−1: (a & ~(m<<off)) \| ((b&m)<<off), 32 bits|
|17–21, 53, 54, 56–127|0|

### Multicycle ALU ops (MD=0)
For these, `imd_val_we_o`=01 when F=1 and 00 when F=0. Let P = `imd_val_q_i`[65:34].
- CMOV: result = (b==0) ? a : P; X=a.
- CMIX: X=a&b; result = P \| (a&b).
- ROL, ROR, FSL, FSR: S is a shifted by n with zero fill. ROL shifts left if F, else right. ROR is the opposite. FSL shifts left if F XOR h, else right. FSR is the opposite of FSL. X=S. If n=0, result = h ? a : P; otherwise result = P \| S.

## Multiply/divide (MD=1)
`multdiv_operator_i`: 0 MULL, 1 MULH, 2 DIV, 3 REM. `multdiv_signed_mode_i`[0]/[1] mark operand a/b as signed. sa = op_a[31]&mode[0] and sb = op_b[31]&mode[1]. A={sa,op_a} and B={sb,op_b}, both 33 bits.

W = `imd_val_q_i`[66:34]. `imd_val_d_o` word 0 = {1'b0, W'}, where W'=W unless stated. Word 1 = 0. `imd_val_we_o` = {0, !stall}.

**Progress.** An operation advances one cycle at a rising edge only if MD=1, (`mult_en_i | div_en_i`)=1 and there is no stall. Otherwise its position and everything it has captured are unchanged. Deasserting select or enable pauses it; it does not abort. A stall occurs only in a completion cycle (a multiply's last cycle, or a divide's result cycle) with `multdiv_ready_id_i`=0. The current operator and operand inputs are used in every cycle, so changing the operator mid-operation changes the rule applied from that cycle without restarting. The captured multiplicand and the quotient are one shared value (M/Q). The captured multiplier and divisor are likewise shared (Y). All captures happen only on advancing edges.

**Sum.** T is the 34-bit sum of two 33-bit terms, and `alu_adder_result_ex_o` = T[32:1].
- Multiply operators: T = W + {~(M[32]&Y[0]), M[31:0] & {32{Y[0]}}}. For MULH in a last-iteration cycle, the second term is instead its complement: {M[32]&Y[0], ~(M[31:0]&{32{Y[0]}})}.
- DIV/REM: the adder output is a difference x−y modulo 2^32. In the first cycle it is 0−op_b; in the second, 0−op_a; in the third, 0−op_b; in the sign-correction cycle, 0−W[31:0]; in iteration, last-iteration and result cycles, W[31:0]−Y[31:0].

**Result.** `result_ex_o` = `div_en_i` ? W[31:0] : T[31:0].

**First cycle** (idle). The iteration number i is set to 31.
- MULL: W'={~(A[32]&op_b[0]), A[31:0]&op_b[0] replicated}; M=A<<1; Y=B>>1 (logical). Next is the last iteration if `data_ind_timing_i`=0 and B>>1 is 0; otherwise iteration.
- MULH: W'={1, ~(A[32]&op_b[0]), A[31:1]&op_b[0] replicated}; M=A; Y=B>>1. Next is iteration.
- DIV: W'=all ones; record z = (adder output == 0). REM: W'=A, and z is unchanged. For both, if z-condition "adder output is 0" holds and `data_ind_timing_i`=0, next is the result cycle; otherwise the second cycle.

**Second cycle.** Q becomes 0. The dividend magnitude N is captured as sa ? adder output : op_a. **Third cycle.** Y = sb ? adder output : op_b (zero-extended). W'={32'b0, N[31]}. Then iteration.

**Iteration** (i decrements on each advance).
- MULL: W'=T[32:0]; M<<=1; Y>>=1. Go to the last iteration if i=1, or if `data_ind_timing_i`=0 and the shifted Y is 0.
- MULH: W'=T[33:1]; Y>>=1. Go to the last iteration if i=1.
- DIV/REM: ge = (W[31]==Y[31]) ? !adder[31] : W[31]. The remainder r = ge ? adder output : W[31:0]. W'={r, N[i−1]}. Q gains bit i if ge. Go to the last iteration if i=1.

**Last iteration.**
- Multiply: W'=T[32:0]; this is the completion cycle, and the next advance returns to idle.
- DIV: W' = Q with bit i ORed in if ge (i is 0 in a full run). REM: W'={0,r}. Both go to sign correction.

**Sign correction.** DIV: if (sa^sb) and not z, W'={0,adder output}. REM: if sa, the same. Otherwise W'=W. Then the result cycle.

**Result cycle.** This is the completion cycle; the next advance returns to idle.

**`ex_valid_o`** is 1 in every result cycle, and in a last-iteration cycle when the current operator is a multiply. Otherwise it is 0. It does not depend on enables or ready.

**Reset** returns to idle and clears i, M/Q, Y, N and z. Outputs remain the combinational functions above.

## Corner cases
- A full MULH takes 33 cycles from the first cycle to completion inclusive. MULL takes at most that, and at least 2.
- A full divide takes 37 cycles. Early divide-by-zero takes 2. The quotient is then all ones and the remainder A.
- Back-to-back operations can start in the cycle after an accepted completion.
- With MD=1 and enables low, `imd_val_we_o`[0] is still 1 unless stalled.

## Where it is used
`design/ibex_core.v` (module `ibex_core`) instantiates it. The ID stage drives operators, operands, selects, enables, first-cycle and ready, and holds the intermediate words. `data_ind_timing` comes from control/status configuration. The adder result also goes to the load/store unit.

*Verification note: only this module's source was supplied, so the ALU and multiply/divide details rely on knowledge of upstream Ibex. Check them against the original by simulation.*

---

## Files

Edit: `ibex_ex_block.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_ex_block`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `alu_operator_i` | in | 7 |  |
| `alu_operand_a_i` | in | 32 |  |
| `alu_operand_b_i` | in | 32 |  |
| `alu_instr_first_cycle_i` | in | 1 |  |
| `bt_a_operand_i` | in | 32 |  |
| `bt_b_operand_i` | in | 32 |  |
| `multdiv_operator_i` | in | 2 |  |
| `mult_en_i` | in | 1 |  |
| `div_en_i` | in | 1 |  |
| `mult_sel_i` | in | 1 |  |
| `div_sel_i` | in | 1 |  |
| `multdiv_signed_mode_i` | in | 2 |  |
| `multdiv_operand_a_i` | in | 32 |  |
| `multdiv_operand_b_i` | in | 32 |  |
| `multdiv_ready_id_i` | in | 1 |  |
| `data_ind_timing_i` | in | 1 |  |
| `imd_val_q_i` | in | 68 |  |
| `imd_val_we_o` | out | 2 | |
| `imd_val_d_o` | out | 68 | |
| `alu_adder_result_ex_o` | out | 32 | |
| `result_ex_o` | out | 32 | |
| `branch_target_o` | out | 32 | |
| `branch_decision_o` | out | 1 | |
| `ex_valid_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_ex_block.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
