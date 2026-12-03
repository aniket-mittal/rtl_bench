# Implement `aes_key_mem` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_key_mem`, removed. `aes_key_mem.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_key_mem` is used. You may instantiate modules from `design/`.

It is instantiated in `design/aes_core.v` (module `aes_core`).

## Purpose

`aes_key_mem` is the AES key expansion unit and round key store. On request it expands a 128-bit or 256-bit cipher key into round keys (11 or 14+1 entries), keeps them in a table of 15 entries (indices 0–14, 128 bits each), and serves any entry by index. It has no S-box of its own: it sends a 32-bit word out on `sboxw` and receives the substituted word on `new_sboxw`.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock |
| | `reset_n` | Asynchronous, active-low reset |
| Command | `init` | Request to start an expansion |
| | `key` | Cipher key; a 128-bit key occupies `key[255:128]` |
| | `keylen` | Key length select |
| Read | `round` | Table index to read |
| | `round_key` | Contents of the selected entry |
| Status | `ready` | High when no expansion is in progress |
| S-box | `sboxw` | Word to be substituted |
| | `new_sboxw` | Substitution result, expected in the same cycle |

## Port encodings

| `keylen` | Key | Final step index N |
|---|---|---|
| 0 | AES-128 | 10 |
| 1 | AES-256 | 14 |

`round` values 0–14 select an entry. There is no entry 15; `round_key` is then undefined (don't care).

## Behaviour and timing contract

### Reset
While `reset_n` is low (effective immediately, without a clock), `ready` = 1, all table entries are 0 (so `round_key` = 0 for valid `round`), and `sboxw` = 0. All expansion history is cleared, and any expansion in progress is abandoned.

### Sequencing
- **Accept:** a rising edge E0 with the unit idle and `init` = 1 starts an expansion. `ready` is 0 after E0.
- **Preparation:** the next edge, E1, produces no table write.
- **Steps:** edges E2, E3, … are expansion steps with index i = 0, 1, 2, …, 15, 0, 1, … (modulo 16). Each step computes a 128-bit value V and writes it to table entry i. At i = 15, V is not stored, but it still counts as history below.
- **Termination:** a step is the last one if i equals N for the `keylen` sampled **at that edge**. If `keylen` changes during expansion, the match can be missed. Stepping then continues, wrapping and overwriting entries, until some step matches.
- **Completion:** the edge after the last step writes nothing, and `ready` becomes 1 after it. The unit is idle from the following edge.
- With constant `keylen`, `ready` is low for 13 cycles (AES-128) or 17 cycles (AES-256).
- `init` is ignored at every edge from E1 through the completion edge. If it is held high, a new expansion is accepted at the first edge after `ready` rises.

`key`, `keylen` and `new_sboxw` are **not latched at acceptance**. Each step uses the values present at its own edge.

### Outputs
- `ready` changes only at clock edges (or on reset).
- `round_key` is combinational from `round` and the current table contents. A written entry is visible after the writing edge, including during expansion. Entries not yet rewritten keep their old values. Nothing clears the table except reset.
- `sboxw` is not a combinational function of any current input. It always equals bits [31:0] of L (defined below), whether idle or busy. It holds between expansions and is not cleared by `init`.

### History values (defined over step edges since reset)
- **L:** V of the most recent step, excluding steps that had i = 0 with `keylen` = 1. It is 0 if there is no such step.
- **H:** determined by the most recent earlier step that had `keylen` = 1 and i ≠ 1. If that step had i = 0, H is the `key[255:128]` sampled there. If it had i ≥ 2, H is the value L had just before that edge. H is 0 if there is no such step.

Both persist across idle periods and across expansions. At a given step, L and H mean their values before that edge.

- **C (8-bit round constant):** a step is "advancing" if (`keylen` = 0, any i) or (`keylen` = 1 and i odd, including 1). Let n be the number of earlier advancing steps in the current expansion (since its E0, not reduced by index wrap). If n = 0, C = 0x8d. Otherwise C is 0x01 doubled n−1 times in GF(2^8), reduction polynomial 0x11b (01, 02, 04, …, 80, 1b, 36, …).

### Value computed at each step
Let T = `new_sboxw` and R = {T[23:0], T[31:24]} XOR {C, 24'h0}.

For a 128-bit base B made of 32-bit words a, b, c, d (a most significant) and a 32-bit mask X, define F(B, X) = { a^X, a^b^X, a^b^c^X, a^b^c^d^X }.

| `keylen` | i | V |
|---|---|---|
| 0 | 0 | `key[255:128]` |
| 0 | 1–15 | F(L, R) |
| 1 | 0 | `key[255:128]` |
| 1 | 1 | `key[127:0]` |
| 1 | even, 2–14 | F(H, R) |
| 1 | odd, 3–15 | F(H, T) |

## Corner cases

- `init` pulses while busy are neither queued nor remembered.
- `keylen` may differ from step to step. Apply the table and the history definitions per edge, including mixed sequences (for example, F(L, R) with n = 0 uses C = 0x8d).
- `new_sboxw` affects only the V of steps that use F. It has no effect at other edges.
- Back-to-back expansions restart the index at 0 and restart C, but L, H and unwritten table entries carry over.
- `round` may change at any time and has no effect on expansion.

## Where it is used

`design/aes_core.v` (module `aes_core`) instantiates it once:
- `clk`, `reset_n`, `key`, `keylen` and `init` connect to the core's signals of the same names.
- `round` is driven by `muxed_round_nr`, the round number selected from the cipher datapath.
- `round_key` supplies the round key to that datapath, and `ready` drives `key_ready`.
- `sboxw` drives `keymem_sboxw` into a shared S-box multiplexer feeding `aes_sbox`. The S-box output `new_sboxw` returns combinationally.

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
