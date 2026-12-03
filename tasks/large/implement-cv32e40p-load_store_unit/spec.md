# Implement `cv32e40p_load_store_unit` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_load_store_unit`, removed. `cv32e40p_load_store_unit.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_load_store_unit` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `PULP_OBI = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_load_store_unit` is the data-memory interface of the core. It turns load/store requests from the EX stage into OBI-style memory transactions: it computes the address, byte enables and rotated write data, and detects accesses that cross a word boundary. It also aligns and extends returned load data, reassembling split accesses, and provides stall, busy and load-event signals. At most two transactions may be outstanding.

## Parameters

- `PULP_OBI` (default 0): selects legacy request-issue behaviour when nonzero. Only `PULP_OBI = 0` is graded, and this specification describes only that value.

## Ports

- **Clock/reset:** `clk` (rising edge); `rst_n` (asynchronous, active low).
- **Memory request:** `data_req_o`, `data_gnt_i`, `data_addr_o`, `data_we_o` (1 = store), `data_be_o`, `data_wdata_o`, `data_atop_o`.
- **Memory response:** `data_rvalid_i`, `data_rdata_i`, `data_err_i` (bus error), `data_err_pmp_i` (PMP error).
- **EX-stage command:** `data_req_ex_i`, `data_we_ex_i`, `data_type_ex_i` (size), `data_wdata_ex_i`, `data_reg_offset_ex_i` (byte position of the store data within its register), `data_sign_ext_ex_i`, `data_load_event_ex_i`, `data_atop_ex_i`.
- **Address:** `operand_a_ex_i`, `operand_b_ex_i`, `addr_useincr_ex_i`.
- **Misalignment:** `data_misaligned_o` (this access needs a second transaction); `data_misaligned_ex_i` (the current command is that second part).
- **Results/status:** `data_rdata_ex_o`, `lsu_ready_ex_o`, `lsu_ready_wb_o`, `busy_o`, `p_elw_start_o`, `p_elw_finish_o`.

## Behaviour and timing contract, at the ports

### Address phase (combinational, zero latency)

Let A = `operand_a_ex_i + operand_b_ex_i` (modulo 2^32) if `addr_useincr_ex_i` is 1, otherwise `operand_a_ex_i`.

- `data_addr_o` = {A[31:2], 2'b00} if `data_misaligned_ex_i` is 1, otherwise A. The module never adds 4 itself.
- `data_we_o` = `data_we_ex_i`; `data_atop_o` = `data_atop_ex_i`.
- `data_be_o` and `data_wdata_o` are defined under Port encodings.
- All of these are driven from current inputs even when there is no request. They are never held or zeroed.

### Outstanding transactions

Define the outstanding count N as follows. It is the number of rising edges since reset with `data_req_o && data_gnt_i`, minus the number of rising edges since reset with `data_rvalid_i`, taken **modulo 4**. Both events on one edge cancel. There is no saturation or filtering. A `data_rvalid_i` with N = 0 (a protocol violation, but exercised by random test) makes N = 3. `data_gnt_i` without `data_req_o` counts nothing.

- `data_req_o` = `data_req_ex_i` AND N < 2. It does not depend on `data_rvalid_i` or `data_gnt_i`.
- `lsu_ready_ex_o`:

| Condition | Value |
|---|---|
| `data_req_ex_i` = 0 | 1 |
| otherwise, N = 0 | `data_gnt_i` |
| otherwise, N = 1 | `data_rvalid_i && data_gnt_i` |
| otherwise, N = 2 or 3 | `data_rvalid_i` |

- `lsu_ready_wb_o` = 1 if N = 0, else `data_rvalid_i`.
- `busy_o` = (N ≠ 0) OR `data_req_o`.

There is no flush or kill input. A request that is not granted is not remembered.

### Captured access attributes

An **acceptance edge** is a rising edge, out of reset, with `data_req_ex_i && lsu_ready_ex_o`. This includes the N = 2/3 case with `data_rvalid_i`, even though `data_req_o` is 0 there.

The "accepted" type, sign-extension mode, write flag, load-event flag and byte offset k are the values of `data_type_ex_i`, `data_sign_ext_ex_i`, `data_we_ex_i`, `data_load_event_ex_i` and A[1:0] at the most recent acceptance edge. A[1:0] is taken before any word alignment. All are 0 after reset. They change only after the edge, so a response in the same cycle as a new acceptance still uses the previous values. There is only this one set: a newer acceptance replaces it regardless of N.

### Load data

Define the **formatted value** F as `data_rdata_i`, formatted according to the accepted type, offset and extension mode, using the **last-load word** L where bytes span two words (see below).

- `data_rdata_ex_o` = F (combinational) when `data_rvalid_i` is 1, otherwise L. This holds regardless of N or the write flag.
- L is 0 after reset. It changes only at a rising edge where `data_rvalid_i` is 1 and the accepted write flag (value before that edge) is 0.
  - If `data_misaligned_ex_i` or `data_misaligned_o` is 1 in that cycle, L becomes the raw `data_rdata_i`.
  - Otherwise L becomes F (computed with the previous L).

### Misalignment and load events

- `data_misaligned_o` (combinational) is 1 only if `data_req_ex_i` = 1, `data_misaligned_ex_i` = 0, and either (type 00 and A[1:0] ≠ 0) or (type 01 and A[1:0] = 3). It is independent of N and grant.
- `p_elw_start_o` = `data_load_event_ex_i && data_req_o`.
- `p_elw_finish_o` = accepted load-event flag AND `data_rvalid_i` AND NOT `data_misaligned_ex_i`.

### Reset

Reset immediately gives N = 0, L = 0 and all accepted attributes 0. Combinational outputs keep following inputs during reset:

- `data_req_o` = `data_req_ex_i`
- `lsu_ready_ex_o` = `!data_req_ex_i || data_gnt_i`
- `lsu_ready_wb_o` = 1
- `busy_o` = `data_req_ex_i`
- `data_rdata_ex_o` = `data_rvalid_i ? data_rdata_i : 0`
- `p_elw_finish_o` = 0

## Port encodings

**`data_type_ex_i`:** 0 = word, 1 = halfword, 2 or 3 = byte.

**`data_be_o`** (4-bit binary, bit 0 = byte lane 0), by A[1:0]:

| Type, `data_misaligned_ex_i` | 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| word, 0 | 1111 | 1110 | 1100 | 1000 |
| word, 1 | 0000 | 0001 | 0011 | 0111 |
| half, 0 | 0011 | 0110 | 1100 | 1000 |
| half, 1 | 0001 | 0001 | 0001 | 0001 |
| byte, either | 0001 | 0010 | 0100 | 1000 |

**`data_wdata_o`:** `data_wdata_ex_i` rotated **left** by 8·s bits, where s = (A[1:0] − `data_reg_offset_ex_i`) mod 4. It applies to all types, loads and stores alike.

**F, with R = `data_rdata_i`:**

| k | word | half (16-bit field) | byte (8-bit field) |
|---|---|---|---|
| 0 | R | R[15:0] | R[7:0] |
| 1 | {R[7:0], L[31:8]} | R[23:8] | R[15:8] |
| 2 | {R[15:0], L[31:16]} | R[31:16] | R[23:16] |
| 3 | {R[23:0], L[31:24]} | {R[7:0], L[31:24]} | R[31:24] |

**Extension of half and byte fields to 32 bits (accepted `data_sign_ext_ex_i`):** 0 = fill upper bits with zeros; 2 = fill with ones; 1 or 3 = replicate the field's MSB. Words are not extended.

**`data_atop_ex_i`:** opaque 6-bit atomic code, passed through unchanged.

## Corner cases

- `data_err_i` and `data_err_pmp_i` affect no output.
- With N = 2 or 3, `data_gnt_i` has no effect on N or `lsu_ready_ex_o`.
- N = 3 is reachable only through spurious responses. Further responses decrement it normally (3 → 2).
- With N = 1, a response without a grant leaves `lsu_ready_ex_o` = 0 and takes N to 0. A grant without a response also leaves it 0, but the transaction is still counted (N becomes 2), and no acceptance occurs.
- Likewise, with N = 0 a grant is both a counted transaction and an acceptance.
- Store responses never change L, but `data_rdata_ex_o` still shows F during them.

## Where it is used

It is instantiated once, in `design/cv32e40p_core.v` (module `cv32e40p_core`).

- The EX-stage command inputs come from the ID/EX pipeline. `data_wdata_ex_i` is ALU operand C, and the address operands are ALU operands A and B.
- `data_req_o`, `data_gnt_i`, `data_addr_o` and `data_err_pmp_i` connect through the PMP-side signals.
- `data_rvalid_i` and `data_rdata_i` come from the core's data bus.
- `data_err_i` is tied to 0.
- `lsu_ready_wb_o` serves as the writeback-valid signal.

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
