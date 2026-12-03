# Implement `serv_top` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_top`, removed. `serv_top.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_top` is used and which submodules you can instantiate (`serv_aligner`, `serv_alu`, `serv_bufreg`, `serv_bufreg2`, `serv_compdec`, `serv_csr`, `serv_ctrl`, `serv_debug`, `serv_decode`, `serv_immdec`, `serv_mem_if`, `serv_rf_if`, `serv_state`).

It is instantiated in `design/serv_rf_top.v` (module `serv_rf_top`).

Graded at parameter values: `WITH_CSR = 1`, `W = 1`, `B = 0`, `PRE_REGISTER = 1`, `RESET_STRATEGY = "MINI"`, `RESET_PC = 0`, `DEBUG = 1'b0`, `MDU = 1'b0`, `COMPRESSED = 1'b0`, `ALIGN = 1'b0` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_top` is the core of SERV, a bit-serial RISC-V (RV32I, with optional CSR, extension/MDU and compressed support) CPU, without the register file storage. It is essentially a **structural module**: it instantiates the SERV sub-blocks, wires them together and adds a few trivial combinational assignments. It has **no registers or state machines of its own**. All sequential behaviour lives in the submodules, which already exist in the read-only design files. Reuse them; do not reimplement them. Cycle-exactness follows from connecting them exactly as described below. Read each submodule's file for port widths.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `WITH_CSR` | Nonzero: include the CSR unit. Also widens the RF register addresses by 1 bit | 1 |
| `W` | Datapath width (bits processed per cycle) | 1 |
| `B` | Datapath MSB index, `W-1` | 0 |
| `PRE_REGISTER` | Passed to the decoder (selects registered decoding) | 1 |
| `RESET_STRATEGY` | Passed to the state, control and CSR units | "MINI" |
| `RESET_PC` | Reset program counter, passed to the control unit (and debug) | 0 |
| `DEBUG` | Include `serv_debug` | 0 |
| `MDU` | Enable the extension (multiply/divide) result path | 0 |
| `COMPRESSED` | Include the compressed-instruction decoder | 0 |
| `ALIGN` | Include the instruction-fetch aligner (defaults to `COMPRESSED`) | 0 |

## Ports

- **Global:** `clk` is the clock. `i_rst` is a synchronous reset. `i_timer_irq` is the machine timer interrupt request.
- **RVFI (`rvfi_*`):** these exist only under the `RISCV_FORMAL` define, are driven only by `serv_debug`, and are not part of the graded configuration. Keep the header as is.
- **Register file:**
  - `o_rf_rreq`, `o_rf_wreq`: read and write access requests.
  - `i_rf_ready`: the RF is ready.
  - `o_wreg0/1`, `o_wen0/1`, `o_wdata0/1`: two serial write ports (address, enable, data).
  - `o_rreg0/1`, `i_rdata0/1`: two serial read ports.
- **Instruction bus:** `o_ibus_adr`, `o_ibus_cyc`, `i_ibus_rdt`, `i_ibus_ack`.
- **Data bus:** `o_dbus_adr`, `o_dbus_dat` (write data), `o_dbus_sel` (byte selects), `o_dbus_we`, `o_dbus_cyc`, `i_dbus_rdt`, `i_dbus_ack`.
- **Extension / MDU:** `o_ext_funct3`, `o_ext_rs1`, `o_ext_rs2` (operands), `i_ext_ready`, `i_ext_rd` (result), `o_mdu_valid`.

## Behaviour

### Local glue logic

**Instruction fetch path.** Define internal nets for the core-side fetch bus: address (32), cyc, read data (32) and ack. Define also the instruction word fed to decoding (32) and a flag `iscomp`.

- With `ALIGN` = 0: `o_ibus_adr` is the core-side address, `o_ibus_cyc` is the core-side cyc, core-side read data is `i_ibus_rdt`, and core-side ack is `i_ibus_ack`.
- With `ALIGN` = 1: `serv_aligner` (clock `clk`, reset `i_rst`) sits between the two. Its `i_ibus_adr`, `i_ibus_cyc`, `o_ibus_rdt`, `o_ibus_ack` face the core. Its `o_wb_ibus_adr`, `o_wb_ibus_cyc`, `i_wb_ibus_rdt`, `i_wb_ibus_ack` face the external ports.
- With `COMPRESSED` = 0: the instruction word is the core-side read data and `iscomp` = 0.
- With `COMPRESSED` = 1: `serv_compdec` takes `i_clk`, `i_instr` = core-side read data and `i_ack` = core-side ack, and produces `o_instr` (instruction word) and `o_iscomp`.

**Load data path into `bufreg2`.**

- With `MDU` = 0: load data is `i_dbus_rdt` and load strobe is `i_dbus_ack`. `i_ext_rd` is unused.
- With `MDU` = 1: load data is `i_ext_rd` when `i_ext_ready`, otherwise `i_dbus_rdt`. Load strobe is `i_dbus_ack` OR `i_ext_ready`.
- This muxing affects only `bufreg2`. The state unit always receives the raw `i_dbus_ack`.

**Extension operand.** `o_ext_rs2` always equals `o_dbus_dat`.

**Without CSR (`WITH_CSR` = 0).** The CSR write data (`csr_in`, W bits), CSR read data (`csr_rd`, W bits) and `new_irq` are tied to 0.

### Source of every output

| Output | Source |
|---|---|
| `o_rf_rreq`, `o_rf_wreq` | `serv_state` |
| `o_wreg0/1`, `o_wen0/1`, `o_wdata0/1`, `o_rreg0/1` | `serv_rf_if` |
| `o_ibus_adr` | `serv_ctrl` PC address (via the fetch path above) |
| `o_ibus_cyc` | `serv_state` (via the fetch path above) |
| `o_dbus_adr`, `o_ext_rs1` | `serv_bufreg` |
| `o_dbus_dat` (and `o_ext_rs2`) | `serv_bufreg2` (`o_dat`) |
| `o_dbus_sel` | `serv_mem_if` (`o_wb_sel`) |
| `o_dbus_we` | `serv_decode` (`o_mem_cmd`) |
| `o_dbus_cyc`, `o_mdu_valid` | `serv_state` |
| `o_ext_funct3` | `serv_decode` |

## Submodules and connections

Suggested instance names, which help formal equivalence matching, are `state`, `decode`, `immdec`, `bufreg`, `bufreg2`, `ctrl`, `alu`, `rf_if`, `mem_if`, and `csr`. The original places `csr` inside a generate block named `gen_csr`; the other generate branches used in the graded configuration are named `gen_no_align`, `gen_no_compressed` and `gen_no_mdu`.

In the tables, a plain name such as `cnt_en` is an internal net. The same name in several tables is the same net. All nets must be declared explicitly (`default_nettype none`) with the proper width. "Datapath" nets are `[B:0]`.

### `serv_state` (`state`)
Parameters: `RESET_STRATEGY`, `WITH_CSR` (only bit 0 of the parameter), `MDU`, `ALIGN`, `W`.

| Port | Connect to |
|---|---|
| i_clk, i_rst | clk, i_rst |
| i_new_irq | new_irq (from csr) |
| i_alu_cmp | alu_cmp |
| o_init, o_cnt_en | init, cnt_en |
| o_cnt0to3, o_cnt12to31 | cnt0to3, cnt12to31 |
| o_cnt0, o_cnt1, o_cnt2, o_cnt3, o_cnt7, o_cnt11, o_cnt12, o_cnt_done | cnt0, cnt1, cnt2, cnt3, cnt7, cnt11, cnt12, cnt_done |
| o_bufreg_en | bufreg_en |
| o_ctrl_pc_en, o_ctrl_jump, o_ctrl_trap | ctrl_pc_en, jump, trap |
| i_ctrl_misalign | **bit 1** of lsb |
| i_sh_done | sh_done |
| o_mem_bytecnt (2 bits) | mem_bytecnt |
| i_mem_misalign | mem_misalign |
| i_bne_or_bge, i_cond_branch, i_dbus_en, i_two_stage_op, i_branch_op, i_shift_op, i_sh_right | decoder nets of the same name |
| i_alu_rd_sel1 | **bit 1** of alu_rd_sel |
| i_rd_alu_en, i_e_op, i_rd_op, i_mdu_op | rd_alu_en, e_op, rd_op, mdu_op |
| o_mdu_valid | port o_mdu_valid |
| i_mdu_ready | port i_ext_ready (connected regardless of `MDU`) |
| o_dbus_cyc, i_dbus_ack | ports o_dbus_cyc, i_dbus_ack |
| o_ibus_cyc, i_ibus_ack | core-side fetch cyc and ack |
| o_rf_rreq, o_rf_wreq, i_rf_ready | the same-named ports |
| o_rf_rd_en | rd_en |

### `serv_decode` (`decode`)
Parameters: `PRE_REGISTER`, `MDU`.

| Port | Connect to |
|---|---|
| clk | clk |
| i_wb_rdt | instruction word bits [31:2] |
| i_wb_en | core-side fetch ack |
| o_bne_or_bge, o_cond_branch, o_dbus_en, o_e_op, o_ebreak, o_branch_op, o_shift_op, o_rd_op, o_sh_right, o_mdu_op, o_two_stage_op | bne_or_bge, cond_branch, dbus_en, e_op, ebreak, branch_op, shift_op, rd_op, sh_right, mdu_op, two_stage_op |
| o_ext_funct3 | port o_ext_funct3 |
| o_bufreg_rs1_en, o_bufreg_imm_en, o_bufreg_clr_lsb, o_bufreg_sh_signed | bufreg_rs1_en, bufreg_imm_en, bufreg_clr_lsb, bufreg_sh_signed |
| o_op_b_source | op_b_sel |
| o_ctrl_jal_or_jalr, o_ctrl_utype, o_ctrl_pc_rel, o_ctrl_mret | jal_or_jalr, utype, pc_rel, mret |
| o_alu_sub, o_alu_bool_op (2), o_alu_cmp_eq, o_alu_cmp_sig, o_alu_rd_sel (3) | alu_sub, alu_bool_op, alu_cmp_eq, alu_cmp_sig, alu_rd_sel |
| o_mem_cmd | port o_dbus_we |
| o_mem_signed, o_mem_word, o_mem_half | mem_signed, mem_word, mem_half |
| o_csr_en, o_csr_addr (2), o_csr_mstatus_en, o_csr_mie_en, o_csr_mcause_en, o_csr_source (2), o_csr_d_sel, o_csr_imm_en, o_mtval_pc | csr_en, csr_addr, csr_mstatus_en, csr_mie_en, csr_mcause_en, csr_source, csr_d_sel, csr_imm_en, mtval_pc |
| o_immdec_ctrl (4), o_immdec_en (4) | immdec_ctrl, immdec_en |
| o_rd_mem_en, o_rd_csr_en, o_rd_alu_en | rd_mem_en, rd_csr_en, rd_alu_en |

### `serv_immdec` (`immdec`)
Parameter: `W`.

| Port | Connect to |
|---|---|
| i_clk, i_cnt_en, i_cnt_done | clk, cnt_en, cnt_done |
| i_immdec_en, i_csr_imm_en, i_ctrl | immdec_en, csr_imm_en, immdec_ctrl |
| o_rd_addr, o_rs1_addr, o_rs2_addr (5 each) | rd_addr, rs1_addr, rs2_addr |
| o_csr_imm, o_imm (datapath) | csr_imm, imm |
| i_wb_en | core-side fetch ack |
| i_wb_rdt | instruction word bits [31:7] |

### `serv_bufreg` (`bufreg`)
Parameters: `MDU`, `W`.

| Port | Connect to |
|---|---|
| i_clk, i_cnt0, i_cnt1, i_cnt_done | clk, cnt0, cnt1, cnt_done |
| i_en, i_init, i_mdu_op | bufreg_en, init, mdu_op |
| o_lsb (2) | lsb |
| i_sh_signed, i_rs1_en, i_imm_en, i_clr_lsb | bufreg_sh_signed, bufreg_rs1_en, bufreg_imm_en, bufreg_clr_lsb |
| i_shift_op, i_right_shift_op | shift_op, sh_right |
| i_shamt (3) | port o_dbus_dat bits [26:24] |
| i_rs1, i_imm, o_q | rs1, imm, bufreg_q |
| o_dbus_adr, o_ext_rs1 | the same-named ports |

### `serv_bufreg2` (`bufreg2`)
Parameter: `W`.

| Port | Connect to |
|---|---|
| i_clk | clk |
| i_en | **cnt_en** (not bufreg_en) |
| i_init, i_cnt7, i_cnt_done, i_sh_right | init, cnt7, cnt_done, sh_right |
| i_lsb, i_bytecnt | lsb, mem_bytecnt |
| o_sh_done | sh_done |
| i_op_b_sel, i_shift_op | op_b_sel, shift_op |
| i_rs2, i_imm, o_op_b, o_q | rs2, imm, op_b, bufreg2_q |
| o_dat | port o_dbus_dat |
| i_load, i_dat | load strobe and load data (glue logic above) |

### `serv_ctrl` (`ctrl`)
Parameters: `RESET_PC`, `RESET_STRATEGY`, `WITH_CSR`, `W`.

| Port | Connect to |
|---|---|
| clk, i_rst | clk, i_rst |
| i_pc_en, i_cnt12to31, i_cnt0, i_cnt1, i_cnt2 | ctrl_pc_en, cnt12to31, cnt0, cnt1, cnt2 |
| i_jump, i_jal_or_jalr, i_utype, i_pc_rel | jump, jal_or_jalr, utype, pc_rel |
| i_trap | **trap OR mret** |
| i_iscomp | iscomp |
| i_imm, i_buf, i_csr_pc | imm, bufreg_q, csr_pc |
| o_rd, o_bad_pc | ctrl_rd, bad_pc |
| o_ibus_adr | core-side fetch address (32) |

### `serv_alu` (`alu`)
Parameter: `W`.

| Port | Connect to |
|---|---|
| clk, i_en, i_cnt0, o_cmp | clk, cnt_en, cnt0, alu_cmp |
| i_sub, i_bool_op, i_cmp_eq, i_cmp_sig, i_rd_sel | alu_sub, alu_bool_op, alu_cmp_eq, alu_cmp_sig, alu_rd_sel |
| i_rs1, i_op_b, i_buf, o_rd | rs1, op_b, bufreg_q, alu_rd |

### `serv_rf_if` (`rf_if`, purely combinational)
Parameters: `WITH_CSR`, `W`.

| Port | Connect to |
|---|---|
| i_cnt_en | cnt_en |
| o_wreg0/1, o_wen0/1, o_wdata0/1, o_rreg0/1, i_rdata0/1 | the same-named ports |
| i_trap, i_mret | trap (**not** ORed with mret), mret |
| i_mepc | datapath bits [B:0] of the core-side fetch address |
| i_mtval_pc, i_bufreg_q, i_bad_pc, o_csr_pc | mtval_pc, bufreg_q, bad_pc, csr_pc |
| i_csr_en, i_csr_addr, i_csr | csr_en, csr_addr, csr_in |
| i_rd_wen, i_rd_waddr | rd_en, rd_addr |
| i_ctrl_rd, i_alu_rd, i_rd_alu_en | ctrl_rd, alu_rd, rd_alu_en |
| i_csr_rd, i_rd_csr_en, i_mem_rd, i_rd_mem_en | csr_rd, rd_csr_en, mem_rd, rd_mem_en |
| i_rs1_raddr, o_rs1, i_rs2_raddr, o_rs2 | rs1_addr, rs1, rs2_addr, rs2 |
| o_csr | rf_csr_out |

### `serv_mem_if` (`mem_if`)
Parameters: `WITH_CSR` (bit 0 only), `W`.

| Port | Connect to |
|---|---|
| i_clk, i_bytecnt, i_lsb, o_misalign | clk, mem_bytecnt, lsb, mem_misalign |
| i_mdu_op, i_signed, i_word, i_half | mdu_op, mem_signed, mem_word, mem_half |
| i_bufreg2_q, o_rd | bufreg2_q, mem_rd |
| o_wb_sel | port o_dbus_sel |

### `serv_csr` (`csr`, only if `WITH_CSR` is nonzero)
Parameters: `RESET_STRATEGY`, `W`.

| Port | Connect to |
|---|---|
| i_clk, i_rst | clk, i_rst |
| i_trig_irq | core-side fetch ack |
| i_en, i_cnt0to3, i_cnt3, i_cnt7, i_cnt11, i_cnt12, i_cnt_done | cnt_en, cnt0to3, cnt3, cnt7, cnt11, cnt12, cnt_done |
| i_mem_op | **NOT mtval_pc** |
| i_mtip | port i_timer_irq |
| i_trap, o_new_irq | trap, new_irq |
| i_e_op, i_ebreak, i_mem_cmd | e_op, ebreak, port o_dbus_we |
| i_mstatus_en, i_mie_en, i_mcause_en | csr_mstatus_en, csr_mie_en, csr_mcause_en |
| i_csr_source, i_mret, i_csr_d_sel | csr_source, mret, csr_d_sel |
| i_rf_csr_out, o_csr_in, i_csr_imm, i_rs1, o_q | rf_csr_out, csr_in, csr_imm, rs1, csr_rd |

### `serv_debug` (only if `DEBUG`; not graded)
It goes in a generate block `gen_debug`, instance `debug`, with parameters `W` and `RESET_PC`.

- It always receives `i_clk`, `i_rst`, `i_ibus_rdt` and `i_ibus_ack` (external ports), `i_rd_addr`, `i_cnt_en`, `i_csr_in`, `i_csr_mstatus_en`, `i_csr_mie_en`, `i_csr_mcause_en`, `i_csr_en`, `i_csr_addr`, `i_wen0` (= `o_wen0`), `i_wdata0` (= `o_wdata0`) and `i_cnt_done`.
- Under `RISCV_FORMAL` it also drives all `rvfi_*` ports and receives the matching dbus signals, `ctrl_pc_en`, `rs1`, `rs2`, their addresses, `immdec_en`, `rd_en`, `trap`, `i_rf_ready`, `o_ibus_cyc`, `o_ibus_adr`, `two_stage_op` and `init`. See its file for the port names.

## Timing

`serv_top` adds no latency or registers. In the graded configuration the external instruction bus, data bus and RF signals connect straight to the submodules. All handshakes (fetch cyc/ack, RF request/ready, data cyc/ack, the serial bit counter and the two-stage operations) are implemented by `serv_state` and the other submodules. A fetch ack acts in the same cycle on `serv_state`, `serv_decode`, `serv_immdec` and `serv_csr`.

## Corner cases

- Inputs are not gated at this level. `i_ibus_ack`, `i_dbus_ack`, `i_rf_ready` and `i_ext_ready` go to the submodules even when no request is outstanding.
- `i_rst` goes only to `serv_state`, `serv_ctrl` and `serv_csr` (plus the aligner and debug blocks when enabled). Add no other reset logic.
- `i_ibus_rdt` bits [1:0] have no effect when `COMPRESSED` = 0. `i_ext_rd` has no effect when `MDU` = 0.
- `i_ext_ready` must still be connected to the state unit's `i_mdu_ready`.

## Where it is used

`design/serv_rf_top.v` (module `serv_rf_top`) instantiates this module as `cpu`, passing `RESET_PC`, `PRE_REGISTER`, `RESET_STRATEGY`, `WITH_CSR`, `DEBUG`, `MDU`, `COMPRESSED`, `ALIGN` and `W`; `B` is left at its default.

- `clk`, `i_rst` and `i_timer_irq` come from the wrapper's own signals.
- The RF ports connect to internal nets (`rf_rreq`, `rf_wreq`, `rf_ready`, `wreg0/1`, `wen0/1`, `wdata0/1`, `rreg0/1`, `rdata0/1`) that serve the register file interface.
- The instruction and data bus ports connect to the wrapper's same-named bus ports.

---

## Files

Edit: `serv_top.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_ram_if.v`, `design/serv_rf_top.v`, `design/serv_state.v`.

## Interface of `serv_top`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_timer_irq` | in | 1 |  |
| `i_rf_ready` | in | 1 |  |
| `i_rdata0` | in | 1 |  |
| `i_rdata1` | in | 1 |  |
| `i_ibus_rdt` | in | 32 |  |
| `i_ibus_ack` | in | 1 |  |
| `i_dbus_rdt` | in | 32 |  |
| `i_dbus_ack` | in | 1 |  |
| `i_ext_ready` | in | 1 |  |
| `i_ext_rd` | in | 32 |  |
| `o_rf_rreq` | out | 1 | |
| `o_rf_wreq` | out | 1 | |
| `o_wreg0` | out | 6 | |
| `o_wreg1` | out | 6 | |
| `o_wen0` | out | 1 | |
| `o_wen1` | out | 1 | |
| `o_wdata0` | out | 1 | |
| `o_wdata1` | out | 1 | |
| `o_rreg0` | out | 6 | |
| `o_rreg1` | out | 6 | |
| `o_ibus_adr` | out | 32 | |
| `o_ibus_cyc` | out | 1 | |
| `o_dbus_adr` | out | 32 | |
| `o_dbus_dat` | out | 32 | |
| `o_dbus_sel` | out | 4 | |
| `o_dbus_we` | out | 1 | |
| `o_dbus_cyc` | out | 1 | |
| `o_ext_funct3` | out | 3 | |
| `o_ext_rs1` | out | 32 | |
| `o_ext_rs2` | out | 32 | |
| `o_mdu_valid` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_top.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_ram_if.v design/serv_rf_top.v design/serv_state.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
