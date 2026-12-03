# Implement `cv32e40p_obi_interface` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_obi_interface`, removed. `cv32e40p_obi_interface.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_obi_interface` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_load_store_unit.v` (module `cv32e40p_load_store_unit`), `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

Graded at parameter values: `TRANS_STABLE = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_obi_interface` adapts a simple valid/ready transaction request interface to an OBI (Open Bus Interface) master port. It drives the OBI address phase (request/grant) and passes the OBI response phase back to the requester. With `TRANS_STABLE = 0`, it guarantees that an OBI request, once raised and not granted, is neither retracted nor changed until granted, even if the requester's signals change.

## Parameters

| Parameter | Meaning |
|---|---|
| `TRANS_STABLE` (default 0) | 0: the requester may change or withdraw `trans_*` while OBI has not yet granted, so this block must keep the OBI address phase stable. 1: the requester guarantees stability, so the address phase passes straight through. **Grading uses 0.** |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst_n` | Rising-edge clock; asynchronous, active-low reset |
| Transaction request | `trans_valid_i`, `trans_ready_o` | Requester's valid and this block's ready |
| | `trans_addr_i`, `trans_we_i`, `trans_be_i`, `trans_wdata_i`, `trans_atop_i` | Address, write enable, byte enables, write data, atomic-operation attribute |
| Transaction response | `resp_valid_o`, `resp_rdata_o`, `resp_err_o` | Response valid, read data, error. There is no backpressure; the consumer must always accept. |
| OBI address phase | `obi_req_o`, `obi_gnt_i`, `obi_addr_o`, `obi_we_o`, `obi_be_o`, `obi_wdata_o`, `obi_atop_o` | OBI request, grant and request attributes |
| OBI response phase | `obi_rvalid_i`, `obi_rdata_i`, `obi_err_i` | OBI response valid, read data, error |

## Behaviour and timing contract, at the ports

### Response path

In every cycle, including during reset, and combinationally with zero latency:

- `resp_valid_o` = `obi_rvalid_i`
- `resp_rdata_o` = `obi_rdata_i`
- `resp_err_o` = `obi_err_i`

Nothing is gated or qualified. Data and error pass through even when `obi_rvalid_i` is 0. Responses are not matched against requests, and unsolicited responses pass through too.

### Address phase, `TRANS_STABLE = 0`

Each cycle is either a **free** cycle or a **held** cycle. A cycle is held exactly when, in the immediately preceding clock cycle (as sampled at the rising edge that began this one), `obi_req_o` was 1 and `obi_gnt_i` was 0, and reset has not been asserted at or since that edge. All other cycles are free.

| Output | Free cycle | Held cycle |
|---|---|---|
| `trans_ready_o` | 1 | 0 |
| `obi_req_o` | `trans_valid_i` | 1 |
| `obi_addr_o` | `trans_addr_i` | value of `obi_addr_o` in the preceding cycle |
| `obi_we_o` | `trans_we_i` | value of `obi_we_o` in the preceding cycle |
| `obi_be_o` | `trans_be_i` | value of `obi_be_o` in the preceding cycle |
| `obi_wdata_o` | `trans_wdata_i` | value of `obi_wdata_o` in the preceding cycle |
| `obi_atop_o` | `trans_atop_i` | value of `obi_atop_o` in the preceding cycle |

Consequences:

- In free cycles, the OBI request outputs follow the inputs combinationally. This applies to the attribute outputs even when `trans_valid_i` is 0; they are not zeroed or held.
- Over a run of consecutive held cycles, the attributes therefore stay equal to the `trans_*` values present in the free cycle that raised the ungranted request.
- A transaction is accepted from the requester when `trans_valid_i` and `trans_ready_o` are both 1, whether or not OBI grants in that cycle. If it is not granted, this block takes responsibility for completing it.
- `obi_gnt_i` has no combinational effect on any output. It only affects whether the next cycle is held.
- `trans_ready_o` does not depend combinationally on `trans_valid_i` or `obi_gnt_i`.
- In the cycle where a held request is granted, the cycle is still held: `trans_ready_o` is 0 and `trans_*` are ignored. The next cycle is free.

### Reset

Reset takes effect asynchronously. While `rst_n` is 0, the block behaves as in a free cycle: `trans_ready_o` = 1, and `obi_req_o` and the attributes follow `trans_*`. Outputs are not forced to zero. Any pending ungranted request is dropped immediately. A rising edge while `rst_n` is 0 never makes the following cycle held, regardless of `obi_req_o` and `obi_gnt_i`. The first cycle after reset release is free.

### Address phase, `TRANS_STABLE = 1`

This mode is purely combinational: `obi_req_o` = `trans_valid_i`, each `obi_*` attribute output equals the corresponding `trans_*` input, and `trans_ready_o` = `obi_gnt_i`.

## Port encodings

No field is decoded or modified. `trans_we_i` is 1 for write and 0 for read. `trans_be_i[k]` enables byte lane k (bits 8k+7:8k). `trans_atop_i` is an opaque 6-bit value, and all 64 encodings pass through. The address is not aligned or altered, and every `trans_be_i` value, including 0, is legal here.

## Corner cases

- `obi_gnt_i` = 1 while `obi_req_o` = 0 has no effect.
- A free cycle with request and grant together completes immediately. The next cycle is free, so back-to-back transfers can occur every cycle.
- Withdrawing `trans_valid_i` or changing `trans_*` during held cycles has no effect on OBI outputs.
- After a held request is granted, a still-asserted `trans_valid_i` is first presented in the following free cycle, using that cycle's `trans_*` values.
- There is no limit on, or tracking of, outstanding transactions. `obi_rvalid_i` and `obi_err_i` never affect the address phase.
- A response may coincide with any request activity.

## Where it is used

- `design/cv32e40p_load_store_unit.v` (module `cv32e40p_load_store_unit`), with `TRANS_STABLE = 1`. The load/store unit's internal transaction signals drive `trans_*`. The `obi_*` ports connect to the data bus (`data_req_o`, `data_gnt_i`, `data_rvalid_i`, `data_rdata_i`, `data_err_i`, and so on).
- `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`), with `TRANS_STABLE = 0`. The prefetch buffer drives `trans_valid_i` and a word-aligned `trans_addr_i` (low two bits 0). It ties `trans_we_i` = 0, `trans_be_i` = 4'b1111, and `trans_wdata_i` and `trans_atop_i` = 0. The OBI side connects to the instruction bus (`instr_req_o`, `instr_gnt_i`, `instr_addr_o`, `instr_rvalid_i`, `instr_rdata_i`, `instr_err_i`). `obi_we_o`, `obi_be_o`, `obi_wdata_o` and `obi_atop_o` are left unconnected.

---

## Files

Edit: `cv32e40p_obi_interface.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_obi_interface`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `trans_valid_i` | in | 1 |  |
| `trans_addr_i` | in | 32 |  |
| `trans_we_i` | in | 1 |  |
| `trans_be_i` | in | 4 |  |
| `trans_wdata_i` | in | 32 |  |
| `trans_atop_i` | in | 6 |  |
| `obi_gnt_i` | in | 1 |  |
| `obi_rdata_i` | in | 32 |  |
| `obi_rvalid_i` | in | 1 |  |
| `obi_err_i` | in | 1 |  |
| `trans_ready_o` | out | 1 | |
| `resp_valid_o` | out | 1 | |
| `resp_rdata_o` | out | 32 | |
| `resp_err_o` | out | 1 | |
| `obi_req_o` | out | 1 | |
| `obi_addr_o` | out | 32 | |
| `obi_we_o` | out | 1 | |
| `obi_be_o` | out | 4 | |
| `obi_wdata_o` | out | 32 | |
| `obi_atop_o` | out | 6 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_obi_interface.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
