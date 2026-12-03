# Implement `serv_bufreg2` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_bufreg2`, removed. `serv_bufreg2.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_bufreg2` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_bufreg2` is the second data buffer of the bit-serial SERV core. It selects the ALU's second operand and holds a 32-bit word, visible on `o_dat`, that serves three purposes:

- **Stores:** operand bits are streamed in serially to form the bus write data.
- **Loads:** bus read data is captured in parallel and then read out serially, with byte-lane selection.
- **Shifts:** the shift amount is captured and then counted down to signal completion.

## Parameters

| Name | Meaning |
|---|---|
| `W` | Serial datapath width. This specification and the grading use `W` = 1. |
| `B` | Derived as `W`-1 (0 here). Do not override. |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock | `i_clk` | All state changes occur on the rising edge. There is no reset port. |
| State | `i_en` | Serial cycle enable |
| | `i_init` | Initialization (first) pass of a two-pass instruction |
| | `i_cnt7` | Marks serial bit position 7 |
| | `i_cnt_done` | Marks the last serial bit |
| | `i_sh_right` | The shift is a right shift |
| | `i_lsb` | Byte offset (data address bits 1:0) |
| | `i_bytecnt` | Index of the byte currently being processed serially |
| | `o_sh_done` | Shift-count completion indication |
| Control | `i_op_b_sel` | Operand B source select |
| | `i_shift_op` | The current operation is a shift |
| Data | `i_rs2`, `i_imm` | Serial rs2 and immediate bits |
| | `o_op_b` | Selected serial operand B |
| | `o_q` | Serial read-out of the selected byte lane |
| External | `i_load`, `i_dat` | Parallel load strobe and 32-bit load data |
| | `o_dat` | Current 32-bit word |

## Behaviour and timing contract

### Combinational outputs

- `o_op_b` equals `i_rs2` when `i_op_b_sel` = 1, otherwise `i_imm`.
- `o_q` equals bit 8·`i_lsb` of `o_dat`: bit 0, 8, 16 or 24 for `i_lsb` = 0, 1, 2, 3. It does not depend on any enable.
- `o_sh_done` depends on the current inputs and current `o_dat`, as defined below.

`o_dat` changes only at a rising edge of `i_clk`.

### When a cycle is "counting"

A cycle is **counting** when `i_shift_op` = 1 and either:

- `i_init` = 0, or
- both `i_cnt_done` = 1 and `i_sh_right` = 1.

Counting does **not** depend on `i_en`.

### When a cycle is "streaming"

- With `i_shift_op` = 0: `i_en` = 1 and `i_lsb` + `i_bytecnt` < 4 (unsigned sum, no wrap). `i_init` is irrelevant.
- With `i_shift_op` = 1: `i_en` = 1, `i_init` = 1 and `i_bytecnt` = 0.

A cycle can be both counting and streaming (shift, init, enabled, byte 0, last bit, right shift).

### `o_sh_done`

- In a counting cycle, it is bit 5 of the 6-bit value (`o_dat[29:24]` − 1) mod 64. For example, it is 1 when that field is 0 (wrap to 63).
- In any other cycle, it equals `o_dat[30]`. This applies whether or not the cycle is streaming.

### Next value of `o_dat` (visible one cycle later)

**`i_load` = 1** has highest priority: `o_dat` becomes `i_dat`, all 32 bits, regardless of every other input. `o_sh_done` in that cycle still follows the rules above, using the old `o_dat`.

Otherwise, the new value depends on the cycle type:

| Counting | Streaming | New `o_dat[31]` | New `o_dat[30]` | New `o_dat[29:24]` | New `o_dat[23:0]` |
|---|---|---|---|---|---|
| no | no | hold | hold | hold | hold |
| no | yes | `o_op_b` | old bit 31 | old bits 30:25, subject to the clear below | old bits 24:1 |
| yes | no | `o_op_b` | old bit 31 | (old bits 29:24 − 1) mod 64 | hold |
| yes | yes | `o_op_b` | old bit 31 | (old bits 29:24 − 1) mod 64 | old bits 24:1 |

**Bit 29 clear:** on a streaming, non-counting edge with `i_shift_op` = 1 and `i_cnt7` = 1, new `o_dat[29]` is 0 instead of old `o_dat[30]`. This never affects `o_sh_done` in the same cycle. It never applies when `i_shift_op` = 0 or in a counting cycle.

### Reset, handshakes and initial value

There is no reset, so a core reset has no effect here; the inputs act normally during it. The power-up value of `o_dat` is unspecified until it has been loaded or shifted through. There are no stalls, flushes or internal handshakes. Back-to-back loads, streams and counts each take effect on every edge.

## Port encodings and resulting usage

| `i_lsb` | `i_bytecnt` values that stream (non-shift, `i_en` = 1) |
|---|---|
| 0 | 0, 1, 2, 3 |
| 1 | 0, 1, 2 |
| 2 | 0, 1 |
| 3 | 0 |

- In a non-shift stream, the whole word moves right by one, with `o_op_b` entering at bit 31. Operand bits arrive LSB first.
- For shifts, `o_dat[29:24]` acts as an unsigned 6-bit down-count. Bit 30 is not part of the subtraction.

## Corner cases

- All input combinations are legal and follow the rules above, including `i_init`, `i_cnt_done` or `i_cnt7` asserted with `i_en` = 0.
- A counting cycle updates `o_dat[31:24]` even when `i_en` = 0.
- `i_sh_right` and `i_cnt_done` matter only when `i_shift_op` = 1 and `i_init` = 1.
- In a counting cycle, old `o_dat[30]` does not carry into any bit of the new top byte.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates this block once:

- `i_clk` is the core clock.
- The state inputs come from the core's sequencing logic, except `i_lsb` (the data address low bits) and `i_sh_right` (instruction decode).
- `i_op_b_sel` and `i_shift_op` come from instruction decode.
- `i_rs2` and `i_imm` are the serial register-file and immediate streams.
- `i_load` is the data bus acknowledge (`dbus_ack`), and `i_dat` is the bus read data (`dbus_rdt`).
- `o_dat` drives the data bus write data (`o_dbus_dat`).
- `o_op_b`, `o_q` and `o_sh_done` feed the rest of the core's datapath and sequencing.

---

## Files

Edit: `serv_bufreg2.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_bufreg2`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_en` | in | 1 |  |
| `i_init` | in | 1 |  |
| `i_cnt7` | in | 1 |  |
| `i_cnt_done` | in | 1 |  |
| `i_sh_right` | in | 1 |  |
| `i_lsb` | in | 2 |  |
| `i_bytecnt` | in | 2 |  |
| `i_op_b_sel` | in | 1 |  |
| `i_shift_op` | in | 1 |  |
| `i_rs2` | in | 1 |  |
| `i_imm` | in | 1 |  |
| `i_load` | in | 1 |  |
| `i_dat` | in | 32 |  |
| `o_sh_done` | out | 1 | |
| `o_op_b` | out | 1 | |
| `o_q` | out | 1 | |
| `o_dat` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_bufreg2.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
