# Implement `aes_core` in secworks_aes

This folder holds a large design, secworks/aes (https://github.com/secworks/aes), with the body of one module, `aes_core`, removed. `aes_core.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `aes_core` is used and which submodules you can instantiate (`aes_decipher_block`, `aes_encipher_block`, `aes_key_mem`, `aes_sbox`).

It is instantiated in `design/aes.v` (module `aes`).

## Purpose

`aes_core` is the top level of an iterative AES-128/AES-256 engine that supports encryption and decryption. It contains no cipher arithmetic of its own. It:

- instantiates the encipher datapath, the decipher datapath, the key memory (key expansion and round-key storage) and one shared forward S-box;
- routes control and data between them;
- runs a small control FSM that produces the `ready` and `result_valid` status flags.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock/reset | `clk` | in | Rising-edge clock |
| | `reset_n` | in | Asynchronous, active-low reset |
| Control | `encdec` | in | 1 = encipher, 0 = decipher |
| | `init` | in | Request key expansion |
| | `next` | in | Request processing of one block |
| | `ready` | out | Core status flag (registered) |
| Key | `key` | in | Cipher key, passed to the key memory |
| | `keylen` | in | Key length select (0 = AES-128, 1 = AES-256), passed to the submodules |
| Data | `block` | in | Input block, passed to both datapaths |
| | `result` | out | Output block (combinational mux of the datapath outputs) |
| | `result_valid` | out | Result-valid flag (registered) |

## Submodules

All four already exist in the read-only design files and must be reused. Use named port connections. For the formal check, it is advisable to use the instance names given here.

| Module (instance) | Connections |
|---|---|
| `aes_encipher_block` (`enc_block`) | `clk`, `reset_n`; `next` ← internal `enc_next`; `keylen` ← `keylen`; `round` → `enc_round_nr` (4 bits); `round_key` ← shared `round_key` (128); `sboxw` → `enc_sboxw` (32); `new_sboxw` ← shared `new_sboxw` (32); `block` ← `block`; `new_block` → `enc_new_block` (128); `ready` → `enc_ready` |
| `aes_decipher_block` (`dec_block`) | `clk`, `reset_n`; `next` ← `dec_next`; `keylen` ← `keylen`; `round` → `dec_round_nr` (4); `round_key` ← `round_key`; `block` ← `block`; `new_block` → `dec_new_block` (128); `ready` → `dec_ready`. It has no S-box ports here. |
| `aes_key_mem` (`keymem`) | `clk`, `reset_n`; `key` ← `key`; `keylen` ← `keylen`; `init` ← `init` (the raw input port); `round` ← `muxed_round_nr`; `round_key` → `round_key`; `ready` → `key_ready`; `sboxw` → `keymem_sboxw` (32); `new_sboxw` ← `new_sboxw` |
| `aes_sbox` (`sbox_inst`) | `sboxw` ← `muxed_sboxw` (32); `new_sboxw` → `new_sboxw` |

## Behaviour

### Datapath steering (purely combinational, independent of FSM state)

| Signal | `encdec` = 1 | `encdec` = 0 |
|---|---|---|
| `enc_next` | equals `next` | 0 |
| `dec_next` | 0 | equals `next` |
| `muxed_round_nr` (to key memory) | `enc_round_nr` | `dec_round_nr` |
| `result` | `enc_new_block` | `dec_new_block` |
| `muxed_ready` (to FSM) | `enc_ready` | `dec_ready` |

- `encdec` is never latched. Changing it mid-operation immediately changes `result`, the round number seen by the key memory, and which `ready` the FSM watches.
- `next` reaches the selected datapath in every cycle it is high, whatever the core FSM state, and even if `init` is high too. Do not gate it.
- `init` likewise goes straight to the key memory in every state.
- `keylen`, `key` and `block` are also passed through unlatched.

### Control FSM

There are three states: Idle, Init (waiting for key expansion) and Next (waiting for a block operation). Hold them in a 2-bit register.

Registers (all rising-edge, asynchronous active-low reset):

| Register (suggested name) | Reset value |
|---|---|
| FSM state (`aes_core_ctrl_reg`) | Idle |
| `ready_reg`, drives `ready` | **1** |
| `result_valid_reg`, drives `result_valid` | 0 |

Transitions and register updates, evaluated at each clock edge out of reset. Anything not listed holds its value.

| State | Condition | Next state | `ready_reg` | `result_valid_reg` |
|---|---|---|---|---|
| Idle | `init` = 1 (takes priority over `next`) | Init | 0 | 0 |
| Idle | `init` = 0, `next` = 1 | Next | 0 | 0 |
| Idle | neither | Idle | hold | hold |
| Init | `key_ready` = 1 | Idle | 1 | hold (not set) |
| Init | `key_ready` = 0 | Init | hold | hold |
| Next | `muxed_ready` = 1 | Idle | 1 | 1 |
| Next | `muxed_ready` = 0 | Next | hold | hold |
| unused fourth encoding | any | hold | hold | hold |

In the Init and Next states the `init` and `next` inputs have no effect on the core FSM. They still reach the submodules as described above.

### Shared S-box select (combinational)

`muxed_sboxw` equals `keymem_sboxw` when either:
- the FSM is in Init, or
- the FSM is in Idle and `init` is currently 1 (same cycle, combinationally).

In every other case it equals `enc_sboxw`. This includes the Next state (even if `init` is high), Idle with `init` = 0, and the unused encoding.

`new_sboxw` is broadcast to both the key memory and the encipher block at all times. There is no real combinational loop through this path, although a lint tool may flag it (UNOPTFLAT).

## Timing

- **Accepting a request:** if `init` or `next` is sampled high in Idle, then in the following cycle `ready` = 0 and `result_valid` = 0.
- **Completion:** the earliest the FSM can examine `key_ready` or `muxed_ready` is the cycle after acceptance. There is no extra guard or delay: whatever value the submodule presents then is used. When it is 1, `ready` becomes 1 on the next edge, and for a block operation `result_valid` becomes 1 on the same edge.
- The minimum low time of `ready` is therefore one cycle.
- `result_valid` stays set until a new `init` or `next` is accepted in Idle, or reset. It does not self-clear.
- After returning to Idle, a request that is still held high is accepted on the very next edge. `ready` is then high for just one cycle.
- `result` has no register in this module and follows the selected datapath output at all times, whether or not `result_valid` is set.

## Corner cases

- **`init` and `next` both high in Idle:** the core goes to Init and the S-box is given to the key memory. The selected datapath still receives `next`.
- **`next` during Init, or `init` during Next:** the submodules see the pulse and may start work. The core FSM ignores it. An `init` during Next does not steal the S-box.
- **Reset:** takes effect asynchronously on the core registers and all submodules. During reset the combinational paths still operate. With the state at Idle, `init` = 1 still selects the key memory's S-box word, and the `encdec` muxes remain live.

## Where it is used

`design/aes.v`, module `aes`, instantiates it once as `core`:

- `clk` and `reset_n` are the wrapper's clock and reset.
- `encdec`, `keylen`, `init`, `next`, `key` and `block` are driven by the wrapper's `core_*` signals, which come from its bus-written registers. `init` and `next` are registered in the wrapper on every cycle. `encdec` and `keylen` update on configuration writes.
- `ready`, `result_valid` and `result` connect to `core_ready`, `core_valid` and `core_result`. The wrapper registers all three on every clock.

The core must not rely on any of the wrapper's input behaviour. It is graded with fully random inputs.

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
