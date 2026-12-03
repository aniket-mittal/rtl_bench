# Implement `ibex_fetch_fifo` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_fetch_fifo`, removed. `ibex_fetch_fifo.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_fetch_fifo` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_prefetch_buffer.v` (module `ibex_prefetch_buffer`).

Graded at parameter values: `NUM_REQS = 2`, `ResetAll = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_fetch_fifo` is the instruction fetch FIFO. It accepts 32-bit, word-aligned memory fetch results, each with an error flag, and presents a stream of instructions that may start on any halfword boundary. Instructions are 16-bit (compressed) or 32-bit and may straddle two fetch words. An arriving word can be used at the output in the same cycle (zero-latency bypass).

## Parameters

| Parameter | Meaning |
|---|---|
| `NUM_REQS` (graded: 2) | Maximum number of outstanding memory requests. The block can buffer up to `NUM_REQS`+1 words, which is 3 here. |
| `ResetAll` (graded: 0) | If 1, address and data storage are also cleared by reset. If 0, `out_addr_o` has no reset. |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous, active-low reset |
| Control | `clear_i` | Flush all buffered words and load a new instruction address |
| Status | `busy_o` | Buffer fill level |
| Input | `in_valid_i`, `in_rdata_i`, `in_err_i` | A fetched word and its bus error flag. There is no input ready or backpressure. |
| Input address | `in_addr_i` | New instruction address, used only when `clear_i`=1. Bit 0 is ignored. |
| Output | `out_valid_o`, `out_ready_i`, `out_addr_o`, `out_rdata_o`, `out_err_o`, `out_err_plus2_o` | Instruction stream with valid/ready handshake |

## Behaviour and timing contract

### Buffered words

Let N (0 to 3) be the number of words that, as of the start of the cycle, have been accepted and not yet retired or flushed. They are ordered oldest first, and each keeps its `in_rdata_i` and `in_err_i` values.

Define two (data, error) pairs for the current cycle:

- **Current word (D, E):** the oldest buffered word if N≥1; otherwise (`in_rdata_i`, `in_err_i`).
- **Following word (D2, E2):** the second-oldest buffered word if N≥2; otherwise (`in_rdata_i`, `in_err_i`).

When N=0, both pairs are the live inputs. These selections do **not** depend on `in_valid_i`.

Define two flags:

- A = (D[1:0] ≠ 3) and not E
- C = (D[17:16] ≠ 3) and not E

### Outputs

All outputs except `out_addr_o` and `busy_o` are combinational functions of the buffered history, `out_addr_o[1]` and the current `in_*` inputs. None depends combinationally on `clear_i`, `out_ready_i` or `in_addr_i`.

| Output | When `out_addr_o[1]`=0 | When `out_addr_o[1]`=1 |
|---|---|---|
| `out_rdata_o` | D (all 32 bits, even if compressed) | {D2[15:0], D[31:16]} (even if compressed) |
| `out_err_o` | E | E or (not C and E2) |
| `out_err_plus2_o` | 0 | E2 and not E (not qualified by C or any valid) |
| `out_valid_o` | N≥1 or `in_valid_i` | If C: N≥1 or `in_valid_i`. If not C: N≥2, or (N=1 and `in_valid_i`). |

Data and error outputs are never forced to zero or held when `out_valid_o`=0. They always follow the formulas above. For example, with N=0 and `out_addr_o[1]`=1, `out_rdata_o` is `in_rdata_i` with its halves swapped. With N=1, `in_err_i` can affect the error outputs even while `in_valid_i`=0.

### `out_addr_o`

`out_addr_o` changes only at a rising clock edge. Bit 0 is always 0. At each edge, in priority order:

1. If `clear_i`=1, it becomes {`in_addr_i[31:1]`, 0}.
2. Otherwise, if `out_valid_o` and `out_ready_i` are both 1 (a handshake), it advances by 2 if the instruction is compressed, else by 4. "Compressed" means A when `out_addr_o[1]`=0, and C when `out_addr_o[1]`=1. Addition wraps modulo 2^32.
3. Otherwise it holds.

A word with an error therefore always advances the address by 4.

### Accepting, retiring and flushing (at each rising edge, out of reset)

- **Flush:** if `clear_i`=1, N becomes 0. All buffered words and any word arriving that cycle are discarded, whatever the handshake does. The outputs during that cycle are still computed normally.
- **Accept:** otherwise, if `in_valid_i`=1 and N<3, the input word is appended as the newest. If N=3, the input word is silently dropped, **even if a word is retired in the same cycle**.
- **Retire:** a handshake removes the oldest word (counting a word accepted in this cycle) when `out_addr_o[1]`=1, or when `out_addr_o[1]`=0 and A=0. A handshake on an aligned compressed instruction retires nothing, so the same word then supplies its upper half.
- Accept and retire may happen together. With N=0, a word that arrives and is retired in the same cycle is never buffered.

Without a handshake, nothing is retired. `out_ready_i` has no effect while `out_valid_o`=0. Nothing enforces holding `out_valid_o` or data stable beyond the formulas above.

### `busy_o`

`busy_o` depends only on buffered history, so it changes after clock edges or on reset. `busy_o[0]` = (N≥2) and `busy_o[1]` = (N=3). In general, bit k means N≥k+2.

### Reset

- While `rst_ni`=0, N is 0, taking effect asynchronously, so `busy_o`=0 and no input word is stored. The other outputs follow the N=0 formulas, so `out_valid_o` can be 1 during reset.
- With `ResetAll`=0, `out_addr_o` is **not** reset. It keeps its value, and it still updates on clock edges during reset by the same rules (`clear_i` load, or handshake increment). It is undefined until first loaded.
- With `ResetAll`=1, reset forces `out_addr_o` to 0.

## Port encodings

The low two bits of an instruction's first halfword give its length: value 3 means 32-bit; values 0, 1 and 2 mean 16-bit. No other decoding or legality checking is done. `out_err_plus2_o`=1 indicates that the error comes from the second halfword's fetch word (address `out_addr_o`+2) and not the first. It is meaningful to users only together with `out_err_o`, but it must match the formula in every cycle.

## Corner cases

- An unaligned 32-bit instruction with N=0 is never valid, even if `in_valid_i`=1. That word is accepted, and the instruction completes once a following word is available.
- An unaligned instruction with E=1 has C=0, so it needs the following word to be valid. With N=1 and `in_valid_i`=0, `out_valid_o`=0.
- `clear_i` together with a handshake: the address takes `in_addr_i`, not the increment.
- Pushes while full are legal stimulus and must be ignored as described above.

## Where it is used

It is instantiated once, as `fifo_i` in `design/ibex_prefetch_buffer.v` (module `ibex_prefetch_buffer`):

- `clear_i` and `in_addr_i` come from the parent's `fifo_clear` and `fifo_addr` (branch redirect and target).
- `in_valid_i` comes from `fifo_valid` (a memory response that is to be kept).
- `in_rdata_i` and `in_err_i` come directly from `instr_rdata_i` and `instr_err_i`.
- `out_ready_i` is the parent's `ready_i`.
- The outputs drive `valid_o`, `rdata_o`, `addr_o`, `err_o` and `err_plus2_o`.
- `busy_o` (`fifo_busy`) is used by the parent to throttle new memory requests.

---

## Files

Edit: `ibex_fetch_fifo.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_fetch_fifo`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clear_i` | in | 1 |  |
| `in_valid_i` | in | 1 |  |
| `in_addr_i` | in | 32 |  |
| `in_rdata_i` | in | 32 |  |
| `in_err_i` | in | 1 |  |
| `out_ready_i` | in | 1 |  |
| `busy_o` | out | 2 | |
| `out_valid_o` | out | 1 | |
| `out_addr_o` | out | 32 | |
| `out_rdata_o` | out | 32 | |
| `out_err_o` | out | 1 | |
| `out_err_plus2_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_fetch_fifo.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
