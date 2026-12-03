# Implement `sha256` in secworks_sha256

This folder holds a large design, secworks/sha256 (https://github.com/secworks/sha256), with the body of one module, `sha256`, removed. `sha256.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `sha256` is used and which submodules you can instantiate (`sha256_core`).

It is the top module of this design configuration; its submodules are in `design/`.

## Purpose

`sha256` is the top-level wrapper of a SHA-224/SHA-256 hash core. It provides a simple 32-bit, word-addressed register interface. Through it, a host loads a 512-bit message block, issues init/next commands, selects the mode, polls status and reads the 256-bit digest. All hashing is done by the existing submodule `sha256_core`. The wrapper contains only the bus registers, the address decoding and the read multiplexer.

## Parameters

The module has no parameters. All addresses and constants below are fixed internal constants.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Clock. All state updates on the rising edge. |
| | `reset_n` | Asynchronous, active-low reset. |
| Control | `cs` | Chip select. Qualifies every bus access. |
| | `we` | With `cs`: 1 = write, 0 = read. |
| Data | `address` | Word address of the register being accessed. |
| | `write_data` | Write data. |
| | `read_data` | Read data (combinational). |
| | `error` | Error flag. It is **constant 0** for every input and state, including illegal addresses and writes to read-only addresses. |

The header is preceded by the directive that sets the default net type to none, so declare all nets explicitly.

## Submodule: `sha256_core`

Instantiate the existing `sha256_core` once (suggested instance name `core`).

| Core port | Direction (from core) | Connected to |
|---|---|---|
| `clk` | in | `clk` |
| `reset_n` | in | `reset_n` |
| `init` | in | the init command register |
| `next` | in | the next command register |
| `mode` | in | the mode register |
| `block` (512 bits) | in | concatenation of the 16 block registers, with word 0 in bits [511:480] and word 15 in bits [31:0] |
| `ready` | out | sampled into the ready register |
| `digest` (256 bits) | out | captured into the digest register |
| `digest_valid` | out | sampled into the digest-valid register, and used as the load enable of the digest register |

The core's inputs come directly from the wrapper's registers. No bus signal reaches the core combinationally.

## Registers

All wrapper registers use the rising edge of `clk` with asynchronous reset on the falling edge of, or low level of, `reset_n`. The suggested names help formal equivalence matching.

| Register (suggested name) | Width | Reset value | Update when not in reset |
|---|---|---|---|
| `init_reg` | 1 | 0 | Loaded **every cycle**. It takes `write_data[0]` if this cycle is a CTRL write, otherwise 0. |
| `next_reg` | 1 | 0 | Loaded **every cycle**. It takes `write_data[1]` if this cycle is a CTRL write, otherwise 0. |
| `mode_reg` | 1 | **1** (SHA-256) | Takes `write_data[2]` on a CTRL write, otherwise holds. 1 = SHA-256, 0 = SHA-224. |
| `ready_reg` | 1 | 0 | Loaded every cycle from the core's `ready`. |
| `digest_valid_reg` | 1 | 0 | Loaded every cycle from the core's `digest_valid`. |
| `digest_reg` | 256 | 0 | Loads the core's `digest` in any cycle where the core's `digest_valid` is 1 (the unregistered core output), otherwise holds. |
| `block_reg[0..15]` | 16 × 32 | all 0 | On a block write, the entry indexed by `address[3:0]` takes `write_data`. All others hold. |

Definitions:
- **CTRL write:** `cs` = 1, `we` = 1 and `address` = 0x08.
- **Block write:** `cs` = 1, `we` = 1 and `address` in 0x10 to 0x1F inclusive.

Writes to any other address have no effect.

## Read behaviour (`read_data`)

`read_data` is purely combinational from `cs`, `we`, `address` and the wrapper registers. It is 0 whenever `cs` = 0 or `we` = 1. When `cs` = 1 and `we` = 0:

| `address` | `read_data` |
|---|---|
| 0x00 | 0x73686132 (ASCII "sha2") |
| 0x01 | 0x2d323536 (ASCII "-256") |
| 0x02 | 0x312e3830 (ASCII "1.80") |
| 0x08 (CTRL) | bit 0 = `init_reg`, bit 1 = `next_reg`, bit 2 = `mode_reg`, bits 31:3 = 0 |
| 0x09 (STATUS) | bit 0 = `ready_reg`, bit 1 = `digest_valid_reg`, bits 31:2 = 0 |
| 0x10 to 0x1F | `block_reg[address[3:0]]` |
| 0x20 to 0x27 | digest word *i* = `address` − 0x20, most significant first: bits [255 − 32·*i* : 224 − 32·*i*] of `digest_reg`. So 0x20 gives [255:224] and 0x27 gives [31:0]. |
| all others | 0 |

All 8 address bits are decoded. There is no aliasing.

## Timing

- **Reads** have zero latency. They show register values as they are before the next clock edge.
- **CTRL write in cycle N:** `init_reg`, `next_reg` and `mode_reg` show the written bits during cycle N+1, and the core sees them then. `init_reg` and `next_reg` return to 0 in cycle N+2 unless another CTRL write with those bits set occurred in cycle N+1. Back-to-back writes therefore keep them high.
- **Block write in cycle N:** the new word is visible on readback and on the core's `block` input from cycle N+1.
- **Status:** `ready_reg` and `digest_valid_reg` lag the core's outputs by exactly one cycle.
- **Digest:** `digest_reg` reflects the core's digest from the cycle after `digest_valid` was high. It keeps reloading every cycle while `digest_valid` stays high, and holds the last value after it drops.

## Corner cases

- The wrapper does no gating on core busy or ready. Block, CTRL and mode writes are accepted at any time, including during hashing, and are passed to the core as described.
- `init` and `next` may both be written as 1. Both are forwarded, and any arbitration belongs to the core.
- Every CTRL write updates the mode from bit 2, even a write intended only to issue init or next. Bits 31:3 of the write are ignored.
- Reading CTRL in the cycle after a command write returns the still-high command bits. Later reads return them as 0.
- Because the ready register resets to 0, STATUS reads 0 during reset and until the first clock edge after release has sampled the core.
- Asserting reset clears all registers immediately, without waiting for a clock edge. Reads remain combinational during reset and return the reset values or constants (for example, CTRL reads 0x4).
- A cycle with `cs` = 0 changes no block or mode state. `init_reg` and `next_reg` are cleared, and the status and digest registers keep tracking the core.

## Where it is used

`sha256` is the top module of this design configuration, so nothing in the design instantiates it. All its ports are primary I/O, driven by an external bus master (or testbench). In grading, every input may take any value in any cycle.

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
