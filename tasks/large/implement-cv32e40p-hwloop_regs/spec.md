# Implement `cv32e40p_hwloop_regs` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_hwloop_regs`, removed. `cv32e40p_hwloop_regs.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_hwloop_regs` is used.

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`).

Graded at parameter values: `N_REGS = 2`, `N_REG_BITS = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cv32e40p_hwloop_regs` specification

### Purpose

This is the register bank for the hardware loops of the CV32E40P core. For each of `N_REGS` loop register sets it holds a 32-bit start address, a 32-bit end address and a 32-bit iteration counter. The registers are written from the decode stage, one set selected at a time. Counters can also be decremented on request from the hardware loop controller. All stored values are continuously visible on the outputs.

### Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `N_REGS` | Number of hardware loop register sets | 2 |
| `N_REG_BITS` | Width of the set-select index; defaults to ceil(log2(`N_REGS`)) | 1 |

### Ports

**Clock and reset**
- `clk`: clock; state updates on the rising edge.
- `rst_n`: asynchronous, active-low reset.

**Write interface**
- `hwlp_start_data_i`: write data for a start address.
- `hwlp_end_data_i`: write data for an end address.
- `hwlp_cnt_data_i`: write data for a counter.
- `hwlp_we_i`: independent write enables. Bit 0 writes the start address, bit 1 the end address and bit 2 the counter. Any combination, including all three, is legal.
- `hwlp_regid_i`: index of the register set targeted by all three write enables.

**Decrement control**
- `valid_i`: qualifies decrement requests only.
- `hwlp_dec_cnt_i`: one decrement request bit per register set; bit k refers to set k.

**Outputs**
- `hwlp_start_addr_o`: all start address registers, flattened. Set k occupies bits [32k+31 : 32k].
- `hwlp_end_addr_o`: all end address registers, same packing.
- `hwlp_counter_o`: all counter registers, same packing.

### Behaviour

There are three arrays of `N_REGS` 32-bit registers: start, end and counter. Each output is driven directly from its array. All outputs are therefore registered, and there is no combinational path or write-through bypass from any data or control input to any output.

All registers reset to 0. Reset is asynchronous: while `rst_n` is 0, all outputs are 0, taking effect on the falling edge of `rst_n` without waiting for a clock. Reset overrides all writes and decrements.

The following rules apply at each rising edge of `clk` with `rst_n` = 1.

**Start address, set k**
- If `hwlp_we_i[0]` = 1 and `hwlp_regid_i` = k, it loads `hwlp_start_data_i` with bits [1:0] forced to 0 (bits [31:2] are kept).
- Otherwise it holds.
- `valid_i` and `hwlp_dec_cnt_i` have no effect.

**End address, set k**
- If `hwlp_we_i[1]` = 1 and `hwlp_regid_i` = k, it loads `hwlp_end_data_i` with bits [1:0] forced to 0.
- Otherwise it holds.
- `valid_i` and `hwlp_dec_cnt_i` have no effect.

**Counter, set k**, in priority order:

| Priority | Condition | Next value |
|---|---|---|
| 1 | `hwlp_we_i[2]` = 1 and `hwlp_regid_i` = k | `hwlp_cnt_data_i`, all 32 bits unmodified |
| 2 | `hwlp_dec_cnt_i[k]` = 1 and `valid_i` = 1 | current counter k minus 1, modulo 2^32 |
| 3 | otherwise | hold |

Each counter evaluates these conditions independently.

### Timing

- A write or decrement sampled at a rising edge appears on the outputs immediately after that edge (one-cycle latency).
- There is no handshake and no back-pressure. Writes take effect on every edge where their enable is set, whatever the value of `valid_i`.
- A decrement request held with `valid_i` = 1 over several edges decrements once per edge.

### Corner cases

- **Write and decrement on the same counter:** the write wins. The loaded value is `hwlp_cnt_data_i`, not that value minus 1.
- **Write to one set, decrement of another:** both happen on the same edge.
- **Several decrement bits set:** every selected counter decrements. The original design assumes at most one is set when `valid_i` is high, but this is only a simulation assertion and the hardware does not enforce it.
- **Decrement at zero:** the counter wraps to `0xFFFFFFFF`. There is no saturation or zero check.
- **Counter data:** it is not word-aligned or masked. Only start and end addresses have their low two bits cleared.
- **Set selection:** with the graded values, `hwlp_regid_i` is one bit, so both of its values address an existing set.

### Submodules

None. The module instantiates no other design modules.

### Where it is used

It is instantiated as `hwloop_regs_i` in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`), inside a generate branch for the configuration with hardware loops. `N_REGS` is set to `N_HWLP`, and `N_REG_BITS` is left at its default. In the other generate branch, the corresponding signals are tied to zero.

| Port | Driven by / connected to |
|---|---|
| `clk`, `rst_n` | stage clock and reset |
| `hwlp_start_data_i` | `hwlp_start`, selected by `hwlp_start_mux_sel`: 0 gives `hwlp_end`, 1 gives `pc_id_i + 4`, 2 or 3 gives the forwarded operand A (`operand_a_fw_id`) |
| `hwlp_end_data_i` | `hwlp_end`, selected by `hwlp_target_mux_sel`: 0 gives `pc_id_i` plus `imm_iz_type` shifted left by 2, 1 gives `pc_id_i` plus `imm_z_type` shifted left by 2, 2 or 3 gives `operand_a_fw_id` |
| `hwlp_cnt_data_i` | `hwlp_cnt`, selected by `hwlp_cnt_mux_sel`: 0 gives `imm_iz_type`, 1 gives `operand_a_fw_id` |
| `hwlp_we_i` | `hwlp_we_masked`: the decoder's `hwlp_we`, cleared when `hwlp_mask` is set and gated by `id_ready_o` |
| `hwlp_regid_i` | `instr[7]` |
| `valid_i` | `hwlp_valid` = `instr_valid_i` AND `clear_instr_valid_o` |
| `hwlp_dec_cnt_i` | `hwlp_dec_cnt` |
| `hwlp_start_addr_o`, `hwlp_end_addr_o`, `hwlp_counter_o` | `hwlp_start_o`, `hwlp_end_o`, `hwlp_cnt_o` |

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
