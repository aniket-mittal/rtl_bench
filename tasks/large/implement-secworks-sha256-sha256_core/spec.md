# Implement `sha256_core` in secworks_sha256

This folder holds a large design, secworks/sha256 (https://github.com/secworks/sha256), with the body of one module, `sha256_core`, removed. `sha256_core.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `sha256_core` is used and which submodules you can instantiate (`sha256_k_constants`, `sha256_w_mem`).

It is instantiated in `design/sha256.v` (module `sha256`).

## `sha256_core` specification

### Purpose

`sha256_core` is the iterative SHA-256 / SHA-224 compression engine. It processes one 512-bit message block at a time, running one round per clock for 64 rounds. It keeps the chaining hash value across blocks, so multi-block messages are handled by one "init" followed by any number of "next" operations. Message padding is not done here.

### Parameters

The module has no parameters, so there are no graded parameter values. The constants below are internal.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock. |
| | `reset_n` | **Asynchronous**, active-low reset. |
| Commands | `init` | Start hashing the first block of a message, from the standard initial hash value. |
| | `next` | Start hashing a further block, continuing from the current chaining value. |
| | `mode` | 1 = SHA-256, 0 = SHA-224. Only selects the initial hash value. |
| Data | `block` | 512-bit message block. It goes only to the message-schedule submodule. |
| Status/result | `ready` | High when the core is idle and can accept a command. Combinational from the state. |
| | `digest` | The eight chaining registers concatenated, `H0` in bits [255:224] down to `H7` in bits [31:0]. |
| | `digest_valid` | Registered flag saying a block computation has completed. |

### Submodules (reuse these; they are in the read-only files)

**`sha256_k_constants`** is the round-constant lookup.
- `round` is driven by the 6-bit round counter.
- Output `K` is the 32-bit constant Kt used in the current round.

**`sha256_w_mem`** is the message schedule.
- `clk`, `reset_n` and `block` connect straight to the core's ports.
- `round` is driven by the round counter.
- `init` is a core-internal strobe, high in exactly the idle cycles where a command is accepted (state IDLE and (`init` or `next`)).
- `next` is a core-internal strobe, high in every ROUNDS-state cycle (all 64, including the last).
- Output `w` is the 32-bit schedule word Wt used in the current round.

Both strobes are combinational and are low in all other cycles.

### State

All registers use the rising edge of `clk` and are cleared asynchronously while `reset_n` is low. Each holds its value unless an update below applies. Using these names is suggested, as it helps formal matching.

| Register | Width | Reset value |
|---|---|---|
| `a_reg` … `h_reg` (working variables) | 8 × 32 | 0 |
| `H0_reg` … `H7_reg` (chaining value) | 8 × 32 | 0 |
| `t_ctr_reg` (round counter) | 6 | 0 |
| `digest_valid_reg` | 1 | 0 |
| `sha256_ctrl_reg` (control FSM) | 2 | IDLE |

The FSM has three states, in this order: IDLE (the reset state), ROUNDS, DONE. The state encoding is not visible at any port. A natural sequential encoding in that order is expected. The fourth, unused 2-bit value is unreachable. If the FSM were in it, `ready` would be 0, no strobes would be active, and every register (including the state) would hold.

### Initial hash values

| Word | SHA-256 (`mode`=1) | SHA-224 (`mode`=0) |
|---|---|---|
| 0 | 6a09e667 | c1059ed8 |
| 1 | bb67ae85 | 367cd507 |
| 2 | 3c6ef372 | 3070dd17 |
| 3 | a54ff53a | f70e5939 |
| 4 | 510e527f | ffc00b31 |
| 5 | 9b05688c | 68581511 |
| 6 | 1f83d9ab | 64f98fa7 |
| 7 | 5be0cd19 | befa4fa4 |

### Behaviour per state

#### IDLE (`ready` = 1)

If `init` and `next` are both low, nothing changes and the FSM stays in IDLE.

If either is high, then at the clock edge:
- The round counter is cleared to 0.
- `digest_valid_reg` is cleared to 0.
- The FSM goes to ROUNDS.
- The `sha256_w_mem` `init` strobe is high during this cycle.
- The working and chaining registers load as follows:

| `init` | `next` | `a`…`h` load | `H0`…`H7` load |
|---|---|---|---|
| 1 | 0 | initial value chosen by `mode` | the same initial value |
| 0 | 1 | current `H0`…`H7` | unchanged |
| 1 | 1 | initial value chosen by `mode` (`init` wins) | initial value chosen by `mode` |

#### ROUNDS (`ready` = 0)

Every cycle performs one SHA-256 round with t = `t_ctr_reg`, Wt = `w` and Kt = `K`. All additions are modulo 2^32.

- Σ1(e) = ROTR6(e) ⊕ ROTR11(e) ⊕ ROTR25(e)
- Ch(e,f,g) = (e ∧ f) ⊕ (¬e ∧ g)
- T1 = h + Σ1(e) + Ch(e,f,g) + Wt + Kt
- Σ0(a) = ROTR2(a) ⊕ ROTR13(a) ⊕ ROTR22(a)
- Maj(a,b,c) = (a ∧ b) ⊕ (a ∧ c) ⊕ (b ∧ c)
- T2 = Σ0(a) + Maj(a,b,c)

At the edge, all of these update simultaneously from the old values:

| New | Value |
|---|---|
| a | T1 + T2 |
| b | a |
| c | b |
| d | c |
| e | d + T1 |
| f | e |
| g | f |
| h | g |

The counter increments by 1. If the counter equals 63 in this cycle, the round is still performed, the counter wraps to 0, and the FSM goes to DONE. Otherwise it stays in ROUNDS. `H0`…`H7` and `digest_valid_reg` do not change.

#### DONE (`ready` = 0)

At the edge:
- Each Hi becomes Hi + the corresponding working variable (H0+a, H1+b, …, H7+h), each a separate modulo-2^32 addition.
- `digest_valid_reg` is set to 1.
- The FSM returns to IDLE.

The working variables and counter hold. This state always lasts exactly one cycle.

### Timing

Let edge E0 be the edge at which a command is sampled in IDLE.

| Interval | Activity | `ready` | `digest_valid` |
|---|---|---|---|
| After E0, up to E64 | 64 round cycles (t = 0…63), executed at edges E1…E64 | 0 | 0 |
| After E64, up to E65 | DONE cycle | 0 | 0 |
| After E65 | IDLE; new digest visible | 1 | 1 |

- `ready` is therefore low for exactly 65 cycles.
- `digest_valid` stays high until the next accepted command or a reset. It is not a pulse.
- `digest` changes only at E0 of an `init` (it shows the initial value from then on), at the DONE edge, and on reset.
- During a `next` operation, `digest` keeps the previous chaining value until the DONE edge.
- A new command can be accepted in the very first cycle that `ready` is high again.

### Corner cases

- `init` and `next` are level-sampled and ignored outside IDLE. A command held high restarts immediately on return to IDLE, so `digest_valid` is then high for only one cycle.
- `mode` matters only in an IDLE cycle with `init` high. Changes at any other time, or with `next` alone, have no effect.
- `next` without any prior `init` since reset starts from an all-zero chaining value.
- In SHA-224 mode, `digest` still drives all 256 bits, including `H7`. No truncation or masking is applied.
- Reset at any point, including mid-computation, immediately clears all registers. While reset is held, `ready` = 1, `digest` = 0 and `digest_valid` = 0, whatever `init` and `next` do.
- `ready` depends only on the state, with no combinational path from `init` or `next`.

### Where it is used

`design/sha256.v` (module `sha256`) instantiates it as `core`:
- `clk` and `reset_n` are the wrapper's own clock and reset.
- `init`, `next` and `mode` come from the wrapper registers `init_reg`, `next_reg` and `mode_reg`. `mode_reg` resets to the SHA-256 setting.
- `block` is driven by `core_block`, formed from the wrapper's sixteen 32-bit block registers.
- `ready` and `digest_valid` are registered by the wrapper every cycle.
- `digest` is captured into the wrapper's `digest_reg` whenever `digest_valid` is high.

---

## Files

Edit: `sha256_core.v`. Only these files are graded.
Read-only (restored before grading): `design/sha256.v`, `design/sha256_k_constants.v`, `design/sha256_w_mem.v`.

## Interface of `sha256_core`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `init` | in | 1 |  |
| `next` | in | 1 |  |
| `mode` | in | 1 |  |
| `block` | in | 512 |  |
| `ready` | out | 1 | |
| `digest` | out | 256 | |
| `digest_valid` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v sha256_core.v design/sha256.v design/sha256_k_constants.v design/sha256_w_mem.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
