# Implement `ibex_fetch_fifo` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_fetch_fifo`, removed. `ibex_fetch_fifo.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_fetch_fifo` is used.

It is instantiated in `design/ibex_prefetch_buffer.v` (module `ibex_prefetch_buffer`).

Graded at parameter values: `NUM_REQS = 2`, `ResetAll = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_fetch_fifo` is the instruction fetch FIFO and realigner of the Ibex core. It buffers 32-bit, word-aligned memory responses (each with a bus-error flag) and presents one instruction at a time to the consumer, with its halfword-aligned address. An instruction may be 16-bit (compressed) or 32-bit, and may straddle two fetched words. An empty FIFO has a combinational bypass from the input to the output. The module also tracks the instruction address (PC).

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `NUM_REQS` | Maximum number of outstanding memory requests. The FIFO depth is DEPTH = NUM_REQS + 1. | 2 (so DEPTH = 3) |
| `ResetAll` | If 1, the data, error and address registers are also asynchronously reset to 0. If 0, only the valid bits are reset. | 1'b0 |

## Ports

**Clock and reset**
- `clk_i`: clock; all state updates on the rising edge.
- `rst_ni`: asynchronous, active-low reset.

**Control and status**
- `clear_i`: flushes the FIFO and loads a new instruction address.
- `busy_o`: occupancy of the upper NUM_REQS FIFO entries.

**Input side (memory responses; no ready signal)**
- `in_valid_i`: a word is presented this cycle.
- `in_addr_i`: new instruction address. It is used only when `clear_i` is high, and bit 0 is always ignored.
- `in_rdata_i`: fetched 32-bit word.
- `in_err_i`: bus error for that word.

**Output side (valid/ready handshake)**
- `out_valid_o`: an instruction is available.
- `out_ready_i`: the consumer accepts it.
- `out_addr_o`: address of the current instruction.
- `out_rdata_o`: instruction bits.
- `out_err_o`: error associated with the instruction.
- `out_err_plus2_o`: the error is attributable to the second halfword of an unaligned instruction.

The outputs declared `reg` in the header are purely combinational.

## State

| Register (suggested name; matching names helps equivalence checking) | Width | Reset (with `ResetAll` = 0) |
|---|---|---|
| `valid_q` | 3 bits, one per entry 0..2 | asynchronously cleared to 0 while `rst_ni` is low |
| `rdata_q` | 3 entries × 32 bits (entry 0 in the least significant bits if flattened) | **none** |
| `err_q` | 3 bits, one per entry | **none** |
| `instr_addr_q` | bits [31:1] | **none** |

Entry 0 is the head (oldest). In normal operation the valid entries are contiguous from entry 0. All equations below must nevertheless be implemented literally for every state and input combination, including non-contiguous or otherwise unreachable `valid_q` patterns. Do not simplify them using reachability assumptions.

With `ResetAll` = 0, `rdata_q`, `err_q` and `instr_addr_q` are plain clocked flops with only their enables. **They still load on clock edges while `rst_ni` is low** if the enable is true. The enables are evaluated with the (cleared) `valid_q` and the current random inputs. Do not gate them with reset.

With `ResetAll` = 1, all of them use an asynchronous active-low reset to 0, which takes priority over the enable.

## Combinational behaviour

Below, v0, v1, v2 are the bits of `valid_q`, D0..D2 are the entries of `rdata_q`, and e0..e2 are the bits of `err_q`.

### Head-word view (with bypass)
- W (head word) = v0 ? D0 : `in_rdata_i`
- E (head error) = v0 ? e0 : `in_err_i`
- V (head valid) = v0 OR `in_valid_i`

### Compression detection
- AC (aligned compressed) = (W[1:0] ≠ 2'b11) AND NOT E
- UC (unaligned compressed) = (W[17:16] ≠ 2'b11) AND NOT E

A head word with an error is therefore never treated as compressed.

### Unaligned candidates
- **Data:** bits [15:0] = W[31:16]. Bits [31:16] = v1 ? D1[15:0] : `in_rdata_i`[15:0]. The selection depends only on v1.
- **Error:**
  - If v1: (e1 AND NOT UC) OR e0. This uses the raw e0, not E, and is not qualified by v0.
  - Else: (v0 AND e0) OR (`in_err_i` AND (NOT v0 OR NOT UC)).
- **Plus-2 flag:**
  - If v1: e1 AND NOT e0.
  - Else: `in_err_i` AND v0 AND NOT e0.
  - It is *not* qualified by UC.
- **Valid for a 32-bit unaligned instruction:** v1 ? 1 : (v0 AND `in_valid_i`).

### Outputs
- `out_addr_o` = {`instr_addr_q`, 1'b0}. It is registered, so bit 0 is always 0.
- The alignment case is selected by `out_addr_o`[1], i.e. `instr_addr_q`[1].

| Output | Aligned (bit 1 = 0) | Unaligned (bit 1 = 1) |
|---|---|---|
| `out_rdata_o` | W (all 32 bits, even if compressed) | unaligned data |
| `out_err_o` | E | unaligned error |
| `out_err_plus2_o` | 0 | plus-2 flag (may be 1 regardless of UC or validity) |
| `out_valid_o` | V | UC ? V : unaligned-32-bit valid |

Data and error outputs are driven by these formulas even when `out_valid_o` is 0. `out_valid_o` does not depend on `out_ready_i` or `clear_i`.

- `busy_o`[0] = v1 and `busy_o`[1] = v2. In general it is `valid_q`[DEPTH−1 : DEPTH−NUM_REQS]. It is purely a function of registered state.

## Sequential behaviour

### Handshake and pop
- handshake = `out_ready_i` AND `out_valid_o`
- pop (remove the head word) = handshake AND (NOT AC OR `instr_addr_q`[1])

So consuming an aligned compressed instruction does not pop. Every unaligned handshake pops, whether the instruction is compressed or not. An aligned 32-bit instruction, or an aligned instruction with an error, also pops.

### Instruction address
- **Enable:** `clear_i` OR handshake.
- **Next value:** if `clear_i`, then `in_addr_i`[31:1]. This has priority over any increment.
- **Otherwise:** increment the 31-bit halfword address by 1 (+2 bytes) if the consumed instruction is compressed, else by 2 (+4 bytes). "Compressed" means UC when `instr_addr_q`[1] = 1 and AC when it is 0. The addition wraps modulo 2^31.

### Valid bits
**Write-slot flags:**
- f0 = NOT v0
- f1 = NOT v1 AND v0
- f2 = NOT v2 AND v1

In unreachable patterns more than one flag can be set.

**After push:** pi = vi OR (`in_valid_i` AND fi).

**Next valid bits, after pop and shift:**

| Entry | pop = 1 | pop = 0 |
|---|---|---|
| 0 | p1 | p0 |
| 1 | p2 | p1 |
| 2 | 0 | p2 |

Each result is then forced to 0 if `clear_i` is high. `valid_q` loads this every clock; the asynchronous reset overrides it.

### Data and error entries
Each entry's `rdata_q` and `err_q` share one enable. `clear_i` does **not** gate or alter these enables or their data.

| Entry | Load enable | Loaded data and error |
|---|---|---|
| 0 | (p1 AND pop) OR (`in_valid_i` AND f0 AND NOT pop) | v1 ? entry 1 : input |
| 1 | (p2 AND pop) OR (`in_valid_i` AND f1 AND NOT pop) | v2 ? entry 2 : input |
| 2 | `in_valid_i` AND f2 (**not** qualified by pop) | input |

"Input" means `in_rdata_i` and `in_err_i`. Shifts use the pre-edge values of the higher entry.

## Timing

- **Bypass:** with an empty FIFO, an incoming word can appear on the outputs and be consumed in the same cycle (zero latency).
- **Stored words:** a word that is not consumed is visible from its entry on the following cycle.
- **Clear:** in the cycle `clear_i` is high, the outputs still reflect the old state and current inputs. On the next cycle all valid bits are 0 and `out_addr_o` equals the new address (bit 0 cleared). A word presented during the clear cycle is not retained as valid.
- **Handshake:** the address advances on the next cycle. If a pop occurred, entries shift down by one on that same edge.

## Corner cases

- **Empty FIFO, aligned, bypass:**
  - A compressed instruction accepted in the same cycle leaves the word stored in entry 0 (no pop), and the address advances by 2.
  - A 32-bit instruction accepted in the same cycle pops, so nothing remains valid.
- **Empty FIFO, unaligned:**
  - If the upper half of the incoming word is compressed (and error-free), it is valid immediately. If accepted, the word is popped and discarded.
  - Otherwise `out_valid_o` is 0 and the word is stored in entry 0.
  - If `in_err_i` is high, UC is false, so `out_valid_o` stays 0 while v0 = v1 = 0.
- **Only entry 0 valid, unaligned 32-bit:** valid only when `in_valid_i` is high, combining the two halves.
- **Unaligned with `in_valid_i` low and an empty FIFO:** UC is still computed from `in_rdata_i` and `in_err_i`, but `out_valid_o` is 0 in both branches.
- **Full FIFO with `in_valid_i`** (illegal, but randomly exercised): all flags are 0, so the input is dropped. With a simultaneous pop, entry 2 becomes invalid and entries 0 and 1 shift normally. The incoming word is not captured.
- **`clear_i` together with a handshake:** the address takes `in_addr_i` and the valid bits clear. Data entries still follow their enables, including any pop-driven shift.

## Submodules

None. The original also contains simulation assertions (no push when the top entry is valid unless clearing). They are not part of the required behaviour.

## Where it is used

It is instantiated once, as `fifo_i`, in `design/ibex_prefetch_buffer.v` (module `ibex_prefetch_buffer`), which passes `NUM_REQS` and `ResetAll` through.

| FIFO port | Connection in the prefetch buffer |
|---|---|
| `clk_i`, `rst_ni` | the buffer's clock and reset |
| `clear_i` | `fifo_clear`, the flush on a branch or redirect |
| `in_addr_i` | `fifo_addr`, the branch target address |
| `in_valid_i` | `fifo_valid`, a memory read response that is not being discarded |
| `in_rdata_i`, `in_err_i` | directly from `instr_rdata_i`, `instr_err_i` |
| `busy_o` | `fifo_busy`, used with the outstanding-request tracking to decide whether a new request may be issued (`fifo_ready`) |
| `out_ready_i` | the buffer's `ready_i` |
| `out_valid_o`, `out_rdata_o`, `out_addr_o`, `out_err_o`, `out_err_plus2_o` | the buffer's `valid_o`, `rdata_o`, `addr_o`, `err_o`, `err_plus2_o` |

See that file for the exact expressions behind `fifo_clear`, `fifo_addr`, `fifo_valid` and `fifo_ready`. The FIFO must not rely on any constraints they imply.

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
