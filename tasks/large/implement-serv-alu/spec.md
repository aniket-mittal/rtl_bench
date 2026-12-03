# Implement `serv_alu` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_alu`, removed. `serv_alu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_alu` is used.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `W = 1`, `B = 0` (the defaults in the header). The module only has to be correct at these values.

## `serv_alu` specification

### Purpose

`serv_alu` is the arithmetic and logic unit of the SERV bit-serial RISC-V core. It processes operands W bits per clock cycle, least significant first. It provides:

- serial add and subtract, with the carry held between cycles;
- serial comparison (equality, signed less-than and unsigned less-than), accumulated across cycles;
- bitwise XOR, OR and AND;
- the result mux toward the register file, which also merges in an external buffer stream `i_buf`.

### Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `W` | Datapath width in bits processed per cycle | 1 |
| `B` | MSB index of the data ports, equal to `W-1` | 0 |

For W > 1, each description below applies to W-bit vectors, and "MSB" means bit `B`.

### Ports

| Group | Port | Meaning |
|---|---|---|
| Clock | `clk` | All state updates on the rising edge |
| State | `i_en` | A serial step is active: propagate the carry and capture the compare result |
| State | `i_cnt0` | The current step is the first (least significant) one of a pass |
| State | `o_cmp` | Comparison result for the current step (combinational) |
| Control | `i_sub` | 1 = subtract (invert operand B, initial carry 1), 0 = add |
| Control | `i_bool_op` | Selects the bitwise operation |
| Control | `i_cmp_eq` | 1 = `o_cmp` is the equality result, 0 = less-than result |
| Control | `i_cmp_sig` | 1 = signed comparison, 0 = unsigned |
| Control | `i_rd_sel` | Independent enables for the result sources: bit 0 adder, bit 1 set-less-than, bit 2 boolean |
| Data | `i_rs1` | Operand A |
| Data | `i_op_b` | Operand B |
| Data | `i_buf` | External data ORed into the result |
| Data | `o_rd` | Result (combinational) |

There is **no reset port**.

### State

There are exactly two bits of state at W = 1. Suggested names, which may help the equivalence checker match registers, are `add_cy_r` (W bits wide) and `cmp_r` (1 bit). Neither has a reset or a specified initial value.

| Register | Update on each rising edge of `clk` |
|---|---|
| `add_cy_r` | Updates every cycle. Bit 0 becomes the adder carry-out if `i_en` = 1, otherwise `i_sub`. All higher bits (W > 1) are always loaded with 0. |
| `cmp_r` | If `i_en` = 1, takes the current value of `o_cmp`. Otherwise it holds. |

`i_cnt0` does not clear or load either register by itself.

### Combinational behaviour

#### Adder

- Effective operand B: `i_op_b` with every bit XORed with `i_sub`.
- `{carry_out, sum}` = `i_rs1` + effective B + `add_cy_r`, an unsigned addition producing W+1 bits.
- The carry-in is the registered `add_cy_r`, not `i_sub` directly.

#### Less-than

- `a_x` = `i_rs1[B]` AND `i_cmp_sig`.
- `b_x` = `i_op_b[B]` AND `i_cmp_sig`. This uses the raw `i_op_b`, not the version inverted by `i_sub`.
- `lt` = `a_x` XOR (NOT `b_x`) XOR `carry_out`. This is a single bit: the low bit of the sum of those three terms.
- `carry_out` is the adder carry above, whatever the value of `i_sub`. The formula applies on every cycle, not only the last one of a pass.

#### Equality

- `eq` = 1 only if all W bits of `sum` are 0 **and** (`cmp_r` OR `i_cnt0`) is 1.
- When `i_cnt0` = 1, the history in `cmp_r` is overridden. Otherwise a previous 0 keeps the result at 0.
- Equality is judged on the adder output, so it means operand equality only when subtracting. The logic does not enforce this.

#### Compare output

- `o_cmp` = `eq` if `i_cmp_eq` = 1, else `lt`.
- `o_cmp` does not depend on `i_en` or `i_rd_sel`.

`cmp_r` is shared by both modes. It stores whichever result `i_cmp_eq` selected. So after less-than steps, a following equality step with `i_cnt0` = 0 uses the stored less-than value as its history.

#### Boolean result (bitwise)

| `i_bool_op` | Result |
|---|---|
| 2'b00 | `i_rs1` XOR `i_op_b` |
| 2'b01 | 0 (used during shifts, so only `i_buf` contributes) |
| 2'b10 | `i_rs1` OR `i_op_b` |
| 2'b11 | `i_rs1` AND `i_op_b` |

`i_sub` has no effect on the boolean result.

#### Set-less-than result

- Bit 0 = `cmp_r` AND `i_cnt0`. It uses the registered value, not the current `o_cmp`.
- Bits B down to 1 (only present when W > 1) are 0.

#### Result mux

`o_rd` is the bitwise OR of:

1. `i_buf`, always, unconditionally;
2. `sum`, if `i_rd_sel[0]`;
3. the set-less-than result, if `i_rd_sel[1]`;
4. the boolean result, if `i_rd_sel[2]`.

The select is not one-hot encoded and has no priority. Any of the 8 values is legal, multiple enabled sources are ORed together, and 3'b000 gives `o_rd` = `i_buf`. `o_rd` does not depend on `i_en`.

### Timing

- `o_cmp` and `o_rd` are purely combinational, with zero latency from the inputs and the current register values. There are no handshakes.
- **Carry:** while `i_en` = 0, the carry register reloads `i_sub` each cycle. The first enabled step after an idle cycle therefore has carry-in equal to the `i_sub` value sampled in that preceding idle cycle. During consecutive enabled cycles, each step uses the carry-out of the previous one.
- **Compare:** after the last enabled step of a pass, `cmp_r` holds that step's `o_cmp` through any number of idle cycles. In a later pass, the set-less-than path emits it on the step where `i_cnt0` = 1.

### Corner cases

- `i_sub` changing while `i_en` = 1 immediately affects operand inversion. It does not affect the current carry-in, which is already registered.
- `i_cnt0` may be 1 while `i_en` = 0. It still affects `o_cmp` (equality mode) and `o_rd` (set-less-than path), but `cmp_r` does not update.
- `i_cnt0` = 1 does not force the carry-in to `i_sub`.
- If `i_en` = 1 and `i_cnt0` = 1 with the set-less-than path selected, `o_rd` shows the old `cmp_r` in that cycle, and `cmp_r` takes the new `o_cmp` at the edge.
- The testbench's reset has no connection to this module. `add_cy_r` becomes defined after the first clock edge, given defined inputs. `cmp_r` is unknown in simulation until the first edge with `i_en` = 1 that captures a defined value.

### Submodules

None. The module is self-contained.

### Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it once as `alu`, passing `.W(W)` and leaving `B` at its default.

| Port | Connected to in `serv_top` |
|---|---|
| `clk` | `clk` |
| `i_en` | `cnt_en` |
| `i_cnt0` | `cnt0` |
| `o_cmp` | `alu_cmp` |
| `i_sub` | `alu_sub` |
| `i_bool_op` | `alu_bool_op` |
| `i_cmp_eq` | `alu_cmp_eq` |
| `i_cmp_sig` | `alu_cmp_sig` |
| `i_rd_sel` | `alu_rd_sel` |
| `i_rs1` | `rs1` |
| `i_op_b` | `op_b` |
| `i_buf` | `bufreg_q` |
| `o_rd` | `alu_rd`, which feeds `i_alu_rd` of the `serv_rf_if` instance `rf_if` |

---

## Files

Edit: `serv_alu.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_alu`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_en` | in | 1 |  |
| `i_cnt0` | in | 1 |  |
| `i_sub` | in | 1 |  |
| `i_bool_op` | in | 2 |  |
| `i_cmp_eq` | in | 1 |  |
| `i_cmp_sig` | in | 1 |  |
| `i_rd_sel` | in | 3 |  |
| `i_rs1` | in | 1 |  |
| `i_op_b` | in | 1 |  |
| `i_buf` | in | 1 |  |
| `o_cmp` | out | 1 | |
| `o_rd` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_alu.v design/serv_aligner.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
