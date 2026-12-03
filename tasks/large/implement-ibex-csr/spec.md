# Implement `ibex_csr` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_csr`, removed. `ibex_csr.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_csr` is used.

It is instantiated in `design/ibex_cs_registers.v` (module `ibex_cs_registers`).

Graded at parameter values: `Width = 32`, `ShadowCopy = 1'b0`, `ResetValue = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `ibex_csr`: single control/status register storage element

### Purpose

`ibex_csr` is the generic storage primitive for one control and status register (CSR) in the Ibex core. It holds a `Width`-bit value that is loaded from a write port when enabled, and presents that value continuously on a read port. It can optionally keep a second, bit-inverted copy of the value and flag an error if the two copies disagree, to detect fault injection or corruption.

It does no address decoding, bit masking, legalisation of values, or set/clear operations. The instantiating logic does all of that before driving the write data.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `Width` | Number of bits in the register, and in the data ports | 32 |
| `ShadowCopy` | 1 enables the redundant inverted copy and error checking; 0 disables it | 0 |
| `ResetValue` | `Width`-bit value the register takes on reset | 0 (all bits zero) |

The module must remain correctly parameterised, because the design instantiates it with other widths and reset values.

### Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock and reset | `clk_i` | in | Clock. State updates on the rising edge. |
| | `rst_ni` | in | Asynchronous reset, active low. |
| Write | `wr_data_i` | in | Value to store. |
| | `wr_en_i` | in | Write enable, active high. |
| Read | `rd_data_o` | out | Current register contents. |
| Integrity | `rd_error_o` | out | High when a mismatch between the main and shadow copies is detected. Only meaningful when `ShadowCopy` is 1. |

### Behaviour

#### Main register (always present)

There is one `Width`-bit register, referred to here as the main copy.

| Condition (in priority order) | Main copy |
|---|---|
| `rst_ni` is low (takes effect immediately on the falling edge of `rst_ni`, without needing a clock, and holds while low) | `ResetValue` |
| Rising edge of `clk_i` with `rst_ni` high and `wr_en_i` high | takes `wr_data_i`, all bits |
| Otherwise | holds its value |

`rd_data_o` is driven directly by the main copy. It has no combinational path from `wr_data_i` or `wr_en_i`, and there is no write-through or bypass.

#### `ShadowCopy` = 0 (the graded configuration)

- There is no further state.
- `rd_error_o` is constantly 0, for all inputs and at all times, including during reset.

#### `ShadowCopy` = 1

- A second `Width`-bit register, the shadow copy, uses the same clock, asynchronous reset and write enable as the main copy.
- Its reset value is the bitwise inverse of `ResetValue`.
- On an enabled write it takes the bitwise inverse of `wr_data_i`. Otherwise it holds.
- `rd_error_o` is combinational from the two registers. It is 1 if the main copy differs in any bit from the bitwise inverse of the shadow copy, and 0 otherwise.
- In fault-free operation `rd_error_o` therefore stays 0. The error does not affect `rd_data_o` or write behaviour, and there is no separate sticky error register.

### Timing

- Write latency is one clock. Data sampled with `wr_en_i` high at a rising edge appears on `rd_data_o` after that edge.
- During the cycle in which a write is requested, `rd_data_o` still shows the old value.
- Back-to-back writes are accepted every cycle, and the last one wins.
- There is no handshake, acknowledge or busy indication.

### Corner cases

- **Reset together with a write:** reset has priority. While `rst_ni` is low, `wr_en_i` and `wr_data_i` have no effect.
- **Reset asserted mid-cycle:** `rd_data_o` changes to `ResetValue` without waiting for a clock edge.
- **Reset release:** the register keeps `ResetValue` until the first rising edge with `rst_ni` high and `wr_en_i` high.
- **Write enable low:** `wr_data_i` may take any value or toggle freely with no effect.
- **Writing the current value:** there is no visible change.
- All data patterns are legal. No bits are reserved, masked or read-only inside this module.

### Submodules

None. The module is self-contained.

The original SystemVerilog also has a simulation assertion that `wr_en_i` is never unknown. It has no functional effect, is absent from the graded Verilog, and does not need to be implemented.

### Where it is used

`design/ibex_cs_registers.v` (module `ibex_cs_registers`) instantiates it once per stored CSR. In all cases `clk_i` and `rst_ni` are the parent's clock and reset. The parent computes the next value and the write enable, and consumes `rd_data_o` as the current CSR value. Examples:

| Instance | `Width` | `ShadowCopy` / `ResetValue` | `wr_data_i` / `wr_en_i` | `rd_data_o` / `rd_error_o` |
|---|---|---|---|---|
| `u_mstatus_csr` | 6 | parent's `ShadowCSR` / `MSTATUS_RST_VAL` | `mstatus_d` / `mstatus_en` | `mstatus_q` / `mstatus_err` |
| `u_mepc_csr` | 32 | 0 / 0 | `mepc_d` / `mepc_en` | `mepc_q` / unconnected |
| `u_mie_csr` | 18 | 0 / 0 | `mie_d` (interrupt-enable bits gathered from `csr_wdata_int`) / `mie_en` | `mie_q` / unconnected |
| `u_mscratch_csr` | 32 | 0 / 0 | `csr_wdata_int` / `mscratch_en` | `mscratch_q` / unconnected |
| `u_mcause_csr` | 7 | 0 / 0 | `mcause_d` / corresponding enable | corresponding read value |

This table is not an exhaustive list of the instances. See the parent file for the others.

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
