# Implement `aes_decipher_block` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_decipher_block`, removed. `aes_decipher_block.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_decipher_block` is used and which submodules you can instantiate (`aes_inv_sbox`).

It is instantiated in `design/aes_core.v` (module `aes_core`).

## Purpose

`aes_decipher_block` is the iterative AES block decryption datapath and its controller, for AES-128 and AES-256. It processes one 128-bit block at a time. Round keys come from an external key memory, addressed by the `round` output. Inverse SubBytes is done 32 bits per clock through one shared inverse S-box submodule. All other round transforms act on the full 128 bits in one clock.

## Parameters

The module has no parameters, so it is graded in a single configuration.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk` | Rising-edge clock. |
| | `reset_n` | **Asynchronous**, active-low reset of all state. |
| Control | `next` | Start request. Acted on only when the controller is idle. |
| | `keylen` | Key length: 0 = AES-128 (10 rounds), 1 = AES-256 (14 rounds). |
| | `ready` | 1 when idle or finished, 0 while processing. Registered. |
| Key interface | `round` | Index of the round key currently wanted. It is the round counter register. |
| | `round_key` | Round key for the current `round`. Used in the same cycle it is presented. |
| Data | `block` | Input ciphertext block. |
| | `new_block` | The 128-bit internal state register (the result when finished). |

## Behaviour

### State

All outputs come directly from registers. No input has a combinational path to any output (asynchronous reset aside).

| Register | Width | Reset value | Visible as |
|---|---|---|---|
| Block words W0, W1, W2, W3 | 32 each | 0 | `new_block` = {W0, W1, W2, W3}, with W0 in bits 127:96 |
| Round counter | 4 | 0 | `round` |
| Ready flag | 1 | **1** | `ready` |
| Word counter (SWC) | 2 | 0 | internal |
| Controller state | 4 states: IDLE, INIT, SBOX, MAIN | IDLE | internal |

While `reset_n` is low, all registers are held at their reset values, regardless of the clock and other inputs. Any registers not listed as updated in a given cycle hold their value.

### Controller, per state (actions take effect at the rising clock edge)

**IDLE**
- If `next` = 0, nothing changes.
- If `next` = 1:
  - The round counter loads 14 if `keylen` = 1, else 10.
  - `ready` becomes 0.
  - The state goes to INIT.
  - The block words and SWC are unchanged.

**INIT** (unconditional, one cycle)
- All four block words load InvShiftRows(`block` XOR `round_key`). `block` and `round_key` are the values in this cycle, not those present when `next` was seen.
- SWC is cleared to 0.
- The state goes to SBOX.

**SBOX** (four cycles)
- Only the block word selected by SWC (0 → W0, 1 → W1, 2 → W2, 3 → W3) is replaced by InvSubWord of its current value. The other three words hold.
- SWC increments, wrapping from 3 to 0.
- When SWC = 3, the round counter also decrements by 1 and the state goes to MAIN. Otherwise the state stays SBOX.
- `round_key` is not used.

**MAIN** (one cycle)
- SWC is cleared to 0.
- If the round counter is greater than 0:
  - The block loads InvShiftRows(InvMixColumns(block register XOR `round_key`)). The order is AddRoundKey, then InvMixColumns, then InvShiftRows.
  - The state goes to SBOX.
  - `ready` and the round counter are unchanged.
- If the round counter equals 0:
  - The block loads block register XOR `round_key`, with no InvMixColumns or InvShiftRows.
  - `ready` becomes 1.
  - The state goes to IDLE.
  - The round counter stays 0.

`next` is ignored in INIT, SBOX and MAIN. `keylen` matters only on the IDLE cycle in which `next` = 1. `block` matters only in INIT.

### Byte and word conventions

A 128-bit value is four 32-bit columns w0..w3, with w0 = bits 127:96 and w3 = bits 31:0. Within a column, byte b0 is bits 31:24 and b3 is bits 7:0. Globally, bytes are numbered 0 (bits 127:120) to 15 (bits 7:0).

### InvShiftRows

Output bytes 0 to 15, in order, are taken from these input bytes:

0, 13, 10, 7, 4, 1, 14, 11, 8, 5, 2, 15, 12, 9, 6, 3

Equivalently, output column j, byte row r, equals input column (j − r) mod 4, byte row r.

### InvMixColumns

Each column is transformed independently over GF(2^8) with reduction polynomial x^8 + x^4 + x^3 + x + 1. Multiplying by 2 means shifting left by one and XORing with 0x1B if the old bit 7 was 1. Addition is XOR.

| Output byte | Coefficient of b0 | b1 | b2 | b3 |
|---|---|---|---|---|
| b0' | 14 | 11 | 13 | 9 |
| b1' | 9 | 14 | 11 | 13 |
| b2' | 13 | 9 | 14 | 11 |
| b3' | 11 | 13 | 9 | 14 |

The coefficients are decimal.

### InvSubWord

The standard AES inverse S-box is applied to each of the four bytes independently, with byte positions preserved. It is provided by the submodule below.

## Timing

Let Nr be 10 or 14, as selected by `keylen` at the start. Let edge E0 be the rising edge where the controller is in IDLE and samples `next` = 1.

| Edge(s) | Operation | After the edge |
|---|---|---|
| E0 | Start | `ready` = 0, `round` = Nr |
| E1 | INIT, using the round key for `round` = Nr | `round` = Nr |
| E2–E5 | SBOX on W0, W1, W2, W3 in turn | `round` = Nr − 1 after E5 |
| E6 | MAIN, using the key for `round` = Nr − 1 | next SBOX phase begins |
| … | Repeat 4 SBOX + 1 MAIN, Nr times in total | |
| E(5·Nr + 1) | Final MAIN with `round` = 0 | `ready` = 1, result on `new_block` |

- `ready` rises after E51 for AES-128 and after E71 for AES-256.
- `round` changes only at E0 and at the fourth edge of each SBOX phase.
- `new_block` shows all intermediate state, including partially substituted blocks during SBOX phases. It is not masked while `ready` = 0.
- After completion, `new_block` holds the result and `round` stays 0 until the next start or reset. The result is still held during the E0 cycle of a new operation and is first overwritten at E1.

## Corner cases

- If `next` is held high, a new operation starts on the first edge after the controller returns to IDLE. `ready` is then high for exactly one cycle.
- `next` pulses while busy are neither latched nor remembered.
- Changing `keylen` mid-operation has no effect.
- `round_key` is used only in INIT and MAIN, with whatever value it has in that cycle. The module does not check it against `round`.
- Reset at any point aborts the operation immediately (asynchronously): `new_block` = 0, `round` = 0, `ready` = 1, controller in IDLE, SWC = 0.
- The round counter never underflows in normal operation, because the final MAIN exits at 0 and every start reloads it.

## Submodules

Instantiate the existing design module `aes_inv_sbox` once (the original instance name is `inv_sbox_inst`). It is purely combinational.

- `sboxw` (32-bit input): drive it with the block word selected by SWC during SBOX. In the original it is 0 at other times, and its value then has no effect on any output.
- `new_sboxw` (32-bit output): the byte-wise inverse S-box of `sboxw`. Write it back into the selected word.

Sharing this one 32-bit instance across the four words is what sets the four-cycle SBOX phase.

## Where it is used

`design/aes_core.v`, module `aes_core`, instantiates it as `dec_block`:

| Port | Connection in `aes_core` |
|---|---|
| `clk`, `reset_n`, `keylen`, `block` | Driven directly by the core signals of the same names. |
| `next` | `dec_next`, produced by the core's encrypt/decrypt selection logic (see that file for the exact gating). |
| `round` | `dec_round_nr`, which feeds the round-number mux whose output `muxed_round_nr` addresses `aes_key_mem`. |
| `round_key` | `round_key` from the `aes_key_mem` instance `keymem`. |
| `new_block` | `dec_new_block`, a source for the core's result mux. |
| `ready` | `dec_ready`, used by the core's control logic to detect completion. |

The core's forward S-box (`aes_sbox`) is shared between other blocks and is not used by this module.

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
