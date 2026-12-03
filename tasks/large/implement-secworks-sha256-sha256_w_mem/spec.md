# Implement `sha256_w_mem` in secworks_sha256

This folder holds a large design, secworks/sha256 (https://github.com/secworks/sha256), with the body of one module, `sha256_w_mem`, removed. `sha256_w_mem.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `sha256_w_mem` is used.

It is instantiated in `design/sha256_core.v` (module `sha256_core`).

## `sha256_w_mem`: message schedule for SHA-256

### Purpose

This module produces the SHA-256 message schedule word W_t for the current round. It holds a sliding window of sixteen 32-bit words, M[0] to M[15]. The window is loaded from a 512-bit message block. From round 16 onward, new schedule words are computed from the window, which shifts by one word per advance.

### Parameters

None.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk` | Clock. State updates on the rising edge. |
| | `reset_n` | Active-low **asynchronous** reset. |
| Data in | `block` | 512-bit message block, most significant word first. |
| | `round` | Current round index, 0 to 63. All 64 values are legal inputs. |
| Control | `init` | Load the window from `block`. |
| | `next` | Advance (shift) the window. Effective only when `round` is 16 or more. |
| Data out | `w` | Schedule word for `round`. |

### State

The only state is the window M[0..15], sixteen 32-bit registers. There is no FSM, counter or output register.

**Reset:** while `reset_n` is 0, all sixteen words are 0. Reset takes effect immediately on the falling edge of `reset_n`, without waiting for a clock edge. It overrides `init` and `next`. Any comment elsewhere calling this style of reset synchronous should be disregarded: the required behaviour is asynchronous.

### Computed new word

W_new is a combinational function of the **current** register contents, evaluated at all times regardless of `round`, `init` or `next`:

W_new = (s1(M[14]) + M[9] + s0(M[1]) + M[0]) mod 2^32

where:

- s0(x) = ROTR(x, 7) XOR ROTR(x, 18) XOR SHR(x, 3)
- s1(x) = ROTR(x, 17) XOR ROTR(x, 19) XOR SHR(x, 10)

ROTR is a 32-bit right rotation. SHR is a logical right shift with zero fill. All additions are 32-bit, and carries out of bit 31 are discarded.

### Output `w`

`w` is purely combinational, with zero latency from `round` and the current state.

| `round` | `w` |
|---|---|
| 0 to 15 (`round[5:4]` = 0) | M[`round[3:0]`] |
| 16 to 63 | W_new |

`w` does not depend directly on `block`, `init` or `next`. These affect it only through the registers, after a clock edge.

### Register updates (rising edge of `clk`, `reset_n` = 1)

Define "advance" as `next` = 1 **and** `round` > 15.

| Priority | Condition | New window contents |
|---|---|---|
| 1 (highest) | advance | M[i] takes the old M[i+1] for i = 0 to 14. M[15] takes W_new, computed from the old contents. |
| 2 | not advance, and `init` = 1 | M[i] takes `block[511 - 32*i : 480 - 32*i]` for i = 0 to 15. So M[0] = `block[511:480]`, M[1] = `block[479:448]`, and M[15] = `block[31:0]`. |
| 3 | otherwise | All words hold. |

All sixteen words are always written together.

### Timing

- **After a load:** from the cycle following the edge that sampled `init`, `w` reflects the new block. For `round` < 16 it shows the selected block word. For `round` ≥ 16 it shows W_new derived from the loaded block.
- **After an advance:** in the following cycle the window has shifted by one, and W_new reflects the shifted contents.
- **Normal use:** after a load, `round` steps 0 to 15 with the window static, so `w` reads the block words. From round 16, `next` is asserted each round. `w` presents W_new for the current round during that cycle, and the same value is shifted into M[15] at the closing edge.
- There is no handshake, ready or valid signalling.

### Corner cases

- `init` and `next` both 1 with `round` > 15: the advance wins and `block` is ignored.
- `init` and `next` both 1 with `round` ≤ 15: the block is loaded.
- `next` = 1 with `round` ≤ 15 and `init` = 0: nothing changes. The threshold is exact: `round` = 15 does not advance, `round` = 16 does.
- `init` loads for any value of `round`, subject only to the advance priority above.
- `init` or `next` held for several cycles acts on every rising edge. Repeated advances keep shifting, and repeated loads capture the current `block` each time.
- The module does not track how many advances have occurred, and does not check that `round` is sequential. For `round` ≥ 16, the value of `round` does not otherwise affect `w` or the new window contents.
- After reset, with no load, every word is 0, so `w` = 0 for every `round`, and advancing keeps the window at 0.

### Submodules

None. The module is self-contained.

### Where it is used

`design/sha256_core.v`, module `sha256_core`, instantiates it as `w_mem_inst`:

| Port | Connected to in `sha256_core` |
|---|---|
| `clk` | `clk` |
| `reset_n` | `reset_n` |
| `block` | `block` |
| `round` | `t_ctr_reg`, the core's 6-bit round counter (reset to 0) |
| `init` | `w_init`, a load strobe from the core's control logic |
| `next` | `w_next`, an advance strobe from the core's control logic |
| `w` | `w_data`, the schedule word consumed by the core's round computation |

The control logic that generates `w_init` and `w_next` is in the same file. The module must not rely on any restriction that logic places on these inputs, because grading drives all inputs randomly.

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
