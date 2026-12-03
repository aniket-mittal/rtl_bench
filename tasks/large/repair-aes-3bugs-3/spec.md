# AES-128/256 Iterative Block Cipher Core (`aes_core`)

## 1. Purpose and architecture

The core implements the FIPS-197 AES block cipher on 128-bit blocks, with 128-bit or 256-bit keys, for both encryption and decryption. It is iterative: one datapath is reused for every round, and byte substitution is done one 32-bit word per clock. All round keys are expanded in advance into an internal key memory and then read during block processing.

| Module | Role |
|---|---|
| `aes_core` | Top level: control FSM, `ready`/`result_valid` flags, encrypt/decrypt multiplexing, S-box sharing |
| `aes_key_mem` | Key expansion and storage of up to 15 round keys of 128 bits |
| `aes_encipher_block` | Iterative encryption datapath and FSM |
| `aes_decipher_block` | Iterative decryption datapath and FSM, containing its own inverse S-box |
| `aes_sbox` | Forward S-box: four parallel byte lookups on a 32-bit word (combinational) |
| `aes_inv_sbox` | Inverse S-box, same word-wide structure |

Both S-boxes contain the standard FIPS-197 tables.

There is one forward S-box, shared between key expansion and encryption. The key memory owns it while key initialization is being started or is in progress. At all other times the encipher block owns it. The substituted word is broadcast to both users.

The selected datapath supplies a round number to the key memory, which returns that round key combinationally in the same cycle.

## 2. Interface

| Port | Dir | Meaning |
|---|---|---|
| `clk` | in | Clock; all state updates on the rising edge |
| `reset_n` | in | Asynchronous, active-low reset |
| `encdec` | in | 1 = encrypt, 0 = decrypt |
| `init` | in | Request key expansion |
| `next` | in | Request processing of one block |
| `key` | in, 256 | Cipher key. AES-256 uses all bits; AES-128 uses only bits 255:128 |
| `keylen` | in | 0 = AES-128 (10 rounds), 1 = AES-256 (14 rounds) |
| `block` | in, 128 | Input block (plaintext or ciphertext) |
| `ready` | out | High when the core is idle and can accept `init` or `next` |
| `result` | out, 128 | Output of the datapath selected by `encdec` |
| `result_valid` | out | High when a block operation has completed and its result is available |

### Protocol

- `init` and `next` are intended as single-cycle pulses, issued while `ready` is high. A request is accepted on the rising edge where it is sampled high with the core idle. `ready` goes low after that edge and returns high on completion. Holding a request high past completion starts the operation again.
- Run `init` after reset and after any change of `key` or `keylen`, before using `next`. The expanded keys persist, so many blocks, in either direction, can follow one `init`.
- `key` and `keylen` must be held stable for the whole key expansion. `keylen`, `encdec` and `block` should be held stable for the whole block operation.
- `init` takes priority over `next` in the top-level FSM. Asserting both together, or pulsing either while `ready` is low, is not a supported use; the submodules see these requests directly.
- `result` is a combinational selection by `encdec` between the two datapaths' block registers. It shows intermediate values while busy. It is meaningful when `result_valid` is high and `encdec` still matches the completed operation.
- `result_valid` rises together with `ready` at the end of a block operation. It stays high until the next `init` or `next` is accepted, which clears it. Completion of key expansion does not set it.

There are no error outputs. Using `next` without a prior `init` is not detected; the stored keys are used as they are (all zero after reset).

There are no module parameters. The only configuration is the run-time `keylen` and `encdec` inputs.

## 3. Data formats

- The 128-bit block and each round key are four 32-bit words. Word 0 is bits 127:96 and word 3 is bits 31:0.
- Each word is one AES state column. Its most significant byte is row 0. The first byte of the FIPS-197 byte sequence is therefore in bits 127:120.
- GF(2^8) arithmetic uses the AES polynomial; doubling is a left shift with conditional XOR of 0x1B.
- ShiftRows rotates row r left by r columns; InvShiftRows rotates it right by r columns.
- MixColumns uses the standard circulant with first row (2, 3, 1, 1). InvMixColumns uses first row (14, 11, 13, 9). Both act independently on each column.

## 4. Programmer-visible and internal state

| State | Location | Reset value |
|---|---|---|
| `ready` flag | core | 1 |
| `result_valid` flag | core | 0 |
| Core FSM | core | IDLE |
| Round-key memory, 15 × 128 bits | key memory | all zero |
| Key memory ready flag | key memory | 1 |
| Key memory FSM, round counter | key memory | IDLE, 0 |
| Two previous-key registers (128 bits each) | key memory | 0 |
| Rcon register (8 bits) | key memory | 0 |
| Block registers (4 × 32 bits), per datapath | encipher, decipher | 0, so `result` is 0 |
| Round counter, S-box word counter, per datapath | encipher, decipher | 0 |
| Ready flag and FSM, per datapath | encipher, decipher | 1, IDLE |

Reset at any time aborts all activity and discards the expanded keys.

## 5. Control

### 5.1 Top-level FSM

| State | Behaviour |
|---|---|
| IDLE | On `init`: clear `ready` and `result_valid`, go to INIT. Otherwise on `next`: clear both, go to NEXT |
| INIT | S-box assigned to key memory. When key memory reports ready: set `ready`, return to IDLE |
| NEXT | Wait for the selected datapath's ready. Then set `ready` and `result_valid`, return to IDLE |

`next` is forwarded only to the datapath selected by `encdec`. The same selection steers the round number, the result and the ready signal. `init` goes directly to the key memory.

### 5.2 Key expansion

Key memory FSM:

1. **IDLE**: on `init`, clear its ready flag and go to INIT.
2. **INIT**: reset the round counter to 0.
3. **GENERATE**: each cycle, write one round key at the counter's index and increment the counter. Leave after writing index Nr (10 or 14), so Nr+1 keys are written.
4. **DONE**: set ready and return to IDLE.

The Rcon register is preloaded with 0x8D whenever no round key is being generated. Each "advance" doubles it in GF(2^8), so the first advance yields 0x01, followed by 0x02, 0x04, …, 0x80, 0x1B, 0x36.

The S-box input is always the last word (bits 31:0) of the most recently generated key. Two transforms are derived from it:

- **T_rot**: SubWord, then rotate left by one byte, then XOR Rcon into the most significant byte.
- **T_sub**: SubWord only.

A new round key is formed from a base key with words b0..b3 and a transform T. New word 0 is b0 ⊕ T, and each following new word i is bi ⊕ new word i−1.

**AES-128**
- Index 0 is `key[255:128]`.
- Each later key uses the immediately preceding round key as base, with T_rot.
- Rcon advances on every generated index, including 0.

**AES-256**
- Index 0 is `key[255:128]` and index 1 is `key[127:0]`.
- Each later key uses the round key two positions back as base, with the S-box fed from the immediately preceding key.
- Even indices use T_rot. Odd indices use T_sub.
- Rcon advances at index 1 and at each later odd index.

The two previous-key registers hold the last two keys so that this history is available.

### 5.3 Encryption

| State | Cycles | Action |
|---|---|---|
| IDLE | — | On `next`: round counter := 0, clear ready |
| INIT | 1 | Block registers := `block` ⊕ round key 0; round counter := 1; word counter := 0 |
| SBOX | 4 | Replace words 0, 1, 2, 3 in turn with their SubWord, one per cycle |
| MAIN | 1 | If round < Nr: state := MixColumns(ShiftRows(state)) ⊕ round key[round], then back to SBOX. If round = Nr: state := ShiftRows(state) ⊕ round key[Nr], set ready, go to IDLE |

In MAIN the round counter increments and the word counter is cleared.

### 5.4 Decryption

| State | Cycles | Action |
|---|---|---|
| IDLE | — | On `next`: round counter := Nr, clear ready |
| INIT | 1 | State := InvShiftRows(`block` ⊕ round key[Nr]); word counter := 0 |
| SBOX | 4 | Apply the inverse S-box to words 0..3, one per cycle. On the fourth, decrement the round counter |
| MAIN | 1 | If round > 0: state := InvShiftRows(InvMixColumns(state ⊕ round key[round])), then back to SBOX. If round = 0: state := state ⊕ round key 0, set ready, go to IDLE |

## 6. Timing

Count rising edges after the edge that accepts the request (edge 0). The table gives the edge after which the top-level `ready` is high again.

| Operation | AES-128 | AES-256 |
|---|---|---|
| Key expansion (Nr + 4) | 14 | 18 |
| Encrypt or decrypt one block (5·Nr + 2) | 52 | 72 |

- For a block operation, the datapath loads `block` at edge 1. It finishes and raises its own ready at edge 5·Nr + 1. The top level raises `ready` and `result_valid` one edge later. `result` already holds the final value then and keeps it until that datapath starts another block.
- For key expansion, round keys are written on edges 2 through Nr + 2. The key memory raises its ready at edge Nr + 3, and the top level follows at edge Nr + 4.
- A new request may be issued in the first cycle in which `ready` is high.

## Bugs

This copy of the design has **3 independent bugs**, in different places. Each one on its own makes `aes_core` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `ready`, `result`, `result_valid`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `aes_core.v`, `aes_decipher_block.v`, `aes_encipher_block.v`, `aes_inv_sbox.v`, `aes_key_mem.v`, `aes_sbox.v`. Only these files are graded.

## Interface of `aes_core`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `encdec` | in | 1 |  |
| `init` | in | 1 |  |
| `next` | in | 1 |  |
| `key` | in | 256 |  |
| `keylen` | in | 1 |  |
| `block` | in | 128 |  |
| `ready` | out | 1 | |
| `result` | out | 128 | |
| `result_valid` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v aes_core.v aes_decipher_block.v aes_encipher_block.v aes_inv_sbox.v aes_key_mem.v aes_sbox.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
