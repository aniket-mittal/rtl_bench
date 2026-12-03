# Implement `cv32e40p_obi_interface` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_obi_interface`, removed. `cv32e40p_obi_interface.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_obi_interface` is used.

It is instantiated in `design/cv32e40p_load_store_unit.v` (module `cv32e40p_load_store_unit`), `design/cv32e40p_prefetch_buffer.v` (module `cv32e40p_prefetch_buffer`).

Graded at parameter values: `TRANS_STABLE = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_obi_interface` adapts an internal transaction request/response interface (`trans_*`, `resp_*`) to an OBI (Open Bus Interface) master port (`obi_*`).

- **Address (A) channel:** OBI requires that once `obi_req_o` is raised without a grant, the request stays asserted and its address-phase signals stay unchanged until granted. When the internal side does not guarantee this (`TRANS_STABLE = 0`), the module latches an ungranted request and replays it from registers until it is granted.
- **Response (R) channel:** a pure combinational pass-through. The consumer is assumed to be always ready.

The module does not count or limit outstanding transactions.

## Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `TRANS_STABLE` | 0 | Nonzero means the requester keeps `trans_*` stable while a request is not accepted, so no holding logic is needed. Zero means the module must provide the stability itself. |

**Grading uses `TRANS_STABLE = 0`.** The design also instantiates the module with `TRANS_STABLE = 1` (in the load/store unit), so both variants should be implemented, selected at elaboration time with a generate if/else.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst_n` | Rising-edge clock; asynchronous, active-low reset |
| Transaction request | `trans_valid_i` (in) | Requester has a transaction |
| | `trans_ready_o` (out) | Module can take a new transaction |
| | `trans_addr_i`, `trans_we_i`, `trans_be_i`, `trans_wdata_i`, `trans_atop_i` (in) | Address, write enable, byte enables, write data, atomic-operation field |
| Transaction response | `resp_valid_o`, `resp_rdata_o`, `resp_err_o` (out) | Response valid, read data, error |
| OBI A channel | `obi_req_o` (out), `obi_gnt_i` (in) | Request and grant |
| | `obi_addr_o`, `obi_we_o`, `obi_be_o`, `obi_wdata_o`, `obi_atop_o` (out) | Address-phase attributes |
| OBI R channel | `obi_rvalid_i`, `obi_rdata_i`, `obi_err_i` (in) | Response valid, read data, error |

## Behaviour

### Response channel (both parameter values)

These are combinational, with no state, gating or dependence on reset:

- `resp_valid_o` = `obi_rvalid_i`
- `resp_rdata_o` = `obi_rdata_i`
- `resp_err_o` = `obi_err_i`

They pass through even if no request is outstanding.

### Request channel, `TRANS_STABLE = 0` (graded)

**State:**

| Register | Width | Reset value | Content |
|---|---|---|---|
| `state_q` | 1 | TRANSPARENT (0) | FSM state: TRANSPARENT = 0, REGISTERED = 1 |
| `obi_addr_q` | 32 | 0 | Held address |
| `obi_we_q` | 1 | 0 | Held write enable |
| `obi_be_q` | 4 | 0 | Held byte enables |
| `obi_wdata_q` | 32 | 0 | Held write data |
| `obi_atop_q` | 6 | 0 | Held atomic field |

All registers are clocked on the rising edge of `clk` and cleared asynchronously while `rst_n` = 0 (sensitive to the falling edge of `rst_n`).

**Outputs by state** (all combinational from the current state, inputs and holding registers):

| Output | TRANSPARENT | REGISTERED |
|---|---|---|
| `obi_req_o` | `trans_valid_i` | 1 |
| `obi_addr_o` | `trans_addr_i` | `obi_addr_q` |
| `obi_we_o` | `trans_we_i` | `obi_we_q` |
| `obi_be_o` | `trans_be_i` | `obi_be_q` |
| `obi_wdata_o` | `trans_wdata_i` | `obi_wdata_q` |
| `obi_atop_o` | `trans_atop_i` | `obi_atop_q` |
| `trans_ready_o` | 1 | 0 |

All fields are passed at full width with no masking or alignment. The attribute outputs follow `trans_*_i` in TRANSPARENT even when `trans_valid_i` = 0. `trans_ready_o` depends only on the state, not on `obi_gnt_i` or `trans_valid_i`.

**Transitions:**

| Current state | Condition | Next state |
|---|---|---|
| TRANSPARENT | `trans_valid_i` = 1 and `obi_gnt_i` = 0 | REGISTERED |
| TRANSPARENT | otherwise | TRANSPARENT |
| REGISTERED | `obi_gnt_i` = 1 | TRANSPARENT |
| REGISTERED | `obi_gnt_i` = 0 | REGISTERED |

**Holding registers:** all five load together, only on a clock edge that takes the FSM from TRANSPARENT to REGISTERED. They capture the current A-channel values, which at that moment equal the `trans_*_i` inputs. At every other edge outside reset they keep their value, including while in REGISTERED and on the edge that leaves it.

## Timing

- **Immediate grant:** with `trans_valid_i` = 1 and `obi_gnt_i` = 1 in TRANSPARENT, the request reaches OBI and is granted in the same cycle. The state stays TRANSPARENT, so back-to-back requests can be issued every cycle.
- **Delayed grant:** in the first cycle `obi_req_o` = 1 and `trans_ready_o` = 1, so the requester considers the transaction accepted. From the next cycle the module drives the captured values with `obi_req_o` = 1 and `trans_ready_o` = 0. This continues up to and including the cycle in which `obi_gnt_i` = 1.
- **After the grant:** the cycle after a grant in REGISTERED is TRANSPARENT again. A new request cannot be accepted in the grant cycle itself, because `trans_ready_o` is still 0 there.
- **Response:** zero latency from `obi_*` response inputs to `resp_*`.

## Corner cases

- In REGISTERED, all `trans_*_i` inputs, including `trans_valid_i`, are ignored. The request is never retracted.
- `obi_gnt_i` = 1 with no request in TRANSPARENT has no effect.
- While `rst_n` = 0, the state is TRANSPARENT. Therefore `trans_ready_o` = 1 and the A-channel outputs, including `obi_req_o`, follow the inputs combinationally. Outputs are not forced to zero.
- Reset asserted during REGISTERED drops the pending request immediately (asynchronously) and clears the holding registers.
- `trans_atop_i` and `obi_err_i` have no special decoding. Every bit pattern is passed or held as is.

## `TRANS_STABLE = 1` variant

This variant is purely combinational and has no FSM or holding behaviour:

- `obi_req_o` = `trans_valid_i`
- `obi_addr_o`, `obi_we_o`, `obi_be_o`, `obi_wdata_o` and `obi_atop_o` equal the corresponding `trans_*_i` inputs.
- `trans_ready_o` = `obi_gnt_i`
- The response channel is as described above.

Several outputs are declared `output reg` in the header, so drive them from combinational procedural blocks (in either variant). For reference-matching names, the original labels the two generate branches `gen_trans_stable` and `gen_no_trans_stable`. The holding registers live in the latter, and `state_q` and its next-state signal `next_state` are declared at module level.

## Submodules

None. The module instantiates nothing.

## Where it is used

**`design/cv32e40p_load_store_unit.v`, module `cv32e40p_load_store_unit`** (instance `data_obi_i`, `TRANS_STABLE = 1`):

- `clk` and `rst_n` connect to the unit's clock and reset.
- The request side connects to internal signals `trans_valid`, `trans_ready`, `trans_addr`, `trans_we`, `trans_be`, `trans_wdata` and `trans_atop`.
- The response side connects to `resp_valid`, `resp_rdata` and `resp_err`.
- The OBI side connects to the `data_*` bus signals: `data_req_o`, `data_gnt_i`, `data_addr_o`, `data_we_o`, `data_be_o`, `data_wdata_o`, `data_atop_o`, `data_rdata_i`, `data_rvalid_i` and `data_err_i`.

**`design/cv32e40p_prefetch_buffer.v`, module `cv32e40p_prefetch_buffer`** (instance `instruction_obi_i`, `TRANS_STABLE = 0`):

- `trans_valid_i`, `trans_ready_o` and the `resp_*` outputs connect to internal `trans_valid`, `trans_ready`, `resp_valid`, `resp_rdata` and `resp_err`.
- `trans_addr_i` is `trans_addr[31:2]` followed by two zero bits (word aligned).
- The other request fields are tied off: `trans_we_i` = 0, `trans_be_i` = 4'b1111, `trans_wdata_i` = 0, `trans_atop_i` = 0.
- `obi_req_o`, `obi_gnt_i`, `obi_addr_o`, `obi_rdata_i`, `obi_rvalid_i` and `obi_err_i` connect to the corresponding `instr_*` bus signals.
- `obi_we_o`, `obi_be_o`, `obi_wdata_o` and `obi_atop_o` are left unconnected.

These tie-offs are specific to this instance. The module itself must handle arbitrary values on every input.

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
