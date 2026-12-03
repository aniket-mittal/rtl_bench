# Implement `aes_key_mem` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_key_mem`, removed. `aes_key_mem.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_key_mem` is used.

It is instantiated in `design/aes_core.v` (module `aes_core`).

## Purpose

`aes_key_mem` is the AES round-key expansion unit and round-key store. On request it expands a 128-bit or 256-bit cipher key into round keys, one 128-bit round key per clock, and stores them in a 15-entry memory. The cipher datapaths read that memory combinationally by round number. The module has no S-box of its own. It sends one 32-bit word out on `sboxw` and receives the substituted word on `new_sboxw`.

## Parameters

The module has no parameters, so there are no graded parameter values. The fixed constants are:

| Item | Value |
|---|---|
| `keylen` = 0 | AES-128, last round index N = 10 |
| `keylen` = 1 | AES-256, last round index N = 14 |
| Round-key memory | 15 entries (indices 0 to 14), 128 bits each |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock |
| | `reset_n` | Asynchronous, active-low reset |
| Key input | `key` | Cipher key. AES-128 uses only `key[255:128]`. AES-256 uses all 256 bits. |
| | `keylen` | Key size select (0 = 128, 1 = 256) |
| Control | `init` | Start key expansion |
| | `ready` | Registered idle/done flag |
| Read port | `round` | Index of the round key to read |
| | `round_key` | Combinational read data |
| S-box | `sboxw` | Word to be substituted (combinational from state) |
| | `new_sboxw` | Substituted word returned by the external S-box. Treat it as an arbitrary input. |

## Behaviour

### State

| Register | Width | Reset value |
|---|---|---|
| Round-key memory, entries 0 to 14 | 15 × 128 | all zero |
| `prev0` (older previous key) | 128 | 0 |
| `prev1` (newest previous key) | 128 | 0 |
| Round counter `ctr` | 4 | 0 |
| Round constant `rcon` | 8 | 0x00 |
| `ready` register | 1 | **1** |
| Control FSM | states IDLE, INIT, GENERATE, DONE | IDLE |

All registers, including the whole memory, reset asynchronously while `reset_n` is low. FSM encodings are not visible at any output. Any unused encodings are unreachable.

### Outputs

- `ready` is the `ready` register.
- `sboxw` always equals `prev1[31:0]`, in every state and for either `keylen`.
- `round_key` is the memory entry selected by `round`, read combinationally with no read enable. It shows the current register contents, so a newly written entry appears in the cycle after the write edge.
  - `round` = 15 is outside the memory. The original does not define this value (X in simulation, don't-care for synthesis). Declaring a 15-entry array (indices 0 to 14) and indexing it directly with `round` reproduces this.

### FSM

| State | Condition | Actions at the clock edge | Next state |
|---|---|---|---|
| IDLE | `init` = 1 | `ready` ← 0 | INIT |
| IDLE | `init` = 0 | none | IDLE |
| INIT | always | `ctr` ← 0 | GENERATE |
| GENERATE | `ctr` = N | `ctr` ← `ctr`+1, plus key generation step | DONE |
| GENERATE | `ctr` ≠ N | `ctr` ← `ctr`+1, plus key generation step | GENERATE |
| DONE | always | `ready` ← 1 | IDLE |

- N is chosen from the **current** value of `keylen` in each cycle (10 or 14). The comparison is exact equality against the pre-increment `ctr`.
- `ctr` is 4 bits and wraps from 15 to 0. It holds its value in IDLE and DONE.
- `init` is ignored outside IDLE.

### Round constant

- In every cycle where the FSM is **not** in GENERATE (IDLE, INIT, DONE), `rcon` ← 0x8d at the clock edge. The reset value 0x00 therefore becomes 0x8d on the first clock out of reset.
- In GENERATE, `rcon` either holds or advances, as listed below. "Advance" means GF(2^8) doubling: the new value is (`rcon` shifted left by 1, truncated to 8 bits), XORed with 0x1b if the old `rcon[7]` was 1.
- Advancing 0x8d gives 0x01. The sequence then continues 0x02, 0x04, …, 0x80, 0x1b, 0x36, …

### Derived words (combinational)

- T = `new_sboxw`.
- R = {`new_sboxw[23:0]`, `new_sboxw[31:24]`} XOR {`rcon`, 24 zero bits}. This is the substituted word rotated left by one byte, with the current (pre-update) `rcon` XORed into the top byte.
- For a 128-bit source P split into words p0 (bits 127:96), p1, p2, p3 (bits 31:0), and a 32-bit word t, define Expand(P, t) as the 128-bit value {n0, n1, n2, n3}, where:
  - n0 = p0 ⊕ t
  - n1 = p1 ⊕ p0 ⊕ t
  - n2 = p2 ⊕ p1 ⊕ p0 ⊕ t
  - n3 = p3 ⊕ p2 ⊕ p1 ⊕ p0 ⊕ t

### Key generation step (only in GENERATE)

Every GENERATE cycle writes a value V to memory entry `ctr`. The case is selected by the current `keylen` and `ctr`. All right-hand sides use pre-edge register values and current inputs. Registers not listed hold.

| `keylen` | `ctr` | V (written to memory[`ctr`]) | `prev1` ← | `prev0` ← | `rcon` |
|---|---|---|---|---|---|
| 0 | 0 | `key[255:128]` | V | hold | advance |
| 0 | 1 to 15 | Expand(`prev1`, R) | V | hold | advance |
| 1 | 0 | `key[255:128]` | hold | V | hold |
| 1 | 1 | `key[127:0]` | V | hold | advance |
| 1 | even, 2 to 14 | Expand(`prev0`, R) | V | old `prev1` | hold |
| 1 | odd, 3 to 15 | Expand(`prev0`, T) | V | old `prev1` | advance |

When `ctr` = 15, the memory write is discarded: no entry changes, and it must not alias onto another index. The `prev0`, `prev1`, `rcon` and counter updates still happen as in the table.

Outside GENERATE the memory, `prev0` and `prev1` never change.

## Timing

Let E0 be the clock edge at which IDLE samples `init` = 1, with `keylen` held stable.

| Edge | Effect |
|---|---|
| E0 | `ready` falls; FSM enters INIT |
| E1 | `ctr` ← 0; FSM enters GENERATE; `rcon` is 0x8d |
| E2 to E(N+2) | Round keys 0 to N are written, one per edge; the last of these edges moves to DONE |
| E(N+3) | `ready` rises; FSM returns to IDLE; `rcon` ← 0x8d |

- `ready` is low for N+3 cycles: 13 for AES-128 and 17 for AES-256.
- After completion `ctr` holds N+1 (11 or 15).
- `key` is not latched at `init`. It is sampled live in the GENERATE cycles with `ctr` = 0 and, for AES-256, `ctr` = 1.

## Corner cases

- **`init` held high:** after DONE, `ready` is high for exactly one cycle (the IDLE cycle). The next edge starts a new expansion and drops `ready`.
- **No clearing on `init`:** memory, `prev0` and `prev1` keep their old contents. AES-128 overwrites only entries 0 to 10, so entries 11 to 14 keep earlier data.
- **Reads during expansion:** these are allowed and return whatever the entry currently holds.
- **`keylen` changing mid-expansion:** each cycle follows the table and the N for that cycle's `keylen`. For example, if `keylen` becomes 0 when `ctr` is already above 10, GENERATE continues through 15, wraps to 0 and carries on until the exit condition matches. At the wrap, the `ctr` = 0 rules apply again, and `rcon` is not reinitialised while the FSM stays in GENERATE.
- **Reset mid-operation:** it immediately restores all reset values, so `ready` = 1, `sboxw` = 0 and `round_key` = 0 for `round` 0 to 14.

## Submodules

`aes_key_mem` instantiates no submodules. The S-box is external and must not be instantiated inside this module.

## Where it is used

`design/aes_core.v` (module `aes_core`) instantiates it as `keymem`:

| Port | Connection in `aes_core` |
|---|---|
| `clk`, `reset_n`, `key`, `keylen`, `init` | Signals of the same names in `aes_core` |
| `round` | `muxed_round_nr`, the multiplexed round number from the core's datapath side |
| `round_key` | `round_key`, used by the cipher datapaths |
| `ready` | `key_ready` |
| `sboxw` | `keymem_sboxw`, one source of the core's S-box input mux (`muxed_sboxw`) |
| `new_sboxw` | `new_sboxw`, the output of the shared `aes_sbox` instance `sbox_inst`, which is fed by `muxed_sboxw` |

---

## Files

Edit: `aes_key_mem.v`. Only these files are graded.
Read-only (restored before grading): `design/aes.v`, `design/aes_core.v`, `design/aes_decipher_block.v`, `design/aes_encipher_block.v`, `design/aes_inv_sbox.v`, `design/aes_sbox.v`.

## Interface of `aes_key_mem`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `key` | in | 256 |  |
| `keylen` | in | 1 |  |
| `init` | in | 1 |  |
| `round` | in | 4 |  |
| `new_sboxw` | in | 32 |  |
| `round_key` | out | 128 | |
| `ready` | out | 1 | |
| `sboxw` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v aes_key_mem.v design/aes.v design/aes_core.v design/aes_decipher_block.v design/aes_encipher_block.v design/aes_inv_sbox.v design/aes_sbox.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
