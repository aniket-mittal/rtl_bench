# Implement `cv32e40p_core` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_core`, removed. `cv32e40p_core.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_core` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `COREV_PULP = 1`, `COREV_CLUSTER = 0`, `FPU = 0`, `FPU_ADDMUL_LAT = 0`, `FPU_OTHERS_LAT = 0`, `ZFINX = 0`, `NUM_MHPMCOUNTERS = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_core` is the top level of the CV32E40P, a 32-bit, in-order RISC-V processor core. It executes RV32IMC with Zicsr and Zifencei, plus the CORE-V PULP extensions (hardware loops, post-increment and register-offset load/store, bit manipulation, SIMD, MAC). It has an instruction bus, a data bus, interrupt and debug inputs, and sleep control.

The cycle-exact behaviour is that of the CV32E40P as embodied in the rest of the supplied design. This document states the top-level configuration and port contract.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `COREV_PULP` | Enables the PULP extensions, including hardware loops (excluding cv.elw) | 1 |
| `COREV_CLUSTER` | Enables the cluster interface and cv.elw | 0 |
| `FPU` | Enables floating point through the APU port | 0 |
| `FPU_ADDMUL_LAT`, `FPU_OTHERS_LAT` | FPU latency settings | 0 |
| `ZFINX` | Floating point in integer registers | 0 |
| `NUM_MHPMCOUNTERS` | Number of programmable performance counters | 1 |

The following are fixed for this configuration:

- Machine mode only: no user mode, secure mode or PMP.
- No atomic instructions.
- One debug trigger is present.
- There are two hardware loops.
- Both buses use standard OBI, not the relaxed PULP variant.
- Bus and PMP errors never occur.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk_i`, `rst_ni` | Rising-edge clock; asynchronous active-low reset |
| Clock control | `pulp_clock_en_i`, `scan_cg_en_i` | The first has no effect when `COREV_CLUSTER`=0. The second forces the core's clock gating open (test mode). |
| Static configuration | `boot_addr_i`, `mtvec_addr_i`, `dm_halt_addr_i`, `dm_exception_addr_i`, `hart_id_i` | Boot address, initial trap-vector base, debug entry address, Debug Mode exception address, hart ID (CSR 0xF14) |
| Instruction bus | `instr_*` | Read-only OBI master |
| Data bus | `data_*` | OBI master |
| APU | `apu_*` | Unused here |
| Interrupts | `irq_i`, `irq_ack_o`, `irq_id_o` | Level interrupt lines and acknowledge |
| Debug | `debug_req_i`, `debug_*_o` | Halt request and core status |
| Control | `fetch_enable_i`, `core_sleep_o` | Start and sleep indication |

## Behaviour and timing contract

### Unused APU outputs
With `FPU`=0, `apu_busy_o`, `apu_req_o`, `apu_operands_o`, `apu_op_o` and `apu_flags_o` are constantly zero. All APU inputs are ignored.

### Reset values
While reset is asserted:

| Output | Value |
|---|---|
| `instr_req_o`, `data_req_o`, `data_we_o`, `irq_ack_o`, `core_sleep_o` | 0 |
| `irq_id_o`, `data_addr_o`, `data_wdata_o` | 0 |
| `data_be_o` | 4'b1111 |
| `instr_addr_o` | 32'h4 |
| `debug_havereset_o` | 1 |
| `debug_running_o`, `debug_halted_o` | 0 |

### Start, sleep and wake
- After reset the core is idle until `fetch_enable_i` is 1 at a rising edge. This is remembered until the next reset, and later values of `fetch_enable_i` are ignored. Execution starts after this registered indication, not combinationally.
- Core activity stops (clock gated) before start, and during sleep (for example after WFI, once instruction, data and control activity has drained).
- `core_sleep_o` is 1 only after start, while the core is gated for lack of activity. It is 0 before start.
- An enabled pending interrupt or a debug request wakes the core. `core_sleep_o` can therefore respond within the same cycle to wake conditions.
- `scan_cg_en_i`=1 lets the gated logic receive clock edges even when it would be stopped. It does not directly change `core_sleep_o`.
- Wake detection, start capture and interrupt-line sampling keep operating while the core is gated.

### Instruction bus
- `instr_addr_o` is always word aligned (bits [1:0] = 0). Compressed and misaligned 32-bit instructions are assembled from successive words.
- A request is accepted when `instr_req_o` and `instr_gnt_i` are both 1. Once raised, the request and address stay stable until granted, even if a redirect occurs meanwhile.
- Responses arrive in order, flagged by `instr_rvalid_i`. The core prefetches with at most two words outstanding or buffered ahead, as the CV32E40P does. After a jump, taken branch, trap or return, stale responses are discarded.
- Request and address may depend combinationally on same-cycle redirect conditions. `instr_rvalid_i` does not create the relaxed-OBI combinational path to `instr_req_o`.

### Data bus
- The same request/grant and in-order `data_rvalid_i` rules apply, with at most two transactions outstanding. Stores also receive a response.
- `data_we_o` is 1 for a store.
- `data_addr_o` is rs1 plus the immediate or register offset. For post-increment forms it is rs1 alone.
- When `data_req_o` is 0, the address, write enable, byte enables and write data are not forced to zero. They continue to follow the instruction operands currently held for execution.
- `irq_i` and `debug_req_i` do not abort an issued transaction.

### Interrupts
- Only lines 3, 7, 11 and 16–31 of `irq_i` are implemented (mask 0xFFFF0888). Other lines are ignored.
- Lines are level sensitive and sampled on the clock. They are taken subject to the interrupt-enable CSR (0x304) and the global enable in the status CSR (0x300). A same-cycle CSR write to the enables is honoured, so a just-disabled interrupt is not taken.
- Priority, highest first: 31 down to 16, then 11, 3, 7.
- `irq_ack_o` is a combinational one-cycle indication in the cycle the interrupt is taken. `irq_id_o` then gives its number; otherwise `irq_id_o` is 0.

### Trap targets
- The trap-vector base (CSR 0x305) is initialised from `mtvec_addr_i[31:8]` during boot, and software may rewrite it.
- Its low mode field selects the interrupt target. Mode 0 (direct) sends interrupts to the base. Vectored mode, the reset default, sends them to base + 4×ID.
- Synchronous exceptions always go to the base.
- MRET and DRET return to the saved PCs held in CSRs 0x341 and 0x7B1.

### Debug status
- Exactly one of `debug_havereset_o`, `debug_running_o` and `debug_halted_o` is 1. They change only on clock edges.
- Have-reset persists after reset until the core begins operating. It then becomes running, or halted if it enters Debug Mode.
- Halted means in Debug Mode; DRET returns to running.
- Debug entry (request, EBREAK when so configured, single step, trigger match) jumps to `dm_halt_addr_i`. An exception inside Debug Mode jumps to `dm_exception_addr_i`.
- A `debug_req_i` pulse is remembered until it is serviced.

## Port encodings

The first fetch is at `boot_addr_i` with bits [1:0] cleared. Data lanes depend on o = `data_addr_o[1:0]` of the original access:

| Size | `data_be_o` for o = 0,1,2,3 | Second transaction (only if crossing a word) |
|---|---|---|
| Byte | 0001, 0010, 0100, 1000 | none |
| Halfword | 0011, 0110, 1100, 1000 | o=3: 0001 |
| Word | 1111, 1110, 1100, 1000 | o=1: 0001; o=2: 0011; o=3: 0111 |

- `data_wdata_o` is the store register rotated left by 8×o bits (adjusted by any register byte offset used by SIMD-style stores).
- A crossing access issues the unaligned address first, then the next word address with bits [1:0] = 0.
- Load data is realigned and zero- or sign-extended (or one-extended where the instruction specifies it).

## Corner cases

- Illegal or unsupported instructions, including all floating-point ones, raise an illegal-instruction exception (cause 2). EBREAK is cause 3 and ECALL is cause 11.
- Random or protocol-violating bus inputs, such as an unsolicited `instr_rvalid_i` or `data_rvalid_i`, get no added filtering or masking at the top level.
- Reset during any operation immediately restores the reset values and forgets the start indication and outstanding work.
- Changes on the static address inputs take effect only when the corresponding address is next used. The initial trap base is captured only at boot.

## Where it is used

This is the top module of this design configuration. Nothing else instantiates it.

---

## Files

Edit: `cv32e40p_core.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_if_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_core`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `pulp_clock_en_i` | in | 1 |  |
| `scan_cg_en_i` | in | 1 |  |
| `boot_addr_i` | in | 32 |  |
| `mtvec_addr_i` | in | 32 |  |
| `dm_halt_addr_i` | in | 32 |  |
| `hart_id_i` | in | 32 |  |
| `dm_exception_addr_i` | in | 32 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `data_gnt_i` | in | 1 |  |
| `data_rvalid_i` | in | 1 |  |
| `data_rdata_i` | in | 32 |  |
| `apu_gnt_i` | in | 1 |  |
| `apu_rvalid_i` | in | 1 |  |
| `apu_result_i` | in | 32 |  |
| `apu_flags_i` | in | 5 |  |
| `irq_i` | in | 32 |  |
| `debug_req_i` | in | 1 |  |
| `fetch_enable_i` | in | 1 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `data_req_o` | out | 1 | |
| `data_we_o` | out | 1 | |
| `data_be_o` | out | 4 | |
| `data_addr_o` | out | 32 | |
| `data_wdata_o` | out | 32 | |
| `apu_busy_o` | out | 1 | |
| `apu_req_o` | out | 1 | |
| `apu_operands_o` | out | 96 | |
| `apu_op_o` | out | 6 | |
| `apu_flags_o` | out | 15 | |
| `irq_ack_o` | out | 1 | |
| `irq_id_o` | out | 5 | |
| `debug_havereset_o` | out | 1 | |
| `debug_running_o` | out | 1 | |
| `debug_halted_o` | out | 1 | |
| `core_sleep_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_core.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_if_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
