# Implement `ibex_csr` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_csr`, removed. `ibex_csr.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_csr` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_cs_registers.v` (module `ibex_cs_registers`).

Graded at parameter values: `Width = 32`, `ShadowCopy = 1'b0`, `ResetValue = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_csr` is the generic storage primitive for a single control and status register (CSR) in the Ibex core. It holds a `Width`-bit value that is loaded through a simple write-enable interface and is continuously visible on a read port. It also provides an error flag for optional integrity protection of the stored value. It performs no address decoding, masking, field legalisation or privilege checking; any such processing happens outside the module.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `Width` | Number of bits in the CSR value (width of `wr_data_i` and `rd_data_o`). | 32 |
| `ShadowCopy` | Enables redundant integrity protection of the stored value, reported on `rd_error_o`. | 1'b0 (disabled) |
| `ResetValue` | `Width`-bit value the CSR takes on reset. The default is all zeros. | 0 |

The module should remain correctly parameterised for other `Width` and `ResetValue` values, because the design instantiates it at several widths.

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock and reset | `clk_i` | in | Clock. State changes caused by writes occur on its rising edge. |
| | `rst_ni` | in | Asynchronous reset, active low. |
| Write | `wr_data_i` | in | New CSR value. |
| | `wr_en_i` | in | Write strobe, active high. |
| Read | `rd_data_o` | out | Current CSR value. |
| Status | `rd_error_o` | out | Integrity error indication, active high. |

## Behaviour and timing contract

### `rd_data_o`

- **During reset:** whenever `rst_ni` is 0, `rd_data_o` equals `ResetValue`. This takes effect as soon as `rst_ni` falls, without waiting for a clock edge.
- **Writes:** at a rising edge of `clk_i` with `rst_ni` = 1 and `wr_en_i` = 1, the value of `wr_data_i` at that edge becomes the CSR value. It appears on `rd_data_o` after the edge (one-cycle write latency).
- **Hold:** at a rising edge with `wr_en_i` = 0, `rd_data_o` is unchanged, whatever `wr_data_i` does.
- **In general:** `rd_data_o` equals the `wr_data_i` value sampled at the most recent rising edge with `wr_en_i` = 1 and `rst_ni` = 1, provided reset has not been asserted since that edge. Otherwise it equals `ResetValue`.
- **No combinational path:** `rd_data_o` does not depend combinationally on `wr_data_i` or `wr_en_i`. There is no write-through or bypass. In the cycle in which a write is requested, `rd_data_o` still shows the old value.

### `rd_error_o`

- With `ShadowCopy` = 0 (the graded configuration), `rd_error_o` is constantly 0, in and out of reset, for all inputs.
- With `ShadowCopy` = 1, `rd_error_o` indicates that the stored value has failed a check against a redundant copy, which is maintained under the same reset and write conditions. It is 1 only while the two disagree, for example after an injected fault. It is not sticky beyond the disagreement. In fault-free operation it stays 0, including during reset and after any sequence of writes.

### Handshake

There is no ready, acknowledge, stall, flush or kill. Every write request outside reset is accepted in the cycle it is presented.

## Port encodings

There are no opcodes, commands or field formats. `wr_data_i` is an uninterpreted bit vector, stored and returned bit for bit. All `Width` bits are written together; there are no byte or bit enables. No arithmetic is performed, and every input encoding is legal.

## Corner cases

- **Back-to-back writes:** with `wr_en_i` held at 1, each rising edge loads the current `wr_data_i`, so `rd_data_o` follows it with one cycle of delay.
- **Reset and write together:** reset has priority. A write presented while `rst_ni` = 0 is discarded and is not remembered after reset is released.
- **Reset release:** after `rst_ni` returns to 1, `rd_data_o` stays at `ResetValue` until the first rising edge with `wr_en_i` = 1.
- **Short or repeated reset:** any assertion of `rst_ni`, even between clock edges, discards the previously written value.
- **Rewriting the same value:** this causes no visible change.

## Where it is used

`design/ibex_cs_registers.v` (module `ibex_cs_registers`) instantiates this module once per stored CSR. Examples include:

| Instance | `Width` | `wr_data_i` driven by | `wr_en_i` driven by |
|---|---|---|---|
| `u_mstatus_csr` | 6 | `mstatus_d` | `mstatus_en` |
| `u_mepc_csr` | 32 | `mepc_d` | `mepc_en` |
| `u_mie_csr` | 18 | `mie_d` (bits selected from `csr_wdata_int`) | `mie_en` |
| `u_mscratch_csr` | 32 | `csr_wdata_int` | `mscratch_en` |
| `u_mcause_csr` | 7 | `mcause_d` | `mcause_en` |

In these instances, `clk_i` and `rst_ni` connect to the parent's clock and reset, and `rd_data_o` supplies the corresponding current CSR value to the parent. `u_mstatus_csr` sets `ShadowCopy` from the parent's `ShadowCSR` parameter, uses a non-default reset value, and connects `rd_error_o` to `mstatus_err`. The other instances listed disable `ShadowCopy` and leave `rd_error_o` unconnected.

---

## Files

Edit: `ibex_csr.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_csr`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `wr_data_i` | in | 32 |  |
| `wr_en_i` | in | 1 |  |
| `rd_data_o` | out | 32 | |
| `rd_error_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_csr.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
