# Implement `mor1kx_rf_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_rf_espresso`, removed. `mor1kx_rf_espresso.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_rf_espresso` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu_espresso.v` (module `mor1kx_cpu_espresso`), `design/mor1kx_cpu_prontoespresso.v` (module `mor1kx_cpu_prontoespresso`).

Graded at parameter values: `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_OPERAND_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_rf_espresso` is the general-purpose register file of the espresso and pronto-espresso mor1kx pipelines. It has one write port and two synchronous read ports (A and B). It forwards the most recently written result to a read output when the destination address of the last write matches that port's last requested read address.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `OPTION_RF_ADDR_WIDTH` | Register address width. Storage holds 2^width words. | 5 |
| `OPTION_RF_WORDS` | Nominal register count. It has no effect on behaviour. | 32 |
| `OPTION_OPERAND_WIDTH` | Data width | 32 |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Rising-edge clock; active-high reset |
| Write | `rf_we_i` | Write strobe |
| | `rfd_adr_i` | Destination address |
| | `result_i` | Write data |
| Read | `rf_re_i` | Read request strobe, shared by A and B |
| | `rfa_adr_i`, `rfb_adr_i` | Read addresses |
| | `rfa_o`, `rfb_o` | Read data |

## Behaviour and timing contract

Port A is described below. Port B is identical and fully independent, with `rfb_adr_i` and `rfb_o` substituted.

### Writes

At every rising edge with `rf_we_i`=1, register `rfd_adr_i` takes `result_i`. This happens even while `rst`=1. Reset never clears or alters register contents, and contents are undefined until written. Both read ports see the same register contents.

### History quantities

These are defined purely from port events:

- **Last write address and data:** the values of `rfd_adr_i` and `result_i` at the most recent rising edge with `rf_we_i`=1 and reset inactive. Both are 0 if there has been no such edge since reset.
- **Last requested address (A):** the value of `rfa_adr_i` at the most recent rising edge with `rf_re_i`=1 and reset inactive. It is 0 if there has been no such edge since reset.
- `rfd_adr_i` has no effect on edges with `rf_we_i`=0, even if `rf_re_i`=1.

**Forwarding condition (A):** the last write address equals the last requested address (A).

### Output value

- **While the forwarding condition holds,** `rfa_o` equals the last write data.
- **Otherwise,** `rfa_o` equals port A's most recent **array sample**.

### When an array sample is taken

Port A takes a new array sample at every rising edge where **either**:

1. `rf_re_i`=1, **or**
2. port A's forwarding condition held immediately before that edge, even though `rf_re_i`=0.

The sample is the content of the register addressed by **`rfa_adr_i` as it is at that edge**. In case 2, this is the current input, which may differ from the last requested address.

The sample is the content **before** any write at the same edge (read-old-data). At edges meeting neither condition, the sample is held. A later write to the sampled register does not change a held sample. Samples are taken regardless of `rst`, and reset does not clear them.

### Timing

- Neither output depends combinationally on any address, data or strobe input. Outputs change only after a clock edge, or through reset.
- A read request has 1-cycle latency: after an edge with `rf_re_i`=1, the output reflects that address.
- A write that matches the last requested address appears on the output in the cycle after the write edge.
- There are no handshakes, stalls or flushes. Back-to-back reads and writes are accepted every cycle.

### Reset

Reset sensitivity must follow the design's `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v`, used in the usual mor1kx way.

Reset sets the last write address, last write data and both last requested addresses to 0. Therefore both forwarding conditions hold, and `rfa_o` = `rfb_o` = 0. This persists after release until a qualifying read or write edge changes it.

Because forwarding holds during reset, edges at which reset is already in effect also satisfy sampling case 2.

## Port encodings

Addresses are plain binary register numbers, 0–31. Every encoding is legal. **Register 0 is not special:** it is writable, readable and forwardable, and it is not hardwired to zero. Data is passed through unmodified; there is no arithmetic.

## Corner cases

| Situation (reset inactive) | Result after the edge |
|---|---|
| `rf_re_i` and `rf_we_i` both 1, `rfa_adr_i` = `rfd_adr_i` | `rfa_o` = that edge's `result_i` (forwarded) |
| Both 1, addresses differ | Forwarding is judged between the new write address and the new read address. If they differ, `rfa_o` is the stored content of `rfa_adr_i`. |
| Read only, address equals an earlier last write address | Forwards the last write data |
| Write only, to the last requested address | `rfa_o` = new `result_i` |
| Write only, to a different address, while forwarding | Forwarding ends. `rfa_o` = the pre-edge content of the register at that edge's `rfa_adr_i`. |
| Neither strobe, while forwarding | `rfa_o` stays at the last write data. A new array sample from the current `rfa_adr_i` is taken but is not yet visible. |
| Neither strobe, not forwarding | `rfa_o` holds |
| Write only, neither old nor new write address matches | `rfa_o` holds |

Forwarding compares addresses only. After reset, address 0 "matches" even though nothing has been written, so `rfa_o` shows 0 rather than the content of register 0.

## Where it is used

| Instantiating file (module) | `rf_re_i` | `rf_we_i` | `rfd_adr_i` | `rfa_adr_i` / `rfb_adr_i` | `result_i` |
|---|---|---|---|---|---|
| `design/mor1kx_cpu_espresso.v` (`mor1kx_cpu_espresso`) | `fetch_advancing_o` | `rf_we_o` | `decode_rfd_adr_o` | `fetch_rfa_adr_o` / `fetch_rfb_adr_o` | `rf_result_o` |
| `design/mor1kx_cpu_prontoespresso.v` (`mor1kx_cpu_prontoespresso`) | `fetch_rf_re_o` | `rf_we_o` | `decode_rfd_adr_o` | `fetch_rfa_adr_o` / `fetch_rfb_adr_o` | `rf_result_o` |

In both, `clk` and `rst` are the CPU clock and reset, and `rfa_o`/`rfb_o` supply the CPU's operand values.

---

## Files

Edit: `mor1kx_rf_espresso.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_rf_espresso`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `rfd_adr_i` | in | 5 |  |
| `rfa_adr_i` | in | 5 |  |
| `rfb_adr_i` | in | 5 |  |
| `rf_we_i` | in | 1 |  |
| `rf_re_i` | in | 1 |  |
| `result_i` | in | 32 |  |
| `rfa_o` | out | 32 | |
| `rfb_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_rf_espresso.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
