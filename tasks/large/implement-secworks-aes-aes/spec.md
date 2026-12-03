# Implement `aes` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes`, removed. `aes.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `aes` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

## Purpose

`aes` is a memory-mapped, 32-bit register interface to an AES block cipher engine (ECB, single 128-bit block, 128-bit or 256-bit key, encrypt or decrypt). A host writes the key, input block and configuration, issues key-initialisation and block-processing commands, polls status and reads the 128-bit result.

The cipher computation, its handshake and its cycle timing are those of the AES cipher core supplied in the read-only remainder of the design. This must be matched cycle for cycle, including its response to commands while busy and to key, block or configuration changes during an operation. This specification defines how the bus maps to that core's `encdec`, `init`, `next`, `key`, `keylen`, `block`, `ready`, `result` and `result_valid` ports. The core shares `clk` and `reset_n`.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock |
| | `reset_n` | Asynchronous, active-low reset |
| Control | `cs` | Access select |
| | `we` | 1 = write, 0 = read (only meaningful with `cs`=1) |
| Data | `address` | Word address; all 8 bits are decoded |
| | `write_data` | Write value |
| | `read_data` | Read value |

## Behaviour and timing contract

**Writes.** A write occurs at each rising edge where `reset_n`=1, `cs`=1 and `we`=1. There are no wait states or stalls, and back-to-back writes are all accepted. Writes are accepted regardless of whether the cipher is busy.

- **Configuration, key and block** values hold until rewritten or reset. A new value is visible to the cipher, and to reads where readable, from the cycle after the write edge.
- **Commands** are not sticky. During the cycle following a write edge to address 0x08, the cipher's `init` equals that write's `write_data[0]` and its `next` equals `write_data[1]`. In every cycle not immediately following such a write, both are 0. Consecutive writes to 0x08 give consecutive command cycles, each following its own data. Commands are not queued, filtered or gated by this interface.

**Reads.** `read_data` is combinational, with zero-cycle latency, from `cs`, `we`, `address` and the currently visible state. It is 0 whenever `cs`=0, `we`=1, or the address is not readable. Reads have no side effects.

**Status and result sampling.** The status bits and the readable result are the cipher's `ready`, `result_valid` and `result` as sampled at the most recent rising edge. They therefore lag the cipher's outputs by exactly one clock, update at every edge, and need no bus access to be captured.

**Reset.** While `reset_n`=0 (effective immediately, without a clock edge):

- Configuration, all key and block words, pending command bits, both status bits and the readable result are all 0.
- No write takes effect.
- `read_data` still decodes combinationally. The identification addresses return their constants, and all other addresses return 0.

In the first cycle after reset release, the status and result still read 0 until a rising edge samples the cipher.

## Port encodings

| Address | Access | Contents |
|---|---|---|
| 0x00 | R | 0x61657320 ("aes ") |
| 0x01 | R | 0x20202020 (four spaces) |
| 0x02 | R | 0x302e3630 ("0.60") |
| 0x08 | R/W | Control. Write: bit 0 = init (key setup), bit 1 = next (process block). Read: bit 0 = init command currently active, bit 1 = next command currently active, bit 2 = encdec, bit 3 = keylen, bits 31:4 = 0 |
| 0x09 | R | Status: bit 0 = ready, bit 1 = result valid, bits 31:2 = 0 |
| 0x0a | W | Config: bit 0 = encdec (1 encrypt, 0 decrypt), bit 1 = keylen (1 = 256-bit, 0 = 128-bit) |
| 0x10–0x17 | W | Key words. 0x10 is `key[255:224]`, continuing downward to 0x17, which is `key[31:0]` |
| 0x20–0x23 | W | Block words. 0x20 is `block[127:96]`, through 0x23, which is `block[31:0]` |
| 0x30–0x33 | R | Result words. 0x30 is `result[127:96]`, through 0x33, which is `result[31:0]` |

## Corner cases

- Writing 0x08 changes only the command bits. Bits 2 and 3 of that write do **not** alter encdec or keylen, which change only through 0x0a.
- Writing 0x0a uses only `write_data[1:0]`.
- Writing 0x08 with both bits set asserts `init` and `next` to the cipher in the same cycle. The cipher core determines the outcome.
- Address 0x0a and the key and block addresses are write-only and read as 0.
- Writes to read-only or unmapped addresses (including 0x00–0x02, 0x09, 0x30–0x33, 0x18–0x1f, 0x24–0x2f) change nothing.
- Control bits 1:0 can be read as 1 only in the cycle immediately after a write to 0x08 that set them. Reading in that cycle does not extend the command.
- All eight key words are always presented to the cipher, whatever the value of keylen.
- A reset in the middle of an operation clears everything listed above, including a pending command.

## Where it is used

`aes` is the top module of this design configuration. Its ports are the external host interface.

---

## Files

Edit: `aes.v`. Only these files are graded.
Read-only (restored before grading): `design/aes_core.v`, `design/aes_decipher_block.v`, `design/aes_encipher_block.v`, `design/aes_inv_sbox.v`, `design/aes_key_mem.v`, `design/aes_sbox.v`.

## Interface of `aes`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `cs` | in | 1 |  |
| `we` | in | 1 |  |
| `address` | in | 8 |  |
| `write_data` | in | 32 |  |
| `read_data` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v aes.v design/aes_core.v design/aes_decipher_block.v design/aes_encipher_block.v design/aes_inv_sbox.v design/aes_key_mem.v design/aes_sbox.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
