# Implement `mor1kx` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx`, removed. `mor1kx.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_CPU0 = "CAPPUCCINO"`, `FEATURE_DATACACHE = "NONE"`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `OPTION_DCACHE_LIMIT_WIDTH = 32`, `OPTION_DCACHE_SNOOP = "NONE"`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1`, `FEATURE_TIMER = "ENABLED"`, `FEATURE_DEBUGUNIT = "NONE"`, `FEATURE_PERFCOUNTERS = "NONE"`, `OPTION_PERFCOUNTERS_NUM = 0`, `FEATURE_MAC = "NONE"`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_PIC = "ENABLED"`, `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0`, `FEATURE_DSX = "ENABLED"`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `FEATURE_FASTCONTEXTS = "NONE"`, `OPTION_RF_CLEAR_ON_INIT = 0`, `OPTION_RF_NUM_SHADOW_GPR = 0`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_RESET_PC = 256`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_ATOMIC = "ENABLED"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `FEATURE_FPU = "NONE"`, `OPTION_SHIFTER = "BARREL"`, `FEATURE_STORE_BUFFER = "ENABLED"`, `OPTION_STORE_BUFFER_DEPTH_WIDTH = 8`, `FEATURE_MULTICORE = "NONE"`, `FEATURE_TRACEPORT_EXEC = "NONE"`, `FEATURE_BRANCH_PREDICTOR = "SIMPLE"`, `BUS_IF_TYPE = "WISHBONE32"`, `IBUS_WB_TYPE = "B3_READ_BURSTING"`, `DBUS_WB_TYPE = "CLASSIC"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx` is the top level of an OpenRISC 1000 processor. It presents the design's processor core (CPU variant `OPTION_CPU0`) to the outside world through two independent 32-bit Wishbone masters, one for instructions (`iwbm_*`) and one for data (`dwbm_*`). It also exposes interrupt, debug, trace, multicore and snoop ports. It adds no architectural function beyond the core and the Wishbone protocol adaptation. Cycle-exact behaviour is that of the processor core and Wishbone master bridge already provided in the design, configured as below.

## Parameters

- Every core-related parameter (all except `BUS_IF_TYPE`, `IBUS_WB_TYPE` and `DBUS_WB_TYPE`) configures the processor core and must reach it unchanged. `OPTION_CPU0` supplies the core's CPU-variant selection. This includes widths, cache and MMU options, ISA feature switches, register file options, `OPTION_RESET_PC` (256, i.e. 0x100), multiplier, divider, shifter, store buffer, trace port and branch predictor choices.
- `BUS_IF_TYPE`: only "WISHBONE32" is legal. Any other value is a configuration error: simulation prints an error and finishes.
- `IBUS_WB_TYPE` ("B3_READ_BURSTING") and `DBUS_WB_TYPE` ("CLASSIC") select the Wishbone protocol of each master.
- Burst length of a master is 1 when its cache is "NONE". With a cache enabled, it is 4 for a cache block width of 4, 8 for a block width of 5, and otherwise 1. The graded configuration uses 1 on both masters.

## Ports

| Group | Meaning |
|---|---|
| `clk`, `rst` | Rising-edge clock; active-high reset for the core and both bus masters |
| `iwbm_*` | Instruction Wishbone master; read only |
| `dwbm_*` | Data Wishbone master; loads and stores |
| `irq_i` | 32 interrupt request lines, to the core (level triggered) |
| `du_addr_i`, `du_stb_i`, `du_dat_i`, `du_we_i`, `du_dat_o`, `du_ack_o` | Debug access port of the core |
| `du_stall_i`, `du_stall_o` | Debug stall request to, and stall indication from, the core |
| `traceport_exec_*` | Execution trace outputs of the core |
| `multicore_coreid_i`, `multicore_numcores_i` | Core identifier and core count, to the core |
| `snoop_adr_i`, `snoop_en_i` | Snoop address and enable, to the core |

## Behaviour and timing contract

### Core-connected ports

`irq_i`, the `du_*` inputs, multicore inputs and snoop inputs go to the core unmodified. `du_dat_o`, `du_ack_o`, `du_stall_o` and all `traceport_exec_*` outputs are the core's corresponding outputs, with no added latency, gating or reset logic. Their idle and reset values are the core's.

No external special-purpose-register units exist (DMMU, IMMU, MAC, power management, performance counter or FPU units outside the core). The core's response inputs for these are left unconnected, not driven by new logic. The core's external SPR bus and status register outputs are unused.

### Data master (CLASSIC, burst length 1)

Call the core's data-bus request, a core output, "the data request".

`dwbm_cyc_o` and `dwbm_stb_o` are always equal. They are **not** simply the data request. Both are 1 exactly when the data request is 1 and the master is not in a suppressed cycle. A cycle is suppressed when either:

- `dwbm_ack_i` or `dwbm_err_i` was 1 at the most recent rising edge, or
- `rst` was 1 at that edge.

Consequences:

- After a terminating ack or error, strobe and cycle are low for the following cycle, even if the data request stays high or a new back-to-back access is pending.
- If ack or error is sampled high on consecutive edges, suppression continues. The first cycle after an edge that samples both low (with `rst` low) is unsuppressed.
- Any sampled ack or error counts, including one arriving while `dwbm_stb_o` is low or with no request. Simultaneous ack and error behave like either one alone.
- The current-cycle value of `dwbm_ack_i`/`dwbm_err_i` does not itself drop the strobe; the effect begins after the edge.
- Reset puts the master in the suppressed condition. The first cycle after `rst` is released therefore still has strobe and cycle low, and normal operation can resume after the first edge sampling `rst`, ack and error all low. Whether suppression begins immediately when `rst` rises or at the next edge follows the design-wide reset convention (`OR_ASYNC_RST` in `mor1kx-defines.v`).

The other data-master signals are combinational pass-throughs, not affected by suppression:

| Signal | Value |
|---|---|
| `dwbm_adr_o` | Core data address, low 32 bits |
| `dwbm_dat_o` | Core store data |
| `dwbm_sel_o` | Core byte selects |
| `dwbm_we_o` | Core write enable |
| `dwbm_cti_o` | 3'b000 |
| `dwbm_bte_o` | 2'b00 |

`dwbm_dat_i`, `dwbm_ack_i` and `dwbm_err_i` reach the core's data-bus read data, acknowledge and error combinationally and unqualified. `dwbm_rty_i` has no effect in this mode.

The suppression rule and its reset condition should be confirmed against the design's CLASSIC-mode Wishbone bridge, which is the reference for this behaviour.

### Instruction master (B3_READ_BURSTING, burst length 1)

The instruction master behaves cycle for cycle as the design's Wishbone bridge in this mode and burst length, serving the core's instruction request, address and burst indication. Its acknowledge, error and read data returned to the core are the ones that bridge produces from `iwbm_ack_i`, `iwbm_err_i` and `iwbm_dat_i`. `iwbm_rty_i` is also presented to the bridge.

The bridge's processor-side write enable is constantly 0, its write data is all zeros, and its byte select is 4'b1111. It never issues instruction writes. The two masters have separate protocol histories: data-bus responses never directly affect the instruction master's handshake, or vice versa. Any interaction occurs only through the core.

## Port encodings

| Field | Values |
|---|---|
| `*_cti_o` (Wishbone B3) | 000 classic, 010 incrementing burst, 111 end of burst |
| `*_bte_o` | 00 linear; 01, 10, 11 wrap-4, 8, 16 |
| `*_sel_o` | Bit 3 selects data bits 31:24, down to bit 0 selecting bits 7:0 |

Instruction, SPR and trace encodings are those of the core and OpenRISC 1000.

## Corner cases

- Random or unsolicited bus responses are not filtered by this level, beyond what is stated for each master.
- Reset may be asserted mid-transfer. No top-level logic completes or remembers an aborted access.
- Data address, select, write data and write enable may change or be non-zero while `dwbm_stb_o` is 0; do not zero them.

## Where it is used

This is the top module of the design configuration. Nothing else instantiates it.

---

## Files

Edit: `mor1kx.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `iwbm_err_i` | in | 1 |  |
| `iwbm_ack_i` | in | 1 |  |
| `iwbm_dat_i` | in | 32 |  |
| `iwbm_rty_i` | in | 1 |  |
| `dwbm_err_i` | in | 1 |  |
| `dwbm_ack_i` | in | 1 |  |
| `dwbm_dat_i` | in | 32 |  |
| `dwbm_rty_i` | in | 1 |  |
| `irq_i` | in | 32 |  |
| `du_addr_i` | in | 16 |  |
| `du_stb_i` | in | 1 |  |
| `du_dat_i` | in | 32 |  |
| `du_we_i` | in | 1 |  |
| `du_stall_i` | in | 1 |  |
| `multicore_coreid_i` | in | 32 |  |
| `multicore_numcores_i` | in | 32 |  |
| `snoop_adr_i` | in | 32 |  |
| `snoop_en_i` | in | 1 |  |
| `iwbm_adr_o` | out | 32 | |
| `iwbm_stb_o` | out | 1 | |
| `iwbm_cyc_o` | out | 1 | |
| `iwbm_sel_o` | out | 4 | |
| `iwbm_we_o` | out | 1 | |
| `iwbm_cti_o` | out | 3 | |
| `iwbm_bte_o` | out | 2 | |
| `iwbm_dat_o` | out | 32 | |
| `dwbm_adr_o` | out | 32 | |
| `dwbm_stb_o` | out | 1 | |
| `dwbm_cyc_o` | out | 1 | |
| `dwbm_sel_o` | out | 4 | |
| `dwbm_we_o` | out | 1 | |
| `dwbm_cti_o` | out | 3 | |
| `dwbm_bte_o` | out | 2 | |
| `dwbm_dat_o` | out | 32 | |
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

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx.v 00_defines.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
