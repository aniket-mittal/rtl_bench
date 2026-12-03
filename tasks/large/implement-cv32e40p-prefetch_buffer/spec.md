# Implement `cv32e40p_prefetch_buffer` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_prefetch_buffer`, removed. `cv32e40p_prefetch_buffer.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_prefetch_buffer` is used and which submodules you can instantiate (`cv32e40p_fifo`, `cv32e40p_obi_interface`, `cv32e40p_prefetch_controller`).

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`).

Graded at parameter values: `PULP_OBI = 0`, `COREV_PULP = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_prefetch_buffer` is the instruction prefetcher of the IF stage. It requests 32-bit instruction words over an OBI-style bus, buffers returned words in a 2-entry FIFO with a bypass path, and presents them to the fetch consumer through a valid/ready handshake. It also handles redirects from branches and jumps (`branch_i`) and hardware-loop jumps (`hwlp_jump_i`).

The module is purely structural. It instantiates three existing modules, adds one 2:1 data multiplexer and ties off some constants. It has **no registers or state machines of its own**. All sequential behaviour comes from the submodules, so reuse them rather than reimplementing them.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `PULP_OBI` | Selects legacy PULP OBI behaviour. Passed to the prefetch controller. | 0 |
| `COREV_PULP` | Enables the PULP ISA extension, including hardware loops. Passed to the prefetch controller. | 1 |

Keep the header defaults, and pass both parameters through to the controller rather than hard-coding them.

Internal constant: the FIFO depth is **2**. This also sets the controller's outstanding-request depth. The FIFO occupancy count signal is therefore **2 bits** wide (range 0 to 2).

## Ports

**Clock and reset**
- `clk`: clock.
- `rst_n`: asynchronous, active-low reset, passed to all three submodules.

**Control from the IF stage**
- `req_i`: instruction fetching is requested.
- `branch_i`: redirect (taken branch, jump or PC set).
- `branch_addr_i`: redirect target. It is normally halfword aligned.
- `hwlp_jump_i`: hardware-loop jump.
- `hwlp_target_i`: hardware-loop target address.
- `busy_o`: prefetcher busy status.

**Fetch interface**
- `fetch_ready_i`: the consumer accepts a word.
- `fetch_valid_o`: a word is available.
- `fetch_rdata_o`: the fetched 32-bit word.

**Instruction bus (OBI)**
- `instr_req_o`: request.
- `instr_gnt_i`: grant.
- `instr_addr_o`: request address.
- `instr_rdata_i`: response data.
- `instr_rvalid_i`: response valid.
- `instr_err_i`: bus error. It is routed to the OBI interface, whose error output goes nowhere.
- `instr_err_pmp_i`: PMP error. It is completely unused.

## Submodules and connections

You need these internal signals:

| Group | Signals |
|---|---|
| Transaction | `trans_valid`, `trans_ready`, `trans_addr` (32 bits) |
| Response | `resp_valid`, `resp_rdata` (32 bits), `resp_err` (unused) |
| FIFO | `fifo_flush`, `fifo_flush_but_first`, `fifo_push`, `fifo_pop`, `fifo_empty`, `fifo_cnt` (2 bits), `fifo_rdata` (32 bits) |

Declare all of them explicitly with the stated widths, so that no implicit 1-bit nets are created.

### 1. `cv32e40p_prefetch_controller`

Parameters: `DEPTH` = 2, `PULP_OBI` = `PULP_OBI`, `COREV_PULP` = `COREV_PULP`.

| Submodule port | Connected to |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `req_i`, `branch_i`, `branch_addr_i` | same-named top ports |
| `hwlp_jump_i`, `hwlp_target_i` | same-named top ports |
| `busy_o` | top `busy_o` |
| `fetch_ready_i`, `fetch_valid_o` | same-named top ports |
| `trans_valid_o` | `trans_valid` |
| `trans_ready_i` | `trans_ready` |
| `trans_addr_o` | `trans_addr` |
| `resp_valid_i` | `resp_valid` |
| `fifo_push_o`, `fifo_pop_o` | `fifo_push`, `fifo_pop` |
| `fifo_flush_o` | `fifo_flush` |
| `fifo_flush_but_first_o` | `fifo_flush_but_first` |
| `fifo_cnt_i` | `fifo_cnt` |
| `fifo_empty_i` | `fifo_empty` |

### 2. `cv32e40p_fifo`

Parameters: `FALL_THROUGH` = 0, `DATA_WIDTH` = 32, `DEPTH` = 2.

| Submodule port | Connected to |
|---|---|
| `clk_i`, `rst_ni` | `clk`, `rst_n` |
| `flush_i` | `fifo_flush` |
| `flush_but_first_i` | `fifo_flush_but_first` |
| `testmode_i` | constant 0 |
| `full_o` | unconnected |
| `empty_o` | `fifo_empty` |
| `cnt_o` | `fifo_cnt` |
| `data_i` | `resp_rdata` |
| `push_i` | `fifo_push` |
| `data_o` | `fifo_rdata` |
| `pop_i` | `fifo_pop` |

### 3. `cv32e40p_obi_interface`

Parameter: `TRANS_STABLE` = 0. It must be 0, because the transaction address is not guaranteed stable while waiting, and hardware loops rely on this.

| Submodule port | Connected to |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `trans_valid_i` | `trans_valid` |
| `trans_ready_o` | `trans_ready` |
| `trans_addr_i` | `trans_addr` bits [31:2], with bits [1:0] forced to 00 |
| `trans_we_i` | constant 0 |
| `trans_be_i` | constant 4'b1111 |
| `trans_wdata_i` | 32-bit zero |
| `trans_atop_i` | 6-bit zero |
| `resp_valid_o`, `resp_rdata_o`, `resp_err_o` | `resp_valid`, `resp_rdata`, `resp_err` |
| `obi_req_o` | `instr_req_o` |
| `obi_gnt_i` | `instr_gnt_i` |
| `obi_addr_o` | `instr_addr_o` |
| `obi_we_o`, `obi_be_o`, `obi_wdata_o`, `obi_atop_o` | unconnected |
| `obi_rdata_i` | `instr_rdata_i` |
| `obi_rvalid_i` | `instr_rvalid_i` |
| `obi_err_i` | `instr_err_i` |

For the formal equivalence check, using the instance names `prefetch_controller_i`, `fifo_i` and `instruction_obi_i` is recommended so that internal state matches by name.

## Behaviour

| Output | Source |
|---|---|
| `fetch_valid_o` | directly from the controller |
| `busy_o` | directly from the controller |
| `instr_req_o` | directly from the OBI interface |
| `instr_addr_o` | directly from the OBI interface |
| `fetch_rdata_o` | local combinational mux: `resp_rdata` when `fifo_empty` is 1, otherwise `fifo_rdata` |

The `fetch_rdata_o` mux is selected only by `fifo_empty`. It is not gated by `fetch_valid_o`, `resp_valid`, `branch_i` or any other signal, so it drives a defined path even when `fetch_valid_o` is 0.

There is no other gating or registering at this level. Do not add qualification of `branch_i` with `req_i`, error handling, or extra alignment of `branch_addr_i` or `hwlp_target_i`. The only alignment done here is the zeroing of bits [1:0] on the address entering the OBI interface.

## Timing

- **Fall-through:** while the FIFO is empty, response data appears on `fetch_rdata_o` combinationally in the same cycle it arrives. The controller decides whether it is valid, consumed or pushed.
- **Buffered data:** the FIFO is not itself fall-through. A pushed word is available from `fifo_rdata` from the following cycle, and the output mux switches to it once `fifo_empty` is deasserted.
- **Handshakes:** the fetch transfer is `fetch_valid_o` with `fetch_ready_i`. The bus address phase is `instr_req_o` with `instr_gnt_i`, and responses are flagged by `instr_rvalid_i`. Request acceptance, address holding while ungranted, outstanding-transaction counting, and discarding of stale responses after a redirect are all implemented inside the submodules. Their sources are authoritative for cycle-level detail.
- **Reset:** this level needs no reset logic beyond connecting `rst_n` to the submodules.

## Corner cases

- Grading drives illegal combinations, such as `branch_i` without `req_i`, odd branch addresses, unsolicited `instr_rvalid_i`, simultaneous branch and hardware-loop jump, and mid-transaction reset. Exact equivalence follows from wiring the submodules exactly as above, with no protective logic added.
- `instr_err_i` and `instr_err_pmp_i` must not affect any logic at this level. `instr_err_i` is only connected to `obi_err_i`.
- The original's simulation assertions (aligned addresses, branch implies request, no bus errors) are not functional logic and need not be reproduced.

## Where it is used

`design/cv32e40p_if_stage.v`, module `cv32e40p_if_stage`, instance `prefetch_buffer_i`. Both `PULP_OBI` and `COREV_PULP` are passed down from the IF stage.

| Port | Connection in the IF stage |
|---|---|
| `clk`, `rst_n` | stage clock and reset |
| `req_i` | the stage's `req_i` |
| `branch_i` | `branch_req`, which is 1 exactly when `pc_set_i` is 1 |
| `branch_addr_i` | bits [31:1] of `branch_addr_n`, with bit 0 forced to 0 |
| `hwlp_jump_i`, `hwlp_target_i` | the stage's same-named inputs |
| `fetch_ready_i` | `fetch_ready`, which equals `aligner_ready` when `pc_set_i` is 0 and `fetch_valid`, `req_i` and `if_valid` are all 1; otherwise 0 |
| `fetch_valid_o` | `fetch_valid`, also used for `fetch_ready`, `if_ready` and `perf_imiss_o` |
| `fetch_rdata_o` | `fetch_rdata` |
| `instr_req_o`, `instr_addr_o`, `instr_gnt_i`, `instr_rvalid_i`, `instr_rdata_i`, `instr_err_i`, `instr_err_pmp_i` | the stage's same-named instruction bus signals |
| `busy_o` | `prefetch_busy`, which drives `if_busy_o` |

---

## Files

Edit: `cv32e40p_prefetch_buffer.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_prefetch_buffer`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `req_i` | in | 1 |  |
| `branch_i` | in | 1 |  |
| `branch_addr_i` | in | 32 |  |
| `hwlp_jump_i` | in | 1 |  |
| `hwlp_target_i` | in | 32 |  |
| `fetch_ready_i` | in | 1 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_err_i` | in | 1 |  |
| `instr_err_pmp_i` | in | 1 |  |
| `fetch_valid_o` | out | 1 | |
| `fetch_rdata_o` | out | 32 | |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `busy_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_prefetch_buffer.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
