# SHA-224/SHA-256 Hash Core (`sha256_core`)

## 1. Purpose and architecture

The core implements the SHA-256 compression function of FIPS 180-4, with SHA-224 as a selectable variant. It processes one 512-bit message block per command, at one round per clock cycle. Message padding, length encoding and splitting into blocks are the responsibility of the surrounding logic.

| Module | Role |
|---|---|
| `sha256_core` | Control FSM, round counter, working variables a–h, hash state H0–H7, round arithmetic |
| `sha256_w_mem` | Message schedule: a sliding window of sixteen 32-bit words that supplies W(t) |
| `sha256_k_constants` | Combinational lookup of the round constant K(t), indexed by the round counter |

When a command is accepted, the block is loaded into the schedule window, the working variables are initialised, and the round counter is cleared. During each of the 64 rounds, the counter selects W(t) and K(t), and the working variables are updated. A final cycle then adds the working variables into the hash state, which drives `digest`.

## 2. Interface

There are no parameters. The internal constants fix 64 rounds (final round index 63), and both SHA-224 and SHA-256 are always available.

| Port | Dir | Width | Meaning |
|---|---|---|---|
| `clk` | in | 1 | Clock; all state updates on the rising edge |
| `reset_n` | in | 1 | Asynchronous, active-low reset |
| `init` | in | 1 | Start a new message and process `block` as its first block |
| `next` | in | 1 | Process `block` as a continuation block of the current message |
| `mode` | in | 1 | 1 = SHA-256, 0 = SHA-224 |
| `block` | in | 512 | Message block; bits 511:480 are word W0, bits 31:0 are word W15 |
| `ready` | out | 1 | High when the core is idle and can accept a command |
| `digest` | out | 256 | Concatenation H0 (bits 255:224) through H7 (bits 31:0) |
| `digest_valid` | out | 1 | High when `digest` holds the result of the most recently completed block |

### Command protocol

- `init` and `next` are level-sampled on a rising clock edge, only while the core is idle (`ready` high). A one-cycle pulse is sufficient.
- Commands presented while `ready` is low are ignored and not queued.
- A command still held high when the core returns to idle is accepted again.
- If `init` and `next` are both high in an idle cycle, the command behaves as `init`.
- `block` is captured on the accepting edge. It may change freely afterwards.
- `mode` matters only on the edge that accepts `init`, where it selects the initial hash values. It has no effect on `next` or during the rounds.
- `ready` is decoded combinationally from the FSM state. It is high exactly in the idle state, including while reset is asserted.

### Digest interpretation

In SHA-256 mode the result is all 256 bits. In SHA-224 mode the result is bits 255:32 (H0–H6). Bits 31:0 still show H7, which is not part of the SHA-224 digest.

`digest` is wired directly to the H registers. It is not gated by `digest_valid`.

## 3. State and reset values

| State | Size | Reset | Description |
|---|---|---|---|
| FSM state | 2 bits | IDLE | IDLE, ROUNDS or DONE |
| Round counter t | 6 bits | 0 | Current round index |
| a–h | 8 × 32 | 0 | Working variables |
| H0–H7 | 8 × 32 | 0 | Intermediate and final hash value |
| `digest_valid` flag | 1 | 0 | Result-valid indicator |
| Schedule window | 16 × 32 | 0 | Message schedule words |

All of these reset asynchronously when `reset_n` is low. After reset, `ready` is 1, `digest_valid` is 0 and `digest` is zero. Asserting reset during a computation aborts it.

## 4. Operation

### 4.1 FSM

| State | `ready` | Actions | Next state |
|---|---|---|---|
| IDLE | 1 | On `init` or `next`: load the schedule window from `block`, load a–h, clear t, clear `digest_valid`. On `init` also load H0–H7 with the initial values. | ROUNDS if a command is present, else IDLE |
| ROUNDS | 0 | Each cycle: perform one round, advance the schedule, increment t | DONE after the cycle with t = 63, else ROUNDS |
| DONE | 0 | Add a–h into H0–H7, set `digest_valid` | IDLE |

The counter wraps from 63 to 0 on the last round.

### 4.2 Initialisation

- **On `init`:** both H0–H7 and a–h are loaded, on the same edge, with the initial values selected by `mode`.
- **On `next` alone:** H0–H7 are unchanged, and a–h are loaded from the current H0–H7 (a from H0, through h from H7).

A `next` issued without a preceding `init` simply chains from whatever H0–H7 currently hold.

| Word | SHA-256 | SHA-224 |
|---|---|---|
| H0 | 6a09e667 | c1059ed8 |
| H1 | bb67ae85 | 367cd507 |
| H2 | 3c6ef372 | 3070dd17 |
| H3 | a54ff53a | f70e5939 |
| H4 | 510e527f | ffc00b31 |
| H5 | 9b05688c | 68581511 |
| H6 | 1f83d9ab | 64f98fa7 |
| H7 | 5be0cd19 | befa4fa4 |

### 4.3 Round function

All additions are modulo 2^32. ROTR is a right rotation and SHR a logical right shift.

- Σ1(e) = ROTR6 ⊕ ROTR11 ⊕ ROTR25
- Σ0(a) = ROTR2 ⊕ ROTR13 ⊕ ROTR22
- Ch(e,f,g) = (e AND f) ⊕ (NOT e AND g)
- Maj(a,b,c) = (a AND b) ⊕ (a AND c) ⊕ (b AND c)
- T1 = h + Σ1(e) + Ch(e,f,g) + K(t) + W(t)
- T2 = Σ0(a) + Maj(a,b,c)

All working variables update simultaneously from their old values:

| New value | Source |
|---|---|
| a | T1 + T2 |
| b | a |
| c | b |
| d | c |
| e | d + T1 |
| f | e |
| g | f |
| h | g |

In DONE, each Hi becomes Hi plus the corresponding working variable (H0 + a, H1 + b, through H7 + h).

### 4.4 Message schedule

For t from 0 to 15, W(t) is read directly from window entry t, and the window does not move.

For t from 16 to 63, W(t) is computed combinationally as σ1(w14) + w9 + σ0(w1) + w0, where wN denotes window entry N, and:

- σ0(x) = ROTR7 ⊕ ROTR18 ⊕ SHR3
- σ1(x) = ROTR17 ⊕ ROTR19 ⊕ SHR10

On each of these rounds, the window also shifts at the clock edge: entry i takes the old entry i+1 for i from 0 to 14, and entry 15 takes the newly computed W(t). This realises the standard recurrence W(t) = σ1(W(t−2)) + W(t−7) + σ0(W(t−15)) + W(t−16).

A new command reloads all sixteen entries.

### 4.5 Round constants

K(t) are the standard FIPS 180-4 SHA-256 constants, used for both modes (hexadecimal, in increasing t):

| t | K(t) … K(t+7) |
|---|---|
| 0 | 428a2f98 71374491 b5c0fbcf e9b5dba5 3956c25b 59f111f1 923f82a4 ab1c5ed5 |
| 8 | d807aa98 12835b01 243185be 550c7dc3 72be5d74 80deb1fe 9bdc06a7 c19bf174 |
| 16 | e49b69c1 efbe4786 0fc19dc6 240ca1cc 2de92c6f 4a7484aa 5cb0a9dc 76f988da |
| 24 | 983e5152 a831c66d b00327c8 bf597fc7 c6e00bf3 d5a79147 06ca6351 14292967 |
| 32 | 27b70a85 2e1b2138 4d2c6dfc 53380d13 650a7354 766a0abb 81c2c92e 92722c85 |
| 40 | a2bfe8a1 a81a664b c24b8b70 c76c51a3 d192e819 d6990624 f40e3585 106aa070 |
| 48 | 19a4c116 1e376c08 2748774c 34b0bcb5 391c0cb3 4ed8aa4a 5b9cca4f 682e6ff3 |
| 56 | 748f82ee 78a5636f 84c87814 8cc70208 90befffa a4506ceb bef9a3f7 c67178f2 |

## 5. Timing

Let edge E0 be the rising edge that accepts a command.

| Edge / interval | Effect |
|---|---|
| E0 | Block captured, a–h loaded, t = 0, `digest_valid` cleared; H loaded if `init`. `ready` falls after this edge. |
| E1 – E64 | Rounds t = 0 to 63, one per edge |
| E65 | H0–H7 updated, `digest_valid` set, FSM returns to IDLE |
| After E65 | `ready` = 1, `digest_valid` = 1, `digest` final |

- `ready` is therefore low for 65 clock cycles per block.
- The earliest edge that can accept the following command is E66, giving a minimum of 66 cycles per block.
- `digest_valid` stays high, and `digest` stays stable, while the core idles. Both persist until the next accepted command or reset.
- During the rounds, `digest` is stable: it shows the initial values (after `init`) or the previous chaining value (after `next`).
- `digest_valid` rises after every block, including intermediate blocks of a multi-block message. The user decides which result is final.

There are no error or exception conditions.

## 6. Reference results

For the single padded block of the three-byte message "abc" (issued with `init`):

- **SHA-256:** ba7816bf 8f01cfea 414140de 5dae2223 b00361a3 96177a9c b410ff61 f20015ad
- **SHA-224 (bits 255:32):** 23097d22 3405d822 8642a477 bda255b3 2aadbce4 bda0b3f7 e36c9da7

## Bugs

This copy of the design has **3 independent bugs**, in different places. Each one on its own makes `sha256_core` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `ready`, `digest`, `digest_valid`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `sha256_core.v`, `sha256_k_constants.v`, `sha256_w_mem.v`. Only these files are graded.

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

    iverilog -g2012 -s tb -o sim public_tb.v sha256_core.v sha256_k_constants.v sha256_w_mem.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
