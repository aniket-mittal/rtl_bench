# Implement `ibex_load_store_unit` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_load_store_unit`, removed. `ibex_load_store_unit.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_load_store_unit` is used and which submodules you can instantiate (`prim_buf`, `prim_secded_inv_39_32_dec`, `prim_secded_inv_39_32_enc`).

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `MemECC = 1'b0`, `MemDataWidth = 32` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_load_store_unit` (LSU) is the data-memory interface of the Ibex core. It takes a load or store request (type, write data, sign-extension flag, and an address computed by the ALU) and runs a request/grant/response transaction on the 32-bit data bus. It:

- aligns write data and generates byte enables;
- splits accesses that cross a word boundary into two word-aligned bus transactions;
- reassembles and sign- or zero-extends load data;
- reports bus and PMP errors;
- records the last address, used for `mtval` and for computing the second address of a split access.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `MemECC` | Enables bus integrity (ECC) generation and checking | `1'b0` |
| `MemDataWidth` | Width of the memory data buses (39 with ECC, otherwise 32) | `32` |

With `MemECC = 0`, `data_wdata_o` is the rotated write data directly, and the internal "integrity error" is constant 0.

## Ports

**Clock and reset:** `clk_i` is the rising-edge clock. `rst_ni` is an asynchronous, active-low reset.

**Data bus:**
- `data_req_o`: bus request.
- `data_gnt_i`: request granted.
- `data_rvalid_i`: response valid.
- `data_bus_err_i`: bus error accompanying a response.
- `data_pmp_err_i`: PMP violation for the address currently being requested (address phase).
- `data_addr_o`: word-aligned address.
- `data_we_o`: write enable.
- `data_be_o`: byte enables.
- `data_wdata_o`: write data.
- `data_rdata_i`: read data.

**From ID/EX:**
- `lsu_req_i`: access request.
- `lsu_we_i`: 1 for a store, 0 for a load.
- `lsu_type_i`: `00` = word, `01` = halfword, `10` or `11` = byte.
- `lsu_wdata_i`: store data, right-justified.
- `lsu_sign_ext_i`: sign-extend loaded bytes and halfwords.
- `adder_result_ex_i`: byte address.

**To ID/EX, controller and writeback:**
- `lsu_rdata_o`: aligned and extended load data.
- `lsu_rdata_valid_o`: load data is valid and error-free.
- `addr_incr_req_o`: asks EX to present the incremented address for the second half of a split access.
- `addr_last_o`: registered last transaction address.
- `lsu_req_done_o`: all request phases are complete this cycle.
- `lsu_resp_valid_o`: final response.
- `load_err_o`, `store_err_o`: bus or PMP error on the final response.
- `load_resp_intg_err_o`, `store_resp_intg_err_o`: integrity errors.
- `busy_o`: the FSM is not idle.
- `perf_load_o`, `perf_store_o`: performance-counter pulses.

## Behaviour

Let `off` = `adder_result_ex_i[1:0]`. This is always the *current* input value.

### Combinational bus outputs (independent of the FSM except where noted)

- `data_addr_o` = {`adder_result_ex_i[31:2]`, `00`}.
- `data_we_o` = `lsu_we_i`.

**`data_be_o`** is a function of `lsu_type_i`, `off` and the register `handle_misaligned_q` (written `hm` below):

| type | hm | off=0 | off=1 | off=2 | off=3 |
|---|---|---|---|---|---|
| `00` (word) | 0 | 1111 | 1110 | 1100 | 1000 |
| `00` (word) | 1 | 0000 | 0001 | 0011 | 0111 |
| `01` (half) | 0 | 0011 | 0110 | 1100 | 1000 |
| `01` (half) | 1 | 0001 | 0001 | 0001 | 0001 |
| `10`/`11` (byte) | any | 0001 | 0010 | 0100 | 1000 |

**`data_wdata_o`** is `lsu_wdata_i` rotated left by 8·`off` bits, regardless of type, state or `lsu_we_i`:

| off | `data_wdata_o` |
|---|---|
| 0 | `lsu_wdata_i[31:0]` |
| 1 | {w[23:0], w[31:24]} |
| 2 | {w[15:0], w[31:16]} |
| 3 | {w[7:0], w[31:8]} |

Here `w` = `lsu_wdata_i`.

**Split condition** (internal): `split` = (`lsu_type_i` == `00` and `off` != 0) or (`lsu_type_i` == `01` and `off` == 3). Byte types never split.

### Registers

All registers reset asynchronously to 0, and the FSM resets to IDLE.

| Register | Width | Contents and update |
|---|---|---|
| FSM state (`ls_fsm_cs`) | 3 bits | Loads the next state every cycle |
| `handle_misaligned_q` | 1 | See FSM; otherwise holds |
| `pmp_err_q` | 1 | See FSM |
| `lsu_err_q` | 1 | See FSM; otherwise holds |
| `rdata_offset_q` | 2 | Captures `off` on `ctrl_update` |
| `data_type_q` | 2 | Captures `lsu_type_i` on `ctrl_update` |
| `data_sign_ext_q` | 1 | Captures `lsu_sign_ext_i` on `ctrl_update` |
| `data_we_q` | 1 | Captures `lsu_we_i` on `ctrl_update` |
| `rdata_q` | 24 bits, indexed [31:8] | Captures `data_rdata_i[31:8]` on `rdata_update` |
| `addr_last_q` | 32 | On `addr_update`, captures the word-aligned address if `addr_incr_req_o` is 1 in that cycle, else the full unaligned `adder_result_ex_i` |

`addr_last_o` = `addr_last_q` (registered).

### FSM

There are five states: IDLE, WAIT_GNT_MIS, WAIT_RVALID_MIS, WAIT_GNT and WAIT_RVALID_MIS_GNTS_DONE (abbreviated DONE below). The numeric encoding is not visible at any output. Any unused encoding goes to IDLE, with all of the defaults below.

**Defaults in every state:** stay in the current state; `data_req_o`, `addr_incr_req_o`, `perf_load_o`, `perf_store_o`, `addr_update`, `ctrl_update` and `rdata_update` are 0; `handle_misaligned_q`, `pmp_err_q` and `lsu_err_q` hold. These outputs are combinational (Mealy).

#### IDLE
- `pmp_err_q` next value is 0 unless `lsu_req_i` is set (below).
- If `lsu_req_i`:
  - `data_req_o` = 1.
  - `perf_load_o` = not `lsu_we_i`; `perf_store_o` = `lsu_we_i`. These assert whether or not the request is granted.
  - `pmp_err_q` ← `data_pmp_err_i`.
  - `lsu_err_q` ← 0.
  - If `data_gnt_i`: assert `ctrl_update` and `addr_update`; `handle_misaligned_q` ← `split`; go to WAIT_RVALID_MIS if `split`, else stay in IDLE.
  - If not granted: go to WAIT_GNT_MIS if `split`, else WAIT_GNT. `handle_misaligned_q` holds.
- A PMP error alone does not change the IDLE transition.

#### WAIT_GNT_MIS (first request of a split access, not yet granted)
- `data_req_o` = 1.
- If `data_gnt_i` or `pmp_err_q`: assert `addr_update` and `ctrl_update`; `handle_misaligned_q` ← 1; go to WAIT_RVALID_MIS.
- `pmp_err_q` and `lsu_err_q` hold.

#### WAIT_RVALID_MIS (awaiting the first response while requesting the second half)
- `data_req_o` = 1 and `addr_incr_req_o` = 1.
- If `data_rvalid_i` or `pmp_err_q` (this branch has priority):
  - `pmp_err_q` ← `data_pmp_err_i`.
  - `lsu_err_q` ← `data_bus_err_i` OR the old `pmp_err_q`.
  - `rdata_update` = not `data_we_q`.
  - Next state is IDLE if `data_gnt_i`, else WAIT_GNT.
  - `addr_update` = `data_gnt_i` and not (`data_bus_err_i` or `pmp_err_q`).
  - `handle_misaligned_q` ← not `data_gnt_i`.
  - `data_bus_err_i` is used here even if only `pmp_err_q` triggered the branch.
- Else if `data_gnt_i`: go to DONE; `handle_misaligned_q` ← 0.
- `ctrl_update` is never asserted in this state.

#### WAIT_GNT (awaiting the grant of an aligned request, or of the second half)
- `data_req_o` = 1.
- `addr_incr_req_o` = `handle_misaligned_q`.
- If `data_gnt_i` or `pmp_err_q`: assert `ctrl_update`; `addr_update` = not `lsu_err_q`; go to IDLE; `handle_misaligned_q` ← 0.
- `pmp_err_q` and `lsu_err_q` hold.

#### DONE (both requests granted, awaiting the first response)
- `addr_incr_req_o` = 1 and `data_req_o` = 0.
- Only if `data_rvalid_i` (`pmp_err_q` is ignored here): `pmp_err_q` ← `data_pmp_err_i`; `lsu_err_q` ← `data_bus_err_i`; `addr_update` = not `data_bus_err_i`; `rdata_update` = not `data_we_q`; go to IDLE.
- `handle_misaligned_q` holds; it is already 0.

`lsu_req_i` is only examined in IDLE. In other states the FSM proceeds whether or not it is asserted. The type, address, write-enable and data inputs are not latched for the bus outputs, so those always follow the live inputs.

### Status outputs (combinational)

Let `err` = `lsu_err_q` | `data_bus_err_i` | `pmp_err_q`.

| Output | Function |
|---|---|
| `busy_o` | state != IDLE |
| `lsu_req_done_o` | (`lsu_req_i` or state != IDLE) and next state == IDLE |
| `lsu_resp_valid_o` | (`data_rvalid_i` or `pmp_err_q`) and state == IDLE |
| `lsu_rdata_valid_o` | state == IDLE, and `data_rvalid_i`, and not `err`, and not `data_we_q`, and no integrity error |
| `load_err_o` | `lsu_resp_valid_o` and `err` and not `data_we_q` |
| `store_err_o` | `lsu_resp_valid_o` and `err` and `data_we_q` |
| `load_resp_intg_err_o` | integrity error and `data_rvalid_i` and not `data_we_q` (constant 0 when `MemECC` = 0) |
| `store_resp_intg_err_o` | integrity error and `data_rvalid_i` and `data_we_q` (constant 0 when `MemECC` = 0) |

All of these use the *current* register values (for example the old `data_we_q`), even in a cycle where a new request is being accepted.

### Load data (`lsu_rdata_o`)

This is purely combinational from `data_rdata_i` (`d`), `rdata_q` (`r`), `rdata_offset_q`, `data_type_q` and `data_sign_ext_q`. It is driven in every cycle, whether or not a response is valid.

| `rdata_offset_q` | word (type `00`) | halfword (type `01`), 16-bit value | byte (type `10`/`11`), 8-bit value |
|---|---|---|---|
| 0 | d[31:0] | d[15:0] | d[7:0] |
| 1 | {d[7:0], r[31:8]} | d[23:8] | d[15:8] |
| 2 | {d[15:0], r[31:16]} | d[31:16] | d[31:24] for offset 3, d[23:16] for offset 2 |
| 3 | {d[23:0], r[31:24]} | {d[7:0], r[31:24]} | d[31:24] |

Halfword and byte values are extended to 32 bits with their own most significant bit if `data_sign_ext_q` = 1, and with zeros otherwise. For halfword offset 3 the sign bit is d[7].

## Timing

- **Aligned access granted immediately:** `data_req_o` and `lsu_req_done_o` assert in the request cycle, and the FSM stays in IDLE. In a later IDLE cycle, `data_rvalid_i` gives `lsu_resp_valid_o` (and `lsu_rdata_valid_o` for an error-free load) combinationally. A new request may be issued in the same cycle as the previous response.
- **Aligned access with delayed grant:** the FSM waits in WAIT_GNT with the request held. `lsu_req_done_o` asserts in the grant cycle.
- **Split access:** there are two grants and two responses. The first response is consumed in WAIT_RVALID_MIS or DONE and produces no `lsu_resp_valid_o`. The second response arrives in IDLE, or after WAIT_GNT has completed.
- **PMP error on an aligned request:** in the following cycle `pmp_err_q` = 1.
  - If the request was granted, the FSM is in IDLE, so `lsu_resp_valid_o` and the matching error output assert without needing `data_rvalid_i`. `pmp_err_q` then clears unless a new request reloads it.
  - If it was not granted, WAIT_GNT sees `pmp_err_q` and returns to IDLE. The error response appears in the cycle after that. Because `pmp_err_q` is only cleared or reloaded in IDLE, it is still set there.
- **First-half errors in a split access:** these are remembered in `lsu_err_q` and reported with the final response.

## Corner cases

- Inputs are random in grading, so `data_rvalid_i` may arrive with nothing outstanding. In IDLE it still produces `lsu_resp_valid_o`, using the stale `data_we_q`, `lsu_err_q` and `pmp_err_q`.
- `lsu_err_q` is cleared only by a request seen in IDLE (or by reset, or overwritten in WAIT_RVALID_MIS or DONE). It therefore stays set across idle cycles.
- `data_bus_err_i` contributes to `err` even without `data_rvalid_i`, for example when the response is triggered by `pmp_err_q`.
- In WAIT_GNT and WAIT_GNT_MIS, `ctrl_update` captures the current inputs at the exit cycle. These may differ from those present when the request began.
- `data_gnt_i` has no effect in IDLE without `lsu_req_i`, or in DONE.
- `handle_misaligned_q` affects `data_be_o` in all states. It is 0 in IDLE and WAIT_GNT_MIS in all reachable behaviour. It is 1 in WAIT_RVALID_MIS, and in WAIT_GNT when that state was reached from the second half.

## Submodules

With `MemECC = 0` no submodules are needed. For completeness, when `MemECC = 1`:

- `data_rdata_i` passes through `prim_buf` (parameter `Width` = `MemDataWidth`; ports `in_i`, `out_o`) into `prim_secded_inv_39_32_dec` (`data_i`; `data_o` and `syndrome_o` unconnected; `err_o[1:0]`). The integrity error is the OR of `err_o`.
- The rotated write data passes through `prim_secded_inv_39_32_enc` (`data_i`, `data_o`) to form `data_wdata_o`.

Load alignment still uses the low 32 bits of `data_rdata_i`.

## Where it is used

`design/ibex_core.v` (module `ibex_core`) instantiates it as `load_store_unit_i`, passing `MemECC` and `MemDataWidth` through.

| LSU port(s) | Net in `ibex_core` |
|---|---|
| `clk_i`, `rst_ni` | core clock and reset |
| `data_req_o` | `data_req_out` |
| `data_gnt_i`, `data_rvalid_i`, `data_rdata_i` | core ports of the same names |
| `data_bus_err_i` | core `data_err_i` |
| `data_pmp_err_i` | `pmp_req_err[ibex_pkg_PMP_D]` |
| `data_addr_o`, `data_we_o`, `data_be_o`, `data_wdata_o` | core ports of the same names |
| `lsu_req_i`, `lsu_we_i`, `lsu_type_i`, `lsu_wdata_i`, `lsu_sign_ext_i` | `lsu_req`, `lsu_we`, `lsu_type`, `lsu_wdata`, `lsu_sign_ext` (decode/execute control) |
| `adder_result_ex_i` | `alu_adder_result_ex` (ALU adder in the EX block) |
| `lsu_rdata_o`, `lsu_rdata_valid_o` | `rf_wdata_lsu`, `lsu_rdata_valid` |
| `lsu_req_done_o`, `lsu_resp_valid_o` | `lsu_req_done`, `lsu_resp_valid` |
| `addr_incr_req_o`, `addr_last_o` | `lsu_addr_incr_req`, `lsu_addr_last` |
| `load_err_o`, `store_err_o` | `lsu_load_err_raw`, `lsu_store_err_raw` |
| `load_resp_intg_err_o`, `store_resp_intg_err_o` | `lsu_load_resp_intg_err`, `lsu_store_resp_intg_err` |
| `busy_o` | `lsu_busy` |
| `perf_load_o`, `perf_store_o` | `perf_load`, `perf_store` |

---

## Files

Edit: `ibex_load_store_unit.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_load_store_unit`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `data_gnt_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_bus_err_i` | in | 1 |  |
| `data_pmp_err_i` | in | 1 |  |
| `data_rdata_i` | in | 32 |  |
| `lsu_we_i` | in | 1 |  |
| `lsu_type_i` | in | 2 |  |
| `lsu_wdata_i` | in | 32 |  |
| `lsu_sign_ext_i` | in | 1 |  |
| `lsu_req_i` | in | 1 |  |
| `adder_result_ex_i` | in | 32 |  |
| `data_req_o` | out | 1 | |
| `data_addr_o` | out | 32 | |
| `data_we_o` | out | 1 | |
| `data_be_o` | out | 4 | |
| `data_wdata_o` | out | 32 | |
| `lsu_rdata_o` | out | 32 | |
| `lsu_rdata_valid_o` | out | 1 | |
| `addr_incr_req_o` | out | 1 | |
| `addr_last_o` | out | 32 | |
| `lsu_req_done_o` | out | 1 | |
| `lsu_resp_valid_o` | out | 1 | |
| `load_err_o` | out | 1 | |
| `load_resp_intg_err_o` | out | 1 | |
| `store_err_o` | out | 1 | |
| `store_resp_intg_err_o` | out | 1 | |
| `busy_o` | out | 1 | |
| `perf_load_o` | out | 1 | |
| `perf_store_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_load_store_unit.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
