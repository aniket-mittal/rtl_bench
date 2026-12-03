# Implement `cv32e40p_load_store_unit` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_load_store_unit`, removed. `cv32e40p_load_store_unit.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_load_store_unit` is used and which submodules you can instantiate (`cv32e40p_obi_interface`).

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `PULP_OBI = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_load_store_unit` (LSU) is the data-memory access unit of the cv32e40p core. It:

- computes the data address from EX-stage operands;
- generates byte enables and rotates store data;
- issues OBI-style requests and tracks up to 2 outstanding transactions;
- detects misaligned accesses, which are performed as two bus transactions sequenced by the pipeline;
- assembles, aligns and extends load data;
- produces EX/WB ready, busy and load-event (p.elw) indications.

All registers use `clk` (rising edge) and an asynchronous, active-low reset `rst_n`.

## Parameters

| Name | Meaning |
|---|---|
| `PULP_OBI` | Default 0. Graded value is **0**. A nonzero value selects legacy behaviour, where a new request is issued while a transaction is outstanding only in a cycle with `data_rvalid_i` = 1. |

The maximum number of outstanding transactions is a fixed local constant, DEPTH = 2.

## Ports

### Clock and reset
- `clk`, `rst_n`.

### Data memory (OBI) side
- `data_req_o`: request valid.
- `data_gnt_i`: request grant.
- `data_addr_o`, `data_we_o` (1 = store), `data_be_o` (byte enables), `data_wdata_o`, `data_atop_o` (atomic operation code): address-phase signals.
- `data_rvalid_i`: response valid.
- `data_rdata_i`: response read data.
- `data_err_i`: bus error. It affects no output.
- `data_err_pmp_i`: PMP error. It affects no output.

### EX-stage side
- `data_req_ex_i`: EX wants a data access.
- `data_we_ex_i`: store.
- `data_type_ex_i`: 00 = word, 01 = halfword, 10 or 11 = byte.
- `data_wdata_ex_i`: store data.
- `data_reg_offset_ex_i`: byte offset of the store data within the source register.
- `data_sign_ext_ex_i`: load extension mode.
- `data_load_event_ex_i`: this access is a load event (p.elw).
- `operand_a_ex_i`, `operand_b_ex_i`, `addr_useincr_ex_i`: address operands and select.
- `data_atop_ex_i`: atomic code.
- `data_misaligned_ex_i`: 1 while the second part of a misaligned access is being performed.
- `data_rdata_ex_o`: load result.

### Control and status
- `data_misaligned_o`: a first-part misaligned access is detected.
- `lsu_ready_ex_o`, `lsu_ready_wb_o`: stage ready flags.
- `p_elw_start_o`, `p_elw_finish_o`: load-event start and finish.
- `busy_o`: a transaction is outstanding or being requested.

## Submodules

Reuse `cv32e40p_obi_interface` (instance name `data_obi_i` in the original) with parameter `TRANS_STABLE` = 1. In this mode it is a transparent combinational pass-through.

| Submodule port | Connect to |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `trans_valid_i` | internal `trans_valid` |
| `trans_ready_o` | internal `trans_ready` (equals `data_gnt_i`) |
| `trans_addr_i`, `trans_we_i`, `trans_be_i`, `trans_wdata_i`, `trans_atop_i` | internal address-phase values defined below |
| `resp_valid_o` | internal `resp_valid` (equals `data_rvalid_i`) |
| `resp_rdata_o` | internal `resp_rdata` (equals `data_rdata_i`) |
| `resp_err_o` | internal, unused |
| `obi_req_o`, `obi_gnt_i` | `data_req_o`, `data_gnt_i` |
| `obi_addr_o`, `obi_we_o`, `obi_be_o`, `obi_wdata_o`, `obi_atop_o` | `data_addr_o`, `data_we_o`, `data_be_o`, `data_wdata_o`, `data_atop_o` |
| `obi_rdata_i`, `obi_rvalid_i`, `obi_err_i` | `data_rdata_i`, `data_rvalid_i`, `data_err_i` |

So `data_req_o` = `trans_valid`, and each address-phase output equals the corresponding `trans_*` value in the same cycle. These outputs are driven from the inputs even when `data_req_o` = 0.

## Behaviour: request path (combinational)

### Address
- `addr` = (`operand_a_ex_i` + `operand_b_ex_i`) mod 2^32 if `addr_useincr_ex_i` = 1, else `operand_a_ex_i`.
- Let `off` = `addr[1:0]`.
- `data_addr_o` = {`addr[31:2]`, 2'b00} if `data_misaligned_ex_i` = 1, else `addr`.
- `data_we_o` = `data_we_ex_i`.
- `data_atop_o` = `data_atop_ex_i`.

### Byte enables `data_be_o` (binary, bit 3 leftmost)

| `data_type_ex_i` | `data_misaligned_ex_i` | `off`=0 | `off`=1 | `off`=2 | `off`=3 |
|---|---|---|---|---|---|
| 00 (word) | 0 | 1111 | 1110 | 1100 | 1000 |
| 00 (word) | 1 | 0000 | 0001 | 0011 | 0111 |
| 01 (half) | 0 | 0011 | 0110 | 1100 | 1000 |
| 01 (half) | 1 | 0001 | 0001 | 0001 | 0001 |
| 10, 11 (byte) | either | 0001 | 0010 | 0100 | 1000 |

`off` here is taken from the unaligned `addr`, including during the second part of a misaligned access.

### Store data `data_wdata_o`
Let `rot` = (`off` − `data_reg_offset_ex_i`) mod 4. The output is `data_wdata_ex_i` rotated **left** by 8·`rot` bits:

| `rot` | `data_wdata_o` (W = `data_wdata_ex_i`) |
|---|---|
| 0 | W |
| 1 | {W[23:0], W[31:24]} |
| 2 | {W[15:0], W[31:16]} |
| 3 | {W[7:0], W[31:8]} |

### Misalignment detection `data_misaligned_o`
It is 1 only if `data_req_ex_i` = 1 and `data_misaligned_ex_i` = 0, and either:
- `data_type_ex_i` = 00 and `off` ≠ 0; or
- `data_type_ex_i` = 01 and `off` = 3.

It is 0 in all other cases, including all byte types. It does not depend on the counter, grant or write enable.

## Behaviour: outstanding-transaction counter and handshakes

### State `cnt` (2 bits, reset 0)
- `trans_valid` = `data_req_ex_i` AND (`cnt` < 2), with an unsigned compare. This is the `PULP_OBI` = 0 behaviour. For nonzero `PULP_OBI`, when `cnt` ≠ 0, `data_rvalid_i` is additionally required.
- Count up = `trans_valid` AND `data_gnt_i`.
- Count down = `data_rvalid_i`.
- Each clock edge: up only gives `cnt`+1; down only gives `cnt`−1; both or neither holds the value.
- Arithmetic is modulo 4 with no saturation or guard. A response with `cnt` = 0 and no accepted request wraps `cnt` to 3. The value 3 is reachable only this way, and it blocks requests like 2 does. Random stimulus exercises this, so it must be reproduced.

### Outputs
- `data_req_o` = `trans_valid`.
- `busy_o` = (`cnt` ≠ 0) OR `trans_valid`.
- `lsu_ready_wb_o` = 1 if `cnt` = 0, else `data_rvalid_i`.
- `lsu_ready_ex_o`:

| Condition | Value |
|---|---|
| `data_req_ex_i` = 0 | 1 |
| else `cnt` = 0 | `trans_valid` AND `data_gnt_i` |
| else `cnt` = 1 | `data_rvalid_i` AND `trans_valid` AND `data_gnt_i` |
| else (`cnt` = 2 or 3) | `data_rvalid_i` |

## Behaviour: WB control registers

Define `ctrl_update` = `lsu_ready_ex_o` AND `data_req_ex_i`. Note that with `cnt` = 2 or 3 it is true whenever there is a request and `data_rvalid_i` = 1, even though no new request is issued in that cycle.

All of these reset to 0, load on a clock edge when `ctrl_update` = 1, and otherwise hold:

| Register | Loaded from |
|---|---|
| `data_type_q` [1:0] | `data_type_ex_i` |
| `rdata_offset_q` [1:0] | `off` (`addr[1:0]`, before any word alignment) |
| `data_sign_ext_q` [1:0] | `data_sign_ext_ex_i` |
| `data_we_q` | `data_we_ex_i` |
| `data_load_event_q` | `data_load_event_ex_i` |

## Behaviour: load data path

State `rdata_q` [31:0], reset 0. Let R = `data_rdata_i` and Q = `rdata_q`.

### Extended value `ext` (combinational, selected by registered controls)

**Word** (`data_type_q` = 00). `data_sign_ext_q` is ignored.

| `rdata_offset_q` | `ext` |
|---|---|
| 0 | R |
| 1 | {R[7:0], Q[31:8]} |
| 2 | {R[15:0], Q[31:16]} |
| 3 | {R[23:0], Q[31:24]} |

**Halfword** (`data_type_q` = 01). The 16-bit value H is:

| `rdata_offset_q` | H |
|---|---|
| 0 | R[15:0] |
| 1 | R[23:8] |
| 2 | R[31:16] |
| 3 | {R[7:0], Q[31:24]} |

**Byte** (`data_type_q` = 10 or 11). The 8-bit value B is byte number `rdata_offset_q` of R: R[7:0], R[15:8], R[23:16] or R[31:24]. Q is not used.

**Extension of H or B to 32 bits**, according to `data_sign_ext_q`:

| `data_sign_ext_q` | Upper bits |
|---|---|
| 00 | all zeros |
| 10 | all ones |
| 01 or 11 | copies of the MSB of H or B |

### `rdata_q` update
On a clock edge, `rdata_q` updates only if `data_rvalid_i` = 1 AND `data_we_q` = 0. `data_we_q` is the registered value before the edge. Otherwise it holds.

- If `data_misaligned_ex_i` = 1 OR `data_misaligned_o` = 1 (current cycle), it loads raw R.
- Else it loads `ext`, computed from the pre-edge registers and Q.

This update does not depend on `cnt` or `ctrl_update`.

### Output
`data_rdata_ex_o` = `ext` if `data_rvalid_i` = 1, else `rdata_q`. It is combinational, and `ext` applies on any rvalid, including for stores or when `cnt` = 0.

## Behaviour: load events (combinational)

- `p_elw_start_o` = `data_load_event_ex_i` AND `data_req_o`. Grant is not required.
- `p_elw_finish_o` = `data_load_event_q` AND `data_rvalid_i` AND NOT `data_misaligned_ex_i`.

## Timing

- The request path is fully combinational, with zero latency from the EX inputs to the OBI outputs. There is no request buffering or address-stability logic in this module.
- A response is expected at least one cycle after its grant. Load data is forwarded combinationally in the `data_rvalid_i` cycle and is also held in `rdata_q` from the next cycle (for loads).
- Control registers captured in an accepting cycle take effect from the next cycle. If a response arrives in the same cycle as a new acceptance (`cnt` = 1), that response is decoded with the **old** registers, and the new ones apply afterwards. `cnt` stays at 1.
- Misaligned sequence in normal operation:
  1. The first part is issued with `data_misaligned_o` = 1.
  2. The pipeline then raises `data_misaligned_ex_i` and presents the incremented address for the second part, which is sent word-aligned.
  3. The first response is stored raw in `rdata_q`.
  4. The second response is merged with it through `ext`.

## Corner cases

- During reset, all registers are 0 asynchronously. The combinational outputs still follow the inputs using that zero state. For example, `data_req_o` = `data_req_ex_i`, and `data_rdata_ex_o` is R if `data_rvalid_i` = 1 (word, offset 0), else 0.
- Spurious `data_rvalid_i` is not filtered anywhere: it decrements or wraps `cnt`, can update `rdata_q`, and drives the rdata output.
- `data_gnt_i` without `data_req_o` has no effect on `cnt`. `lsu_ready_ex_o` with `cnt` of 0 or 1 includes `trans_valid`.
- `data_err_i` and `data_err_pmp_i` influence nothing observable. The original's internal load and store error signals are unconnected.
- There are no registered outputs. Every output is combinational from inputs and state.

## Where it is used

The module is instantiated once, as `load_store_unit_i` in `design/cv32e40p_core.v` (module `cv32e40p_core`), with `PULP_OBI` passed through from the core.

| LSU port(s) | Connection in the core |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_ni` |
| `data_req_o`, `data_gnt_i`, `data_addr_o`, `data_err_pmp_i` | `data_req_pmp`, `data_gnt_pmp`, `data_addr_pmp`, `data_err_pmp` (the PMP path, or its bypass, to the core data bus) |
| `data_rvalid_i`, `data_rdata_i`, `data_we_o`, `data_be_o`, `data_wdata_o`, `data_atop_o` | the core's data bus signals of the same names |
| `data_err_i` | tied to 0 |
| `data_we_ex_i`, `data_atop_ex_i`, `data_type_ex_i`, `data_reg_offset_ex_i`, `data_load_event_ex_i`, `data_sign_ext_ex_i`, `data_req_ex_i`, `data_misaligned_ex_i` | `data_we_ex`, `data_atop_ex`, `data_type_ex`, `data_reg_offset_ex`, `data_load_event_ex`, `data_sign_ext_ex`, `data_req_ex`, `data_misaligned_ex` |
| `data_wdata_ex_i` | `alu_operand_c_ex` |
| `operand_a_ex_i`, `operand_b_ex_i`, `addr_useincr_ex_i` | `alu_operand_a_ex`, `alu_operand_b_ex`, `useincr_addr_ex` |
| `data_rdata_ex_o` | `lsu_rdata` |
| `data_misaligned_o` | `data_misaligned` |
| `p_elw_start_o`, `p_elw_finish_o` | `p_elw_start`, `p_elw_finish` |
| `lsu_ready_ex_o`, `lsu_ready_wb_o` | `lsu_ready_ex`, `lsu_ready_wb` (the latter also drives `wb_valid`) |
| `busy_o` | `lsu_busy` |

---

## Files

Edit: `cv32e40p_load_store_unit.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_load_store_unit`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `data_gnt_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_err_i` | in | 1 |  |
| `data_err_pmp_i` | in | 1 |  |
| `data_rdata_i` | in | 32 |  |
| `data_we_ex_i` | in | 1 |  |
| `data_type_ex_i` | in | 2 |  |
| `data_wdata_ex_i` | in | 32 |  |
| `data_reg_offset_ex_i` | in | 2 |  |
| `data_load_event_ex_i` | in | 1 |  |
| `data_sign_ext_ex_i` | in | 2 |  |
| `data_req_ex_i` | in | 1 |  |
| `operand_a_ex_i` | in | 32 |  |
| `operand_b_ex_i` | in | 32 |  |
| `addr_useincr_ex_i` | in | 1 |  |
| `data_misaligned_ex_i` | in | 1 |  |
| `data_atop_ex_i` | in | 6 |  |
| `data_req_o` | out | 1 | |
| `data_addr_o` | out | 32 | |
| `data_we_o` | out | 1 | |
| `data_be_o` | out | 4 | |
| `data_wdata_o` | out | 32 | |
| `data_rdata_ex_o` | out | 32 | |
| `data_misaligned_o` | out | 1 | |
| `data_atop_o` | out | 6 | |
| `p_elw_start_o` | out | 1 | |
| `p_elw_finish_o` | out | 1 | |
| `lsu_ready_ex_o` | out | 1 | |
| `lsu_ready_wb_o` | out | 1 | |
| `busy_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_load_store_unit.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
