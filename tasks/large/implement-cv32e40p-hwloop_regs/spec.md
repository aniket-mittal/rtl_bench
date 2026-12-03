# Implement `cv32e40p_hwloop_regs` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_hwloop_regs`, removed. `cv32e40p_hwloop_regs.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_hwloop_regs` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`).

Graded at parameter values: `N_REGS = 2`, `N_REG_BITS = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_hwloop_regs` holds the architectural settings of the RISC-V core's hardware loops. For each of `N_REGS` loops it keeps a start address, an end address and an iteration count, and presents all of them continuously on its outputs. Each value can be written through a shared write interface, and each count can also be decremented by one.

## Parameters

| Parameter | Meaning |
|---|---|
| `N_REGS` | Number of hardware loops. Graded at 2. |
| `N_REG_BITS` | Width of the loop index `hwlp_regid_i`, default `$clog2(N_REGS)`. Graded at 1. |

## Ports

**Clock and reset**
- `clk`: clock; state changes on the rising edge.
- `rst_n`: asynchronous, active-low reset.

**Write interface**
- `hwlp_start_data_i`: start address to write.
- `hwlp_end_data_i`: end address to write.
- `hwlp_cnt_data_i`: iteration count to write.
- `hwlp_we_i`: three independent write enables.
- `hwlp_regid_i`: index of the loop targeted by any enabled write.

**Decrement interface**
- `hwlp_dec_cnt_i`: one decrement request per loop; bit k refers to loop k.
- `valid_i`: qualifies all decrement requests. It has no effect on writes.

**Outputs**
- `hwlp_start_addr_o`, `hwlp_end_addr_o`, `hwlp_counter_o`: packed vectors of `N_REGS` 32-bit words. Loop k occupies bits [32k+31 : 32k], so loop 0 is in bits [31:0] and loop 1 in bits [63:32].

## Behaviour and timing contract

- All three outputs change only on a rising edge of `clk` or through reset. No input other than `rst_n` has a combinational path to any output.
- An event sampled at a rising edge is visible on the outputs immediately after that edge (one-cycle latency). During the cycle in which a request is presented, the outputs still show the old values. There is no write-through or bypass.
- While `rst_n` is 0, all bits of all three outputs are 0. This takes effect asynchronously, as soon as `rst_n` falls, without waiting for a clock edge. Writes and decrements are ignored during reset.
- There are no handshakes, stalls or flushes. A new write and/or decrement is accepted on every rising edge, back to back.
- A value with no applicable write or decrement is held indefinitely, whatever the data inputs and `hwlp_regid_i` do.

## Port encodings and functions

| `hwlp_we_i` bit | Effect at a rising edge when 1 (loop selected by `hwlp_regid_i`) |
|---|---|
| 0 | That loop's word in `hwlp_start_addr_o` takes `hwlp_start_data_i` with bits [1:0] forced to 00. |
| 1 | That loop's word in `hwlp_end_addr_o` takes `hwlp_end_data_i` with bits [1:0] forced to 00. |
| 2 | That loop's word in `hwlp_counter_o` takes all 32 bits of `hwlp_cnt_data_i`, unmodified. |

All eight values of `hwlp_we_i` are legal. The bits act independently and may be asserted together, all targeting the same loop index. The unselected loop's start and end addresses never change on a write.

**Decrement.** At a rising edge, loop k's count becomes its previous value minus 1 (modulo 2^32) if all of the following hold:
- `valid_i` = 1;
- `hwlp_dec_cnt_i[k]` = 1;
- loop k's count is not being written on that edge, meaning it is not the case that `hwlp_we_i[2]` = 1 and `hwlp_regid_i` = k.

Decrement never affects start or end addresses.

## Corner cases

- **Write and decrement of the same count:** the write wins. The result is exactly `hwlp_cnt_data_i`, not that value minus 1.
- **Write to one loop, decrement of the other:** both happen on the same edge.
- **Multiple decrement bits:** each requested loop decrements independently. Although normal core operation requests at most one at a time, simultaneous requests must all be honoured.
- **Underflow:** decrementing a count of 0 gives 0xFFFFFFFF. There is no saturation or stop at zero.
- **Held request:** a decrement request held for n qualifying edges subtracts n.
- **Start and end writes with a decrement:** writes enabled by `hwlp_we_i[0]` or `hwlp_we_i[1]` do not block a count decrement, even for the same loop.
- **Address relationships:** no check is made between start, end and count.

## Where it is used

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`) with `N_REGS` = `N_HWLP`, inside the conditional branch that includes hardware-loop support. The other branch ties the corresponding signals to zero.

| Port | Driver or destination in the ID stage |
|---|---|
| `hwlp_start_data_i` | Selected among the computed end value, `pc_id_i` + 4, and the forwarded operand A. |
| `hwlp_end_data_i` | Selected among `pc_id_i` plus a shifted immediate (two immediate types) and the forwarded operand A. |
| `hwlp_cnt_data_i` | An immediate or the forwarded operand A. |
| `hwlp_we_i` | Decoder write enables, cleared when the hardware-loop mask is active or `id_ready_o` is 0. |
| `hwlp_regid_i` | Instruction bit 7. |
| `valid_i` | `instr_valid_i` AND `clear_instr_valid_o`. |
| `hwlp_dec_cnt_i` | The ID stage's `hwlp_dec_cnt` signal. |
| Outputs | Drive the ID stage's `hwlp_start_o`, `hwlp_end_o` and `hwlp_cnt_o`. |

---

## Files

Edit: `cv32e40p_hwloop_regs.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_hwloop_regs`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `hwlp_start_data_i` | in | 32 |  |
| `hwlp_end_data_i` | in | 32 |  |
| `hwlp_cnt_data_i` | in | 32 |  |
| `hwlp_we_i` | in | 3 |  |
| `hwlp_regid_i` | in | 1 |  |
| `valid_i` | in | 1 |  |
| `hwlp_dec_cnt_i` | in | 2 |  |
| `hwlp_start_addr_o` | out | 64 | |
| `hwlp_end_addr_o` | out | 64 | |
| `hwlp_counter_o` | out | 64 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_hwloop_regs.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
