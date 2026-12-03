# Implement `serv_ctrl` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_ctrl`, removed. `serv_ctrl.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_ctrl` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `RESET_STRATEGY = "MINI"`, `RESET_PC = 0`, `WITH_CSR = 1`, `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Specification: `serv_ctrl`

### Purpose

`serv_ctrl` is the program-counter and control-flow unit of the bit-serial SERV RISC-V core. It holds the 32-bit instruction address and updates it serially, LSB first, W bits per enabled clock. While doing so it computes:

- the sequential next PC (PC+4, or PC+2 for compressed instructions),
- a PC-relative or absolute target (branch, jump, LUI/AUIPC),
- the choice of next PC (sequential, jump target, or trap/return address from the CSR path),
- the serial register-writeback data for JAL/JALR/LUI/AUIPC.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `RESET_STRATEGY` | If `"NONE"`, the PC has no reset and only gets an initial (power-up) value of `RESET_PC`. Any other string means the PC is synchronously reset by `i_rst`. | `"MINI"` |
| `RESET_PC` | 32-bit reset or initial PC value | 0 |
| `WITH_CSR` | If non-zero, the trap/CSR next-PC path exists. If zero, `i_trap` and `i_csr_pc` are ignored. | 1 |
| `W` | Datapath width in bits per cycle (1 or 4) | 1 |
| `B` | W−1, the MSB index of the data ports | 0 |

### Ports

**Clock and reset**
- `clk`: clock; all state updates on the rising edge.
- `i_rst`: synchronous, active-high reset.

**State (sequencing)**
- `i_pc_en`: the PC shifts and the adders are active this cycle.
- `i_cnt12to31`: the current serial position is in bits 12..31.
- `i_cnt0`, `i_cnt1`, `i_cnt2`: the current serial position is bit 0, 1 or 2.

**Control**
- `i_jump`: the next PC is the computed target.
- `i_jal_or_jalr`: write the sequential next PC to rd.
- `i_utype`: LUI/AUIPC-type instruction. It selects the upper immediate as an adder operand and writes the adder result to rd.
- `i_pc_rel`: the current PC is an operand of the target adder.
- `i_trap`: the next PC comes from `i_csr_pc` (trap entry or return).
- `i_iscomp`: the current instruction is compressed, so the increment is 2 instead of 4.

**Data (serial, W bits)**
- `i_imm`: immediate bit.
- `i_buf`: bit from the buffer register (precomputed offset/address).
- `i_csr_pc`: trap vector or return PC bit from the CSR path.
- `o_rd` (output): writeback data bit.
- `o_bad_pc` (output): target-adder result with bit 0 of the address cleared.

**External**
- `o_ibus_adr` (output, registered, 32 bits): the current PC, used as the instruction bus address.

The inputs are independent. No one-hot or mutual-exclusion assumption may be made about the `i_cnt*` or control signals; the formulas below apply to every combination.

### State

There are three registers.

| Register (suggested name) | Width | Reset |
|---|---|---|
| `o_ibus_adr` | 32 | loaded with `RESET_PC` by `i_rst` |
| `pc_plus_4_cy_r`: carry of the increment adder | 1 | none (not affected by `i_rst`) |
| `pc_plus_offset_cy_r`: carry of the target adder | 1 | none (not affected by `i_rst`) |

### Combinational behaviour (W = 1)

Let `pc` = `o_ibus_adr[0]`, the LSB of the current PC register.

**Increment adder**
- The increment bit `inc` is `i_cnt1` if `i_iscomp` is 1, otherwise `i_cnt2`.
- The 2-bit sum {c4, s4} = `pc` + `inc` + `pc_plus_4_cy_r`. s4 is the sequential next-PC bit and c4 is the carry out.

**Target adder**
- Operand A = `i_pc_rel` AND `pc`.
- Operand B = if `i_utype`, then (`i_imm` AND `i_cnt12to31`); otherwise `i_buf`.
- The 2-bit sum {co, so} = A + B + `pc_plus_offset_cy_r`.
- The aligned result `tgt` = `so` AND NOT `i_cnt0`. This masking affects only the result bit. The carry `co` is computed from the unmasked addition.

**Outputs**
- `o_bad_pc` = `tgt`, always.
- `o_rd` = (`i_utype` AND `tgt`) OR (`i_jal_or_jalr` AND s4). If both controls are 1, the two terms are ORed. If both are 0, the output is 0.
- Neither output is gated by `i_pc_en` or `i_rst`.

**Next-PC bit** (internal), in priority order when `WITH_CSR` is non-zero:
1. If `i_trap`: `i_csr_pc` AND NOT (`i_cnt0` OR `i_cnt1`). This forces the two low address bits to zero.
2. Else if `i_jump`: `tgt`.
3. Else: s4.

When `WITH_CSR` is 0, rule 1 is absent.

### Sequential behaviour (rising edge of `clk`)

**Carry registers.** Both update on every clock edge, unconditionally:
- `pc_plus_4_cy_r` takes `i_pc_en` AND c4.
- `pc_plus_offset_cy_r` takes `i_pc_en` AND co.

So any cycle with `i_pc_en` = 0 clears both carries on the next edge. `i_rst` has no direct effect on them: with `i_pc_en` = 1 during reset they still capture the adder carries, computed from the pre-edge PC and carry values.

**PC register**, with a reset strategy other than `"NONE"`:
1. If `i_rst`, load all 32 bits with `RESET_PC`, regardless of `i_pc_en`.
2. Else if `i_pc_en`, shift right by W: the new value is {next-PC bit(s), old `o_ibus_adr[31:W]`}. The new bits enter at the MSB end.
3. Else hold.

With `RESET_STRATEGY` = `"NONE"`, `i_rst` is ignored, the shift happens whenever `i_pc_en` is 1, and the register has an initial value of `RESET_PC`.

### Timing

- `o_rd` and `o_bad_pc` are combinational, with zero latency from the inputs, the current PC LSB and the carry registers.
- `o_ibus_adr` changes only on a clock edge. It shows `RESET_PC` in the cycle after `i_rst` is sampled high.
- A full PC update takes 32 enabled cycles (for W = 1). After them, the register holds the 32 next-PC bits in their natural positions.
- Pausing `i_pc_en` midway holds the PC but loses both carries.
- There are no handshakes and no explicit state machine.

### Other widths (not graded at W = 1, for completeness)

For W = 4:
- The increment operand is the 4-bit value 2 (if `i_iscomp`) or 4 (otherwise) when `i_cnt0` OR `i_cnt1`, and 0 otherwise. `i_cnt2` is unused.
- Both adders are 4 bits wide, with the registered carry added at bit 0 and the carry out taken from bit 3.
- `i_pc_rel`, `i_utype`, `i_jal_or_jalr` and `i_cnt12to31` apply to all 4 bits.
- Only bit 0 of the target result is masked by `i_cnt0`.
- The trap path ANDs `i_csr_pc` with binary 1100 when `i_cnt0` OR `i_cnt1`, and with 1111 otherwise.

The width-dependent logic (the increment operand and the CSR next-PC selection) should be chosen with generate blocks on `W`.

### Corner cases

- `i_cnt0` masks `tgt`, and therefore also `o_bad_pc`, the `i_utype` part of `o_rd` and a jump's next-PC bit. It does not mask s4.
- With `i_utype` = 1, `i_buf` is ignored. With `i_utype` = 0, `i_imm` and `i_cnt12to31` are ignored.
- With `i_pc_rel` = 0, the target is operand B plus the stored carry.
- `i_trap` overrides `i_jump`, but does not alter `o_rd` or `o_bad_pc`.
- If `i_cnt1` and `i_cnt2` are both high, only the one selected by `i_iscomp` is added.

### Submodules

None. The module is self-contained.

### Where it is used

It is instantiated once, as `ctrl`, in `design/serv_top.v` (module `serv_top`). `RESET_PC`, `RESET_STRATEGY`, `WITH_CSR` and `W` are passed through from the top level, and `B` is left at its default.

| Port | Connected to in `serv_top` |
|---|---|
| `clk`, `i_rst` | `clk`, `i_rst` |
| `i_pc_en` | `ctrl_pc_en` |
| `i_cnt12to31`, `i_cnt0`, `i_cnt1`, `i_cnt2` | `cnt12to31`, `cnt0`, `cnt1`, `cnt2` |
| `i_jump`, `i_jal_or_jalr`, `i_utype`, `i_pc_rel` | `jump`, `jal_or_jalr`, `utype`, `pc_rel` |
| `i_trap` | `trap` OR `mret` |
| `i_iscomp` | `iscomp` |
| `i_imm`, `i_buf`, `i_csr_pc` | `imm`, `bufreg_q`, `csr_pc` |
| `o_rd`, `o_bad_pc` | `ctrl_rd`, `bad_pc` |
| `o_ibus_adr` | `wb_ibus_adr` (instruction bus address) |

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
