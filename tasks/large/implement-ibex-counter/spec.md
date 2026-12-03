# Implement `ibex_counter` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_counter`, removed. `ibex_counter.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_counter` is used.

It is instantiated in `design/ibex_cs_registers.v` (module `ibex_cs_registers`).

Graded at parameter values: `CounterWidth = 64`, `ProvideValUpd = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `ibex_counter` specification

### Purpose

`ibex_counter` is a loadable up-counter with a 64-bit external view. It implements the Ibex performance counters (cycle, retired-instruction and the other hardware performance monitor counters) inside the CSR register file. Software can overwrite either 32-bit half through a shared 32-bit write bus. Otherwise the counter increments by one when requested. It can also expose the "current value plus one" so the surrounding logic can forward a pending increment.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `CounterWidth` | Number of implemented (stored) counter bits, at most 64. Bits of the 64-bit view at and above this width always read as zero. | 64 |
| `ProvideValUpd` | If 1, `counter_val_upd_o` carries the incremented value. If 0, `counter_val_upd_o` is constant zero. | 1'b1 |

Keep the parameter defaults as given in the header.

### Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock and reset | `clk_i` | in | Clock. State updates on the rising edge. |
| | `rst_ni` | in | Asynchronous, active-low reset. |
| Control | `counter_inc_i` | in | Request to increment by one at the next rising edge. |
| Write | `counter_we_i` | in | Write the low half (bits 31:0). |
| | `counterh_we_i` | in | Write the high half (bits 63:32). |
| | `counter_val_i` | in | 32-bit write data, shared by both halves. |
| Outputs | `counter_val_o` | out | Current counter value, zero-extended to 64 bits. |
| | `counter_val_upd_o` | out | Current counter value plus one (see below). |

### Behaviour

#### State

There is a single register of `CounterWidth` bits, the counter value.

- **Reset:** asynchronous. It clears to all zeros as soon as `rst_ni` falls, without waiting for a clock edge, and stays zero while `rst_ni` is low, including across rising clock edges. The reset is asynchronous in the graded configuration. The synchronous-reset variant in the original source, intended for FPGA DSP inference, is not active and must not be used.
- **Update:** on each rising edge of `clk_i` with `rst_ni` high, the next value is chosen by this priority:

| Priority | Condition | Next value (64-bit view, then truncated to `CounterWidth` bits) |
|---|---|---|
| 1 | `counterh_we_i` = 1 | bits 63:32 = `counter_val_i`; bits 31:0 = current bits 31:0 |
| 2 | else `counter_we_i` = 1 | bits 63:32 = current bits 63:32; bits 31:0 = `counter_val_i` |
| 3 | else `counter_inc_i` = 1 | current value + 1, modulo 2^`CounterWidth` |
| 4 | else | unchanged |

In these expressions, "current" means the zero-extended 64-bit view of the register.

#### Outputs

Both outputs are combinational functions of the register only (plus parameters). Neither depends combinationally on `counter_inc_i`, `counter_we_i`, `counterh_we_i` or `counter_val_i`.

- `counter_val_o`: the register value in bits `CounterWidth`-1:0, with any higher bits zero.
- `counter_val_upd_o`:
  - With `ProvideValUpd` = 1, bits `CounterWidth`-1:0 are (register + 1) modulo 2^`CounterWidth`, and any higher bits are zero. This is driven all the time, whether or not an increment or write is requested.
  - With `ProvideValUpd` = 0, all 64 bits are zero.

### Timing

- A write or increment sampled at a rising edge is visible on `counter_val_o` immediately after that edge (one-cycle latency). `counter_val_upd_o` follows in the same cycle.
- There is no handshake. Every cycle with a request asserted is acted on, so a held `counter_inc_i` counts once per cycle.
- Assertion of reset affects the outputs immediately. While in reset, `counter_val_o` = 0 and, with `ProvideValUpd` = 1, `counter_val_upd_o` = 1.
- After reset is released, the first update happens at the next rising edge with `rst_ni` high.

### Corner cases

- **Both write enables high:** only the high half is written. The low half keeps its old value and does **not** take `counter_val_i`.
- **Write together with increment:** the write wins and the increment is dropped. The half not being written is held exactly, with no increment and no carry into or out of it.
- **Carry:** an increment carries across the bit 31/32 boundary. For example, 0x00000000_FFFFFFFF becomes 0x00000001_00000000.
- **Wrap:** at `CounterWidth` = 64, all ones increments to zero. In that state `counter_val_upd_o` is zero. There is no overflow flag.
- **Narrow widths (`CounterWidth` < 64, used elsewhere in the design):** written bits at or above `CounterWidth` are discarded. If `CounterWidth` ≤ 32, a high-half write changes nothing, but it still takes priority over both a low-half write and an increment. The module should remain legal to elaborate for these widths. Take care that no part-select becomes out of range or reversed when the width is 64, for example by using generate branches.

### Submodules

None. The module is self-contained.

### Where it is used

`design/ibex_cs_registers.v` (module `ibex_cs_registers`) instantiates it. In every instance, `clk_i` and `rst_ni` are the module clock and reset, and `counter_val_i` is the internal CSR write data `csr_wdata_int`. For counter index N, `counter_inc_i` is `mhpmcounter_incr[N] & ~mcountinhibit[N]`, `counter_we_i` is `mhpmcounter_we[N]`, and `counterh_we_i` is `mhpmcounterh_we[N]`.

| Instance | Index | Parameters | Output use |
|---|---|---|---|
| `mcycle_counter_i` | 0 | `CounterWidth` = 64, `ProvideValUpd` left at default | `counter_val_o` drives `mhpmcounter[0]`; `counter_val_upd_o` is unconnected. |
| `minstret_counter_i` | 2 | `CounterWidth` = 64, `ProvideValUpd` = 1 | `mhpmcounter[2]` selects `counter_val_upd_o` when `instr_ret_spec_i & ~mcountinhibit[2]`, else `counter_val_o`. |
| `mcounters_variable_i` (generated, one per implemented additional counter) | `Cnt` | `CounterWidth` = `MHPMCounterWidth`, `ProvideValUpd` = (`Cnt` == 10) | For `Cnt` = 10 (compressed instructions retired), the updated value is selected when `instr_ret_compressed_spec_i & ~mcountinhibit[10]`. Otherwise only `counter_val_o` is used. |

---

## Files

Edit: `ibex_counter.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_counter`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `counter_inc_i` | in | 1 |  |
| `counterh_we_i` | in | 1 |  |
| `counter_we_i` | in | 1 |  |
| `counter_val_i` | in | 32 |  |
| `counter_val_o` | out | 64 | |
| `counter_val_upd_o` | out | 64 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_counter.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
