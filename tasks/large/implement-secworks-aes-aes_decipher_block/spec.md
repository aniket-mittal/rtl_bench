# Implement `aes_decipher_block` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_decipher_block`, removed. `aes_decipher_block.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_decipher_block` is used. You may instantiate modules from `design/`.

It is instantiated in `design/aes_core.v` (module `aes_core`).

## Purpose

`aes_decipher_block` performs AES block decryption (FIPS-197 inverse cipher) on one 128-bit block, with a 128-bit or 256-bit key schedule. It does not store or expand keys. It presents a round number on `round` and receives the matching round key on `round_key`. It processes one block at a time.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock |
| | `reset_n` | Asynchronous, active-low reset |
| Control | `next` | Request to start decrypting a block |
| | `keylen` | Key length select |
| | `ready` | 1 when idle and able to accept `next` |
| Key | `round` | Number of the round key currently wanted |
| | `round_key` | Round key supplied by the environment |
| Data | `block` | Ciphertext input |
| | `new_block` | Working value and, on completion, plaintext |

## Behaviour and timing contract

All three outputs are registered. They change only at a rising edge of `clk` or on assertion of reset. No output depends combinationally on any input other than the asynchronous effect of `reset_n`.

**Reset.** While `reset_n` is 0, `ready` = 1, `round` = 0 and `new_block` = 0. This takes effect immediately, without a clock edge, and aborts any operation. `next` has no effect during reset.

**Idle.** While `ready` = 1 and `next` = 0, `new_block` and `round` hold, whatever the other inputs do.

**Acceptance (edge E0).** A rising edge with reset inactive, `ready` = 1 before the edge, and `next` = 1 starts an operation. Let N = 10 if `keylen` = 0 and N = 14 if `keylen` = 1, sampled at E0 only. After E0, `ready` = 0 and `round` = N. `new_block` is unchanged.

Edges below are numbered E1, E2, ... consecutively after E0. There are no stalls.

| Edge | Effect on `new_block` (values on the right are those just before or at that edge) |
|---|---|
| E1 | becomes InvShiftRows(`block` XOR `round_key`) |
| E(5k+2), k = 0..N−1 | bits [127:96] are replaced by their InvSubBytes; other bits hold |
| E(5k+3) | same for bits [95:64] |
| E(5k+4) | same for bits [63:32] |
| E(5k+5) | same for bits [31:0] |
| E(5k+1), k = 1..N−1 | becomes InvShiftRows(InvMixColumns(`new_block` XOR `round_key`)) |
| E(5N+1) | becomes `new_block` XOR `round_key` (the plaintext); `ready` becomes 1 |

**`round`.** It equals N from after E0 until E5. At each edge E(5k), k = 1..N, it becomes N−k. It therefore reaches 0 at E(5N) and stays 0 after completion, until the next acceptance or reset. It changes at no other time.

**Latency.** `ready` returns to 1 after E51 for N = 10 and after E71 for N = 14.

**Input sampling during an operation.**
- `block` is used only at E1, not at E0.
- `round_key` is used only at E1 and at each E(5k+1), k = 1..N. The value present at that edge is used. At those edges `round` shows N−k (N at E1, 0 at the last).
- `round_key` is ignored at all other edges.

**Output validity.** `new_block` is visible throughout, including all the intermediate values above, and must match every cycle. After completion it holds the plaintext until E1 of a later operation, or until reset.

## Port encodings and functions

| `keylen` | Key size | N |
|---|---|---|
| 0 | AES-128 | 10 |
| 1 | AES-256 | 14 |

**Byte layout** (`block`, `round_key`, `new_block`). The 16 bytes are numbered 0 to 15 from the most significant end: byte 0 is bits [127:120] and byte 15 is bits [7:0]. Byte number 4c+r is row r of column c (r and c in 0..3). Column 0 is bits [127:96].

**InvShiftRows.** The output byte at row r, column c equals the input byte at row r, column (c − r) mod 4. Row 0 is unchanged.

**InvSubBytes.** Each byte is independently mapped through the FIPS-197 inverse S-box. For example, 0x00 maps to 0x52 and 0x63 maps to 0x00.

**InvMixColumns.** Each column, taken as a vector from row 0 to row 3, is multiplied by the matrix below. Arithmetic is in GF(2^8) modulo x^8+x^4+x^3+x+1 (0x11B), and addition is XOR.

| Output row | × input row 0 | × row 1 | × row 2 | × row 3 |
|---|---|---|---|---|
| 0 | 0x0E | 0x0B | 0x0D | 0x09 |
| 1 | 0x09 | 0x0E | 0x0B | 0x0D |
| 2 | 0x0D | 0x09 | 0x0E | 0x0B |
| 3 | 0x0B | 0x0D | 0x09 | 0x0E |

## Corner cases

- `next` is ignored at every edge where `ready` was 0 before the edge, including E(5N+1). Requests are not queued.
- If `next` is held at 1, a new operation is accepted at E(5N+2), so `ready` is high for exactly one cycle between operations.
- Changes on `keylen` after E0 do not affect the running operation.
- At acceptance, `new_block` still shows the previous result (or 0 after reset).
- A `next` present at the first rising edge after reset release is accepted.
- After a reset in mid-operation, the following operation behaves exactly like a first one, with all four 32-bit substitution steps starting again from bits [127:96].
- `round_key` is used as supplied. The module does not check that it corresponds to `round`.

## Where it is used

It is instantiated in `design/aes_core.v`, module `aes_core`, as `dec_block`:
- `clk` and `reset_n` connect to the core's clock and reset.
- `next` is driven by the core's `dec_next`, its start request for decryption.
- `keylen` and `block` come from the core's `keylen` and `block` signals.
- `round_key` comes from the `aes_key_mem` instance. `round` leaves as `dec_round_nr`, which feeds the core's round-number selection for that key memory.
- `new_block` and `ready` go to the core as `dec_new_block` and `dec_ready`.

---

## Files

Edit: `aes_decipher_block.v`. Only these files are graded.
Read-only (restored before grading): `design/aes.v`, `design/aes_core.v`, `design/aes_encipher_block.v`, `design/aes_inv_sbox.v`, `design/aes_key_mem.v`, `design/aes_sbox.v`.

## Interface of `aes_decipher_block`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `next` | in | 1 |  |
| `keylen` | in | 1 |  |
| `round_key` | in | 128 |  |
| `block` | in | 128 |  |
| `round` | out | 4 | |
| `new_block` | out | 128 | |
| `ready` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v aes_decipher_block.v design/aes.v design/aes_core.v design/aes_encipher_block.v design/aes_inv_sbox.v design/aes_key_mem.v design/aes_sbox.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
