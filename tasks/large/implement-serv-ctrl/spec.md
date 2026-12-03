# Implement `serv_ctrl` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_ctrl`, removed. `serv_ctrl.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_ctrl` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `RESET_STRATEGY = "MINI"`, `RESET_PC = 0`, `WITH_CSR = 1`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_ctrl` is the program-counter and control-flow datapath of the bit-serial SERV RISC-V core. It holds the instruction fetch address and updates it serially, W bits per enabled cycle, LSB first. The next value is the sequential address, a jump or branch target, or a trap/return address from the CSR path. It also produces the serial link or U-type result for `rd`, and the serial computed target address.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| RESET_STRATEGY | If not `"NONE"`, `i_rst` loads RESET_PC into `o_ibus_adr`. If `"NONE"`, `i_rst` does not affect the address, which instead has RESET_PC as its initial value. | `"MINI"` |
| RESET_PC | 32-bit reset address | 0 |
| WITH_CSR | Nonzero enables trap redirection through `i_trap` and `i_csr_pc`. If zero, both are ignored. | 1 |
| W | Serial datapath width (1 or 4). The description below is for W = 1. | 1 |
| B | W−1, the MSB index of serial buses | 0 |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk`, `i_rst` | Rising-edge clock; synchronous, active-high reset |
| State | `i_pc_en` | Advance the PC by one serial bit |
| | `i_cnt0`, `i_cnt1`, `i_cnt2` | The current bit position is 0, 1 or 2 |
| | `i_cnt12to31` | The current bit position is in 12..31 |
| Control | `i_jump` | Take the computed target as the next PC |
| | `i_jal_or_jalr` | Put the sequential (link) address on `o_rd` |
| | `i_utype` | U-type operation (LUI/AUIPC): selects the immediate as offset and puts the target on `o_rd` |
| | `i_pc_rel` | Include the current PC in the target sum |
| | `i_trap` | Take the next PC from `i_csr_pc` |
| | `i_iscomp` | The instruction is compressed: increment is 2 instead of 4 |
| Data | `i_imm` | Serial immediate |
| | `i_buf` | Serial offset or address from the buffer register |
| | `i_csr_pc` | Serial trap or return address |
| Outputs | `o_rd` | Serial `rd` contribution |
| | `o_bad_pc` | Serial computed target |
| | `o_ibus_adr` | 32-bit instruction fetch address |

## Behaviour and timing contract

All inputs are independent. Nothing assumes that the position flags are one-hot or arrive in order.

### Per-cycle operand bits
- **Current PC bit:** `o_ibus_adr[0]` in this cycle.
- **Increment bit:** `i_cnt1` if `i_iscomp` is 1, otherwise `i_cnt2`.
- **Target operand A:** `o_ibus_adr[0]` if `i_pc_rel` is 1, otherwise 0.
- **Target operand C:** if `i_utype` is 1, `i_imm AND i_cnt12to31`; otherwise `i_buf`.

### Serial additions
Two independent unsigned additions are performed, LSB first:
- **Sequential sum P:** current PC bit + increment bit.
- **Raw target sum T:** operand A + operand C.

For a given cycle t, the addition covers the unbroken run of cycles immediately before t in which `i_pc_en` was 1, followed by cycle t itself (whatever `i_pc_en` is in t). The k-th cycle of that span supplies bit k of each operand, using the port values in that cycle. P (or T) in cycle t is the most significant of these positions in the binary sum of the two operand numbers.

Consequences:
- If `i_pc_en` was 0 in the previous cycle, there is no carry in, and the sum bit is the XOR of the two current operand bits.
- If it was 1, the carry from the previous cycle's addition is added. This also applies when `i_pc_en` is 0 now.
- A carry never survives a cycle with `i_pc_en` = 0.
- Neither `i_cnt0` nor `i_rst` restarts or clears a carry.
- Back-to-back runs with no disabled cycle between them chain their carries, including past 32 bits.

The **aligned target** is T AND NOT `i_cnt0`. This masking affects only the visible bit. Carry propagation uses the unmasked operands, so a carry generated in a `i_cnt0` cycle still propagates.

### Outputs
- **`o_bad_pc`** (combinational, same cycle): the aligned target. It is driven in every cycle, whatever `i_jump`, `i_trap` or `i_pc_en` are.
- **`o_rd`** (combinational): (`i_utype` AND aligned target) OR (`i_jal_or_jalr` AND P). If both controls are 1, the two bits are ORed. If both are 0, the output is 0. P is not masked by `i_cnt0`.
- **`o_ibus_adr`** (registered, changes only at a rising edge):
  - If `i_rst` = 1, it becomes RESET_PC, regardless of `i_pc_en`.
  - Otherwise, if `i_pc_en` = 1, it shifts right by one: new bits [30:0] are old bits [31:1], and new bit 31 is the next-PC bit.
  - Otherwise it holds.

### Next-PC bit, in priority order

| Condition | Bit entering `o_ibus_adr[31]` |
|---|---|
| `i_trap` = 1 (WITH_CSR nonzero) | `i_csr_pc` AND NOT (`i_cnt0` OR `i_cnt1`) |
| else `i_jump` = 1 | aligned target |
| else | P |

After 32 consecutive enabled cycles, `o_ibus_adr` holds the 32 inserted bits, with the first one in bit 0.

There are no handshakes, stalls beyond `i_pc_en` = 0, or flush inputs. Reset does not force `o_rd` or `o_bad_pc`; they keep following the rules above, using the current `o_ibus_adr[0]`. Before the first reset edge, state is undefined for the graded configuration.

## Corner cases
- `i_trap` overrides `i_jump`. It has no direct effect on `o_rd` or `o_bad_pc`.
- Trap addresses have both low positions cleared (as flagged by `i_cnt0`/`i_cnt1`). Jump targets have only the `i_cnt0` position cleared.
- With `i_utype` = 1, `i_buf` is ignored. With `i_utype` = 0, `i_imm` and `i_cnt12to31` are ignored.
- Multiple position flags may be high together; each rule applies independently.
- During a reset cycle with `i_pc_en` = 1, both additions still generate carries into the next cycle, using the `o_ibus_adr[0]` value present before that edge.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it once, passing RESET_PC, RESET_STRATEGY, WITH_CSR and W.

| Port | Connected in `serv_top` to |
|---|---|
| `i_pc_en` | `ctrl_pc_en` |
| `i_cnt0`, `i_cnt1`, `i_cnt2`, `i_cnt12to31` | `cnt0`, `cnt1`, `cnt2`, `cnt12to31` |
| `i_jump`, `i_jal_or_jalr`, `i_utype`, `i_pc_rel`, `i_iscomp` | `jump`, `jal_or_jalr`, `utype`, `pc_rel`, `iscomp` |
| `i_trap` | `trap OR mret` |
| `i_imm`, `i_buf`, `i_csr_pc` | `imm`, `bufreg_q`, `csr_pc` |
| `o_rd`, `o_bad_pc`, `o_ibus_adr` (outputs) | `ctrl_rd`, `bad_pc`, `wb_ibus_adr` |

---

## Files

Edit: `serv_ctrl.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_ctrl`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_pc_en` | in | 1 |  |
| `i_cnt12to31` | in | 1 |  |
| `i_cnt0` | in | 1 |  |
| `i_cnt1` | in | 1 |  |
| `i_cnt2` | in | 1 |  |
| `i_jump` | in | 1 |  |
| `i_jal_or_jalr` | in | 1 |  |
| `i_utype` | in | 1 |  |
| `i_pc_rel` | in | 1 |  |
| `i_trap` | in | 1 |  |
| `i_iscomp` | in | 1 |  |
| `i_imm` | in | 1 |  |
| `i_buf` | in | 1 |  |
| `i_csr_pc` | in | 1 |  |
| `o_rd` | out | 1 | |
| `o_bad_pc` | out | 1 | |
| `o_ibus_adr` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_ctrl.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
