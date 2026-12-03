# Implement `ibex_counter` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_counter`, removed. `ibex_counter.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_counter` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_cs_registers.v` (module `ibex_cs_registers`).

Graded at parameter values: `CounterWidth = 64`, `ProvideValUpd = 1'b1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_counter` is an event counter with a 64-bit read interface, used for RISC-V performance counters. It counts up by one on request and lets software overwrite either 32-bit half of its value. It can also expose the current value plus one.

## Parameters

| Parameter | Meaning |
|---|---|
| `CounterWidth` | Number of implemented counter bits, at most 64. The count wraps modulo 2^`CounterWidth`. Bits of both outputs at positions `CounterWidth` and above are always 0, and written data in those positions is discarded. **Graded at 64.** |
| `ProvideValUpd` | When 1, `counter_val_upd_o` presents the incremented value. When 0, `counter_val_upd_o` is constant 0. **Graded at 1.** |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock and reset | `clk_i` | Clock. State changes on the rising edge. |
| | `rst_ni` | Active-low **asynchronous** reset. |
| Count control | `counter_inc_i` | Request to increment by one. |
| Write | `counter_we_i` | Write `counter_val_i` to bits [31:0] of the count. |
| | `counterh_we_i` | Write `counter_val_i` to bits [63:32] of the count. |
| | `counter_val_i` | 32-bit write data, shared by both write requests. |
| Outputs | `counter_val_o` | Current count. |
| | `counter_val_upd_o` | Current count plus one. |

## Behaviour and timing contract

### `counter_val_o`

- It shows the current 64-bit count. It has no combinational dependence on `counter_inc_i`, the write enables or `counter_val_i`.
- While `rst_ni` is 0, it is 0. This takes effect as soon as `rst_ni` falls, without waiting for a clock edge. Reset overrides all requests.
- After reset is released, it stays 0 until a rising edge with `rst_ni` = 1 changes it.
- At each rising edge with `rst_ni` = 1, the new value follows from the inputs and the value before the edge, according to the priority below. The result is visible after that edge (latency of one cycle).

| Priority | `counterh_we_i` | `counter_we_i` | `counter_inc_i` | New bits [63:32] | New bits [31:0] |
|---|---|---|---|---|---|
| 1 | 1 | any | any | `counter_val_i` | unchanged |
| 2 | 0 | 1 | any | unchanged | `counter_val_i` |
| 3 | 0 | 0 | 1 | bits [63:32] of (old value + 1) | bits [31:0] of (old value + 1) |
| 4 | 0 | 0 | 0 | unchanged | unchanged |

### `counter_val_upd_o`

- With `ProvideValUpd` = 1, `counter_val_upd_o` = `counter_val_o` + 1, modulo 2^`CounterWidth`, at all times.
- It follows the current count with no added latency.
- It does **not** depend on `counter_inc_i`, either write enable or `counter_val_i`. It shows count + 1 even when no increment is requested, and during a write cycle it still reflects the old count.
- During reset it equals 1 (when `ProvideValUpd` = 1).

### Handshakes

There are no handshakes, stalls or flushes. Every cycle's requests are accepted, and back-to-back writes and increments take effect on consecutive edges.

## Port encodings and arithmetic

All control inputs are single-bit and active high, apart from the active-low `rst_ni`. There are no opcodes or reserved encodings, and every input combination is legal.

The count is unsigned. Increment is a full-width addition of 1, so the carry propagates from bit 31 into bit 32. There is no saturation and no overflow flag.

## Corner cases

- **Both write enables high:** only the upper half takes `counter_val_i`. The lower half keeps its old value; it is not written.
- **Write with increment:** the increment is dropped entirely. The half not being written stays exactly as it was, with no increment and no carry into or out of it.
- **Low-half write when the old low half is all ones:** the upper half does not change.
- **Wraparound:** incrementing from all ones (64 bits at the graded width) gives 0. While the count is all ones, `counter_val_upd_o` is 0.
- **Idle:** with no request, the count holds, whatever `counter_val_i` is doing.
- **Narrow widths (`CounterWidth` < 64):** a write still takes priority over increment, even if all the written bits fall in unimplemented positions. In that case the count simply holds.

## Where it is used

`design/ibex_cs_registers.v` (module `ibex_cs_registers`) instantiates this module for the `mcycle` counter, the `minstret` counter and each implemented `mhpmcounter`. For counter index n, the inputs are driven as follows:

| Input | Driver |
|---|---|
| `clk_i`, `rst_ni` | The parent's clock and reset |
| `counter_inc_i` | `mhpmcounter_incr[n] & ~mcountinhibit[n]` |
| `counter_we_i` | `mhpmcounter_we[n]` (low-half CSR write) |
| `counterh_we_i` | `mhpmcounterh_we[n]` (high-half CSR write) |
| `counter_val_i` | `csr_wdata_int` (CSR write data) |

`counter_val_o` supplies the counter's read value. For `minstret` (n = 2) and for counter index 10 (compressed instructions retired), the parent may select `counter_val_upd_o` instead. It does so when an instruction is speculatively retiring and that counter is not inhibited. The `mcycle` instance leaves `counter_val_upd_o` unconnected. `mcycle` and `minstret` are 64 bits wide, while the other counters use the parent's `MHPMCounterWidth`.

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
