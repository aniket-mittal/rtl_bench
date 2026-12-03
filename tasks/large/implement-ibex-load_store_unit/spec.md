# Implement `ibex_load_store_unit` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_load_store_unit`, removed. `ibex_load_store_unit.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_load_store_unit` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `MemECC = 1'b0`, `MemDataWidth = 32` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

The load/store unit (LSU) of the Ibex core connects the ID/EX stage to a 32-bit data bus with request/grant and response-valid handshakes. It word-aligns addresses, generates byte enables, rotates store data, splits accesses that cross a word boundary into two bus transactions, assembles and extends load data, and reports completion, errors and the faulting address.

## Parameters

| Name | Meaning |
|---|---|
| `MemECC` | Enables bus integrity coding. Graded at 0. |
| `MemDataWidth` | Bus data width. Graded at 32. |

With `MemECC`=0, `load_resp_intg_err_o` and `store_resp_intg_err_o` are constant 0, and `data_wdata_o` carries no check bits.

## Ports

- **Clock and reset:** `clk_i` (rising edge); `rst_ni` (asynchronous, active low).
- **Bus request:** `data_req_o`, `data_gnt_i`, `data_addr_o`, `data_we_o`, `data_be_o`, `data_wdata_o`.
- **Bus response:** `data_rvalid_i`, `data_bus_err_i`, `data_rdata_i`.
- **PMP:** `data_pmp_err_i` is the permission failure flag for the address currently presented.
- **Core command:** `lsu_req_i`, `lsu_we_i` (1 = store), `lsu_type_i`, `lsu_wdata_i`, `lsu_sign_ext_i`, `adder_result_ex_i` (byte address).
- **Core feedback:** `addr_incr_req_o` (asks for the next-word address), `addr_last_o`, `lsu_req_done_o`, `lsu_resp_valid_o`, `lsu_rdata_o`, `lsu_rdata_valid_o`.
- **Errors and status:** `load_err_o`, `store_err_o`, the two `*_resp_intg_err_o`, `busy_o`, `perf_load_o`, `perf_store_o`.

## Port encodings

`lsu_type_i`: 0 = word, 1 = halfword, 2 and 3 = byte. Let o = `adder_result_ex_i[1:0]`.

An access is **split** (two transactions) if it is a word with o≠0, or a halfword with o=3. This is decided from the inputs in its start cycle.

`data_be_o` is combinational. The "second-half" column applies exactly when both `data_req_o` and `addr_incr_req_o` are 1. Otherwise the normal column applies.

| type, o | normal | second-half |
|---|---|---|
| word, 0/1/2/3 | 1111 / 1110 / 1100 / 1000 | 0000 / 0001 / 0011 / 0111 |
| half, 0/1/2/3 | 0011 / 0110 / 1100 / 1000 | 0001 for all o |
| byte, 0/1/2/3 | 0001 / 0010 / 0100 / 1000 | same as normal |

Other purely combinational request outputs, valid or not:

- `data_addr_o` = {`adder_result_ex_i[31:2]`, 2'b00}. The LSU never adds 4 itself.
- `data_we_o` = `lsu_we_i`.
- `data_wdata_o` = `lsu_wdata_i` rotated left by 8·o bits.

## Behaviour and timing contract

`data_req_o`, `addr_incr_req_o`, `perf_*`, `lsu_req_done_o`, the response and error outputs and `lsu_rdata_o` can all react to inputs in the same cycle. `busy_o` and `addr_last_o` change only after a clock edge (or on reset).

### Starting an access

A **start cycle** is any cycle with `busy_o`=0 and `lsu_req_i`=1. In it:

- `data_req_o`=1 and `addr_incr_req_o`=0.
- `perf_store_o` = `lsu_we_i` and `perf_load_o` = not `lsu_we_i`.

In all other cycles both `perf_*` are 0. When `busy_o`=0 and `lsu_req_i`=0, `data_req_o` and `addr_incr_req_o` are 0. While `busy_o`=1, `lsu_req_i` has no effect.

### PMP verdict

Throughout this spec, "the verdict" is the most recently sampled value of `data_pmp_err_i`. Samples are taken at the clock edge ending:

- every cycle with `busy_o`=0, where the sample is `data_pmp_err_i` AND `lsu_req_i`;
- the first-half completion cycle of a split access (below), where the sample is `data_pmp_err_i`.

At all other edges it is unchanged. It is 0 after reset.

### Request acceptance

The first (or only) request is accepted in the start cycle only if `data_gnt_i`=1; a PMP error alone does not accept it there. Otherwise `data_req_o` stays 1, with `addr_incr_req_o`=0, until the first later cycle where `data_gnt_i`=1 or the verdict is 1. That cycle accepts it. `data_rvalid_i` is ignored while waiting.

A non-split access ends in its acceptance cycle.

### Split access after the first acceptance

Starting the cycle after the first acceptance, `data_req_o`=1 and `addr_incr_req_o`=1. The **first half completes** in a cycle with `data_rvalid_i`=1 or verdict=1. The second request is granted by `data_gnt_i`.

- **Completion and `data_gnt_i` in the same cycle:** the access ends in that cycle.
- **Completion without grant:** from the next cycle, keep `data_req_o`=1 and `addr_incr_req_o`=1 until a cycle with `data_gnt_i`=1 or verdict=1 (the newly sampled one). The access ends there. `data_rvalid_i` is ignored meanwhile.
- **Grant without completion:** from the next cycle, `data_req_o`=0 and `addr_incr_req_o`=1 until a cycle with `data_rvalid_i`=1. That is the first-half completion cycle, and the access ends there. `data_gnt_i` is ignored.

The **first-half error** is determined in the completion cycle as `data_bus_err_i` OR the verdict in force during that cycle (before resampling).

### End of access, busy

`lsu_req_done_o`=1 exactly in the cycle where an access ends, including a start cycle that is non-split and granted; otherwise it is 0. `busy_o`=1 from the cycle after the start cycle through the ending cycle, and 0 afterwards. If the access ends in its start cycle, `busy_o` stays 0. A new access can start in the first cycle with `busy_o`=0.

### Response attributes

The response side uses the values of `lsu_we_i`, `lsu_type_i`, `lsu_sign_ext_i` and o taken at the most recent **attribute capture** edge. Captures happen at:

- a start cycle with `data_gnt_i`=1;
- a later cycle that accepts the first or only request;
- the cycle that accepts the second request *after* the first half has already completed without a grant.

A second grant in the same cycle as first-half completion, or before it, does not capture. All captured values are 0 after reset (load, word, unsigned, offset 0). Below, `we`, `type`, `sext` and `k` denote these captured port values. A response in a cycle that also captures still uses the older values.

### Response and error outputs

Let E = `data_bus_err_i` OR verdict OR the retained first-half error. The retained error is that of the latest split first-half completion, provided no start cycle has occurred since. A start cycle clears it from the following cycle. It is 0 after reset. It persists through idle cycles without requests.

- `lsu_resp_valid_o` = (not `busy_o`) AND (`data_rvalid_i` OR verdict). This holds even with no access outstanding.
- `load_err_o` = `lsu_resp_valid_o` AND E AND not `we`.
- `store_err_o` = `lsu_resp_valid_o` AND E AND `we`.
- `lsu_rdata_valid_o` = (not `busy_o`) AND `data_rvalid_i` AND not E AND not `we`.

A start cycle may coincide with the previous access's response. That cycle's outputs reflect the old verdict, error and attributes.

### Load data

`lsu_rdata_o` is always driven, regardless of validity, combinationally from `data_rdata_i`, the captured attributes and saved bytes S[31:8]. S equals `data_rdata_i[31:8]` from the most recent split first-half completion cycle in which `we`=0. This includes completions caused only by the verdict. S is 0 after reset and otherwise held.

| `type` | result |
|---|---|
| word | k=0: `data_rdata_i`; k=1: {`data_rdata_i[7:0]`, S[31:8]}; k=2: {`data_rdata_i[15:0]`, S[31:16]}; k=3: {`data_rdata_i[23:0]`, S[31:24]} |
| half | k=0,1,2: the 16 bits of `data_rdata_i` starting at bit 8k; k=3: {`data_rdata_i[7:0]`, S[31:24]} |
| byte (2, 3) | the byte of `data_rdata_i` starting at bit 8k |

Halves and bytes are sign-extended to 32 bits if `sext`=1, else zero-extended. `sext` does not affect words.

### `addr_last_o`

It is 0 after reset. It loads only at these edges, and otherwise holds:

| event | new value |
|---|---|
| start cycle with `data_gnt_i`=1 (even with a PMP error) | `adder_result_ex_i` |
| later acceptance of the first request of a split access | `adder_result_ex_i` |
| later acceptance of a non-split access | `adder_result_ex_i` |
| first-half completion with same-cycle grant, no first-half error | `data_addr_o` |
| later acceptance of the second request after completion, no first-half error | `data_addr_o` |
| completion after an earlier second grant, `data_bus_err_i`=0 | `data_addr_o` |

## Corner cases

- Inputs are never latched for the request side. If address, type, write enable or write data change mid-access, the request outputs follow them immediately. The split/non-split course stays as decided at the start.
- A non-split request with a PMP error and no grant: it ends one cycle after the start, and `lsu_resp_valid_o` (with error) follows in the next cycle.
- With a PMP error and a grant on a non-split start, the error response appears in the next cycle without needing `data_rvalid_i`.
- While reset is asserted, `busy_o`=0, `addr_last_o`=0, and all history is cleared. Combinational outputs still follow the inputs as for an idle unit. For example, `data_req_o`=`lsu_req_i`, `lsu_resp_valid_o`=`data_rvalid_i`, and `lsu_rdata_o`=`data_rdata_i`.

## Where it is used

`design/ibex_core.v`, module `ibex_core`, instance of `ibex_load_store_unit`:

- The command inputs come from the core's `lsu_req`, `lsu_we`, `lsu_type`, `lsu_wdata` and `lsu_sign_ext` signals (ID/EX side).
- `adder_result_ex_i` is the ALU adder result `alu_adder_result_ex`.
- `data_pmp_err_i` is `pmp_req_err[ibex_pkg_PMP_D]`.
- `data_gnt_i`, `data_rvalid_i`, `data_err_i` (to `data_bus_err_i`) and `data_rdata_i` come from the core's data bus.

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
