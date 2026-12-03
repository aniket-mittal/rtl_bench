# Implement `sha256_w_mem` in secworks_sha256

This folder holds a large design, secworks/sha256 (https://github.com/secworks/sha256), with the body of one module, `sha256_w_mem`, removed. `sha256_w_mem.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `sha256_w_mem` is used. You may instantiate modules from `design/`.

It is instantiated in `design/sha256_core.v` (module `sha256_core`).

## Purpose

`sha256_w_mem` is the SHA-256 message schedule. It accepts a 512-bit message block and supplies the 32-bit schedule word W for the compression rounds. The first 16 words come from the block, and later words follow the FIPS 180-4 expansion recurrence.

## Parameters

None.

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock and reset | `clk` | in | Rising-edge clock. |
| | `reset_n` | in | Asynchronous, active-low reset. |
| Data | `block` | in | 512-bit message block, sampled only on a load edge. |
| | `round` | in | Unsigned round number, 0 to 63. It selects the output and qualifies `next`. |
| Control | `init` | in | Request to load `block`. |
| | `next` | in | Request to advance the schedule by one word. |
| Result | `w` | out | 32-bit schedule word. |

## Behaviour and timing contract

### Edge events

Each rising edge of `clk` with `reset_n` high is classified from the values of `init`, `next` and `round` at that edge.

| `next` and `round` ≥ 16 | `init` | Event |
|---|---|---|
| true | 0 or 1 | **Advance**. `init` and `block` are ignored. |
| false | 1 | **Load** of `block`. This includes `init` = 1 with `next` = 1 and `round` < 16. |
| false | 0 | None. The schedule is unchanged. |

`next` with `round` < 16 has no effect.

### Schedule sequence

The observable history defines a sequence of 32-bit words W(0), W(1), W(2), … and an offset k.

- The **origin** is the most recent load edge or reset, whichever is later.
- If the origin is a load, W(0) to W(15) are the sixteen words of the `block` value sampled at that edge, most significant first. So W(0) = `block[511:480]`, W(1) = `block[479:448]`, and so on to W(15) = `block[31:0]`.
- If the origin is reset, W(0) to W(15) are all zero.
- For every t ≥ 16, W(t) = σ1(W(t−2)) + W(t−7) + σ0(W(t−15)) + W(t−16), modulo 2^32.
- k is the number of advance edges since the origin. A load or reset returns k to 0. k has no upper limit: the recurrence simply continues, with no wrap and no saturation, however many advances occur.

### Output `w`

| `round` | `w` |
|---|---|
| 0 to 15 | W(k + `round`) |
| 16 to 63 | W(k + 16), the same for every `round` value in this range |

`w` is a combinational function of the current `round` and the history above. A change on `round` affects `w` in the same cycle.

`block`, `init` and `next` have no combinational path to `w`. Their effect appears only after the rising edge, giving one cycle of latency. During a load or advance cycle, `w` still reflects the history before that edge.

There is no valid flag, handshake, stall or busy indication. `w` is always driven according to the table, including when no request is active.

### Reset

Asserting `reset_n` low takes effect immediately, without waiting for a clock edge. While it is low, `w` is 0 for every `round`, and `init` and `next` are ignored. After release, `w` stays 0 until a load edge brings in nonzero data. Advances after reset with no load keep `w` at 0.

## Port encodings

For a 32-bit unsigned word x, ROTR n is a right rotation by n bits and SHR n is a logical right shift by n bits (zero fill).

- σ0(x) = ROTR7(x) XOR ROTR18(x) XOR SHR3(x)
- σ1(x) = ROTR17(x) XOR ROTR19(x) XOR SHR10(x)

All additions are unsigned 32-bit, and carries out of bit 31 are discarded.

## Corner cases

- **Intended use:** after a load, present `round` = 0 to 15 with no advances to read W(0) to W(15). Then, for each t from 16 to 63, present `round` = t with `next` = 1. `w` shows W(t) in that cycle, provided exactly t−16 advances have occurred since the load.
- **Round number versus offset:** for `round` ≥ 16, the output depends on the number of advances, not on the numeric value of `round`. Skipped, repeated or out-of-order values are not checked or corrected.
- **Reading low rounds after advancing:** `round` < 16 returns W(k + `round`), not the original block word.
- **Back-to-back requests:** consecutive loads each replace the schedule, and the last one wins. Consecutive advance edges each increment k.
- **Simultaneous requests:** with `init`, `next` and `round` ≥ 16 all active, only the advance happens.
- **Holding `init`:** `init` reloads on every qualifying edge, using the `block` value at that edge.

## Where it is used

It is instantiated once, as `w_mem_inst`, in `design/sha256_core.v` (module `sha256_core`):

| Port | Connection in `sha256_core` |
|---|---|
| `clk`, `reset_n` | The core's clock and reset. |
| `block` | The core's `block` signal. |
| `round` | The core's round counter, `t_ctr_reg`. |
| `init` | `w_init`, from the core's control logic. |
| `next` | `w_next`, from the core's control logic. |
| `w` | Drives `w_data`, the schedule word consumed by the core's round computation. |

The grading contract covers all input combinations, not only those the core produces.

---

## Files

Edit: `sha256_w_mem.v`. Only these files are graded.
Read-only (restored before grading): `design/sha256.v`, `design/sha256_core.v`, `design/sha256_k_constants.v`.

## Interface of `sha256_w_mem`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `block` | in | 512 |  |
| `round` | in | 6 |  |
| `init` | in | 1 |  |
| `next` | in | 1 |  |
| `w` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v sha256_w_mem.v design/sha256.v design/sha256_core.v design/sha256_k_constants.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
