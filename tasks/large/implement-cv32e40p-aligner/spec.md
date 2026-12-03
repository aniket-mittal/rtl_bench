# Implement `cv32e40p_aligner` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_aligner`, removed. `cv32e40p_aligner.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_aligner` is used.

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## cv32e40p_aligner: specification

## Purpose

The aligner sits in the instruction fetch stage. It receives 32-bit, word-aligned fetch words and produces a stream of instructions, which may be 16-bit (compressed) or 32-bit and may start on either halfword of a word. It also:

- keeps the PC of the current instruction,
- stores the upper halfword of the previous word, so that instructions straddling two words can be reassembled,
- stalls the fetch side when the current word must not yet be consumed,
- handles branches/jumps, including targets that are only halfword aligned,
- handles hardware-loop PC redirection.

A halfword starts a 32-bit instruction when its two least significant bits are binary 11. Any other value (00, 01, 10) means a 16-bit instruction. No other decoding or legality checking is done.

## Parameters

None.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Clock, rising edge active. |
| | `rst_n` | Asynchronous, active-low reset. |
| Fetch side | `fetch_valid_i` | `fetch_rdata_i` holds a valid word. |
| | `fetch_rdata_i` | Fetched 32-bit word. |
| | `aligner_ready_o` | High when the aligner allows the current fetch word to be consumed. Low to hold it. |
| Pipeline | `if_valid_i` | The IF stage advances this cycle. |
| Instruction out | `instr_aligned_o` | Realigned instruction. For 16-bit instructions only the low 16 bits are meaningful to the consumer, but all 32 bits are exactly specified below. |
| | `instr_valid_o` | `instr_aligned_o` is valid. |
| | `pc_o` | PC register. |
| Control flow | `branch_i` | Branch/jump taken this cycle. |
| | `branch_addr_i` | Branch target. |
| | `hwlp_update_pc_i` | Hardware-loop jump request. |
| | `hwlp_addr_i` | Hardware-loop target. |

## State

All registers are reset asynchronously while `rst_n` is low.

| Register | Width | Reset | Content |
|---|---|---|---|
| `state` | FSM (3 bits in the original) | ALIGNED32 | Alignment state. |
| `pc_q` | 32 | 0 | PC, drives `pc_o` directly. |
| `r_instr_h` | 16 | 0 | Saved bits [31:16] of a fetch word. |
| `aligner_ready_q` | 1 | 0 | Saved value of `aligner_ready_o`. |
| `hwlp_addr_q` | 32 | 0 | Saved hardware-loop target. |
| `hwlp_update_pc_q` | 1 | 0 | A hardware-loop redirect is pending. |

The FSM has four states: ALIGNED32, MISALIGNED32, MISALIGNED16 and BRANCH_MISALIGNED. The encoding is not visible at any output. Any unused encoding behaves as the defaults below (including the branch override) and does not otherwise leave its state.

### Register update rule

An internal combinational signal `update_state` (defined below) controls the updates. At each rising clock edge out of reset:

1. **If `update_state` is 1:**
   - `pc_q` takes `pc_n`.
   - `state` takes `next_state`.
   - `r_instr_h` takes `fetch_rdata_i[31:16]`.
   - `aligner_ready_q` takes the current `aligner_ready_o`.
   - `hwlp_update_pc_q` is cleared.
   - `hwlp_addr_q` holds, even if `hwlp_update_pc_i` is 1.
2. **Else if `hwlp_update_pc_i` is 1:**
   - `hwlp_addr_q` takes `hwlp_addr_i`.
   - `hwlp_update_pc_q` is set.
   - All other registers hold.
3. **Else** everything holds.

## Combinational behaviour

`pc_o` is the registered `pc_q`. `instr_aligned_o`, `instr_valid_o` and `aligner_ready_o` are combinational functions of the current state, registers and inputs. All PC additions wrap modulo 2^32.

Defaults, used unless a state overrides them:

- `instr_valid_o` = `fetch_valid_i`
- `instr_aligned_o` = `fetch_rdata_i`
- `aligner_ready_o` = 1
- `update_state` = 0
- `pc_n` = `pc_q`
- `next_state` = `state`

In the tables below, {H, L} means a 32-bit value with H in bits [31:16] and L in bits [15:0].

### ALIGNED32 (instruction starts at bit 0 of the current word)

For both cases: `instr_aligned_o` = `fetch_rdata_i`, `instr_valid_o` = `fetch_valid_i`, `aligner_ready_o` = 1, `update_state` = `fetch_valid_i` AND `if_valid_i`.

| Condition | `next_state` | `pc_n` |
|---|---|---|
| `fetch_rdata_i[1:0]` = 11 | ALIGNED32 | `hwlp_addr_i` if `hwlp_update_pc_i`; otherwise `hwlp_addr_q` if `hwlp_update_pc_q`; otherwise `pc_q` + 4 |
| otherwise | MISALIGNED32 | `pc_q` + 2 |

The hardware-loop target is used **only** in the 32-bit case of this state. In every other case and state it does not affect `pc_n`. An update there still clears any pending flag.

### MISALIGNED32 (instruction starts in the saved upper halfword)

The case is selected by `r_instr_h[1:0]`, not by the incoming data.

| | `r_instr_h[1:0]` = 11 (32-bit, straddling) | otherwise (16-bit, entirely saved) |
|---|---|---|
| `instr_aligned_o` | {`fetch_rdata_i[15:0]`, `r_instr_h`} | {`fetch_rdata_i[31:16]`, `r_instr_h`} |
| `instr_valid_o` | `fetch_valid_i` | 1 |
| `aligner_ready_o` | 1 | NOT `fetch_valid_i` |
| `update_state` | `fetch_valid_i` AND `if_valid_i` | `if_valid_i` |
| `next_state` | MISALIGNED32 | MISALIGNED16 |
| `pc_n` | `pc_q` + 4 | `pc_q` + 2 |

### MISALIGNED16 (previous instruction was a 16-bit upper half; the next starts at bit 0)

Let `go` = (NOT `aligner_ready_q`) OR `fetch_valid_i`.

- `instr_valid_o` = `go`
- `instr_aligned_o` = `fetch_rdata_i`
- `aligner_ready_o` = 1
- `update_state` = `go` AND `if_valid_i`
- If `fetch_rdata_i[1:0]` = 11: `next_state` = ALIGNED32 and `pc_n` = `pc_q` + 4.
- Otherwise: `next_state` = MISALIGNED32 and `pc_n` = `pc_q` + 2.

### BRANCH_MISALIGNED (after a branch to a target with bit 1 set; the target is the upper halfword)

For both cases: `aligner_ready_o` = 1, `update_state` = `fetch_valid_i` AND `if_valid_i`.

| | `fetch_rdata_i[17:16]` = 11 | otherwise |
|---|---|---|
| `instr_valid_o` | 0 | `fetch_valid_i` |
| `instr_aligned_o` | `fetch_rdata_i` | {`fetch_rdata_i[31:16]`, `fetch_rdata_i[31:16]`} |
| `next_state` | MISALIGNED32 | ALIGNED32 |
| `pc_n` | `pc_q` (unchanged) | `pc_q` + 2 |

In the first case the update only saves the upper halfword. The instruction is emitted from MISALIGNED32 once the next word arrives.

### Branch override (highest priority, applies in every state)

When `branch_i` = 1, after the state logic:

- `update_state` = 1, regardless of `fetch_valid_i` and `if_valid_i`.
- `pc_n` = `branch_addr_i`, all 32 bits unmodified. This overrides any hardware-loop target.
- `next_state` = BRANCH_MISALIGNED if `branch_addr_i[1]` = 1, else ALIGNED32.

`instr_valid_o`, `instr_aligned_o` and `aligner_ready_o` are **not** changed by `branch_i`. They still reflect the current state. The normal update rule also applies, so `r_instr_h` and `aligner_ready_q` are loaded and `hwlp_update_pc_q` is cleared.

## Timing

- `instr_aligned_o`, `instr_valid_o` and `aligner_ready_o` respond to inputs in the same cycle. New PC and state appear the cycle after `update_state`.
- `aligner_ready_o` does not depend on `if_valid_i`.
- In the 16-bit case of MISALIGNED32 with `fetch_valid_i` = 1, `aligner_ready_o` is low, so the fetch side holds the word. If `if_valid_i` = 1, the next cycle is MISALIGNED16 with `aligner_ready_q` = 0. `instr_valid_o` is then 1 even if `fetch_valid_i` = 0, and the update needs only `if_valid_i`.
- If instead `fetch_valid_i` was 0 in that MISALIGNED32 cycle, `aligner_ready_q` becomes 1. MISALIGNED16 then waits for `fetch_valid_i`.
- A hardware-loop request arriving in a cycle without an update is remembered until the next update. A later request without an update overwrites the saved address.

## Corner cases

- While reset is asserted, registers are at their reset values, and the combinational outputs still follow the ALIGNED32 equations on the live inputs. `pc_o` is 0.
- `branch_addr_i[0]` is stored into the PC as given. Only bit 1 selects the next state.
- With `hwlp_update_pc_i` = 1 and `update_state` = 1 in the same cycle, nothing is saved. The live target matters only if this is the ALIGNED32 32-bit case without a branch.
- A live `hwlp_update_pc_i` takes priority over a pending saved target.
- The original has a simulation-only assertion that a new request never coincides with a pending one. It is not part of the required behaviour, and random inputs may violate it; follow the rules above.

## Submodules

None.

## Where it is used

`design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`) instantiates it as `aligner_i`:

| Port | Connected to |
|---|---|
| `clk`, `rst_n` | `clk`, `rst_n` |
| `fetch_valid_i` | `fetch_valid` |
| `fetch_rdata_i` | `fetch_rdata` |
| `aligner_ready_o` | `aligner_ready` |
| `if_valid_i` | `if_valid` |
| `instr_aligned_o` | `instr_aligned`, which feeds `instr_i` of `cv32e40p_compressed_decoder` |
| `instr_valid_o` | `instr_valid` |
| `branch_addr_i` | {`branch_addr_n[31:1]`, 0}, so bit 0 is always zero there |
| `branch_i` | `branch_req` |
| `hwlp_addr_i` | `hwlp_target_i` |
| `hwlp_update_pc_i` | `hwlp_jump_i` |
| `pc_o` | `pc_if_o` |

---

## Files

Edit: `cv32e40p_aligner.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_aligner`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `fetch_valid_i` | in | 1 |  |
| `if_valid_i` | in | 1 |  |
| `fetch_rdata_i` | in | 32 |  |
| `branch_addr_i` | in | 32 |  |
| `branch_i` | in | 1 |  |
| `hwlp_addr_i` | in | 32 |  |
| `hwlp_update_pc_i` | in | 1 |  |
| `aligner_ready_o` | out | 1 | |
| `instr_aligned_o` | out | 32 | |
| `instr_valid_o` | out | 1 | |
| `pc_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
