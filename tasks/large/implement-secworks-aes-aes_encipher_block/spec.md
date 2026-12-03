# Implement `aes_encipher_block` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_encipher_block`, removed. `aes_encipher_block.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_encipher_block` is used.

It is instantiated in `design/aes_core.v` (module `aes_core`).

## Specification: `aes_encipher_block`

### Purpose
This is the iterative AES encryption datapath and its controller, for 128-bit or 256-bit keys. It processes one 128-bit block over multiple cycles:

- It does an initial AddRoundKey.
- Each round then does SubBytes one 32-bit word per cycle, using an **external** S-box.
- One further cycle does ShiftRows, MixColumns (skipped in the last round) and AddRoundKey.

Round keys come from outside. The module presents a round number on `round` and consumes `round_key`.

### Parameters
None.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock |
| | `reset_n` | **Asynchronous**, active-low reset |
| Control | `next` | Request to start encrypting a block |
| | `keylen` | 0 = AES-128 (Nr = 10), 1 = AES-256 (Nr = 14) |
| | `ready` | Registered; 1 after reset and after an operation completes, 0 while busy |
| Key interface | `round` | Current value of the round counter (registered) |
| | `round_key` | Round key, used combinationally in the cycle it is needed |
| S-box interface | `sboxw` | Word sent to the external S-box (combinational from state) |
| | `new_sboxw` | Substituted word returned in the same cycle |
| Data | `block` | Plaintext input |
| | `new_block` | The 128-bit working state register (ciphertext when done) |

### Behaviour

#### State elements
All are clocked on the rising edge of `clk` and asynchronously reset while `reset_n` is 0.

| Register | Width | Reset value |
|---|---|---|
| Data words W0, W1, W2, W3 | 4 × 32 | 0 |
| Word counter (SubBytes index) | 2 | 0 |
| Round counter | 4 | 0 |
| Ready flag | 1 | 1 |
| Control state: IDLE, INIT, SBOX, MAIN | 4 states | IDLE |

A register holds its value unless an update is listed below.

#### Outputs
- `new_block` = {W0, W1, W2, W3}, with W0 in bits [127:96] and W3 in bits [31:0]. It always shows the registers, including intermediate values while busy.
- `round` = round counter.
- `ready` = ready flag.
- `sboxw`: in state SBOX it is the data word selected by the word counter (0→W0, 1→W1, 2→W2, 3→W3). In **every other state it is 32'h0**.

None of the outputs depends combinationally on any input, apart from the asynchronous effect of `reset_n` on the registers.

#### Control state machine

**IDLE**
- If `next` = 1: the round counter is cleared to 0, the ready flag is cleared to 0, and the state goes to INIT.
- The data words and word counter are unchanged.
- If `next` = 0: nothing changes.

**INIT** (one cycle, unconditional)
- {W0..W3} ← `block` XOR `round_key`. `block` and `round_key` are sampled in this cycle, not in the cycle where `next` was accepted.
- The round counter increments.
- The word counter is cleared to 0.
- The state goes to SBOX.

**SBOX**
- Only the data word selected by the current word counter is loaded with `new_sboxw`. The other three words hold.
- The word counter increments modulo 4.
- If the word counter (value before the increment) is 3, the state goes to MAIN. Otherwise it stays in SBOX.
- The round counter and ready flag are unchanged.

**MAIN** (one cycle)
- The word counter is cleared to 0.
- The round counter increments (4-bit).
- Nr is chosen from the **live** value of `keylen` in this cycle: 14 if 1, 10 if 0. `keylen` is not latched at start.
- If round counter (value before the increment) < Nr, as an unsigned compare:
  - {W0..W3} ← MixColumns(ShiftRows(S)) XOR `round_key`
  - The state goes to SBOX.
- Otherwise (greater than or equal to Nr):
  - {W0..W3} ← ShiftRows(S) XOR `round_key`
  - The ready flag is set to 1.
  - The state goes to IDLE.

Here S = {W0, W1, W2, W3} as held before the clock edge.

#### Transformations

**Byte numbering.** Within each 32-bit word, byte 0 is bits [31:24], byte 1 is [23:16], byte 2 is [15:8] and byte 3 is [7:0].

**ShiftRows.** For i = 0..3, with indices taken mod 4, output word i consists of the following, MSB first:

| Output byte | Source |
|---|---|
| 0 | byte 0 of Wi |
| 1 | byte 1 of W(i+1) |
| 2 | byte 2 of W(i+2) |
| 3 | byte 3 of W(i+3) |

**MixColumns.** This is applied independently to each of the four words, preserving word order. Define:
- x2(a) = (a shifted left by 1, truncated to 8 bits) XOR (8'h1b if a[7] = 1, else 0)
- x3(a) = x2(a) XOR a

For input bytes b0..b3, the output bytes are:

| Output byte | Value (⊕ = XOR) |
|---|---|
| 0 (MSB) | x2(b0) ⊕ x3(b1) ⊕ b2 ⊕ b3 |
| 1 | b0 ⊕ x2(b1) ⊕ x3(b2) ⊕ b3 |
| 2 | b0 ⊕ b1 ⊕ x2(b2) ⊕ x3(b3) |
| 3 (LSB) | x3(b0) ⊕ b1 ⊕ b2 ⊕ x2(b3) |

### Timing
Let edge E0 be the edge at which IDLE samples `next` = 1.

- **After E0:** `ready` = 0, `round` = 0, state INIT. `new_block` still holds its old value.
- **After E1:** `new_block` = `block` XOR `round_key` (both as sampled at E1), `round` = 1, state SBOX.
- **Each round k (1..Nr):**
  - There are four SBOX cycles, processing words 0, 1, 2, 3 in order, followed by one MAIN cycle.
  - `round` = k throughout these five cycles.
- **Completion:** with constant `keylen`, `ready` rises after edge E0 + 1 + 5·Nr, which is E51 for AES-128 and E71 for AES-256.
- **After completion:** `round` holds Nr + 1 (11 or 15) and `new_block` holds the ciphertext until a new operation changes them.

### Corner cases
- `next` is level-sampled only in IDLE and is ignored in all other states. If it is held high, a new operation starts on the first edge in IDLE, so `ready` is high for exactly one cycle between operations.
- Starting a new operation clears `round` at E0. The previous result stays on `new_block` until E1.
- If `keylen` changes mid-operation, only its value during each MAIN cycle matters. For example, switching to 0 when the round counter is already 10 or more makes the next MAIN cycle the final one. Switching to 1 before the round-10 MAIN cycle extends the operation to 14 rounds.
- `new_sboxw` is ignored outside SBOX. `block` is used only in INIT. `round_key` is used only in INIT and MAIN.
- While `reset_n` = 0: `ready` = 1, `round` = 0, `new_block` = 0 and `sboxw` = 0, regardless of the other inputs. Reset takes effect immediately, without a clock edge, and aborts any operation.

### Submodules
None. The S-box is **not** instantiated inside this module. It is reached only through `sboxw` and `new_sboxw`. All other logic (ShiftRows, MixColumns, XOR) is local. The provided header begins with `default_nettype none`, so every internal signal must be explicitly declared.

### Where it is used
`design/aes_core.v`, module `aes_core`, instance `enc_block`:

| Port | Connection in `aes_core` |
|---|---|
| `clk`, `reset_n` | Core clock and reset |
| `next` | `enc_next` |
| `keylen` | Core `keylen` |
| `round` | `enc_round_nr`, which feeds the selection of `muxed_round_nr` into the key memory `aes_key_mem` |
| `round_key` | `round_key` from `aes_key_mem` |
| `sboxw` | `enc_sboxw`, which feeds the selection of `muxed_sboxw` into the shared `aes_sbox` instance (also used by the key memory) |
| `new_sboxw` | `new_sboxw`, the output of that shared S-box |
| `block` | Core `block` |
| `new_block` | `enc_new_block`, a source for the core result |
| `ready` | `enc_ready` |

---

## Files

Edit: `aes_encipher_block.v`. Only these files are graded.
Read-only (restored before grading): `design/aes.v`, `design/aes_core.v`, `design/aes_decipher_block.v`, `design/aes_inv_sbox.v`, `design/aes_key_mem.v`, `design/aes_sbox.v`.

## Interface of `aes_encipher_block`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `next` | in | 1 |  |
| `keylen` | in | 1 |  |
| `round_key` | in | 128 |  |
| `new_sboxw` | in | 32 |  |
| `block` | in | 128 |  |
| `round` | out | 4 | |
| `sboxw` | out | 32 | |
| `new_block` | out | 128 | |
| `ready` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v aes_encipher_block.v design/aes.v design/aes_core.v design/aes_decipher_block.v design/aes_inv_sbox.v design/aes_key_mem.v design/aes_sbox.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
