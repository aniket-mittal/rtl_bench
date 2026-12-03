# Implement `cv32e40p_aligner` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_aligner`, removed. `cv32e40p_aligner.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_aligner` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`).

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_aligner` sits in the instruction-fetch path. It receives 32-bit, word-aligned fetch words, which may contain any mix of 16-bit (compressed) and 32-bit instructions. It presents one instruction at a time, together with its address, and handles instructions that straddle two words, branches to either halfword, and hardware-loop PC redirects.

## Parameters

None.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst_n` | Rising-edge clock; asynchronous active-low reset |
| Fetch side | `fetch_valid_i` | `fetch_rdata_i` is valid |
| | `fetch_rdata_i` | Fetch word; bits [15:0] are at the lower address |
| | `aligner_ready_o` | 0 asks the fetch side not to discard the current word |
| Consumer side | `if_valid_i` | The IF stage can advance |
| | `instr_aligned_o` | Realigned instruction |
| | `instr_valid_o` | Instruction output is valid |
| | `pc_o` | Address of the current instruction |
| Redirects | `branch_i`, `branch_addr_i` | Branch/jump and its target |
| | `hwlp_update_pc_i`, `hwlp_addr_i` | Hardware-loop redirect request and target |

## Port encodings

A halfword begins a 32-bit instruction when its two LSBs are `2'b11`. Values 0, 1 and 2 indicate a 16-bit instruction. No other decoding or legality check is performed.

## Behaviour and timing contract

`pc_o` changes only at clock edges (or on reset). `instr_aligned_o`, `instr_valid_o` and `aligner_ready_o` are combinational functions of the current inputs and past history, with zero latency. `branch_i`, `if_valid_i` and the `hwlp_*` inputs have no same-cycle effect on any output.

An **advancing edge** is a rising edge, out of reset, at which the block moves on in the instruction stream. Let H be the value `fetch_rdata_i[31:16]` had at the most recent advancing edge of any kind, including branches (0 if none since reset).

### Stream situations

At any time exactly one of the following situations applies. It changes only at advancing edges.

**1. Instruction starts at the low half of the incoming word.** Applies after reset.
- `instr_aligned_o = fetch_rdata_i`, `instr_valid_o = fetch_valid_i`, `aligner_ready_o = 1`.
- Advances when `fetch_valid_i & if_valid_i`.
- If `fetch_rdata_i[1:0] == 3`: `pc_o` increases by 4 (but see hardware loop), and situation 1 follows.
- Otherwise: `pc_o` increases by 2, and situation 2 follows.

**2. Instruction starts in the previously received upper half H.**
- If `H[1:0] == 3`:
  - `instr_aligned_o = {fetch_rdata_i[15:0], H}`, `instr_valid_o = fetch_valid_i`, `aligner_ready_o = 1`.
  - Advances when `fetch_valid_i & if_valid_i`. `pc_o` increases by 4, and situation 2 follows.
- Otherwise:
  - `instr_aligned_o = {fetch_rdata_i[31:16], H}`, `instr_valid_o = 1`, `aligner_ready_o = !fetch_valid_i`.
  - Advances when `if_valid_i`, regardless of `fetch_valid_i`. `pc_o` increases by 2, and situation 3 follows.

**3. Immediately following a 16-bit instruction taken from H.**
- Let V be the value of `fetch_valid_i` at the advancing edge that led here.
- `instr_aligned_o = fetch_rdata_i`, `aligner_ready_o = 1`, `instr_valid_o = V | fetch_valid_i`.
- Advances when `instr_valid_o & if_valid_i`. So if V = 1, it can advance even with `fetch_valid_i = 0`.
- If `fetch_rdata_i[1:0] == 3`: `pc_o` increases by 4, and situation 1 follows.
- Otherwise: `pc_o` increases by 2, and situation 2 follows.

**4. After a branch to an upper halfword.**
- `aligner_ready_o = 1`. Advances when `fetch_valid_i & if_valid_i`.
- If `fetch_rdata_i[17:16] == 3`:
  - `instr_valid_o = 0` and `instr_aligned_o = fetch_rdata_i`.
  - On advancing, `pc_o` is unchanged, and situation 2 follows (H is this word's upper half).
- Otherwise:
  - `instr_valid_o = fetch_valid_i` and `instr_aligned_o = {fetch_rdata_i[31:16], fetch_rdata_i[31:16]}`.
  - On advancing, `pc_o` increases by 2, and situation 1 follows.

### Branch

Any edge with `branch_i = 1` is an advancing edge, whatever `fetch_valid_i` and `if_valid_i` are. It overrides everything above, including hardware-loop redirects:
- `pc_o` becomes `branch_addr_i`, all 32 bits unmodified.
- Situation 4 follows if `branch_addr_i[1] = 1`, otherwise situation 1.

In the branch cycle itself, the combinational outputs still reflect the current situation.

### Hardware-loop redirect

A redirect is honoured only at a non-branch advancing edge in situation 1 with `fetch_rdata_i[1:0] == 3`. The new `pc_o` is then chosen as follows:
1. If `hwlp_update_pc_i = 1` at that edge, it is the current `hwlp_addr_i`.
2. Otherwise, if `hwlp_update_pc_i` was 1 at any edge since the last advancing edge (or since reset), it is `hwlp_addr_i` from the most recent such edge.
3. Otherwise, it is `pc_o + 4`.

Situation 1 still follows, even if the target has bit 1 set.

Every advancing edge discards any remembered request, including edges where it was not honoured (other situations, 16-bit instructions, branches). A request that coincides with such an edge is lost. Remembered requests persist through any number of non-advancing cycles.

### Reset

While `rst_n = 0` (asynchronously), `pc_o = 0`, situation 1 applies, H = 0 and no redirect is remembered. The combinational outputs therefore equal `fetch_rdata_i`, `fetch_valid_i` and 1.

## Corner cases

- When `instr_valid_o = 0`, `instr_aligned_o` is not zeroed; it follows the formulas above.
- For 16-bit instructions, the upper 16 bits of `instr_aligned_o` are still exactly as specified.
- PC arithmetic is modulo 2^32. `pc_o[0]` can be set by a branch or redirect, and is preserved by +2/+4.
- The situation is determined by the history above, never by inspecting `pc_o[1]`.
- With no advancing edge, `pc_o`, H, V and the situation all hold.

## Where it is used

It is instantiated in `design/cv32e40p_if_stage.v` (module `cv32e40p_if_stage`) as `aligner_i`:

| Port | Connected to |
|---|---|
| `fetch_valid_i`, `fetch_rdata_i` | `fetch_valid`, `fetch_rdata` (instruction fetch/prefetch side) |
| `aligner_ready_o` | `aligner_ready` |
| `if_valid_i` | `if_valid` |
| `branch_i` | `branch_req` |
| `branch_addr_i` | `{branch_addr_n[31:1], 1'b0}` |
| `hwlp_update_pc_i`, `hwlp_addr_i` | `hwlp_jump_i`, `hwlp_target_i` |
| `pc_o` | `pc_if_o` |
| `instr_aligned_o` | `instr_aligned`, which feeds the compressed decoder |
| `instr_valid_o` | `instr_valid` |

Although the instantiation clears bit 0 of the branch address, the module itself must pass that bit through.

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
