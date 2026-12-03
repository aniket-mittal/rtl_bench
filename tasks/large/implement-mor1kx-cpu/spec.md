# Implement `mor1kx_cpu` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_cpu`, removed. `mor1kx_cpu.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_cpu` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx.v` (module `mor1kx`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_CPU = "CAPPUCCINO"`, `FEATURE_DATACACHE = "NONE"`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `OPTION_DCACHE_LIMIT_WIDTH = 32`, `OPTION_DCACHE_SNOOP = "NONE"`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1`, `FEATURE_TIMER = "ENABLED"`, `FEATURE_DEBUGUNIT = "NONE"`, `FEATURE_PERFCOUNTERS = "NONE"`, `OPTION_PERFCOUNTERS_NUM = 0`, `FEATURE_MAC = "NONE"`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_PIC = "ENABLED"`, `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0`, `FEATURE_DSX = "ENABLED"`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `FEATURE_FASTCONTEXTS = "NONE"`, `OPTION_RF_CLEAR_ON_INIT = 0`, `OPTION_RF_NUM_SHADOW_GPR = 0`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_RESET_PC = 256`, `OPTION_TCM_FETCHER = "DISABLED"`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `OPTION_SHIFTER = "BARREL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_MSYNC = "ENABLED"`, `FEATURE_PSYNC = "NONE"`, `FEATURE_CSYNC = "NONE"`, `FEATURE_ATOMIC = "ENABLED"`, `FEATURE_FPU = "NONE"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `FEATURE_STORE_BUFFER = "ENABLED"`, `OPTION_STORE_BUFFER_DEPTH_WIDTH = 8`, `FEATURE_MULTICORE = "NONE"`, `FEATURE_TRACEPORT_EXEC = "NONE"`, `FEATURE_BRANCH_PREDICTOR = "SIMPLE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_cpu` is the processor core of the mor1kx OpenRISC (OR1K) design, as seen by the enclosing `mor1kx` module. It presents one fixed port list for whichever CPU variant `OPTION_CPU` selects. It executes instructions from the instruction bus, performs loads and stores on the data bus, takes interrupts, and gives access to special-purpose registers (SPRs) through the debug and external SPR interfaces.

Only `OPTION_CPU = "CAPPUCCINO"` is graded. **The cycle-exact contract is conformance:** every driven output must match, in every cycle, the port behaviour of the Cappuccino-variant OR1K CPU core supplied read-only in the design sources, configured and connected as described below. This module adds no latency, buffering, gating, inversion or reset behaviour at its boundary.

## Parameters

- Each parameter configures the identically named property of the selected CPU variant. Its value must apply unchanged, including all values that differ from that variant's own defaults.
- `OPTION_CPU` selects the variant: `"CAPPUCCINO"`, `"ESPRESSO"` or `"PRONTO_ESPRESSO"`. Only the first is graded. Any other string is a configuration error: simulation prints a message that `OPTION_CPU` is not valid and finishes.
- `OPTION_TCM_FETCHER` has no effect for Cappuccino.
- `OPTION_OPERAND_WIDTH` sets the data and address width (32).
- `OPTION_RESET_PC` (256) is the reset program-counter value.
- The `FEATURE_*` and remaining `OPTION_*` parameters enable or size caches, MMUs, timer, PIC, debug, exceptions, arithmetic and optional instructions, register file, store buffer, tracing and branch prediction, as their names indicate. Use the graded values supplied with the task.

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Core clock and active-high reset |
| Instruction bus | `ibus_req_o`, `ibus_adr_o`, `ibus_burst_o` | Fetch request, address, burst indication |
| | `ibus_ack_i`, `ibus_err_i`, `ibus_dat_i` | Fetch completion, bus error, instruction word |
| Data bus | `dbus_req_o`, `dbus_adr_o`, `dbus_dat_o`, `dbus_bsel_o`, `dbus_we_o`, `dbus_burst_o` | Access request, address, store data, byte lanes, write, burst |
| | `dbus_ack_i`, `dbus_err_i`, `dbus_dat_i` | Completion, bus error, load data |
| Interrupts | `irq_i` | 32 interrupt request lines |
| Debug | `du_addr_i`, `du_stb_i`, `du_we_i`, `du_dat_i` | SPR access address, strobe, write, write data |
| | `du_dat_o`, `du_ack_o` | Read data, acknowledge |
| | `du_stall_i`, `du_stall_o` | Stall request into the core, stall indication out |
| Trace | `traceport_exec_*_o` | Executed-instruction trace: valid, PC, branch/jump kind, target, instruction, writeback data, register and enable |
| SPR bus | `spr_bus_addr_o`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` | SPR access to external units |
| | `spr_bus_dat_{mac,pmu,pcu,fpu}_i`, `spr_bus_ack_{mac,pmu,pcu,fpu}_i` | Read data and acknowledge from those external units |
| | `spr_bus_dat_{dmmu,immu}_i`, `spr_bus_ack_{dmmu,immu}_i` | External MMU responses (see below) |
| Status | `spr_sr_o` | Low 16 bits of the supervision register |
| Multicore | `multicore_coreid_i`, `multicore_numcores_i` | Core identifier and core count |
| Snoop | `snoop_adr_i`, `snoop_en_i` | Snooped address and its qualifier |

## Behaviour and timing contract

- **Connection:** all inputs and outputs correspond one-to-one, by name and full width, with the selected core's ports.
- **Ignored inputs:** in the Cappuccino configuration, `spr_bus_dat_dmmu_i`, `spr_bus_ack_dmmu_i`, `spr_bus_dat_immu_i` and `spr_bus_ack_immu_i` have **no effect on any output**. MMU SPR behaviour comes from the core itself. Do not merge these inputs into any response.
- **Other inputs:** `multicore_numcores_i`, `snoop_adr_i` and `snoop_en_i` are passed to the core, as are all MAC, PMU, PCU and FPU responses. Whether they affect an output is determined by the core under the given parameters.
- **Timing:** combinational paths, registered outputs, latencies, handshakes, stalls, flushes, exception priority and back-to-back behaviour are exactly those of the core.
- **Reset:** `rst` goes directly to the core. Reset values and the effect of mid-operation reset are the core's. Do not add synchronisation or output masking.
- **Random or illegal stimulus:** unsolicited acknowledges, simultaneous acknowledge and error, illegal instructions, arbitrary debug addresses and changing interrupts receive no filtering here.
- **Idle outputs:** whether they hold, clear or follow inputs is likewise unchanged from the core. This includes the trace outputs when tracing is disabled.

## Port encodings

This boundary defines no new encodings. Instructions, SPR addresses and exception behaviour follow the OR1K definitions in `mor1kx-defines.v`, as implemented by the core.

`spr_sr_o` bit positions are:

| Bits | Fields, in ascending bit order |
|---|---|
| 0–3 | SM, TEE, IEE, DCE |
| 4–7 | ICE, DME, IME, LEE |
| 8–11 | CE, F, CY, OV |
| 12–15 | OVE, DSX, EPH, FO |

SPR addresses on `du_addr_i` and `spr_bus_addr_o` are 16 bits: group in bits [15:11], index in bits [10:0].

## Corner cases

- Parameters left at this module's header defaults must still be applied to the core explicitly where relevant. The core's own defaults must not be assumed to match.
- `OPTION_CPU` is a selector only, and variant selection happens at elaboration. It cannot change at run time.
- Simulation-only debugging or register-inspection hooks are not part of the port contract and are not graded by output comparison.

## Where it is used

`design/mor1kx.v` (module `mor1kx`) instantiates this module, passing its configuration parameters through, with `OPTION_CPU` set from `OPTION_CPU0`.

In that context, the instruction and data bus signals connect to the top level's bus interface logic. Interrupt, debug, trace, multicore and snoop signals connect to the corresponding system-level signals. The instantiation template leaves all external SPR response inputs (DMMU, IMMU, MAC, PMU, PCU, FPU data and acknowledge) unconnected. Grading nevertheless randomizes them, so follow the connectivity rules above.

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
