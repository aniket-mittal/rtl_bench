# Implement `mor1kx_cpu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_cpu`, removed. `mor1kx_cpu.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_cpu` is used and which submodules you can instantiate (`mor1kx_cpu_cappuccino`, `mor1kx_cpu_espresso`, `mor1kx_cpu_prontoespresso`).

It is instantiated in `design/mor1kx.v` (module `mor1kx`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_CPU = "CAPPUCCINO"`, `FEATURE_DATACACHE = "NONE"`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `OPTION_DCACHE_LIMIT_WIDTH = 32`, `OPTION_DCACHE_SNOOP = "NONE"`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1`, `FEATURE_TIMER = "ENABLED"`, `FEATURE_DEBUGUNIT = "NONE"`, `FEATURE_PERFCOUNTERS = "NONE"`, `OPTION_PERFCOUNTERS_NUM = 0`, `FEATURE_MAC = "NONE"`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_PIC = "ENABLED"`, `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0`, `FEATURE_DSX = "ENABLED"`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `FEATURE_FASTCONTEXTS = "NONE"`, `OPTION_RF_CLEAR_ON_INIT = 0`, `OPTION_RF_NUM_SHADOW_GPR = 0`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_RESET_PC = 256`, `OPTION_TCM_FETCHER = "DISABLED"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `OPTION_SHIFTER = "BARREL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_MSYNC = "ENABLED"`, `FEATURE_PSYNC = "NONE"`, `FEATURE_CSYNC = "NONE"`, `FEATURE_ATOMIC = "ENABLED"`, `FEATURE_FPU = "NONE"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `FEATURE_STORE_BUFFER = "ENABLED"`, `OPTION_STORE_BUFFER_DEPTH_WIDTH = 8`, `FEATURE_MULTICORE = "NONE"`, `FEATURE_TRACEPORT_EXEC = "NONE"`, `FEATURE_BRANCH_PREDICTOR = "SIMPLE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_cpu` is the CPU-core selection wrapper of the mor1kx OpenRISC processor. It sits between the bus-level top module `mor1kx` and one of several pipeline implementations. `OPTION_CPU` selects the implementation at elaboration time, and the wrapper passes parameters and ports through to it.

The wrapper **adds no logic of its own**: no registers, state machines, gating, muxing, tie-offs or reset handling. Every output is driven directly by the same-named output of the selected core. All cycle-by-cycle behaviour, latencies, handshakes and reset values therefore come from that core, which already exists in the read-only design and must be reused, not re-implemented.

## Parameters

### Graded configuration

| Parameter | Graded value | Meaning |
|---|---|---|
| `OPTION_OPERAND_WIDTH` | 32 | Data and address width |
| `OPTION_CPU` | "CAPPUCCINO" | Selects the core implementation |
| `FEATURE_DATACACHE` | "NONE" | Data cache enable |
| `OPTION_DCACHE_BLOCK_WIDTH` / `_SET_WIDTH` / `_WAYS` / `_LIMIT_WIDTH` | 5 / 9 / 2 / 32 | Data cache block size (log2), sets (log2), associativity, cacheable address limit width |
| `OPTION_DCACHE_SNOOP` | "NONE" | Data cache bus snooping |
| `FEATURE_DMMU`, `FEATURE_DMMU_HW_TLB_RELOAD` | "NONE", "NONE" | Data MMU and its hardware TLB reload |
| `OPTION_DMMU_SET_WIDTH`, `OPTION_DMMU_WAYS` | 6, 1 | Data TLB geometry |
| `FEATURE_INSTRUCTIONCACHE` | "NONE" | Instruction cache enable |
| `OPTION_ICACHE_BLOCK_WIDTH` / `_SET_WIDTH` / `_WAYS` / `_LIMIT_WIDTH` | 5 / 9 / 2 / 32 | Instruction cache geometry and cacheable limit width |
| `FEATURE_IMMU`, `FEATURE_IMMU_HW_TLB_RELOAD` | "NONE", "NONE" | Instruction MMU and its hardware TLB reload |
| `OPTION_IMMU_SET_WIDTH`, `OPTION_IMMU_WAYS` | 6, 1 | Instruction TLB geometry |
| `FEATURE_TIMER` | "ENABLED" | Tick timer |
| `FEATURE_DEBUGUNIT` | "NONE" | Debug unit |
| `FEATURE_PERFCOUNTERS`, `OPTION_PERFCOUNTERS_NUM` | "NONE", 0 | Performance counters and their number |
| `FEATURE_MAC` | "NONE" | MAC unit |
| `FEATURE_SYSCALL`, `FEATURE_TRAP`, `FEATURE_RANGE` | "ENABLED" each | Syscall, trap and range exceptions |
| `FEATURE_PIC`, `OPTION_PIC_TRIGGER`, `OPTION_PIC_NMI_WIDTH` | "ENABLED", "LEVEL", 0 | Interrupt controller, its trigger mode, number of non-maskable interrupts |
| `FEATURE_DSX` | "ENABLED" | Delay-slot exception status bit |
| `FEATURE_OVERFLOW`, `FEATURE_CARRY_FLAG` | "ENABLED" each | Overflow and carry flags |
| `FEATURE_FASTCONTEXTS` | "NONE" | Fast context switching |
| `OPTION_RF_CLEAR_ON_INIT`, `OPTION_RF_NUM_SHADOW_GPR` | 0, 0 | Register file initial clear, shadow register sets |
| `OPTION_RF_ADDR_WIDTH`, `OPTION_RF_WORDS` | 5, 32 | Register file address width and depth |
| `OPTION_RESET_PC` | 256 | Reset program counter |
| `OPTION_TCM_FETCHER` | "DISABLED" | Tightly coupled memory fetcher (used only by Pronto Espresso) |
| `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER` | "THREESTAGE", "SERIAL" | Multiplier and divider implementation |
| `OPTION_SHIFTER` | "BARREL" | Shifter implementation |
| `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_EXT`, `FEATURE_CMOV`, `FEATURE_FFL1` | "ENABLED", "ENABLED", "NONE", "NONE", "ENABLED", "ENABLED" | Optional ALU instructions |
| `FEATURE_MSYNC`, `FEATURE_PSYNC`, `FEATURE_CSYNC` | "ENABLED", "NONE", "NONE" | Synchronisation instructions |
| `FEATURE_ATOMIC` | "ENABLED" | Atomic load-linked and store-conditional |
| `FEATURE_FPU` | "NONE" | Floating point unit |
| `FEATURE_CUST1` to `FEATURE_CUST8` | "NONE" | Custom instructions |
| `FEATURE_STORE_BUFFER`, `OPTION_STORE_BUFFER_DEPTH_WIDTH` | "ENABLED", 8 | Store buffer and its depth (log2) |
| `FEATURE_MULTICORE` | "NONE" | Multicore support |
| `FEATURE_TRACEPORT_EXEC` | "NONE" | Execution trace port |
| `FEATURE_BRANCH_PREDICTOR` | "SIMPLE" | Branch predictor type |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock and reset | `clk`, `rst` | Core clock and reset, passed straight to the core |
| Instruction bus | inputs `ibus_err_i`, `ibus_ack_i`, `ibus_dat_i`; outputs `ibus_adr_o`, `ibus_req_o`, `ibus_burst_o` | Fetch error, acknowledge and instruction data; fetch address, request and burst indication |
| Data bus | inputs `dbus_err_i`, `dbus_ack_i`, `dbus_dat_i`; outputs `dbus_adr_o`, `dbus_dat_o`, `dbus_req_o`, `dbus_bsel_o`, `dbus_we_o`, `dbus_burst_o` | Load/store error, acknowledge and read data; address, write data, request, byte selects, write enable and burst |
| Interrupts | `irq_i` | 32 external interrupt lines |
| Debug | inputs `du_addr_i`, `du_stb_i`, `du_dat_i`, `du_we_i`, `du_stall_i`; outputs `du_dat_o`, `du_ack_o`, `du_stall_o` | Debug SPR access (address, strobe, write data, write enable, read data, acknowledge), external stall request and core stall indication |
| Trace | `traceport_exec_valid_o`, `_pc_o`, `_jb_o`, `_jal_o`, `_jr_o`, `_jbtarget_o`, `_insn_o`, `_wbdata_o`, `_wbreg_o`, `_wben_o` (all prefixed `traceport_exec`) | Executed-instruction trace: valid, PC, jump/branch, jump-and-link and jump-register indicators, target, instruction, writeback data, register and enable |
| SPR bus | `spr_bus_addr_o`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` | SPR access issued to external units |
| SPR bus returns | `spr_bus_dat_X_i`, `spr_bus_ack_X_i` for X in dmmu, immu, mac, pmu, pcu, fpu | Read data and acknowledge from external SPR units |
| Status | `spr_sr_o` | Low 16 bits of the supervision register |
| Multicore | `multicore_coreid_i`, `multicore_numcores_i` | This core's ID and the number of cores |
| Snoop | `snoop_adr_i`, `snoop_en_i` | Snooped bus write address and strobe |

## Submodules and structure

The selection uses a `generate` construct with one conditional branch per core type. Keep the block and instance names below, since they give the same hierarchy as the original (which helps equivalence matching and hierarchical references).

| `OPTION_CPU` | Generate block name | Module | Instance name |
|---|---|---|---|
| "CAPPUCCINO" (graded) | `cappuccino` | `mor1kx_cpu_cappuccino` | `mor1kx_cpu` |
| "ESPRESSO" | `espresso` | `mor1kx_cpu_espresso` | `mor1kx_cpu` |
| "PRONTO_ESPRESSO" | `prontoespresso` | `mor1kx_cpu_prontoespresso` | `mor1kx_cpu` |

For any other value, no core is instantiated. An `initial` block prints an error saying that `OPTION_CPU` (showing its value) is not valid, then calls `$finish`.

### Cappuccino connection (the graded case)

**Parameters.** Pass every wrapper parameter to the same-named parameter of `mor1kx_cpu_cappuccino`, **except `OPTION_CPU` and `OPTION_TCM_FETCHER`**, which are not passed. All others must be passed explicitly. Do not rely on the submodule's defaults, which may differ from the wrapper's.

**Ports.** Connect each of the following to the same-named submodule port, at full width:

- `clk` and `rst`.
- All instruction bus, data bus, interrupt and debug ports.
- All ten `traceport_exec_*` outputs.
- All four SPR bus outputs and `spr_sr_o`.
- The data and acknowledge inputs for **mac, pmu, pcu and fpu**.
- `multicore_coreid_i`, `multicore_numcores_i`, `snoop_adr_i` and `snoop_en_i`.

**Not connected:** `spr_bus_dat_dmmu_i`, `spr_bus_ack_dmmu_i`, `spr_bus_dat_immu_i` and `spr_bus_ack_immu_i`. The Cappuccino core handles its MMUs internally, so these four wrapper inputs have no effect on any output.

### Other cores (not graded)

These follow the same name-for-name scheme, with these differences:

| Aspect | Espresso | Pronto Espresso |
|---|---|---|
| Parameters passed | The subset of wrapper parameters that the module declares and the original wrapper forwards (see the list below) | Same as Espresso, plus `OPTION_TCM_FETCHER` |
| SPR return inputs | All six units, including dmmu and immu | All six units |
| Trace outputs and snoop inputs | Not connected | Not connected |
| `multicore_coreid_i` | Connected | Connected |
| `multicore_numcores_i` | Not connected | Not connected |

The forwarded subset for these two cores is:

- `OPTION_OPERAND_WIDTH`
- `FEATURE_DATACACHE` and the D-cache block width, set width and ways
- `FEATURE_DMMU`
- `FEATURE_INSTRUCTIONCACHE` and the I-cache block width, set width and ways
- `FEATURE_IMMU`
- `FEATURE_PIC`, `FEATURE_TIMER`, `FEATURE_DEBUGUNIT`, `FEATURE_PERFCOUNTERS`, `FEATURE_MAC`, `FEATURE_MULTICORE`
- `FEATURE_SYSCALL`, `FEATURE_TRAP`, `FEATURE_RANGE`
- `OPTION_PIC_TRIGGER`, `OPTION_PIC_NMI_WIDTH`
- `FEATURE_DSX`, `FEATURE_FASTCONTEXTS`, `FEATURE_OVERFLOW`, `FEATURE_CARRY_FLAG`
- `OPTION_RF_ADDR_WIDTH`, `OPTION_RF_WORDS`, `OPTION_RESET_PC`
- `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER`
- `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_EXT`, `FEATURE_CMOV`, `FEATURE_FFL1`
- `FEATURE_MSYNC`, `FEATURE_PSYNC`, `FEATURE_CSYNC`
- `FEATURE_CUST1` to `FEATURE_CUST8`
- `OPTION_SHIFTER`

Outputs left unconnected for these cores, such as the trace port, are undriven by the wrapper.

## Behaviour, timing and corner cases

- Every output equals the corresponding core output in the same cycle. The wrapper adds zero latency.
- `rst`, including single-cycle random assertions, goes unmodified to the core. All reset behaviour is the core's.
- Unused or illegal input combinations, such as simultaneous bus acknowledge and error, need no wrapper handling.
- Disabled features (debug unit, trace port and so on) must not be tied off in the wrapper. Whatever the core drives is the required value.

## Simulation-only monitor hooks (optional, no effect on grading)

The original also provides Verilator-public debug aids that affect no output:

- `monitor_*` wires: clock, execute instruction, advance and PC, flag set, clear, stored and effective values, SR, ESR, EPCR, EEAR, register file write data and branch mispredict. These are driven by hierarchical references into the core.
- A `monitor` generate block exposing `get_gpr` and `set_gpr`, which forward to the core's routines of the same names.

All hierarchical references, tasks and functions are excluded from synthesis (`translate_off` / `ifndef SYNTHESIS`). You may omit them. If you add them, keep them under the same guards so they cannot disturb synthesis or equivalence checking.

## Where it is used

`design/mor1kx.v` (module `mor1kx`) instantiates `mor1kx_cpu`.

- Its `OPTION_CPU` is set from the top-level parameter `OPTION_CPU0`. The other configuration parameters shown in the instantiation are forwarded from same-named parameters of `mor1kx`.
- The instantiation template leaves all the `spr_bus_dat_*_i` and `spr_bus_ack_*_i` inputs (dmmu, immu, mac, pmu, pcu, fpu) explicitly unconnected.
- The remaining ports follow the Verilog auto-instantiation convention of connecting to same-named signals in `mor1kx`, where they link to the bus bridges and the top-level interrupt, debug, trace, multicore and snoop interfaces. Check that file for the exact nets.

Grading drives all wrapper inputs randomly, whatever the top level does with them.

---

## Files

Edit: `mor1kx_cpu.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_cpu`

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
| `multicore_numcores_i` | in | 32 |  |
| `snoop_adr_i` | in | 32 |  |
| `snoop_en_i` | in | 1 |  |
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
| `traceport_exec_valid_o` | out | 1 | |
| `traceport_exec_pc_o` | out | 32 | |
| `traceport_exec_jb_o` | out | 1 | |
| `traceport_exec_jal_o` | out | 1 | |
| `traceport_exec_jr_o` | out | 1 | |
| `traceport_exec_jbtarget_o` | out | 32 | |
| `traceport_exec_insn_o` | out | 32 | |
| `traceport_exec_wbdata_o` | out | 32 | |
| `traceport_exec_wbreg_o` | out | 5 | |
| `traceport_exec_wben_o` | out | 1 | |
| `spr_bus_addr_o` | out | 16 | |
| `spr_bus_we_o` | out | 1 | |
| `spr_bus_stb_o` | out | 1 | |
| `spr_bus_dat_o` | out | 32 | |
| `spr_sr_o` | out | 16 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_cpu.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
