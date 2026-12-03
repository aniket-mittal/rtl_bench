# Implement `aes_encipher_block` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_encipher_block`, removed. `aes_encipher_block.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_encipher_block` is used. You may instantiate modules from `design/`.

It is instantiated in `design/aes_core.v` (module `aes_core`).

## Purpose

`aes_encipher_block` performs AES block encryption (FIPS-197) of one 128-bit block with a 128-bit or 256-bit key schedule. Round keys are supplied externally, selected by `round`. S-box substitution is also external: the module presents 32 bits on `sboxw` and receives the substituted 32 bits on `new_sboxw` in the same cycle.

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `reset_n` | Rising-edge clock; asynchronous, active-low reset |
| Command | `next`, `keylen` | Start request; key length select |
| Round key | `round`, `round_key` | Round-key index out; the corresponding key in |
| S-box | `sboxw`, `new_sboxw` | Word to substitute out; substituted word in |
| Data | `block`, `new_block` | Plaintext in; working and final result out |
| Status | `ready` | 1 when idle and able to accept `next` |

## Behaviour and timing contract

### Output nature and reset

No output depends combinationally on any current data or control input. `round`, `new_block` and `ready` change only after a rising clock edge or on reset. `sboxw` depends only on the progress of the operation and on the current `new_block`.

While `reset_n` is 0 (taking effect immediately, without a clock edge): `ready`=1, `round`=0, `new_block`=0, `sboxw`=0. Reset aborts any operation.

### Idle

While `ready`=1, `sboxw`=0, and `new_block` and `round` hold their values. A rising edge with `ready`=1 and `next`=1 accepts a request. After that edge `ready`=0 and `round`=0, while `new_block` is still unchanged.

### Operation schedule

Once accepted, an operation advances on every rising edge. There are no stalls.

1. **Initial cycle** (first cycle after acceptance): `round`=0 and `sboxw`=0. At its ending edge, `new_block` becomes `block` XOR `round_key`, using the values in this cycle, and `round` becomes 1. `block` is not used at any other time, including the acceptance edge.

2. **Rounds**, each of exactly 5 cycles, with `round` constant at the round number k (starting at 1):
   - **Cycles 1 to 4 (substitution):** in these cycles, in order, `sboxw` equals column 0, 1, 2, then 3 of the current `new_block`. At each ending edge, that same column of `new_block` is replaced by `new_sboxw`. The other columns hold. `round_key`, `keylen` and `block` have no effect.
   - **Cycle 5 (combine):** `sboxw`=0. `keylen` in this cycle sets Nr (0 gives 10, 1 gives 14).
     - If `round` < Nr, at the ending edge `new_block` becomes MixColumns(ShiftRows(`new_block`)) XOR `round_key`. `round` increments, `ready` stays 0, and the next round begins.
     - Otherwise (`round` ≥ Nr), at the ending edge `new_block` becomes ShiftRows(`new_block`) XOR `round_key`. `round` increments, `ready` becomes 1, and the operation ends.

### Latency

With `keylen` stable, `ready` is low for 1 + 5·Nr cycles: 51 for AES-128 and 71 for AES-256. The result is valid on `new_block` when `ready` returns to 1. It is held until the initial cycle of a later operation ends, or until reset. After completion, `round` holds the final round number plus 1 (11 or 15 with stable `keylen`).

Intermediate values are visible on `new_block` throughout an operation.

## Port encodings and function

`keylen`: 0 = AES-128 (Nr = 10); 1 = AES-256 (Nr = 14).

**Byte layout:** column 0 is bits [127:96], column 1 is [95:64], column 2 is [63:32], and column 3 is [31:0]. Within a column, row 0 is the most significant byte and row 3 the least significant.

**ShiftRows:** the output byte at column c, row r equals the input byte at column (c + r) mod 4, row r.

**MixColumns:** applied to each column independently. The output byte in row r equals 2·(input row r) XOR 3·(input row r+1) XOR (input row r+2) XOR (input row r+3), with row indices mod 4.

Multiplication is in GF(2^8). Multiplying by 2 is a left shift truncated to 8 bits, XORed with 0x1b if the original bit 7 was 1. Multiplying by 3 is that result XOR the original byte.

The module does no substitution itself. It stores whatever `new_sboxw` supplies, which need not be a true S-box value.

## Corner cases

- `next` is ignored whenever `ready`=0, including the last combine cycle. It is not remembered.
- If `next` is held high, a new request is accepted at the first edge ending a cycle with `ready`=1. `ready` is then high for just that one cycle between operations.
- `keylen` matters only in combine cycles and is not latched at start. Changing it mid-operation changes when the operation ends. For example, `keylen`=0 in a combine cycle with `round` ≥ 10 ends the operation there. `round` never exceeds 15.
- `round_key` is used only at the edges ending the initial and combine cycles, with its value in that cycle.
- A new operation after an abort or completion starts with the same full schedule, beginning at column 0.

## Where it is used

`design/aes_core.v` (module `aes_core`) instantiates it as the encryption datapath:

- `clk`, `reset_n`, `keylen` and `block` come from the core's corresponding signals.
- `next` is driven by the core's `enc_next` request.
- `round` goes out as `enc_round_nr`, which is multiplexed into the round address of `aes_key_mem`. That module returns `round_key`.
- `sboxw` goes out as `enc_sboxw`, which is multiplexed with the key memory's request into a shared `aes_sbox`. Its output drives `new_sboxw`.
- `new_block` and `ready` return to the core as `enc_new_block` and `enc_ready`.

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
