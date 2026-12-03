# Implement `cv32e40p_prefetch_buffer` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_prefetch_buffer`, removed. `cv32e40p_prefetch_buffer.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_prefetch_buffer` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`).

Graded at parameter values: `PULP_OBI = 0`, `COREV_PULP = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_prefetch_buffer` is the instruction prefetcher of the fetch stage. It issues word-aligned, read-only requests on an OBI-like instruction bus. It fetches sequentially, redirects on branches and hardware-loop jumps, and delivers 32-bit words in order to the consumer. It buffers up to **2** words and discards stale responses after a redirect.

## Parameters

| Parameter | Meaning |
|---|---|
| `PULP_OBI` | 0: a new request does not need to wait for a response in the same cycle. Graded at 0. |
| `COREV_PULP` | 1: hardware-loop jumps (`hwlp_jump_i`/`hwlp_target_i`) are supported. Graded at 1. |

## Ports

- **Clock and reset:** `clk` (rising edge) and `rst_n` (asynchronous, active low).
- **Control:**
  - `req_i` enables fetching.
  - `branch_i` with `branch_addr_i` redirects and flushes.
  - `hwlp_jump_i` with `hwlp_target_i` is a hardware-loop redirect.
- **Consumer:** `fetch_valid_o`, `fetch_ready_i`, `fetch_rdata_o`.
- **Bus:** `instr_req_o`, `instr_gnt_i`, `instr_addr_o` (request); `instr_rvalid_i`, `instr_rdata_i` (response). `instr_err_i` and `instr_err_pmp_i` are **ignored**.
- **Status:** `busy_o`.

## Behaviour and timing contract, at the ports

The quantities below are defined from port history. All "current" values reflect events up to the previous rising edge. Inputs of the current cycle affect them only after the next edge.

### Request holding

A request is **held** in a cycle if, in the previous cycle, `instr_req_o`=1 and `instr_gnt_i`=0 (outside reset). While held:

- `instr_req_o`=1.
- `instr_addr_o` is unchanged, regardless of `req_i`, `branch_i` or `hwlp_jump_i`.
- No new request can be launched, including in the cycle where the grant finally arrives.

### Launching

The **want** condition is `req_i` AND (buffered words + outstanding count < 2). For this test, buffered words counts as 0 whenever `branch_i` or `hwlp_jump_i` is 1. The comparison does not wrap.

A **launch** is a cycle with no held request and want true. When not held, `instr_req_o` equals want, combinationally.

The **outstanding count** is a 2-bit, modulo-4 number. It gains 1 on each launch (at its first presented cycle, whether or not granted) and loses 1 on each cycle with `instr_rvalid_i`=1. Both together leave it unchanged. A response with count 0 wraps it to 3.

`busy_o` = (outstanding count ≠ 0) OR want. It uses want even while a request is held.

### Address

When not held, `instr_addr_o` is combinational, whether or not `instr_req_o` is 1. Bits [1:0] are always 0. By priority:

1. `branch_i`=1: `branch_addr_i` with bits [1:0] cleared.
2. Otherwise, `hwlp_jump_i`=1: `hwlp_target_i` with bits [1:0] cleared.
3. Otherwise, if a redirect (branch or hwlp) has occurred and no launch has happened in or since the cycle of the most recent redirect: that most recent redirect's aligned target.
4. Otherwise: the reference address + 4, modulo 2^32.

The reference address is the aligned address chosen by these rules at the most recent launch or redirect cycle. It is 0 after reset, so the first sequential address is 4.

A redirect during a held request leaves the bus address alone. Its target is used by the next launch.

### Fetch output

- `fetch_valid_o` = (buffered words > 0 OR `instr_rvalid_i`) AND NOT `branch_i` AND (discard allowance = 0). It is combinational. `hwlp_jump_i` does not mask it.
- `fetch_rdata_o` is the oldest buffered word if any exists, otherwise `instr_rdata_i` (combinationally, even when not valid). A response therefore reaches the consumer with zero latency when nothing is buffered.

### Buffering (in-order, capacity 2)

- A response word is **stored** if `instr_rvalid_i`=1, `branch_i`=0, the discard allowance is 0, and either words are already buffered or `fetch_ready_i`=0. With nothing buffered and `fetch_ready_i`=1, it is consumed directly.
- The oldest buffered word is **removed** whenever one exists and `fetch_ready_i`=1, even if `fetch_valid_o`=0.
- A word arriving when 2 are already buffered is lost, even if one is removed in the same cycle.
- Storing and removing with 1 buffered leaves 1, which is the new word.

Redirect effects on the buffer take effect after the edge, by priority:

1. `branch_i`: the buffer is emptied, and the incoming word is dropped.
2. `hwlp_jump_i` with words buffered and `fetch_ready_i`=1: emptied, and the incoming word is dropped.
3. `hwlp_jump_i` with words buffered and `fetch_ready_i`=0: only the oldest word survives. All others, including an incoming one, are dropped.
4. `hwlp_jump_i` with nothing buffered: normal storing rules apply.

### Discard allowance (stale responses; 2-bit, 0 after reset)

A hardware-loop jump is **deferred** if `hwlp_jump_i`=1, `branch_i`=0, nothing is buffered and `instr_rvalid_i`=0.

The new allowance after each edge is the first matching case:

1. `branch_i`, or a non-deferred `hwlp_jump_i`: the current outstanding count (excluding any launch this cycle), minus 1 if `instr_rvalid_i`=1 and that count is nonzero.
2. This cycle's response completes a pending deferred jump: (outstanding count during the most recent deferred-jump cycle − 1) modulo 4.
3. `instr_rvalid_i`=1 and allowance > 0: allowance − 1.
4. Otherwise unchanged. A deferred jump alone does not change it.

A deferred jump stays pending until the first later cycle with `instr_rvalid_i`=1, or until `branch_i` cancels it. A newer deferred jump replaces the saved value. The completing response is itself delivered or stored normally if the current allowance is 0. If that cycle also has a branch or hwlp jump, case 1 applies and the pending jump is finished.

### Reset

Reset clears the outstanding count, buffer, discard allowance, held request, pending redirect and pending deferred jump, and sets the reference address to 0. Outputs remain combinational during reset:

- `instr_req_o` = `req_i`, and `busy_o` = `req_i`.
- `instr_addr_o` follows the address rules (4 if there is no redirect).
- `fetch_valid_o` = `instr_rvalid_i` AND NOT `branch_i`.
- `fetch_rdata_o` = `instr_rdata_i`.

## Port encodings

There are no opcodes. Addresses are byte addresses and fetches are whole 32-bit words. Data passes through unmodified.

## Corner cases

- `branch_i` and `hwlp_jump_i` together: the branch wins for address, buffer and allowance.
- `branch_i` with `req_i`=0 still redirects and flushes. No new launch occurs.
- Back-to-back redirects: the latest target wins.
- Unsolicited responses are not filtered. They follow all the rules above, including count wrap.

## Where it is used

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`):

- `req_i` comes from the stage's `req_i`.
- `branch_i` is driven when `pc_set_i` is set, and `branch_addr_i` has bit 0 forced to 0.
- The `hwlp_*` inputs come straight from stage inputs.
- `fetch_ready_i` is asserted only when `fetch_valid_o`=1, there is no `pc_set_i`, `req_i` and `if_valid` are set, and the aligner is ready.
- Bus signals connect to the core's instruction interface, and `busy_o` drives `if_busy_o`.

The random test does not obey these usage restrictions.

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
