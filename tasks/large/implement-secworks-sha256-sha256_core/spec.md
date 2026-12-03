# Implement `sha256_core` in secworks_sha256

This folder holds a large design, secworks/sha256 (https://github.com/secworks/sha256), with the body of one module, `sha256_core`, removed. `sha256_core.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `sha256_core` is used. You may instantiate modules from `design/`.

It is instantiated in `design/sha256.v` (module `sha256`).

## Purpose

`sha256_core` is the hashing engine of the design. It runs the FIPS 180-4 SHA-256 compression function on one 512-bit message block per request, and maintains the 256-bit chaining value/digest across blocks. It supports SHA-256 and SHA-224. It does no message padding or length handling.

## Parameters

The module has no parameters.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Rising-edge clock |
| | `reset_n` | Asynchronous, active-low reset |
| Requests | `init` | Start a new message: hash `block` from the standard initial value |
| | `next` | Continue: hash `block` using the current `digest` as the chaining value |
| | `mode` | Selects the initial value: 1 = SHA-256, 0 = SHA-224 |
| Data | `block` | 512-bit message block |
| Status/result | `ready` | 1 when a request can be accepted |
| | `digest` | 256-bit chaining value/result |
| | `digest_valid` | 1 when `digest` holds the result of a completed request |

## Behaviour and timing contract

No output depends combinationally on `init`, `next`, `mode` or `block`. Outputs change only at rising edges of `clk`, or asynchronously when `reset_n` falls.

### Reset

While `reset_n` is 0, `ready` = 1, `digest` = 0 and `digest_valid` = 0. This takes effect immediately, without a clock edge. Requests are not accepted during reset. Reset during an operation aborts it completely, and no later completion occurs.

### Acceptance

A request is accepted at a rising edge (call it edge 0) where `reset_n` = 1, `ready` = 1, and `init` or `next` is 1.

- `block` is sampled only at edge 0. Later changes have no effect on that operation.
- `mode` matters only at edge 0 of an `init` request. It is ignored for `next`-only requests and at all other times.
- If `init` and `next` are both 1, the request behaves exactly as `init` alone.

### Timeline

| Point | `ready` | `digest_valid` | `digest` |
|---|---|---|---|
| After edge 0, `init` | 0 | 0 | The initial value selected by `mode` |
| After edge 0, `next` only | 0 | 0 | Unchanged |
| After edges 1 through 64 | 0 | 0 | Held at the value shown after edge 0 |
| After edge 65 | 1 | 1 | Final result |

So `ready` is low for exactly 65 clock cycles. The result, `digest_valid` = 1 and `ready` = 1 all appear together after edge 65. Intermediate hashing values never appear on `digest`.

### Busy and idle

- While `ready` = 0, including the last busy cycle just before edge 65, `init`, `next`, `mode` and `block` are ignored. Requests are not queued.
- Requests are level-sensitive. A request that is still (or newly) asserted when `ready` = 1 is accepted at that edge. The earliest back-to-back acceptance is therefore edge 66, giving a 66-edge period if a request is held high.
- While idle with no request, `ready` stays 1, and `digest` and `digest_valid` hold indefinitely.
- `digest_valid` is cleared only by accepting a new request or by reset.

## Port encodings and computed function

### Word order

All words are 32 bits and big-endian in position.

- Message word M0 is `block[511:480]`, M1 is `block[479:448]`, and so on to M15 = `block[31:0]`.
- Chaining word H0 is `digest[255:224]`, and so on to H7 = `digest[31:0]`.

### Initial values (H0 through H7)

| `mode` | Values |
|---|---|
| 1 (SHA-256) | 6a09e667, bb67ae85, 3c6ef372, a54ff53a, 510e527f, 9b05688c, 1f83d9ab, 5be0cd19 |
| 0 (SHA-224) | c1059ed8, 367cd507, 3070dd17, f70e5939, ffc00b31, 68581511, 64f98fa7, befa4fa4 |

### Result

Let C be the chaining value:
- for `init`, the initial value selected by `mode`;
- for `next` only, the value on `digest` at edge 0.

The final `digest` is the FIPS 180-4 SHA-256 hash computation (section 6.2.2) for one block M0–M15 starting from C. It uses the standard message schedule, all 64 rounds and the standard round constants. It ends with the word-wise addition of the round result to C. Each of the eight words is added modulo 2^32, with no carry between words.

SHA-224 uses the identical compression function. All 256 bits are output, and `digest[31:0]` is **not** zeroed or masked. Truncation is left to the user.

## Corner cases

- `next` without any prior `init` since reset is legal. C is all zeros.
- `next` after an operation aborted by reset also uses C = 0.
- `next` after a completed operation chains from that result, whatever `mode` is now.
- `init` at any accepting edge discards the previous digest and starts afresh.
- A `next` accepted at edge 66 chains from the result that appeared after edge 65.
- All values of `block` are legal, and every combination of `init`, `next` and `mode` is defined by the rules above.

## Where it is used

`design/sha256.v` (module `sha256`) instantiates it as `core`:

| Core port | Connection in the wrapper |
|---|---|
| `clk`, `reset_n` | Wrapper clock and reset |
| `init`, `next` | Registered request bits (`init_reg`, `next_reg`) |
| `mode` | Stored mode bit (`mode_reg`), which resets to SHA-256 |
| `block` | `core_block`, formed from the wrapper's sixteen writable 32-bit block registers |
| `ready`, `digest_valid` | Registered by the wrapper |
| `digest` | Captured by the wrapper on clock edges where `digest_valid` is 1 |

The wrapper's behaviour does not relax the contract above. The core must meet it for arbitrary input sequences.

---

## Files

Edit: `sha256_core.v`. Only these files are graded.
Read-only (restored before grading): `design/sha256.v`, `design/sha256_k_constants.v`, `design/sha256_w_mem.v`.

## Interface of `sha256_core`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `reset_n` | in | 1 | reset, active low |
| `init` | in | 1 |  |
| `next` | in | 1 |  |
| `mode` | in | 1 |  |
| `block` | in | 512 |  |
| `ready` | out | 1 | |
| `digest` | out | 256 | |
| `digest_valid` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v sha256_core.v design/sha256.v design/sha256_k_constants.v design/sha256_w_mem.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
