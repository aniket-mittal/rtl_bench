# Implement `cv32e40p_register_file` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_register_file`, removed. `cv32e40p_register_file.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_register_file` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`).

Graded at parameter values: `ADDR_WIDTH = 6`, `DATA_WIDTH = 32`, `FPU = 0`, `ZFINX = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_register_file` is the general-purpose register file of the CV32E40P core, used in the instruction decode stage. At the ports it provides 32 architectural registers of `DATA_WIDTH` bits (register 0 hardwired to zero), three independent combinational read ports (a, b, c) and two independent synchronous write ports (a, b).

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `ADDR_WIDTH` | 6 | Width of all address ports. Bit 5 selects the lower (integer, 0–31) or upper (floating-point, 32–63) half of the address space. |
| `DATA_WIDTH` | 32 | Width of each register and of all data ports. |
| `FPU` | 0 | With `FPU` = 1 and `ZFINX` = 0, a separate floating-point register bank exists in the upper half. With `FPU` = 0 there is none. |
| `ZFINX` | 0 | With `ZFINX` = 1, floating-point operands share the integer registers, so no separate bank exists. |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `rst_n` | Rising-edge clock; asynchronous, active-low reset. |
| Test | `scan_cg_en_i` | Scan clock-gate enable. It has no effect on any behaviour. |
| Read a, b, c | `raddr_a_i`/`rdata_a_o`, `raddr_b_i`/`rdata_b_o`, `raddr_c_i`/`rdata_c_o` | Read address in, register contents out. |
| Write a | `waddr_a_i`, `wdata_a_i`, `we_a_i` | Write address, data, and active-high enable. |
| Write b | `waddr_b_i`, `wdata_b_i`, `we_b_i` | Second write port, with higher priority than port a. |

## Behaviour and timing contract

### Reads
- Each `rdata_x_o` is a combinational function of its `raddr_x_i` and the current register contents. Read latency is zero cycles.
- There are no read enables. Every read output always reflects its current address.
- The three read ports are independent and may use the same or different addresses.
- There is **no write-through or bypass**. In a cycle where a register is being written, reads of it show the old value until the rising edge of `clk`. The new value appears after that edge.

### Writes
- A write through port p (a or b) is accepted at a rising edge of `clk` when `rst_n` = 1, `we_p_i` = 1 and `waddr_p_i` is in the range 1 to 31.
- If both ports write the **same** valid address at the same edge, `wdata_b_i` is stored and port a's data is discarded.
- If the two ports write different valid addresses, both writes take effect at that edge.
- A register not targeted by an accepted write holds its value.
- Writes can occur on every cycle, back to back, with no handshake, stall or busy condition.

### Value returned by a read
For an address k from 1 to 31, the read value is the data of the most recent accepted write to k since `rst_n` was last low. If there has been no such write, the value is 0.

### Reset
- Driving `rst_n` low clears all registers to 0 immediately, without waiting for a clock edge.
- While `rst_n` is low, all three read outputs are 0 for every address, and write requests are ignored.
- After release, registers stay 0 until written.

## Port encodings

Address decoding with the graded parameters uses all 6 bits:

| Address (decimal) | Read result | Write effect |
|---|---|---|
| 0 | 0 always | Ignored |
| 1–31 | Contents of integer register 1–31 | Stored |
| 32–63 (bit 5 = 1) | 0 always | Ignored. It must **not** alias onto registers 0–31. |

No arithmetic is performed. Data is stored and returned unmodified over all 32 bits.

For other configurations only (not graded): with `FPU` = 1 and `ZFINX` = 0, addresses 32–63 are 32 further read/write registers. They have the same timing, reset value and port-b priority, and address 32 is an ordinary writable register, not hardwired to zero. In every other configuration the upper half behaves as in the table above.

## Corner cases

- A write to address 32 + k, for any k, leaves register k unchanged.
- Both write enables high at address 0, or at any address from 32 to 63, changes nothing.
- If one port targets an invalid address (0 or 32–63) and the other a valid one, the valid write proceeds normally.
- If a write enable is 0, that port's address and data are irrelevant. A disabled port b does not block port a at the same address.
- Reading an address while both ports write it returns the old value before the edge and port b's data after it.
- Reset asserted in the same cycle as write requests wins. The registers are 0 and the writes are lost.
- A reset pulse in the middle of operation erases all previously written values.
- Toggling `scan_cg_en_i` changes nothing.

## Where it is used

It is instantiated once, in `design/cv32e40p_id_stage.v` (module `cv32e40p_id_stage`), as `register_file_i`, with `ADDR_WIDTH` = 6, `DATA_WIDTH` = 32, and `FPU` and `ZFINX` passed through from the stage.

| Register file ports | Driven by / connected to in the ID stage |
|---|---|
| `clk`, `rst_n`, `scan_cg_en_i` | The stage's signals of the same names |
| `raddr_a_i`, `raddr_b_i`, `raddr_c_i` | `regfile_addr_ra_id`, `regfile_addr_rb_id`, `regfile_addr_rc_id` (operand register addresses formed during decode) |
| `rdata_a_o`, `rdata_b_o`, `rdata_c_o` | `regfile_data_ra_id`, `regfile_data_rb_id`, `regfile_data_rc_id` (operand values) |
| `waddr_a_i`, `wdata_a_i`, `we_a_i` | `regfile_waddr_wb_i`, `regfile_wdata_wb_i`, `regfile_we_wb_power_i` (write-back stage results) |
| `waddr_b_i`, `wdata_b_i`, `we_b_i` | `regfile_alu_waddr_fw_i`, `regfile_alu_wdata_fw_i`, `regfile_alu_we_fw_power_i` (ALU/execute results) |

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
