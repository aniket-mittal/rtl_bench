# Implement `serv_immdec` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_immdec`, removed. `serv_immdec.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_immdec` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_top.v` (module `serv_top`).

Graded at parameter values: `SHARED_RFADDR_IMM_REGS = 1`, `W = 1` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_immdec` is the immediate decoder of the bit-serial SERV RISC-V core. It captures instruction bits 31:7 from the instruction bus. It then presents the register addresses, and delivers the instruction's immediate serially (LSB first), one bit per enabled cycle. It also supplies the serial CSR immediate. In the shared configuration, the register-address outputs double as part of the immediate's serial path, so they change while the immediate is streamed.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `SHARED_RFADDR_IMM_REGS` | 1: address outputs share storage with the immediate and are consumed as it streams. 0: addresses stay stable after a load. | 1 |
| `W` | Serial datapath width in bits | 1 |

## Ports

- **Clock:** `i_clk`, rising edge. There is no reset port.
- **State:** `i_cnt_en` advances the serial stream. `i_cnt_done` marks the final bit of a serial operation.
- **Control:** `i_immdec_en[3:0]` holds per-field advance enables. `i_csr_imm_en` forces the sign value to zero. `i_ctrl[3:0]` selects the immediate format routing.
- **Instruction load:** `i_wb_en` is the load strobe. `i_wb_rdt[31:7]` is the instruction word, indexed by instruction bit number.
- **Outputs:** `o_rd_addr`, `o_rs1_addr`, `o_rs2_addr` are register addresses. `o_imm` is the serial immediate. `o_csr_imm` is the serial CSR immediate.

## Behaviour and timing contract

### Events

- **Load:** a rising edge with `i_wb_en`=1. It captures the whole instruction. It overrides any simultaneous advance, for every field, whatever `i_cnt_en` and `i_immdec_en` are.
- **Step:** a rising edge with `i_wb_en`=0 and `i_cnt_en`=1.
- **Step-k** (k = 0..3): a step with `i_immdec_en[k]`=1.
- With no load and no step, all history-dependent values hold.

### Sign value

S = (`i_wb_rdt[31]` as sampled at the most recent load) AND NOT (current `i_csr_imm_en`).

S responds combinationally to `i_csr_imm_en`. Wherever S is used at an edge, it takes the `i_csr_imm_en` value of that cycle. A cycle with `i_csr_imm_en`=1 does not erase the captured bit 31.

### Register address outputs (change only after a clock edge)

After a load: `o_rd_addr` = `i_wb_rdt[11:7]`, `o_rs1_addr` = `i_wb_rdt[19:15]`, `o_rs2_addr` = `i_wb_rdt[24:20]`.

Each output shifts right by one (new bits [3:0] = old bits [4:1]) only on its own step, and receives a new bit [4]. All right-hand values are those just before the edge.

| Output | Advances on | New bit [4] |
|---|---|---|
| `o_rd_addr` | step-0 | high-field bit H |
| `o_rs1_addr` | step-1 | `i_ctrl[3]` ? S : `o_rs2_addr[0]` |
| `o_rs2_addr` | step-2 | high-field bit H |

### High-field bit H

H depends only on history. Let m be the number of step-3 edges since the last load.

- For m = 0..5, H = loaded instruction bit 25+m.
- For m ≥ 6, H = the value E that was selected at the (m−5)th step-3 edge after that load. In other words, an E value emerges as H after a delay of six step-3 edges.

E is evaluated just before each step-3 edge, with this priority:

1. If `i_ctrl[2]`=1, E = B.
2. Otherwise, if `i_ctrl[1]`=1, E = S.
3. Otherwise, E = L.

**B (bit-7 term):**
- If no step has occurred since the last load, B = loaded instruction bit 7.
- Otherwise, B = the value S had at the most recent step. Any step updates this, regardless of `i_immdec_en`.

**L (low-field term):** let n be the number of step-1 edges since the last load.
- For n = 0, 1, 2, 3, L = loaded instruction bit 20, 12, 13, 14 respectively.
- For n ≥ 4, L = the value `o_rs1_addr[0]` had just before the (n−3)th step-1 edge after that load.

### Combinational outputs

- `o_imm` = S if `i_cnt_done`=1. Otherwise it is `o_rd_addr[0]` if `i_ctrl[0]`=1, else `o_rs2_addr[0]`. `i_cnt_done` has priority, and does not depend on `i_cnt_en`.
- `o_csr_imm` = `o_rs1_addr[0]`, always.

Both are valid every cycle; there is no valid flag or gating by `i_cnt_en`. A loaded value is visible in the cycle after the load edge. A step's effect is likewise visible in the following cycle. There are no handshakes, stalls or flushes beyond the enables above.

## Port encodings

| Bit | Effect when 1 |
|---|---|
| `i_ctrl[0]` | `o_imm` is taken from `o_rd_addr[0]` (S/B-type low bits) instead of `o_rs2_addr[0]` |
| `i_ctrl[1]` | E = S, unless `i_ctrl[2]`=1 |
| `i_ctrl[2]` | E = B (B-type bit 11) |
| `i_ctrl[3]` | `o_rs1_addr` is refilled with S instead of `o_rs2_addr[0]` |
| `i_immdec_en[3:0]` | enables for H/E history, `o_rs2_addr`, `o_rs1_addr`/L, and `o_rd_addr` (bits 3, 2, 1, 0) |

All 16 values of each vector are legal and follow the rules above. No arithmetic is performed.

Example: after a load, with all enables set, `i_ctrl`=0010 and continuous steps, `o_imm` presents instruction bits 20..30 and then bit 31 (the I-type immediate).

## Corner cases

- Back-to-back or held `i_wb_en` reloads on every edge; the last load wins.
- `i_cnt_done` alone changes only `o_imm`. It does not end or restart the stream.
- Enables may differ from cycle to cycle. Each count above advances independently, and a path that is not enabled holds while others use its current value.
- `i_immdec_en` has no effect without `i_cnt_en`.
- Steps may continue indefinitely; there is no wrap or saturation beyond the relations above.
- Outputs have no reset value. Contents before the first load are unspecified, and a system reset has no effect on this module.

## Where it is used

`design/serv_top.v` (module `serv_top`) instantiates it as `immdec`, overriding only `W`.

- `i_clk` is the core clock.
- `i_cnt_en` and `i_cnt_done` are `cnt_en` and `cnt_done`, the core's serial bit-counter status.
- `i_immdec_en`, `i_csr_imm_en` and `i_ctrl` are `immdec_en`, `csr_imm_en` and `immdec_ctrl`, the instruction decode and control signals.
- `i_wb_en` is `wb_ibus_ack`, the instruction fetch acknowledge.
- `i_wb_rdt` is `i_wb_rdt[31:7]`.

The `o_imm` output feeds the serial datapath (for example `serv_bufreg`), the addresses go to register file addressing, and `o_csr_imm` is the CSR immediate operand.

---

## Files

Edit: `serv_immdec.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_immdec`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_cnt_en` | in | 1 |  |
| `i_cnt_done` | in | 1 |  |
| `i_immdec_en` | in | 4 |  |
| `i_csr_imm_en` | in | 1 |  |
| `i_ctrl` | in | 4 |  |
| `i_wb_en` | in | 1 |  |
| `i_wb_rdt` | in | 25 |  |
| `o_rd_addr` | out | 5 | |
| `o_rs1_addr` | out | 5 | |
| `o_rs2_addr` | out | 5 | |
| `o_csr_imm` | out | 1 | |
| `o_imm` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_immdec.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
