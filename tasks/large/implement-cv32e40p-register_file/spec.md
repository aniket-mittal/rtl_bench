# Implement `cv32e40p_register_file` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_register_file`, removed. `cv32e40p_register_file.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_register_file` is used.

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`).

Graded at parameter values: `ADDR_WIDTH = 6`, `DATA_WIDTH = 32`, `FPU = 0`, `ZFINX = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## `cv32e40p_register_file` specification

### Purpose

This is the flip-flop-based general-purpose register file of the cv32e40p core, used in the instruction decode (ID) stage. It provides:

- three independent combinational read ports (A, B, C);
- two synchronous write ports (A, B);
- an integer register bank in which register 0 always reads as zero;
- an optional floating-point register bank, selected by the top address bit. This bank does not exist in the graded configuration.

### Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `ADDR_WIDTH` | Register address width. The top bit selects the bank (0 = integer, 1 = FP). The lower `ADDR_WIDTH-1` bits index within a bank. | 6 |
| `DATA_WIDTH` | Width of each register. | 32 |
| `FPU` | 1 if an FPU is present. | 0 |
| `ZFINX` | 1 if FP instructions use the integer registers, so there is no separate FP bank. | 0 |

Derived sizes:

- Each bank has 2^(`ADDR_WIDTH`−1) = 32 words.
- A separate, writable FP bank exists only when `FPU` = 1 and `ZFINX` = 0.
- The number of writable address locations is 64 if `FPU` = 1 and `ZFINX` = 0. Otherwise it is 32, including the case `FPU` = 1 with `ZFINX` = 1.

The original hard-codes the read-address split as bit 5 (bank select) and bits 4:0 (index), which matches `ADDR_WIDTH` = 6.

### Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `rst_n` | Rising-edge clock. Asynchronous, active-low reset. |
| Test | `scan_cg_en_i` | Scan clock-gate enable. **Unused**: it has no effect on any output or state. |
| Read port A | `raddr_a_i`, `rdata_a_o` | Read address and read data. |
| Read port B | `raddr_b_i`, `rdata_b_o` | Read address and read data. |
| Read port C | `raddr_c_i`, `rdata_c_o` | Read address and read data. |
| Write port A | `waddr_a_i`, `wdata_a_i`, `we_a_i` | Write address, data and active-high enable. |
| Write port B | `waddr_b_i`, `wdata_b_i`, `we_b_i` | Write address, data and active-high enable. Has priority over port A. |

### Behaviour

#### State

- **Integer bank:** 32 registers of `DATA_WIDTH` bits, indices 0 to 31.
- **FP bank:** 32 words of `DATA_WIDTH` bits, indices 0 to 31. These are real registers only when `FPU` = 1 and `ZFINX` = 0. In the graded configuration the whole FP bank is a constant zero.

For the formal equivalence check, it is advisable to hold the integer bank in a signal named `mem` and the FP bank in a signal named `mem_fp`. In the original, each is a single flat vector of 32 × `DATA_WIDTH` bits, with word *i* occupying bits [*i*·`DATA_WIDTH` +: `DATA_WIDTH`].

#### Reads (purely combinational)

The three read ports are identical and independent. For port x in {a, b, c}:

- If `raddr_x_i[5]` = 0, `rdata_x_o` is the integer register at index `raddr_x_i[4:0]`.
- If `raddr_x_i[5]` = 1, `rdata_x_o` is the FP word at index `raddr_x_i[4:0]`. In the graded configuration this is **always 0** for addresses 32 to 63. It does not alias to the integer registers.

Reads have no enable and no write-to-read bypass. The output reflects the current register contents. Any number of ports may read the same address.

#### Write address decoding

A write port targets register *k* when its enable is 1 and its **full** `ADDR_WIDTH`-bit write address equals *k*, for *k* in the range of writable locations.

- Addresses 0 to 31 target the integer registers.
- Addresses 32 to 63 target FP word (address − 32), and only when the FP bank exists.
- In the graded configuration, a write to any address from 32 to 63 is **silently ignored**. Bit 5 is not masked off, so the write must not alias onto integer registers 0 to 31.

#### Register updates

**Integer register 0:** it is 0 on reset and stays 0 on every clock edge. Writes to address 0 from either port have no effect, so reading address 0 always returns 0.

**Integer registers 1 to 31**, in priority order:

1. If `rst_n` = 0 (asynchronously), the register is cleared to 0.
2. Else, on a rising `clk` edge, if port B targets it, it loads `wdata_b_i`.
3. Else, on a rising `clk` edge, if port A targets it, it loads `wdata_a_i`.
4. Otherwise it holds its value.

**FP words 0 to 31** (only when `FPU` = 1 and `ZFINX` = 0): the same reset value, rules and B-over-A priority, using write addresses 32 to 63. FP word 0 (address 32) is an ordinary writable register and is not hardwired to zero.

**FP bank otherwise:** it is constantly zero, with no clocked behaviour.

### Timing

- **Read latency is zero.** Outputs follow changes on the read addresses combinationally.
- **Write latency is one edge.** Data presented with an enable before a rising edge is visible on the read ports after that edge. A read of the same address during the write cycle returns the old value.
- **Reset is asynchronous.** As soon as `rst_n` falls, all registers clear and all read outputs become 0, without waiting for a clock edge. While `rst_n` is low, writes are ignored. The first write that can take effect is on a rising edge with `rst_n` high.
- There are no handshakes and no state machine.

### Corner cases

| Situation | Result |
|---|---|
| Both ports write the same nonzero integer address on the same edge | `wdata_b_i` is stored. |
| Both ports write different valid addresses | Both writes happen. |
| Port B is disabled while its address matches port A's, and port A is enabled | `wdata_a_i` is stored. |
| Write to address 0 | Ignored. |
| Write to address 32 to 63 with `FPU` = 0 | Ignored; no register changes. |
| One port writes an ignored address while the other writes a valid one | The valid write proceeds normally. |
| Read of address 32 to 63 with `FPU` = 0 | Returns 0. |
| Any value on `scan_cg_en_i` | No effect. |

### Submodules

None. The module instantiates no other modules; storage is plain flip-flops, with no latches or clock-gating cells.

### Where it is used

It is instantiated as `register_file_i` in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`), with `ADDR_WIDTH` = 6, `DATA_WIDTH` = 32, and `FPU` and `ZFINX` passed through from the ID stage.

| Port(s) | Connected to in the ID stage |
|---|---|
| `clk`, `rst_n`, `scan_cg_en_i` | `clk`, `rst_n`, `scan_cg_en_i` |
| `raddr_a_i` / `rdata_a_o` | `regfile_addr_ra_id` / `regfile_data_ra_id` |
| `raddr_b_i` / `rdata_b_o` | `regfile_addr_rb_id` / `regfile_data_rb_id` |
| `raddr_c_i` / `rdata_c_o` | `regfile_addr_rc_id` / `regfile_data_rc_id` |
| `waddr_a_i`, `wdata_a_i`, `we_a_i` | `regfile_waddr_wb_i`, `regfile_wdata_wb_i`, `regfile_we_wb_power_i` (write-back stage path) |
| `waddr_b_i`, `wdata_b_i`, `we_b_i` | `regfile_alu_waddr_fw_i`, `regfile_alu_wdata_fw_i`, `regfile_alu_we_fw_power_i` (ALU result path from the execute stage) |

---

## Files

Edit: `cv32e40p_register_file.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_register_file`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `scan_cg_en_i` | in | 1 |  |
| `raddr_a_i` | in | 6 |  |
| `raddr_b_i` | in | 6 |  |
| `raddr_c_i` | in | 6 |  |
| `waddr_a_i` | in | 6 |  |
| `wdata_a_i` | in | 32 |  |
| `we_a_i` | in | 1 |  |
| `waddr_b_i` | in | 6 |  |
| `wdata_b_i` | in | 32 |  |
| `we_b_i` | in | 1 |  |
| `rdata_a_o` | out | 32 | |
| `rdata_b_o` | out | 32 | |
| `rdata_c_o` | out | 32 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_register_file.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
