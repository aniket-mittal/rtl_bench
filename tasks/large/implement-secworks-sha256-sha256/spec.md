# Implement `sha256` in secworks_sha256

This folder holds a large design, secworks/sha256 (https://github.com/secworks/sha256), with the body of one module, `sha256`, removed. `sha256.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `sha256` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

## Purpose

`sha256` is a memory-mapped SHA-256 / SHA-224 hashing peripheral. A host writes a 512-bit message block and a command over a 32-bit register bus, polls status, and reads the digest. It hashes one block per command, and multi-block messages are chained. Padding is the host's job. The functions are those of FIPS 180-4.

## Parameters

None.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `reset_n` | Rising-edge clock; asynchronous, active-low reset |
| Control | `cs`, `we` | `cs`=1 selects the block; `we`=1 means write, `we`=0 means read |
| Bus | `address`, `write_data`, `read_data` | Word address, write value, read value |
| Status | `error` | Always 0, for every input and during reset |

## Behaviour and timing contract

**Bus.** There is no handshake or wait state. A write takes effect at each rising edge where `reset_n`=1, `cs`=1 and `we`=1. Back-to-back writes on every cycle are allowed.

`read_data` is a combinational function of `cs`, `we`, `address` and the current stored or status values. It is 0 whenever `cs`=0 or `we`=1. Reads have no side effects.

## Port encodings

| Address | Access | Read value / write effect |
|---|---|---|
| 0x00 | R | 0x73686132 |
| 0x01 | R | 0x2d323536 |
| 0x02 | R | 0x312e3830 |
| 0x08 | R/W | Control: bit 0 init, bit 1 next, bit 2 mode (1 = SHA-256, 0 = SHA-224). Bits 31:3 are ignored on write and read 0 |
| 0x09 | R | Status: bit 0 ready, bit 1 digest valid; other bits 0 |
| 0x10–0x1F | R/W | Message block words 0–15. Word 0 (0x10) is the most significant, i.e. SHA word W0 |
| 0x20–0x27 | R | Digest words H0 (0x20) through H7 (0x27) |

All other addresses read 0 and ignore writes. Writes to read-only addresses are ignored.

**Control readback.**
- Mode holds the bit 2 value of the most recent control write. Every control write updates it, including writes with neither command bit set and writes made while busy.
- Init and next read back as the written values only during the single cycle following the edge of a control write. After any edge without a control write they read 0.

**Block words** hold the last value written and may be rewritten at any time.

## Hash commands and latency

Let E0 be an edge with a control write that has bit 0 or bit 1 set, and let En be the n-th rising edge after it.

**Acceptance.** The command is accepted if no earlier accepted command is in progress. After an accepted command at E0, any command written at edges E1 through E65 is discarded, not queued. A command written at E66 or later is accepted. After reset, the block is immediately able to accept commands, including at the first edge with `reset_n`=1.

**What is hashed.**
- The message block is the 16 words as they stand just after E0. Writes at E1 or later do not affect this operation.
- Mode is bit 2 of the E0 write. Later mode writes do not affect this operation.
- **Init** (bit 0) starts a new message from the FIPS 180-4 initial hash value for SHA-256 or SHA-224, according to mode.
- **Next** (bit 1 only) continues from the result of the most recently completed operation. Mode has no effect on it. If nothing has completed or been started since reset, the starting hash value is all zeros.
- If both bits are set, init wins.

The result is the standard 64-round compression of the block, followed by word-wise addition modulo 2^32 to the starting hash value.

**Visible timing for an accepted command.**

| Interval | Ready | Digest valid | Digest words |
|---|---|---|---|
| After E0, before E2 | unchanged (1) | unchanged | unchanged |
| After E2, before E67 | 0 | 0 | previous values held |
| After E67 | 1 | 1 | new result |

Ready, valid and the result then persist until two edges after the next accepted command. If that command is written at E66, ready, valid and the new result still appear after E67, and ready and valid drop after E68.

In SHA-224 mode, all eight digest addresses still return the computed words. H7 is not zeroed, and the user ignores it.

The latency figures above should be confirmed cycle-exactly against the rest of the supplied design in simulation.

## Reset

Assertion of `reset_n`=0 takes effect immediately, without a clock. It aborts any operation and discards pending commands. It clears all block words, digest words, the chaining history, init, next, ready and valid, and sets mode to 1.

`read_data` stays combinational during reset. The ID addresses read their constants, 0x08 reads 0x00000004, and status, block and digest addresses read 0.

After release, ready reads 0 until the first rising edge, then 1. Valid stays 0 until a command completes.

## Corner cases

- A command written at the first edge after reset leaves ready at 1 after E1 and drops it after E2.
- A discarded command still updates mode, and its init/next bits still read back for one cycle.
- A control write of 0 (or 4) starts nothing.
- A write with `cs`=0 does nothing.

## Where it is used

This is the top module of this design configuration. Its ports are the external bus interface.

---

## Files

Edit: `sha256.v`. Only these files are graded.
Read-only (restored before grading): `design/sha256_core.v`, `design/sha256_k_constants.v`, `design/sha256_w_mem.v`.

## Interface of `sha256`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `cs` | in | 1 |  |
| `we` | in | 1 |  |
| `address` | in | 8 |  |
| `write_data` | in | 32 |  |
| `read_data` | out | 32 | |
| `error` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v sha256.v design/sha256_core.v design/sha256_k_constants.v design/sha256_w_mem.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
