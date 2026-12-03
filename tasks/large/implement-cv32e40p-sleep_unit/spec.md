# Implement `cv32e40p_sleep_unit` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_sleep_unit`, removed. `cv32e40p_sleep_unit.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_sleep_unit` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `COREV_CLUSTER = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_sleep_unit` is the core's clock and sleep controller. It:

- turns `fetch_enable_i` into a sticky fetch enable;
- produces the gated core clock `clk_gated_o` from the free-running clock `clk_ungated_i`;
- reports on `core_sleep_o` that the core is asleep (started, not recently busy, and with no wake-up request).

## Parameters

| Parameter | Meaning |
|---|---|
| `COREV_CLUSTER` (default 0) | Selects the PULP cluster sleep protocol when non-zero. Only the value 0 is graded, and this specification describes only that configuration. |

## Ports

| Group | Port | Dir | Meaning |
|---|---|---|---|
| Clock and reset | `clk_ungated_i` | in | Free-running clock; all state is timed by it |
| | `rst_n` | in | Asynchronous reset, active low |
| | `clk_gated_o` | out | Gated copy of `clk_ungated_i` |
| | `scan_cg_en_i` | in | Test override that forces the clock gate open |
| Sleep | `core_sleep_o` | out | 1 = core is asleep |
| | `wake_from_sleep_i` | in | Wake-up request |
| Fetch enable | `fetch_enable_i` | in | Start request; a single sampled pulse is enough |
| | `fetch_enable_o` | out | Sticky fetch enable |
| Activity | `if_busy_i`, `ctrl_busy_i`, `lsu_busy_i`, `apu_busy_i` | in | Each is 1 while that unit still needs the clock |
| Cluster only | `pulp_clock_en_i`, `p_elw_start_i`, `p_elw_finish_i`, `debug_p_elw_no_sleep_i` | in | **No effect on any output** when `COREV_CLUSTER = 0` |

## Behaviour and timing contract

"Rising edge" below means a rising edge of `clk_ungated_i`, never of `clk_gated_o`. Events at rising edges while `rst_n` is 0 do not count.

### `fetch_enable_o`

- It is 1 if `fetch_enable_i` was 1 at at least one rising edge since `rst_n` was last low. Otherwise it is 0.
- It changes from 0 to 1 only after a rising edge (one-edge latency, no combinational path from `fetch_enable_i`).
- Once 1, it stays 1 until reset, whatever `fetch_enable_i` does.
- `rst_n` low forces it to 0 immediately, without waiting for a clock.

### Recent activity

The block is **recently busy** when at least one of `if_busy_i`, `ctrl_busy_i`, `lsu_busy_i`, `apu_busy_i` was 1 at the most recent rising edge.

- This depends only on that one edge. It is not sticky.
- It is sampled at every rising edge, whether or not `fetch_enable_o` is 1 and even while the gated clock is stopped.
- Reset clears it immediately. It stays false after reset release until a rising edge samples a busy input as 1.
- The current values of the busy inputs have no combinational effect on any output.

### `core_sleep_o`

- It is 1 exactly when `fetch_enable_o` is 1, `wake_from_sleep_i` is currently 0, and the block is not recently busy.
- It is combinational in `wake_from_sleep_i`: raising it drops `core_sleep_o` in the same cycle, and lowering it can raise `core_sleep_o` in the same cycle.
- A change in the busy inputs affects it only after the next rising edge.
- It is 0 during reset and whenever `fetch_enable_o` is 0.

### `clk_gated_o`

The **gate condition** is true when either of these holds:

- `scan_cg_en_i` is 1; or
- `fetch_enable_o` is 1 and (`wake_from_sleep_i` is 1 or the block is recently busy).

The output behaves as a glitch-free, latch-based clock gate:

- While `clk_ungated_i` is low, `clk_gated_o` is 0. The gate follows the gate condition transparently during this phase.
- While `clk_ungated_i` is high, `clk_gated_o` is 1 if the gate condition was true at the end of the preceding low phase, and 0 otherwise.
- Changes to the gate condition during the high phase neither create nor cut short a pulse. They take effect from the next low phase.
- Consequently, a given rising edge produces a gated edge according to the values in force just before it. State updated at that same edge influences only the following pulse.

## Port encodings

All ports are single-bit and active high, except `rst_n`, which is active low. There are no opcodes or multi-bit fields.

## Corner cases

- **Start-up:** At the first rising edge that samples `fetch_enable_i` = 1, no gated pulse occurs unless `scan_cg_en_i` is 1. After that edge, `fetch_enable_o` is 1. If a busy input was 1 at that same edge, the block is already recently busy. Otherwise, with `wake_from_sleep_i` = 0, `core_sleep_o` is 1.
- **Before start:** Busy and wake inputs cannot open the gate or assert `core_sleep_o` while `fetch_enable_o` is 0.
- **After start:** With `fetch_enable_o` = 1, the non-scan part of the gate condition is exactly the inverse of `core_sleep_o`.
- **Scan override:** `scan_cg_en_i` affects only `clk_gated_o`. It works during reset and before fetch enable, and does not change `core_sleep_o` or `fetch_enable_o`.
- **Reset and clock phase:** Reset clears `fetch_enable_o` and `core_sleep_o` at once. A gated pulse already in its high phase is not truncated by reset or by anything else.
- **Simultaneous inputs:** Busy inputs are simply ORed, with no priority among them. Wake and recent activity are likewise ORed.

## Where it is used

`design/cv32e40p_core.v` (module `cv32e40p_core`) instantiates it once:

| Port | Connection in the core |
|---|---|
| `clk_ungated_i`, `rst_n` | Core inputs `clk_i`, `rst_ni` |
| `scan_cg_en_i`, `fetch_enable_i`, `pulp_clock_en_i` | Core inputs of the same names |
| `if_busy_i` | `if_busy`, from the instruction fetch stage |
| `ctrl_busy_i` | `ctrl_busy`, from the decode stage/controller |
| `lsu_busy_i` | `lsu_busy`, from the load/store unit |
| `apu_busy_i` | `apu_busy_o`, the APU/FPU activity indication |
| `p_elw_start_i`, `p_elw_finish_i` | `p_elw_start`, `p_elw_finish`, event-load progress indications |
| `debug_p_elw_no_sleep_i`, `wake_from_sleep_i` | `debug_p_elw_no_sleep`, `wake_from_sleep`, from the decode stage/controller |
| `clk_gated_o` | Net `clk`, which clocks the core logic (for example the fetch stage) |
| `fetch_enable_o` | Net `fetch_enable`, used by the core's control logic |
| `core_sleep_o` | Core output `core_sleep_o` |

---

## Files

Edit: `cv32e40p_sleep_unit.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`.

## Interface of `cv32e40p_sleep_unit`

| port | dir | width | note |
|---|---|---|---|
| `clk_ungated_i` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `scan_cg_en_i` | in | 1 |  |
| `fetch_enable_i` | in | 1 |  |
| `if_busy_i` | in | 1 |  |
| `ctrl_busy_i` | in | 1 |  |
| `lsu_busy_i` | in | 1 |  |
| `apu_busy_i` | in | 1 |  |
| `pulp_clock_en_i` | in | 1 |  |
| `p_elw_start_i` | in | 1 |  |
| `p_elw_finish_i` | in | 1 |  |
| `debug_p_elw_no_sleep_i` | in | 1 |  |
| `wake_from_sleep_i` | in | 1 |  |
| `clk_gated_o` | out | 1 | |
| `core_sleep_o` | out | 1 | |
| `fetch_enable_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_sleep_unit.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
