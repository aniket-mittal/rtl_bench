# Implement `cv32e40p_alu_div` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_alu_div`, removed. `cv32e40p_alu_div.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_alu_div` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_alu.v` (module `cv32e40p_alu`).

Graded at parameter values: `C_WIDTH = 32`, `C_LOG_WIDTH = 6` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_alu_div` is a multi-cycle, bit-serial integer divider and remainder unit with a valid/ready-style handshake. It produces one quotient bit per cycle by compare-and-subtract. The caller supplies the dividend, a pre-aligned (left-shifted) divisor, and the alignment amount, which sets the number of iterations.

## Parameters

| Parameter | Meaning |
|---|---|
| `C_WIDTH` (32) | Operand and result width. All arithmetic is modulo 2^`C_WIDTH`. |
| `C_LOG_WIDTH` (6) | Width of `OpBShift_DI`. |

## Ports

- **Clock and reset:** `Clk_CI` (rising edge). `Rst_RBI` is an asynchronous, active-low reset.
- **Operation inputs:**
  - `OpA_DI`: dividend.
  - `OpB_DI`: pre-shifted divisor.
  - `OpBShift_DI`: unsigned iteration control, N (0 to 63).
  - `OpBSign_SI`: divisor sign (the user drives 0 for unsigned operations).
  - `OpBIsZero_SI`: divisor-is-zero flag.
  - `OpCode_SI`: operation select.
- **Handshake:** `InVld_SI` requests an operation. `OutRdy_SI` means the consumer takes the result. `OutVld_SO` indicates done/result valid.
- **Result:** `Res_DO`.

## Port encodings

| `OpCode_SI` | Operation | Bit 0 (signed) | Bit 1 (remainder) |
|---|---|---|---|
| 0 | unsigned divide | 0 | 0 |
| 1 | signed divide | 1 | 0 |
| 2 | unsigned remainder | 0 | 1 |
| 3 | signed remainder | 1 | 1 |

All four codes are valid. `OpBSign_SI` is **not** gated by `OpCode_SI` inside this block. It takes effect for unsigned codes too, if driven 1.

## Behaviour and timing contract

### Handshake

The block is always in one of three externally visible conditions:

1. **Idle** (after reset, or after a result is taken):
   - `OutVld_SO` = NOT `InVld_SI`, combinationally.
   - A rising edge with `InVld_SI`=1 (and reset inactive) *accepts* an operation.
   - `OutRdy_SI` is ignored.
2. **Busy:**
   - Lasts exactly N+1 cycles after the accepting edge, where N is `OpBShift_DI` at that edge.
   - `OutVld_SO`=0.
   - `InVld_SI` and `OutRdy_SI` are ignored. Nothing aborts an operation except reset.
3. **Done:**
   - Begins after the (N+1)th busy cycle. If the accept cycle is cycle 0, the first done cycle is N+2.
   - `OutVld_SO`=1, regardless of `InVld_SI`.
   - It persists until a rising edge with `OutRdy_SI`=1, after which the block is idle.
   - An `InVld_SI` present at that edge is not accepted. It can be accepted at the following edge, from idle.
   - If `OutRdy_SI`=1 in the first done cycle, done lasts one cycle.

### Which inputs are sampled when

- `OpA_DI`, `OpB_DI`, `OpBShift_DI`, `OpCode_SI` and `OpBSign_SI` matter only at the accepting edge.
- `OpBIsZero_SI` matters at the accepting edge **and is also used live, not latched, in every busy cycle**.
- `Res_DO` has no combinational path from any input. It changes only at the accepting edge, at the edge ending each busy cycle, or on reset.
- During done and idle, `Res_DO` holds its last value. This includes the cycle in which a new request is presented.

### Value of `Res_DO`

Take these values from the accepting edge:
- X = `OpA_DI`
- Y = `OpB_DI`
- s = `OpBSign_SI`
- m = `OpCode_SI[0]` AND (`OpA_DI[C_WIDTH-1]` XOR `OpBSign_SI`)

The result is defined by an arithmetic sequence over iterations k = 0…N+1, where k counts completed busy cycles.

- The initial partial remainder R(0) is −X if m=1, otherwise X.
- For k ≥ 1, the trial divisor T(k) is Y shifted right by k−1 places, with every vacated upper bit equal to s (not Y's MSB). Once k−1 ≥ `C_WIDTH`, it is all s.
- The quotient bit b(k) is 1 only if both of these hold:
  - The unsigned comparison succeeds: R(k−1) ≥ T(k) when s=0, or R(k−1) ≤ T(k) when s=1.
  - R(k−1) ≠ 0, **or** `OpBIsZero_SI`=1 during the k-th busy cycle.
- R(k) = R(k−1) − b(k)·T(k), modulo 2^`C_WIDTH`.
- Q(0) = 0, and Q(k) = 2·Q(k−1) + b(k), modulo 2^`C_WIDTH`. Older bits fall off the top when more than `C_WIDTH` iterations run.

After k busy cycles, the selected value V is R(k) if the accepted `OpCode_SI[1]`=1, otherwise Q(k).

`Res_DO` is −V (two's complement) if the negate condition holds, otherwise V. The negate condition is fixed at acceptance: m=1 AND (`OpCode_SI[1]`=1 OR `OpBIsZero_SI`=0).

Intermediate values (k = 0…N) are visible on `Res_DO` during busy cycles and must match. The final value, k = N+1, is held through done and the following idle time.

### Reset

While `Rst_RBI`=0, the block is idle, any operation is discarded, `Res_DO`=0, and `OutVld_SO` = NOT `InVld_SI`. No request is accepted. `Res_DO` stays 0 after release until an operation is accepted.

## Corner cases

- N=0 gives exactly one busy cycle.
- N > 31 is legal and runs N+1 iterations.
- With `OpBIsZero_SI` held 1 and properly formed divide-by-zero inputs, the quotient is not negated, but a signed remainder still follows the negate condition.
- A zero partial remainder produces quotient bit 0 unless `OpBIsZero_SI`=1 in that cycle, even if T(k)=0.
- With `InVld_SI` held high and `OutRdy_SI` high, operations repeat with one done cycle and then one idle accept cycle (where `OutVld_SO`=0).

## Where it is used

It is instantiated in `design/cv32e40p_alu.v` (module `cv32e40p_alu`) as the DIV/DIVU/REM/REMU unit.

| Port | Connected to |
|---|---|
| `Clk_CI`, `Rst_RBI` | `clk`, `rst_n` |
| `OpA_DI` | `operand_b_i` (dividend) |
| `OpB_DI` | `shift_left_result` (aligned divisor) |
| `OpBShift_DI` | `div_shift` |
| `OpBIsZero_SI` | `cnt_result == 0` |
| `OpBSign_SI` | `div_op_a_signed` |
| `OpCode_SI` | `operator_i[1:0]` |
| `InVld_SI` | `div_valid` |
| `OutRdy_SI` | `ex_ready_i` |
| `OutVld_SO` | `div_ready`, which drives the ALU's `ready_o` |
| `Res_DO` | `result_div`, selected onto `result_o` for divide and remainder operators |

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
