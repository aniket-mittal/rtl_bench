# Implement `ibex_if_stage` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_if_stage`, removed. `ibex_if_stage.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_if_stage` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `DmHaltAddr = 437323776`, `DmExceptionAddr = 437323784`, `DummyInstructions = 1'b0`, `ICache = 1'b0`, `RV32ZC = 3`, `ICacheECC = 1'b0`, `ICacheTweakInfection = 1'b0`, `BusSizeECC = 32`, `TagSizeECC = 22`, `LineSizeECC = 64`, `PCIncrCheck = 1'b0`, `ResetAll = 1'b0`, `RndCnstLfsrSeed = 32'b10101100010100110011101111110100`, `RndCnstLfsrPerm = 160'b0001111000110101111011001011101001000110011111111101000110110001001011101001010110000001010100101100000001001111101001000011100001111000101010001101101011101101`, `BranchPredictor = 1'b0`, `MemECC = 1'b0`, `MemDataWidth = 32` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_if_stage` is the instruction fetch stage of the Ibex core. It selects redirect targets, fetches 32-bit words over a request/grant/response bus, buffers them, extracts 16- or 32-bit instructions at halfword alignment, expands compressed instructions, merges bus and PMP errors, and hands instructions to the ID stage.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| DmHaltAddr, DmExceptionAddr | Debug halt and debug exception targets (437323776, 437323784) |
| DummyInstructions | Dummy instruction insertion (0) |
| ICache, ICacheECC, ICacheTweakInfection, BusSizeECC, TagSizeECC, LineSizeECC | Instruction cache options and widths (cache absent) |
| RV32ZC | Compressed extension set (3: Zca, Zcb, Zcmp) |
| PCIncrCheck | Sequential PC check (0) |
| ResetAll | Reset of all datapath storage (0) |
| RndCnstLfsrSeed, RndCnstLfsrPerm | Dummy-instruction randomness (no effect) |
| BranchPredictor | Static branch prediction (0) |
| MemECC, MemDataWidth | Bus integrity (0, 32) |

## Ports

- **Clock and reset:** `clk_i` rising edge; `rst_ni` asynchronous, active low.
- **Control:** `req_i` enables new fetches. `pc_set_i`, `pc_mux_i`, `exc_pc_mux_i` and `exc_cause` redirect fetch. `nt_branch_mispredict_i` and `nt_branch_addr_i` are the other redirect.
- **Target sources:** `boot_addr_i`, `branch_target_ex_i`, `csr_mepc_i`, `csr_depc_i`, `csr_mtvec_i`.
- **Bus:** `instr_req_o`, `instr_addr_o`, `instr_gnt_i`, `instr_rvalid_i`, `instr_rdata_i`, `instr_bus_err_i`.
- **PMP:** `pmp_err_if_i` flags the instruction at `pc_if_o`; `pmp_err_if_plus2_i` flags its second halfword.
- **ID interface:** `id_in_ready_i`, `instr_valid_clear_i`, all `*_id_o` outputs, `instr_new_id_o`, `instr_expanded_id_o`, `instr_bp_taken_o`, `instr_fetch_err_o`, `instr_fetch_err_plus2_o`.
- **Other:** `pc_if_o`, `if_busy_o`, `csr_mtvec_init_o`.

## Port encodings

| `pc_mux_i` | Target |
|---|---|
| 0 | {`boot_addr_i`[31:8], 0x80} |
| 1 | `branch_target_ex_i` |
| 2 | exception target (below) |
| 3 | `csr_mepc_i` |
| 4 | `csr_depc_i` |
| 5, 6, 7 | same as 0 |

| `exc_pc_mux_i` | Exception target |
|---|---|
| 0 | {`csr_mtvec_i`[31:8], 8'h00} |
| 1 | {`csr_mtvec_i`[31:8], 1'b0, V, 2'b00}; V = 31 if `exc_cause`[6], else `exc_cause`[4:0] |
| 2 | DmHaltAddr |
| 3 | DmExceptionAddr |

`exc_cause`[5] is ignored. Bit 0 of a selected target is ignored.

`instr_gets_expanded_id_o`: 0 not expanded; 1 expanded; 2 expanded, commit; 3 expanded, last.

## Behaviour and timing contract

### Constant and simple outputs
`instr_intg_err_o`, `icache_ecc_error_o`, `instr_bp_taken_o`, `dummy_instr_id_o`, `pc_mismatch_alert_o`, `ic_scr_key_req_o` and all `ic_tag_*_o` / `ic_data_*_o` outputs are always 0. All cache, scramble-key and dummy inputs are ignored.

`csr_mtvec_init_o` = `pc_set_i` and (`pc_mux_i` == 0), combinationally.

### Redirects
A redirect occurs in any cycle with `pc_set_i` or `nt_branch_mispredict_i`. The new halfword address is the selected target if `pc_set_i` (it wins when both are set), else `nt_branch_addr_i`. A redirect acts even when `req_i` is 0. It empties the instruction buffer at the clock edge, including any response arriving that cycle.

### Bus requests
Let n be the number of granted requests still awaiting a response (0 to 2), and k the number of buffered words not yet fully consumed (0 to 3), both as of the start of the cycle.

- A **new** request starts when no request is pending, `req_i`=1, n<2, and either k+n<3 or there is a redirect this cycle.
- A request not granted in its first cycle stays **pending**: `instr_req_o` stays 1 with an unchanged address until a cycle with `instr_gnt_i`, regardless of `req_i` or redirects.
- `instr_req_o` = pending or new (combinational). A grant counts only when `instr_req_o`=1.
- `instr_addr_o` always has bits [1:0]=0 and is meaningful even without a request:
  - While pending, it is the address from the request's first cycle.
  - Otherwise, in a redirect cycle, it is the target's word address (combinational).
  - Otherwise it is the next sequential word. This is 4 above the last newly started request, or the latest redirect target's word if that redirect started no new request. If the redirect cycle itself started a request, the next word is target word + 4.
- Back-to-back requests and grants are allowed.
- `if_busy_o` = `instr_req_o` or n>0.

### Responses
Responses retire granted requests in order. A request's response is **stale** (retired but discarded) if:
- a redirect occurred while it was granted and outstanding, in a cycle after its grant cycle; or
- a redirect occurred while it was pending, in any cycle after its first, including its grant cycle.

A request first issued in a redirect cycle fetches the new target and is not stale because of that redirect.

`instr_rvalid_i` with n=0 and a grant this cycle retires that just-granted request, and the data is accepted even if that request would have been stale. `instr_rvalid_i` with n=0 and no grant is still accepted as a data word; n stays 0.

Each accepted word carries error = `instr_bus_err_i`. It is appended to the buffer and is usable combinationally in its arrival cycle. A word arriving while k=3 is lost, even if a word is consumed that cycle.

### Instruction presented (combinational)
Let W0 be the oldest unconsumed word and W1 the next, counting a word accepted this cycle. `pc_if_o` is the current halfword address (bit 0 = 0). It changes only at clock edges: it loads on a redirect, or advances on consumption. It is undefined before the first redirect.

- **`pc_if_o`[1]=0:** the raw instruction is W0. It is available when W0 exists. Fetch error F is W0's error; plus-2 error G=0. It is 16-bit if W0[1:0]≠3 and W0 has no error.
- **`pc_if_o`[1]=1:** the raw instruction is {W1[15:0], W0[31:16]}. It is 16-bit if W0[17:16]≠3 and W0 has no error.
  - If 16-bit, only W0 is needed for availability; otherwise both words are needed.
  - F = W0 error, or (W1 present, not 16-bit, and W1 error). When W1 is only arriving this cycle and W0 is not yet buffered (both absent from storage), the arriving word is W0.
  - G = W0 and W1 both present, W0 without error, W1 with error. This applies **even to 16-bit instructions**.
  - The special case: if nothing is buffered and the arriving word has an error, F=1, but availability still follows the rules above.

When words are absent, the data positions show don't-care values (typically current `instr_rdata_i` or stale storage). The repository's `ibex_fetch_fifo` is the reference for these values, since PMP and expansion logic observe them combinationally.

The instruction is **valid** if available and `nt_branch_mispredict_i`=0.

It is **consumed** at the edge when it is available, `id_in_ready_i`=1 and the expansion code is neither 1 nor 2. `pc_if_o` then advances by 2 if 16-bit, else by 4. W0 is removed if the instruction was at `pc_if_o`[1]=1, or was not 16-bit. A redirect overrides all of this.

### Compressed expansion
The expanded instruction, compressed flag C (raw bits [1:0]≠3 outside a sequence), illegal flag and expansion code follow the RV32 Zca/Zcb/Zcmp expansion exactly as the repository's `ibex_compressed_decoder` defines at its ports (RV32ZC=3, ResetAll=0), including multi-instruction Zcmp sequences and illegal/reserved encodings. Its inputs correspond to:
- instruction input: the raw 32-bit instruction above;
- input valid: valid and F=0;
- downstream ready: `id_in_ready_i` and not `pc_set_i`;
- expansion flush: `pc_set_i` and `pc_mux_i`==2;
- same clock and reset.

While the code is 1 or 2, the fetched instruction is not consumed, so successive accepted cycles deliver successive micro-operations at the same `pc_if_o`. With code 3 or 0 it is consumed normally.

### Handoff to ID
**Capture** = valid and `id_in_ready_i` and not `pc_set_i`. Expansion code does not block capture.

At each edge:
- `instr_new_id_o` becomes capture.
- `instr_valid_id_o` becomes capture, or (its old value and not `instr_valid_clear_i`).

Both reset to 0.

On capture only, with one cycle latency, these load; otherwise they hold:

| Output | Value |
|---|---|
| `instr_rdata_id_o`, `instr_rdata_alu_id_o` | expanded instruction |
| `instr_rdata_c_id_o`, `instr_expanded_id_o` | raw bits [15:0] |
| `instr_is_compressed_id_o` | C |
| `instr_gets_expanded_id_o` | expansion code |
| `illegal_c_insn_id_o` | illegal flag |
| `pc_id_o` | `pc_if_o` |
| `instr_fetch_err_o` | F, or `pmp_err_if_i`, or (`pc_if_o`[1] and not C and `pmp_err_if_plus2_i`) |
| `instr_fetch_err_plus2_o` | ((`pc_if_o`[1] and not C and `pmp_err_if_plus2_i`) or G) and not `pmp_err_if_i` |

These captured outputs have **no reset**.

## Corner cases

- Reset clears n, pending requests, stale marks, buffer occupancy and the two ID valid flags. Combinational outputs still respond to inputs during reset; for example, `instr_req_o` follows `req_i`.
- `pc_set_i` blocks capture. `instr_valid_clear_i` in a capture cycle leaves `instr_valid_id_o`=1.
- A mispredict blocks capture and acts as a redirect.
- Redirects on consecutive cycles are legal; the latest wins.
- `req_i`=0 stops new requests only. Buffered instructions are still delivered.

## Where it is used

`design/ibex_core.v` (module `ibex_core`) instantiates it as `if_stage_i`. `req_i` is the core's gated fetch request. The bus ports go to the core's instruction memory interface. PMP errors come from the core's PMP request-error bits for the two instruction channels. Redirect, handshake and target inputs come from the ID/EX stages and CSR registers.

---

## Files

Edit: `ibex_if_stage.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_if_stage`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `boot_addr_i` | in | 32 |  |
| `req_i` | in | 1 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_bus_err_i` | in | 1 |  |
| `ic_tag_rdata_i` | in | 44 |  |
| `ic_data_rdata_i` | in | 128 |  |
| `ic_scr_key_valid_i` | in | 1 |  |
| `pmp_err_if_i` | in | 1 |  |
| `pmp_err_if_plus2_i` | in | 1 |  |
| `instr_valid_clear_i` | in | 1 |  |
| `pc_set_i` | in | 1 |  |
| `pc_mux_i` | in | 3 |  |
| `nt_branch_mispredict_i` | in | 1 |  |
| `nt_branch_addr_i` | in | 32 |  |
| `exc_pc_mux_i` | in | 2 |  |
| `exc_cause` | in | 7 |  |
| `dummy_instr_en_i` | in | 1 |  |
| `dummy_instr_mask_i` | in | 3 |  |
| `dummy_instr_seed_en_i` | in | 1 |  |
| `dummy_instr_seed_i` | in | 32 |  |
| `icache_enable_i` | in | 1 |  |
| `icache_inval_i` | in | 1 |  |
| `branch_target_ex_i` | in | 32 |  |
| `csr_mepc_i` | in | 32 |  |
| `csr_depc_i` | in | 32 |  |
| `csr_mtvec_i` | in | 32 |  |
| `id_in_ready_i` | in | 1 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `instr_intg_err_o` | out | 1 | |
| `ic_tag_req_o` | out | 2 | |
| `ic_tag_write_o` | out | 1 | |
| `ic_tag_addr_o` | out | 8 | |
| `ic_tag_wdata_o` | out | 22 | |
| `ic_data_req_o` | out | 2 | |
| `ic_data_write_o` | out | 1 | |
| `ic_data_addr_o` | out | 8 | |
| `ic_data_wdata_o` | out | 64 | |
| `ic_scr_key_req_o` | out | 1 | |
| `instr_valid_id_o` | out | 1 | |
| `instr_new_id_o` | out | 1 | |
| `instr_rdata_id_o` | out | 32 | |
| `instr_rdata_alu_id_o` | out | 32 | |
| `instr_rdata_c_id_o` | out | 16 | |
| `instr_is_compressed_id_o` | out | 1 | |
| `instr_gets_expanded_id_o` | out | 2 | |
| `instr_expanded_id_o` | out | 16 | |
| `instr_bp_taken_o` | out | 1 | |
| `instr_fetch_err_o` | out | 1 | |
| `instr_fetch_err_plus2_o` | out | 1 | |
| `illegal_c_insn_id_o` | out | 1 | |
| `dummy_instr_id_o` | out | 1 | |
| `pc_if_o` | out | 32 | |
| `pc_id_o` | out | 32 | |
| `icache_ecc_error_o` | out | 1 | |
| `csr_mtvec_init_o` | out | 1 | |
| `pc_mismatch_alert_o` | out | 1 | |
| `if_busy_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_if_stage.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
