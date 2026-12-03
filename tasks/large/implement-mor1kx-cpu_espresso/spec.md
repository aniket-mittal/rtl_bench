# Implement `mor1kx_cpu_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_cpu_espresso`, removed. `mor1kx_cpu_espresso.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_cpu_espresso` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_cpu.v` (module `mor1kx_cpu`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `FEATURE_DATACACHE = "NONE"`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `FEATURE_TIMER = "ENABLED"`, `FEATURE_DEBUGUNIT = "NONE"`, `FEATURE_PERFCOUNTERS = "NONE"`, `FEATURE_MAC = "NONE"`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_PIC = "ENABLED"`, `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0`, `FEATURE_DSX = "ENABLED"`, `FEATURE_FASTCONTEXTS = "NONE"`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_RESET_PC = 256`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_MSYNC = "ENABLED"`, `FEATURE_PSYNC = "NONE"`, `FEATURE_CSYNC = "NONE"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `OPTION_SHIFTER = "BARREL"`, `FEATURE_MULTICORE = "NONE"`, `FEATURE_TRACEPORT_EXEC = "NONE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_cpu_espresso` is the complete CPU core of the "espresso" variant of mor1kx, a 32-bit OpenRISC 1000 (ORBIS32) processor with one branch delay slot. It fetches instructions on the instruction bus, executes them in order, accesses data on the data bus, and holds the architectural registers and system SPRs, including exception, tick-timer and interrupt-controller state.

## Parameters

Parameters have their usual mor1kx meanings (`FEATURE_*` selects an optional capability, `OPTION_*` sizes or configures it). Graded points that affect behaviour:

- Execution starts at `OPTION_RESET_PC` = 0x100. The register file is 32 × 32 bits.
- Multiply is multi-cycle (`THREESTAGE`), divide is serial, and shifts use a barrel shifter. Add-with-carry, arithmetic right shift, conditional move, find-first/last-one and `l.msync` are supported. Rotate, sign/zero extension, MAC and custom instructions are not.
- Syscall, trap, range, tick timer, level-triggered PIC (no NMIs) and delay-slot exception flag are enabled. Caches, MMUs, debug unit and performance counters are absent.
- **Overflow exception to the top-level setting:** although `FEATURE_OVERFLOW` = "ENABLED", arithmetic never updates SR[OV] (see below).

## Ports

| Group | Meaning |
|---|---|
| `clk`, `rst` | Rising-edge clock; reset. |
| `ibus_*` | Instruction fetch: request, byte address, returned word, acknowledge, error. |
| `dbus_*` | Load/store: request, address, write data, read data, byte selects, write enable, acknowledge, error. |
| `irq_i` | 32 level-sensitive interrupt lines. |
| `du_*` | Debug SPR access and stall interface. |
| `spr_bus_*` | SPR address, write, strobe and write data to external units; per-unit read data and acknowledge. |
| `spr_sr_o` | Low 16 bits of the supervision register. |
| `multicore_coreid_i` | Core identifier input. |

## Behaviour and timing contract

**Buses.** A transfer completes in a cycle where the request is active and ack or err is seen. Both inputs may be randomly asserted at other times, so their effect must match the reference's handshake exactly. `ibus_burst_o` and `dbus_burst_o` are always 0. An instruction bus error leads to the bus-error exception for that fetch. A data bus error leads to the bus-error exception for that load or store.

**Execution.** Instructions complete in program order. Loads, stores, multiply, divide and external SPR accesses hold further progress until they finish. Jumps and branches execute their delay slot before the target. An exception redirects fetch to its vector. `l.rfe` restores SR from ESR and resumes at EPCR.

**Debug.** With no debug unit, debug SPR accesses are not serviced.

**Reset.** Execution restarts at 0x100. SR returns to its reset value, 0x8001 (FO and SM set), as seen on `spr_sr_o`. Any outstanding operation is abandoned.

## Port encodings

**`spr_sr_o` bits:** 0 SM, 1 TEE, 2 IEE, 3 DCE, 4 ICE, 5 DME, 6 IME, 7 LEE, 8 CE, 9 F, 10 CY, 11 OV, 12 OVE, 13 DSX, 14 EPH, 15 FO.

**Instructions** use the standard OR1K encodings, with the major opcode in `ibus_dat_i[31:26]`. Unsupported or reserved encodings raise the illegal-instruction exception, according to the decoding rules of this configuration.

**Exception vectors:**

| Cause | Vector |
|---|---|
| Reset | 0x100 |
| Bus error | 0x200 |
| Tick timer | 0x500 |
| Alignment | 0x600 |
| Illegal instruction | 0x700 |
| External interrupt | 0x800 |
| Range | 0xB00 |
| Syscall | 0xC00 |
| Trap | 0xE00 |

**Arithmetic flags**

- Add, subtract, multiply and divide **never set or clear SR[OV]**. This includes signed add/subtract overflow, multiply overflow and divide-by-zero.
- Consequently, ALU overflow never raises the range exception (0xB00), even with SR[OVE] = 1.
- SR[OV] changes only through explicit state writes or restoration, such as `l.mtspr` to SR or `l.rfe`, and reset.
- SR[CY] **is still updated** by arithmetic. For addition it reflects unsigned carry out of bit 31, and for subtraction unsigned borrow. Add-with-carry includes the incoming CY. Unsigned divide-by-zero sets CY.

**Data lanes** are big-endian:

| Access | Address low bits | `dbus_bsel_o` |
|---|---|---|
| Byte | 00 / 01 / 10 / 11 | 1000 / 0100 / 0010 / 0001 |
| Halfword | 00 / 10 | 1100 / 0011 |
| Word | 00 | 1111 |

Misaligned halfword or word accesses raise the alignment exception.

## SPR accesses and corner cases

- The SPR group is address bits [15:11]. External read data and acknowledge come only from the port pair belonging to the addressed unit. Acknowledges from other units must not complete the access.
- **Data-cache (group 3) and instruction-cache (group 4) accesses** have no external data or acknowledge ports. Their return path is unconnected: treat read data as 0 and acknowledge as never asserted. No `spr_bus_dat_*_i` or `spr_bus_ack_*_i` port substitutes for it. An `l.mfspr` or `l.mtspr` that depends on that acknowledge therefore does not complete normally. This rule is inferred from the missing connections and should be confirmed by equivalence check.
- Random inputs can assert ack and err together, assert either without a request, change read data every cycle, and apply reset during any operation.
- Interrupt lines are levels. Recognition depends on the PIC mask and SR[IEE]. Tick-timer recognition depends on SR[TEE].

## Where it is used

`design/mor1kx_cpu.v` (module `mor1kx_cpu`) instantiates this block for the espresso configuration and passes its parameters through. The instance's ports provide the core's instruction bus, data bus, interrupt, debug, external SPR and core-ID connections from the enclosing level.

---

## Files

Edit: `mor1kx_cpu_espresso.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_cpu_espresso`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `ibus_err_i` | in | 1 |  |
| `ibus_ack_i` | in | 1 |  |
| `ibus_dat_i` | in | 32 |  |
| `dbus_err_i` | in | 1 |  |
| `dbus_ack_i` | in | 1 |  |
| `dbus_dat_i` | in | 32 |  |
| `irq_i` | in | 32 |  |
| `du_addr_i` | in | 16 |  |
| `du_stb_i` | in | 1 |  |
| `du_dat_i` | in | 32 |  |
| `du_we_i` | in | 1 |  |
| `du_stall_i` | in | 1 |  |
| `spr_bus_dat_dmmu_i` | in | 32 |  |
| `spr_bus_ack_dmmu_i` | in | 1 |  |
| `spr_bus_dat_immu_i` | in | 32 |  |
| `spr_bus_ack_immu_i` | in | 1 |  |
| `spr_bus_dat_mac_i` | in | 32 |  |
| `spr_bus_ack_mac_i` | in | 1 |  |
| `spr_bus_dat_pmu_i` | in | 32 |  |
| `spr_bus_ack_pmu_i` | in | 1 |  |
| `spr_bus_dat_pcu_i` | in | 32 |  |
| `spr_bus_ack_pcu_i` | in | 1 |  |
| `spr_bus_dat_fpu_i` | in | 32 |  |
| `spr_bus_ack_fpu_i` | in | 1 |  |
| `multicore_coreid_i` | in | 32 |  |
| `ibus_adr_o` | out | 32 | |
| `ibus_req_o` | out | 1 | |
| `ibus_burst_o` | out | 1 | |
| `dbus_adr_o` | out | 32 | |
| `dbus_dat_o` | out | 32 | |
| `dbus_req_o` | out | 1 | |
| `dbus_bsel_o` | out | 4 | |
| `dbus_we_o` | out | 1 | |
| `dbus_burst_o` | out | 1 | |
| `du_dat_o` | out | 32 | |
| `du_ack_o` | out | 1 | |
| `du_stall_o` | out | 1 | |
| `spr_bus_addr_o` | out | 16 | |
| `spr_bus_we_o` | out | 1 | |
| `spr_bus_stb_o` | out | 1 | |
| `spr_bus_dat_o` | out | 32 | |
| `spr_sr_o` | out | 16 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_cpu_espresso.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
