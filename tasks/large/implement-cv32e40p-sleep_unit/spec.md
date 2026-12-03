# Implement `cv32e40p_sleep_unit` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_sleep_unit`, removed. `cv32e40p_sleep_unit.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_sleep_unit` is used and which submodules you can instantiate (`cv32e40p_clock_gate`).

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `COREV_CLUSTER = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_sleep_unit` controls the core's main clock gate and sleep indication. It:

- turns a possibly brief `fetch_enable_i` into a sticky, registered fetch enable;
- registers whether any part of the core is busy;
- derives the clock-gate enable, and from it the gated core clock `clk_gated_o`;
- signals on `core_sleep_o` that the core is asleep (clock gated after fetching has been enabled), which in normal operation follows a WFI.

## Parameters

| Parameter | Meaning |
|---|---|
| `COREV_CLUSTER` | Selects PULP cluster sleep behaviour (`cv.elw` based) when nonzero, or WFI based sleep when 0. **Graded value: 0.** |

The Behaviour section describes `COREV_CLUSTER = 0`. The nonzero variant is summarized in its own section below.

## Ports

**Clock, reset and test**

| Port | Dir | Meaning |
|---|---|---|
| `clk_ungated_i` | in | Free-running clock. All state in this module uses its rising edge. |
| `rst_n` | in | Asynchronous, active-low reset. |
| `clk_gated_o` | out | Gated core clock. |
| `scan_cg_en_i` | in | Test override that forces the clock gate open. It is only passed to the clock gate. |

**Sleep and fetch enable**

| Port | Dir | Meaning |
|---|---|---|
| `core_sleep_o` | out | Core is sleeping. |
| `fetch_enable_i` | in | Request to start fetching. A single sampled high is enough. |
| `fetch_enable_o` | out | Sticky, registered version of `fetch_enable_i`. |

**Core status**

| Port | Dir | Meaning |
|---|---|---|
| `if_busy_i` | in | Instruction fetch stage busy. |
| `ctrl_busy_i` | in | Controller busy. |
| `lsu_busy_i` | in | Load/store unit busy. |
| `apu_busy_i` | in | APU/FPU interface busy. |
| `wake_from_sleep_i` | in | Wake-up request that ends WFI sleep. |

**PULP cluster interface (no effect on any output when `COREV_CLUSTER = 0`)**

| Port | Dir | Meaning |
|---|---|---|
| `pulp_clock_en_i` | in | External clock enable from the cluster. |
| `p_elw_start_i` | in | A `cv.elw` transaction starts. |
| `p_elw_finish_i` | in | A `cv.elw` transaction finishes. |
| `debug_p_elw_no_sleep_i` | in | Debug condition that suppresses `cv.elw` sleep. |

## Behaviour (`COREV_CLUSTER = 0`)

### State

All registers are clocked on the rising edge of `clk_ungated_i`, **not** the gated clock. All are cleared asynchronously while `rst_n` is 0 (assertion takes effect on the falling edge of `rst_n`, without a clock). Reset has priority over everything else.

Please use these register names, which helps the formal equivalence matching.

| Register | Reset | Value loaded at each rising edge when not in reset |
|---|---|---|
| `fetch_enable_q` | 0 | Set to 1 if `fetch_enable_i` is 1; otherwise holds. Only reset can clear it. |
| `core_busy_q` | 0 | The OR of `if_busy_i`, `ctrl_busy_i`, `lsu_busy_i` and `apu_busy_i`. It is reloaded every edge, regardless of `fetch_enable_q` or the clock enable. |
| `p_elw_busy_q` | 0 | Always 0 in this configuration. It never affects an output. |

### Internal clock enable

`clock_en` is combinational: `fetch_enable_q` AND (`wake_from_sleep_i` OR `core_busy_q`).

### Outputs

| Output | Type | Function |
|---|---|---|
| `fetch_enable_o` | registered | Equals `fetch_enable_q`. |
| `core_sleep_o` | combinational | `fetch_enable_q` AND NOT `clock_en`. Equivalently, `fetch_enable_q` AND NOT `wake_from_sleep_i` AND NOT `core_busy_q`. |
| `clk_gated_o` | from clock gate | Output of the clock gate submodule, driven from `clk_ungated_i`, `clock_en` and `scan_cg_en_i`. |

`core_sleep_o` does not depend on `debug_p_elw_no_sleep_i`, `pulp_clock_en_i`, `scan_cg_en_i` or the `p_elw_*` inputs. It also has no direct combinational dependence on the four busy inputs, which act only through `core_busy_q`.

## Timing

- **Fetch enable:** if `fetch_enable_i` is high at a rising edge (out of reset), `fetch_enable_o` is 1 immediately after that edge and stays 1 until reset. There is no combinational path from `fetch_enable_i` to any output.
- **Busy tracking:** a change on the busy inputs affects `clock_en` and `core_sleep_o` only after the next rising edge, which is one cycle of latency.
- **Wake-up:** `wake_from_sleep_i` is not registered. With `fetch_enable_q = 1`, raising it enables the clock and drops `core_sleep_o` in the same cycle. If it is deasserted while `core_busy_q` is 0, sleep returns immediately.
- **Entering sleep:** after an edge at which all four busy inputs are 0, `core_sleep_o` is 1 provided `fetch_enable_q` is 1 and `wake_from_sleep_i` is 0.
- **First cycle after fetch enable:** if all busy inputs were 0 at the edge that set `fetch_enable_q`, and there is no wake request, `core_sleep_o` is 1 right after that edge.

## Corner cases

- During reset, `fetch_enable_o = 0`, `core_sleep_o = 0` and `clock_en = 0`, whatever the other inputs are. `scan_cg_en_i` can still open the clock gate during reset.
- Before the first sampled `fetch_enable_i`, `wake_from_sleep_i` and the busy inputs cannot enable the clock or assert sleep. `core_busy_q` still tracks the busy inputs during this time.
- `fetch_enable_i` going low after it has been sampled high has no effect.
- A `fetch_enable_i` pulse that is only present while `rst_n` is 0 is not remembered.
- `scan_cg_en_i` changes neither `core_sleep_o` nor any state.

## `COREV_CLUSTER` nonzero (not graded; for completeness of the parameter)

- The next value of `p_elw_busy_q` is called `p_elw_busy_d`. It is 1 if `p_elw_start_i` is set; otherwise 0 if `p_elw_finish_i` is set; otherwise it holds. Start therefore has priority over finish.
- The next value of `core_busy_q` is (`if_busy_i` OR `apu_busy_i`) when `p_elw_busy_d` is 1, and 1 otherwise.
- `clock_en` is `fetch_enable_q` AND (`pulp_clock_en_i` OR `core_busy_q`).
- `core_sleep_o` is `p_elw_busy_d` AND NOT `core_busy_q` AND NOT `debug_p_elw_no_sleep_i`.
- `fetch_enable_q` behaves the same as for value 0.

The two variants should be selected by a generate condition on the parameter.

## Submodules

Reuse the existing module `cv32e40p_clock_gate` from the read-only files, with instance name `core_clock_gate_i`. Do not write your own gating logic.

| Clock gate port | Connect to |
|---|---|
| `clk_i` | `clk_ungated_i` |
| `en_i` | `clock_en` |
| `scan_cg_en_i` | `scan_cg_en_i` |
| `clk_o` | `clk_gated_o` |

## Where it is used

`design/cv32e40p_core.v`, module `cv32e40p_core`, instantiates it as `sleep_unit_i` and passes down the core's `COREV_CLUSTER`.

| Sleep unit port | Connection in the core |
|---|---|
| `clk_ungated_i` | core input `clk_i` |
| `rst_n` | core input `rst_ni` |
| `clk_gated_o` | internal net `clk`, the gated clock for the core logic (for example `if_stage_i`) |
| `scan_cg_en_i` | core input `scan_cg_en_i` |
| `core_sleep_o` | core output `core_sleep_o` |
| `fetch_enable_i` | core input `fetch_enable_i` |
| `fetch_enable_o` | internal net `fetch_enable` |
| `if_busy_i` | `if_busy` |
| `ctrl_busy_i` | `ctrl_busy` |
| `lsu_busy_i` | `lsu_busy` |
| `apu_busy_i` | `apu_busy_o` |
| `pulp_clock_en_i` | core input `pulp_clock_en_i` |
| `p_elw_start_i` | `p_elw_start` |
| `p_elw_finish_i` | `p_elw_finish` |
| `debug_p_elw_no_sleep_i` | `debug_p_elw_no_sleep` |
| `wake_from_sleep_i` | `wake_from_sleep` |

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
