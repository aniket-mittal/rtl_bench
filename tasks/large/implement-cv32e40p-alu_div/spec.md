# Implement `cv32e40p_alu_div` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_alu_div`, removed. `cv32e40p_alu_div.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_alu_div` is used.

It is instantiated in `design/cv32e40p_alu.v` (module `cv32e40p_alu`).

Graded at parameter values: `C_WIDTH = 32`, `C_LOG_WIDTH = 6` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cv32e40p_alu_div`: serial integer divider / remainder unit

## Purpose

This is a multi-cycle, radix-2 restoring-style divider used by the CPU's ALU. It computes unsigned or signed quotient or remainder, one quotient bit per clock. The caller pre-aligns the divisor (shifted left) and supplies the iteration count. A small FSM provides a valid/ready style handshake.

The behaviour below is defined for **all** input combinations, including ones that make no arithmetic sense. Implement the register-level behaviour exactly. Do not substitute a `/` or `%` operator or "fix" odd cases.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `C_WIDTH` | Operand and result width | 32 |
| `C_LOG_WIDTH` | Width of the shift/iteration count (intended to be clog2(`C_WIDTH`+1)) | 6 |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `Clk_CI` | Clock, rising edge |
| | `Rst_RBI` | Asynchronous reset, active low |
| Operands | `OpA_DI` | Dividend |
| | `OpB_DI` | Divisor, already shifted left (aligned) by the caller |
| | `OpBShift_DI` | Alignment shift amount, used as the iteration counter load value |
| | `OpBIsZero_SI` | Flag: the divisor is zero |
| | `OpBSign_SI` | Sign of the divisor (the caller gates it to 0 for unsigned operations) |
| | `OpCode_SI` | 0 = unsigned divide, 1 = signed divide, 2 = unsigned remainder, 3 = signed remainder. Bit 0 means signed; bit 1 means remainder. |
| Handshake | `InVld_SI` | Request to start an operation |
| | `OutRdy_SI` | Consumer accepts the result |
| | `OutVld_SO` | Result valid / unit not busy (see below) |
| Result | `Res_DO` | Quotient or remainder |

## State

All registers are clocked on the rising edge of `Clk_CI` and cleared asynchronously while `Rst_RBI` is low. The names below are those of the original design. Using them is recommended, as it helps equivalence matching.

| Register | Width | Reset value | Role |
|---|---|---|---|
| `State_SP` | 2 | IDLE | FSM state: IDLE, DIVIDE, FINISH (original enum declaration order) |
| `AReg_DP` | `C_WIDTH` | 0 | Partial remainder |
| `BReg_DP` | `C_WIDTH` | 0 | Shifting divisor |
| `ResReg_DP` | `C_WIDTH` | 0 | Quotient bits, stored bit-reversed |
| `Cnt_DP` | `C_LOG_WIDTH` | 0 | Iteration down-counter |
| `RemSel_SP` | 1 | 0 | Output the remainder instead of the quotient |
| `CompInv_SP` | 1 | 0 | Latched divisor sign: inverts the comparison and fills the divisor shift |
| `ResInv_SP` | 1 | 0 | Negate the output |

## FSM

Define **load** as "state is IDLE and `InVld_SI` = 1".

| State | `OutVld_SO` | Actions this cycle | Next state |
|---|---|---|---|
| IDLE, `InVld_SI` = 0 | 1 | none | IDLE |
| IDLE, `InVld_SI` = 1 (load) | 0 | load the operation | DIVIDE |
| DIVIDE | 0 | one division iteration | FINISH if `Cnt_DP` (current value) is 0, else DIVIDE |
| FINISH | 1 | none | IDLE if `OutRdy_SI` = 1, else FINISH |
| unused fourth encoding | 0 | none | stays unchanged |

- `OutVld_SO` is combinational. In IDLE it equals the inverse of `InVld_SI`.
- `InVld_SI` is ignored in DIVIDE and FINISH. Dropping it does not abort an operation.
- `OutRdy_SI` matters only in FINISH.

## Comparison signal

Call this `ge`. It is combinational and uses unsigned comparison:

`ge = ( (AReg_DP == BReg_DP) OR ((AReg_DP > BReg_DP) XOR CompInv_SP) ) AND ( (AReg_DP != 0) OR OpBIsZero_SI )`

- `OpBIsZero_SI` here is the **live input in the current cycle**. It is not latched, so it can change from one iteration to the next.
- With `CompInv_SP` = 1, the result is true when `AReg_DP` ≤ `BReg_DP`, subject to the second term.

## Register updates (when not in reset)

### On load

| Register | New value |
|---|---|
| `AReg_DP` | `OpA_DI` if `OpCode_SI[0]` AND (`OpA_DI[C_WIDTH-1]` XOR `OpBSign_SI`) is 0. Otherwise the two's complement negation of `OpA_DI` (0 − `OpA_DI`, mod 2^`C_WIDTH`). |
| `BReg_DP` | `OpB_DI` |
| `ResReg_DP` | 0 |
| `Cnt_DP` | `OpBShift_DI` |
| `RemSel_SP` | `OpCode_SI[1]` |
| `CompInv_SP` | `OpBSign_SI` (regardless of opcode) |
| `ResInv_SP` | (NOT `OpBIsZero_SI` OR `OpCode_SI[1]`) AND `OpCode_SI[0]` AND (`OpA_DI[C_WIDTH-1]` XOR `OpBSign_SI`) |

Note the polarity of the `AReg_DP` load: `OpA_DI` is loaded unchanged unless the operation is signed **and** the two sign bits differ, in which case it is negated.

### In DIVIDE (every DIVIDE cycle, including the last one with `Cnt_DP` = 0)

| Register | New value |
|---|---|
| `AReg_DP` | `AReg_DP` − `BReg_DP` (mod 2^`C_WIDTH`) if `ge`, else hold |
| `BReg_DP` | Shift right by one: {`CompInv_SP`, `BReg_DP[C_WIDTH-1:1]`} |
| `ResReg_DP` | Shift right by one with `ge` entering at the MSB: {`ge`, `ResReg_DP[C_WIDTH-1:1]`} |

The subtraction and comparison use the register values from before this edge.

### In all other non-load cycles

`AReg_DP`, `BReg_DP` and `ResReg_DP` hold. `RemSel_SP`, `CompInv_SP` and `ResInv_SP` change only on load.

### Counter

On load, `Cnt_DP` takes `OpBShift_DI`. In every other cycle, in any state, it decrements by 1 if nonzero and otherwise stays at 0. It never wraps.

## Result output

`Res_DO` is combinational from registers only, with no direct dependence on any input.

1. Select `AReg_DP` if `RemSel_SP` = 1. Otherwise select the full bit reversal of `ResReg_DP` (output bit i = `ResReg_DP[C_WIDTH-1-i]`).
2. If `ResInv_SP` = 1, output the two's complement negation of the selected value (mod 2^`C_WIDTH`). Otherwise output it unchanged.

`Res_DO` is driven in every state. During DIVIDE it shows intermediate values. After the return to IDLE it keeps showing the last result until the next load.

## Timing

Let the load happen in cycle T with `OpBShift_DI` = N.

- Cycle T: `OutVld_SO` = 0.
- Cycles T+1 to T+N+1: DIVIDE, N+1 iterations, `OutVld_SO` = 0. `Cnt_DP` reads N down to 0.
- Cycle T+N+2 onward: FINISH, `OutVld_SO` = 1, `Res_DO` stable, until a cycle with `OutRdy_SI` = 1.
- The cycle after that is IDLE. If `InVld_SI` = 1 there, a new load happens immediately and `OutVld_SO` = 0. There is no load directly from FINISH, even if `InVld_SI` and `OutRdy_SI` are both 1.
- If `OutRdy_SI` is already 1 on entering FINISH, FINISH lasts exactly one cycle.

## Corner cases

- **N = 0:** exactly one DIVIDE cycle.
- **N up to 63:** all values are legal and give N+1 iterations. When N+1 > `C_WIDTH`, the earliest quotient bits are shifted out of `ResReg_DP`. The divisor keeps shifting, filling with `CompInv_SP`.
- **Quotient alignment:** for N+1 ≤ `C_WIDTH`, the first iteration's `ge` ends up at quotient bit N and the last at bit 0. The upper quotient bits are 0.
- **Divide by zero:** there is no special path. `OpBIsZero_SI` only affects `ge` (allowing it to be true when `AReg_DP` = 0) and suppresses negation of a signed quotient at load. It does not suppress negation of a signed remainder.
- **Reset:** asserting reset at any time immediately returns to IDLE with all registers 0. So during reset `Res_DO` = 0 and `OutVld_SO` = NOT `InVld_SI`. No load takes effect while reset is held.
- **Inconsistent inputs** (for example `OpBSign_SI` = 1 with an unsigned opcode, or a flag that does not match `OpB_DI`) follow the equations above literally.

## Submodules

None. The module is self-contained.

## Where it is used

It is instantiated once, as `alu_div_i`, in `design/cv32e40p_alu.v` (module `cv32e40p_alu`), with no parameter override shown.

| Port | Connected to |
|---|---|
| `Clk_CI` / `Rst_RBI` | `clk` / `rst_n` |
| `OpA_DI` | `operand_b_i` (the ALU's operand B is the dividend) |
| `OpB_DI` | `shift_left_result` (the ALU's left shifter output, carrying the aligned divisor) |
| `OpBShift_DI` | `div_shift` |
| `OpBIsZero_SI` | `cnt_result == 0` |
| `OpBSign_SI` | `div_op_a_signed` (sign of the ALU's operand A, the divisor, as qualified for signed operations) |
| `OpCode_SI` | `operator_i[1:0]` |
| `InVld_SI` | `div_valid` |
| `OutRdy_SI` | `ex_ready_i` |
| `OutVld_SO` | `div_ready`, which drives the ALU's `ready_o` |
| `Res_DO` | `result_div`, selected onto `result_o` for the four divide/remainder operators (7-bit codes 0110000 to 0110011) |

For the exact derivation of `div_shift`, `div_valid`, `div_op_a_signed`, `shift_left_result` and `cnt_result`, see that file. The module's graded behaviour does not depend on them, since all its inputs are randomized independently.

---

## Files

Edit: `cv32e40p_alu_div.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_alu_div`

| port | dir | width | note |
|---|---|---|---|
| `Clk_CI` | in | 1 | clock, rising edge |
| `Rst_RBI` | in | 1 | reset, active high |
| `OpA_DI` | in | 32 |  |
| `OpB_DI` | in | 32 |  |
| `OpBShift_DI` | in | 6 |  |
| `OpBIsZero_SI` | in | 1 |  |
| `OpBSign_SI` | in | 1 |  |
| `OpCode_SI` | in | 2 |  |
| `InVld_SI` | in | 1 |  |
| `OutRdy_SI` | in | 1 |  |
| `OutVld_SO` | out | 1 | |
| `Res_DO` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_alu_div.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
