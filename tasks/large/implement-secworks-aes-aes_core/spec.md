# Implement `aes_core` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_core`, removed. `aes_core.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_core` is used. You may instantiate modules from `design/`.

It is instantiated in `design/aes.v` (module `aes`).

## Purpose

`aes_core` is the AES block-cipher core of the design. It expands a 128- or 256-bit key on `init`, and encrypts or decrypts one 128-bit block on `next`. It reports availability on `ready` and completion of a block operation on `result_valid`.

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `reset_n` | Rising-edge clock; asynchronous, active-low reset |
| Commands | `init`, `next` | Level-sampled requests: expand key, process block |
| Mode | `encdec`, `keylen` | Direction and key size |
| Data in | `key`, `block` | Cipher key and input block |
| Status | `ready`, `result_valid` | Core available; block result complete |
| Data out | `result` | Output of the selected cipher direction |

## Port encodings

| Port | Value | Meaning |
|---|---|---|
| `encdec` | 1 / 0 | encrypt / decrypt |
| `keylen` | 0 | AES-128 (10 rounds), key is `key[255:128]` |
| `keylen` | 1 | AES-256 (14 rounds), key is `key[255:0]` |

Blocks and keys use FIPS-197 byte order, with the first byte in the most significant bits. There are no illegal encodings.

## Behaviour and timing contract

### Reset

While `reset_n` is 0, and immediately on its assertion, `ready` = 1, `result_valid` = 0 and `result` = 0. All activity is aborted, and previously expanded key material is discarded.

### `ready` and `result_valid`

Both change only on a rising clock edge (or reset).

- **Acceptance:** at an edge where `ready` = 1, `init` = 1 or `next` = 1 starts a core operation. After that edge `ready` = 0 and `result_valid` = 0.
- **Priority:** if both are 1, the core operation is a key operation.
- **Key operation completion:** at the first later edge at which key expansion is complete, `ready` becomes 1. `result_valid` stays 0.
- **Block operation completion:** at the first later edge at which the cipher direction selected by the **current** `encdec` is not busy, both `ready` and `result_valid` become 1.
- Otherwise both hold. `result_valid` therefore stays 1 until the next accepted command or reset.
- While `ready` = 0, `init` and `next` do not affect which completion the core is waiting for. A new command can be accepted at the first edge after `ready` has returned to 1.

### Underlying activities

Key expansion, encryption and decryption each run independently once started, and are **not** all gated by `ready`:

- At any edge with `init` = 1, key expansion starts if it is not already running. This applies even while the core is busy with a block.
- At any edge with `next` = 1, the direction selected by `encdec` starts if that direction is not already running. This applies even if `ready` = 0, or if `init` is also 1. The other direction receives no start request.
- A request to an activity that is already running does not restart it.

Consequently, changing `encdec` during a block operation to a direction that is idle completes the core operation at the next edge (subject to the acceptance edge coming first). The originally started direction keeps running in the background. Likewise, if the newly selected direction is also busy, the core waits for that one.

### Live inputs

The core takes no command-time snapshot of `key`, `keylen`, `block` or `encdec`. Each affects the activities in whichever cycles the AES algorithm implementation consumes it.

### Round keys

In every cycle, the round key supplied to cipher processing is the stored round key for the round currently needed by the direction selected by the **current** `encdec`. If the other direction is running in the background, it receives that same key, not the one for its own round. Round keys are those left by prior expansion, including partial or disturbed expansions. `next` is accepted even if no key has been expanded since reset.

### Shared forward S-box

Key expansion and encryption share one 32-bit-wide forward S-box lookup (four parallel byte substitutions). Decryption is unaffected. In each cycle exactly one of them owns its input:

- **Key expansion owns it** when `ready` = 1 and `init` = 1, and in every cycle of an ongoing core key operation, including the one ending in its completion edge.
- **Encryption owns it** in all other cycles: idle without `init`, and throughout a core block operation, even if `init` pulses.

Both always see the same substituted output, namely that of the owner's word. A non-owner that is running therefore computes with the wrong substitution data, and this corruption must be reproduced. Examples are key expansion started during a block operation, or background encryption during a key operation.

### `result`

`result` is combinational in `encdec`: it shows the current 128-bit working output of encryption when `encdec` = 1, and of decryption when `encdec` = 0. Toggling `encdec` switches it within the same cycle. It is not gated or zeroed by `ready` or `result_valid`. Intermediate values are visible while that direction runs, and its last value holds while it is idle. After an undisturbed operation it equals the FIPS-197 cipher or inverse cipher of the block.

### Cycle-exact reference

The per-cycle durations of the three activities, their intermediate `result` values, and their sampling of live inputs must match the AES building blocks in the read-only design sources. Their behaviour is normative for this contract, together with the start, round-key selection and S-box sharing rules above.

## Corner cases

- `init` and `next` together while `ready` = 1: key expansion and the selected cipher direction both start; `ready` tracks only key expansion; `result_valid` stays 0. Key expansion owns the S-box.
- If key expansion is already running (started while the core was busy) when a key operation is accepted, completion follows the end of that running expansion.
- Held-high `next` or `init` starts new operations whenever the relevant conditions above permit.
- `result_valid` = 1 does not freeze `result`; changing `encdec`, or background activity, can change it.

## Where it is used

`design/aes.v` (module `aes`) instantiates it as the cipher engine behind a register interface. `init` and `next` come from registered command bits. `encdec` and `keylen` come from configuration registers, and `key` and `block` from the key and block registers. `clk` and `reset_n` are the wrapper's own. The wrapper registers `ready`, `result_valid` and `result` every cycle.

---

## Files

Edit: `aes_core.v`. Only these files are graded.
Read-only (restored before grading): `design/aes.v`, `design/aes_decipher_block.v`, `design/aes_encipher_block.v`, `design/aes_inv_sbox.v`, `design/aes_key_mem.v`, `design/aes_sbox.v`.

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

    iverilog -g2012 -s tb -o sim public_tb.v aes_core.v design/aes.v design/aes_decipher_block.v design/aes_encipher_block.v design/aes_inv_sbox.v design/aes_key_mem.v design/aes_sbox.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
