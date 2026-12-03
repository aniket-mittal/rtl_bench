# Implement `ibex_prefetch_buffer` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_prefetch_buffer`, removed. `ibex_prefetch_buffer.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_prefetch_buffer` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_if_stage.v` (module `ibex_if_stage`).

Graded at parameter values: `ResetAll = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_prefetch_buffer` is the instruction prefetcher of the fetch stage. It issues sequential word fetches on a request/grant/response instruction bus and accepts redirects (branches). It presents an in-order instruction stream with a valid/ready handshake, realigning 16-bit (compressed) and 32-bit instructions that start on any halfword.

## Parameters

`ResetAll`: when 1, address and data storage is also reset. It is graded at 0, where only control history is reset and addresses survive reset (see below).

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous active-low reset |
| Control | `req_i` | Enables starting new fetches |
| Redirect | `branch_i`, `addr_i` | Flush and restart at `addr_i` |
| Consumer | `ready_i`, `valid_o`, `rdata_o`, `addr_o`, `err_o`, `err_plus2_o` | Instruction output stream |
| Bus request | `instr_req_o`, `instr_gnt_i`, `instr_addr_o` | Fetch address phase |
| Bus response | `instr_rvalid_i`, `instr_rdata_i`, `instr_err_i` | In-order response phase |
| Status | `busy_o` | Bus activity |

## Behaviour and timing contract

All "earlier" quantities below refer to history before the current cycle. Changes caused by this cycle's events take effect after the rising edge.

### Bus requests

- A request is **pending** if `instr_req_o` was 1 and `instr_gnt_i` was 0 in the previous cycle. Then `instr_req_o` stays 1 and `instr_addr_o` is unchanged until granted, regardless of `req_i`, `branch_i` or `addr_i`.
- **Outstanding** count m: requests granted (`instr_req_o` and `instr_gnt_i` both 1) in earlier cycles and not yet answered. Each `instr_rvalid_i` cycle answers the oldest one. A response in the grant cycle answers that new request if m = 0. An `instr_rvalid_i` with nothing outstanding and no grant leaves m at 0.
- **Retained** count n: response words held for the consumer from earlier cycles (defined below).
- With no request pending, a **new request** starts (`instr_req_o` = 1, same cycle) iff `req_i` = 1, m < 2, and (n + m ≤ 2 or `branch_i` = 1). Otherwise `instr_req_o` = 0. A grant can occur in the same cycle, and new requests can start back to back.

### Request address

- `instr_addr_o` always has bits [1:0] = 0.
- With a request pending, it holds the address shown in that request's first cycle.
- Otherwise, if `branch_i` = 1, it is `addr_i` word-aligned.
- Otherwise it is the next sequential address, even when `instr_req_o` = 0.
- The next sequential address is set by the most recent `branch_i` cycle (word-aligned `addr_i`) and advances by 4 (mod 2^32) for each new request started. This counts a request started in the branch cycle itself, so the next address is then aligned `addr_i` + 4. It advances once per request, at its first cycle, not per grant. A branch while a request is pending sets it to aligned `addr_i` without advancing.

### Stale responses

A request is **stale** if `branch_i` = 1 in any cycle after its first request cycle while it is still pending (including its grant cycle) or outstanding. A branch in its first cycle does not make it stale. A pending stale request is still completed on the bus.

A response is **accepted** (called A) when `instr_rvalid_i` = 1, unless m ≥ 1 and the oldest outstanding request was made stale by a branch in an earlier cycle. With m = 0, every `instr_rvalid_i` is accepted, including unsolicited ones.

### Retained words

- Accepted words (data plus `instr_err_i`) are consumed strictly in arrival order. An accepted word not retired in its arrival cycle is retained.
- At most 3 words are retained. A word accepted while n = 3 is lost, even if the oldest is retired that cycle.
- `branch_i` = 1 discards all retained words and any word arriving that cycle, effective after the edge.

### Output stream (combinational)

Define:
- H (error He): the oldest retained word if n ≥ 1, else `instr_rdata_i` (`instr_err_i`), whether or not `instr_rvalid_i` is set.
- N (error Ne): the second-oldest retained word if n ≥ 2, else `instr_rdata_i` (`instr_err_i`).
- C: H[17:16] ≠ 2'b11 and He = 0.

| Output | `addr_o[1]` = 0 | `addr_o[1]` = 1 |
|---|---|---|
| `rdata_o` | H | {N[15:0], H[31:16]} |
| `valid_o` | n ≥ 1 or A | if C: n ≥ 1 or A; else n ≥ 2, or (n = 1 and A) |
| `err_o` | He | n = 0: `instr_err_i`; n ≥ 1: He or (Ne and not C) |
| `err_plus2_o` | 0 | n = 0: 0; n ≥ 1: Ne and not He |

None of these are gated by `valid_o`, `branch_i`, `req_i` or `ready_i`. `err_plus2_o` is not qualified by C or `instr_rvalid_i`. Data has zero-cycle latency from response to output when nothing older is retained.

### Consumption and `addr_o`

- A transfer occurs when `valid_o` and `ready_i` are both 1.
- `addr_o` changes only at clock edges, and bit 0 is always 0.
- If `branch_i` = 1, the next `addr_o` is {`addr_i`[31:1], 0}. This overrides any transfer.
- Otherwise, on a transfer, `addr_o` increases by 2 if the instruction is compressed, else by 4 (mod 2^32). "Compressed" means C when `addr_o[1]` = 1, and (H[1:0] ≠ 2'b11 and He = 0) when `addr_o[1]` = 0.
- A transfer retires the oldest word, except when `addr_o[1]` = 0 and the instruction is compressed (the upper half is still needed).

### `busy_o`

`busy_o` = (m > 0) or `instr_req_o`. Retained words do not count.

## Port encodings

There are no opcodes. An instruction halfword whose bits [1:0] are 2'b11 starts a 32-bit instruction; 00, 01 and 10 are 16-bit. An erroneous word is always treated as 32-bit under the rules above. `rdata_o` is never masked for compressed instructions.

## Corner cases

- **Reset** clears pending, outstanding, stale and retained history (m = n = 0). Outputs still follow the combinational rules: for example, `instr_req_o` = `req_i`, and `valid_o` can follow `instr_rvalid_i`.
- **Addresses are not reset.** `addr_o` and the next sequential address keep their values, and they **continue updating on clock edges during reset** by the rules above, with m = n = 0 and nothing pending. So branches, transfers (for `addr_o`), and each cycle with `req_i` or `branch_i` (for the fetch address) still take effect. Both are undefined until first loaded.
- In a branch cycle, the old stream may still show `valid_o` = 1.
- A branch may start a new request even when n is too large otherwise, but never when m = 2.
- At `addr_o[1]` = 1, a 32-bit instruction needs two words. A compressed one, or an erroneous first word when two words are available, follows the table exactly.

## Where it is used

`design/ibex_if_stage.v` (module `ibex_if_stage`) instantiates it as `prefetch_buffer_i`, in the configuration without the instruction cache:
- `req_i` comes from the stage's `req_i`.
- `branch_i`/`addr_i` come from `prefetch_branch`/`prefetch_addr` (PC-set and branch-prediction redirects).
- `ready_i` is `fetch_ready` from the downstream IF logic.
- The bus inputs come from the instruction memory interface, with `instr_err_i` driven by `instr_err`.
- `busy_o` drives `if_busy_o`.

---

## Files

Edit: `ibex_prefetch_buffer.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_prefetch_buffer`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `req_i` | in | 1 |  |
| `branch_i` | in | 1 |  |
| `addr_i` | in | 32 |  |
| `ready_i` | in | 1 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_err_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `valid_o` | out | 1 | |
| `rdata_o` | out | 32 | |
| `addr_o` | out | 32 | |
| `err_o` | out | 1 | |
| `err_plus2_o` | out | 1 | |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `busy_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_prefetch_buffer.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
