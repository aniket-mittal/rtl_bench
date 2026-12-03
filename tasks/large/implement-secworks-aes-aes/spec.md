# Implement `aes` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes`, removed. `aes.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `aes` is used and which submodules you can instantiate (`aes_core`).

It is the top module of this design configuration; its submodules are in `design/`.

## Purpose

`aes` is the top level of an AES block cipher core (encrypt and decrypt, 128-bit or 256-bit key). It is a thin 32-bit memory-mapped register wrapper around the existing submodule `aes_core`, which does all the cryptography. The wrapper:

- holds the key, input block and configuration registers;
- turns writes to the control register into `init` and `next` strobes for the core;
- registers the core's status and result;
- provides a combinational read multiplexer.

## Parameters

The module has no parameters, and it is graded with none. The address map and ID constants below are fixed internal values.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Clock. All registers use the rising edge. |
| | `reset_n` | **Asynchronous**, active-low reset (acts on its falling edge and holds while low). |
| Bus control | `cs` | Chip select. No write and no non-zero read happens without it. |
| | `we` | With `cs` = 1: 1 means write, 0 means read. |
| Bus data | `address` | 8-bit word address. All 8 bits are decoded. |
| | `write_data` | Write data. |
| | `read_data` | Read data, **combinational**. |

## Submodule

Instantiate the existing `aes_core` once (the original instance name is `core`; keeping it may help equivalence matching).

| `aes_core` port | Direction (from core) | Connected to |
|---|---|---|
| `clk`, `reset_n` | in | Top-level `clk`, `reset_n` directly |
| `encdec` | in | `encdec_reg` |
| `init` | in | `init_reg` |
| `next` | in | `next_reg` |
| `keylen` | in | `keylen_reg` |
| `key` (256 bits) | in | Concatenation of the eight key words, with word 0 (address 0x10) in bits [255:224] and word 7 (address 0x17) in bits [31:0] |
| `block` (128 bits) | in | Concatenation of the four block words, with word 0 (address 0x20) in bits [127:96] and word 3 (address 0x23) in bits [31:0] |
| `ready` | out | Sampled into `ready_reg` |
| `result` (128 bits) | out | Sampled into `result_reg` |
| `result_valid` | out | Sampled into `valid_reg` |

## Behaviour

### Registers

All of these reset to 0 asynchronously while `reset_n` is low. Using these names is recommended to help formal matching.

| Register | Width | Update on rising `clk` (when not in reset) |
|---|---|---|
| `init_reg` | 1 | **Every cycle:** loads `write_data[0]` if `cs` & `we` & `address` == 0x08, otherwise 0 |
| `next_reg` | 1 | **Every cycle:** loads `write_data[1]` under the same condition, otherwise 0 |
| `encdec_reg` | 1 | Loads `write_data[0]` if `cs` & `we` & `address` == 0x0A, otherwise holds |
| `keylen_reg` | 1 | Loads `write_data[1]` under the same condition, otherwise holds |
| `key_reg[0..7]` | 8 × 32 | If `cs` & `we` and 0x10 ≤ `address` ≤ 0x17, the word indexed by `address[2:0]` loads `write_data`. All others hold. |
| `block_reg[0..3]` | 4 × 32 | If `cs` & `we` and 0x20 ≤ `address` ≤ 0x23, the word indexed by `address[1:0]` loads `write_data`. All others hold. |
| `ready_reg` | 1 | Every cycle: loads the core's `ready` |
| `valid_reg` | 1 | Every cycle: loads the core's `result_valid` |
| `result_reg` | 128 | Every cycle: loads the core's `result` |

Notes on writes:

- Writes are never gated by core status. Key, block and config can be changed while the core is busy, and the new values reach the core immediately after the clock edge.
- `init` and `next` are not gated by `ready` either. Both can be set by the same write.
- Writes to any other address have no effect. This includes the ID, status and result addresses.
- Unused `write_data` bits are ignored.

### `read_data`

`read_data` is a pure combinational function of `cs`, `we`, `address` and the current register values. It is 0 whenever `cs` = 0 or `we` = 1. When `cs` = 1 and `we` = 0:

| `address` | `read_data` |
|---|---|
| 0x00 | 0x61657320 (ASCII "aes ") |
| 0x01 | 0x20202020 (four spaces) |
| 0x02 | 0x302E3630 (ASCII "0.60") |
| 0x08 | bit 0 = `init_reg`, bit 1 = `next_reg`, bit 2 = `encdec_reg`, bit 3 = `keylen_reg`, bits [31:4] = 0 |
| 0x09 | bit 0 = `ready_reg`, bit 1 = `valid_reg`, bits [31:2] = 0 |
| 0x30 | `result_reg[127:96]` |
| 0x31 | `result_reg[95:64]` |
| 0x32 | `result_reg[63:32]` |
| 0x33 | `result_reg[31:0]` |
| any other | 0 |

The config address 0x0A, the key addresses 0x10–0x17 and the block addresses 0x20–0x23 are **not readable** and return 0. The config bits are visible only through address 0x08, at bits 2 and 3. Note that this layout differs from the write layout at 0x0A, where they are bits 0 and 1.

## Timing

- **Reads** have zero latency: `read_data` follows the inputs and registers within the same cycle.
- **Register writes** take effect at the next rising edge.
- **`init` / `next`:** a control write in cycle N makes `init_reg` / `next_reg` equal to the written bits during cycle N+1 only. They then self-clear, unless another write to 0x08 occurs in cycle N+1, in which case they take that write's bits. Back-to-back control writes therefore keep a strobe high for consecutive cycles. A read of 0x08 shows a strobe only during the cycle following the write.
- **Status and result:** `ready_reg`, `valid_reg` and `result_reg` lag the core outputs by exactly one clock.
- There is no bus handshake or wait state.

## Corner cases

- While `reset_n` is low, all wrapper registers are 0. `read_data` is still decoded combinationally: ID addresses return their constants, while status, control and result addresses return 0.
- `ready_reg` is 0 in reset. It shows the core's `ready` only after the first rising edge following reset release.
- Reset takes priority over any simultaneous write.
- Address decoding is exact, with no aliasing. For example, 0x18, 0x24, 0x34 and 0x90 neither write anything nor return data.

## Where it is used

`aes` is the top module of this design configuration. No other module instantiates it, so all its ports are driven externally. In grading, every input, including `reset_n`, is randomized.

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
