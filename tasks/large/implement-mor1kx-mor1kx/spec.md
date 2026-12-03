# Implement `mor1kx` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx`, removed. `mor1kx.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx` is used and which submodules you can instantiate (`mor1kx_bus_if_wb32`, `mor1kx_cpu`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_CPU0 = "CAPPUCCINO"`, `FEATURE_DATACACHE = "NONE"`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `OPTION_DCACHE_LIMIT_WIDTH = 32`, `OPTION_DCACHE_SNOOP = "NONE"`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_IMMU_SET_WIDTH = 6`, `OPTION_IMMU_WAYS = 1`, `FEATURE_TIMER = "ENABLED"`, `FEATURE_DEBUGUNIT = "NONE"`, `FEATURE_PERFCOUNTERS = "NONE"`, `OPTION_PERFCOUNTERS_NUM = 0`, `FEATURE_MAC = "NONE"`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_PIC = "ENABLED"`, `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0`, `FEATURE_DSX = "ENABLED"`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `FEATURE_FASTCONTEXTS = "NONE"`, `OPTION_RF_CLEAR_ON_INIT = 0`, `OPTION_RF_NUM_SHADOW_GPR = 0`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_RESET_PC = 256`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_ATOMIC = "ENABLED"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `FEATURE_FPU = "NONE"`, `OPTION_SHIFTER = "BARREL"`, `FEATURE_STORE_BUFFER = "ENABLED"`, `OPTION_STORE_BUFFER_DEPTH_WIDTH = 8`, `FEATURE_MULTICORE = "NONE"`, `FEATURE_TRACEPORT_EXEC = "NONE"`, `FEATURE_BRANCH_PREDICTOR = "SIMPLE"`, `BUS_IF_TYPE = "WISHBONE32"`, `IBUS_WB_TYPE = "B3_READ_BURSTING"`, `DBUS_WB_TYPE = "CLASSIC"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx` is the top level of the mor1kx OpenRISC 1000 processor. It is a purely structural wrapper containing:

- one processor core, `mor1kx_cpu`;
- two bus bridges, `mor1kx_bus_if_wb32`, which convert the core's simple instruction and data bus protocols into two independent Wishbone master interfaces.

The top level adds **no registers, state machines or logic of its own**. All sequential behaviour, reset behaviour, latencies and handshakes come from the three submodules, which are available in the read-only sources. Reuse them. Do not reimplement or modify them, and do not add pipeline stages, gating or reset synchronisation between them.

## Parameters

The header's parameter list and defaults are the interface. The graded values are those listed in the task. In particular:

- `OPTION_OPERAND_WIDTH` = 32.
- `OPTION_RESET_PC` = 256. The header default, built from `OR1K_RESET_VECTOR` followed by 8 zero bits and zero-extended, is already in place.
- All caches and MMUs are "NONE".

### Parameters forwarded to `mor1kx_cpu`

Forward each of these to the core parameter of the **same name**, with one exception: the top-level `OPTION_CPU0` drives the core parameter **`OPTION_CPU`**. Forward all of them by parameter name rather than hard-coding the graded values.

| Group | Parameters |
|---|---|
| General | `OPTION_OPERAND_WIDTH`, `OPTION_CPU0` (as `OPTION_CPU`), `OPTION_RESET_PC` |
| Data cache | `FEATURE_DATACACHE`, `OPTION_DCACHE_BLOCK_WIDTH`, `OPTION_DCACHE_SET_WIDTH`, `OPTION_DCACHE_WAYS`, `OPTION_DCACHE_LIMIT_WIDTH`, `OPTION_DCACHE_SNOOP` |
| DMMU | `FEATURE_DMMU`, `FEATURE_DMMU_HW_TLB_RELOAD`, `OPTION_DMMU_SET_WIDTH`, `OPTION_DMMU_WAYS` |
| Instruction cache | `FEATURE_INSTRUCTIONCACHE`, `OPTION_ICACHE_BLOCK_WIDTH`, `OPTION_ICACHE_SET_WIDTH`, `OPTION_ICACHE_WAYS`, `OPTION_ICACHE_LIMIT_WIDTH` |
| IMMU | `FEATURE_IMMU`, `FEATURE_IMMU_HW_TLB_RELOAD`, `OPTION_IMMU_SET_WIDTH`, `OPTION_IMMU_WAYS` |
| Units | `FEATURE_PIC`, `OPTION_PIC_TRIGGER`, `OPTION_PIC_NMI_WIDTH`, `FEATURE_TIMER`, `FEATURE_DEBUGUNIT`, `FEATURE_PERFCOUNTERS`, `OPTION_PERFCOUNTERS_NUM`, `FEATURE_MAC`, `FEATURE_FPU` |
| Exceptions and flags | `FEATURE_SYSCALL`, `FEATURE_TRAP`, `FEATURE_RANGE`, `FEATURE_DSX`, `FEATURE_OVERFLOW`, `FEATURE_CARRY_FLAG` |
| Register file | `FEATURE_FASTCONTEXTS`, `OPTION_RF_CLEAR_ON_INIT`, `OPTION_RF_NUM_SHADOW_GPR`, `OPTION_RF_ADDR_WIDTH`, `OPTION_RF_WORDS` |
| ALU and ISA | `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER`, `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_EXT`, `FEATURE_CMOV`, `FEATURE_FFL1`, `FEATURE_ATOMIC`, `FEATURE_CUST1` to `FEATURE_CUST8`, `OPTION_SHIFTER` |
| Other | `FEATURE_STORE_BUFFER`, `OPTION_STORE_BUFFER_DEPTH_WIDTH`, `FEATURE_MULTICORE`, `FEATURE_TRACEPORT_EXEC`, `FEATURE_BRANCH_PREDICTOR` |

### Parameters used only by the top level and bridges

- `BUS_IF_TYPE`: selects the bus wrapper. Only "WISHBONE32" is supported. Place the two bridges in a generate branch conditional on this value, with the block labelled `bus_gen`. For any other value, no bridges are instantiated, and an initial block prints an error saying `BUS_IF_TYPE` is not correct and ends simulation with `$finish`. The core is instantiated outside this generate construct.
- `IBUS_WB_TYPE` (graded "B3_READ_BURSTING"): passed to the instruction bridge's parameter named **`BUS_IF_TYPE`**.
- `DBUS_WB_TYPE` (graded "CLASSIC"): passed to the data bridge's parameter named **`BUS_IF_TYPE`**.

### Bridge `BURST_LENGTH`

Each bridge's `BURST_LENGTH` is derived from its own cache's parameters:

| Cache feature | Cache block width | `BURST_LENGTH` |
|---|---|---|
| "NONE" | any | 1 |
| not "NONE" | 4 | 4 |
| not "NONE" | 5 | 8 |
| not "NONE" | any other | 1 |

The instruction bridge uses `FEATURE_INSTRUCTIONCACHE` and `OPTION_ICACHE_BLOCK_WIDTH`. The data bridge uses `FEATURE_DATACACHE` and `OPTION_DCACHE_BLOCK_WIDTH`. At the graded values both are **1**. Leave any other bridge parameters at their defaults.

## Ports

| Group | Ports | Meaning and connection |
|---|---|---|
| Clock and reset | `clk`, `rst` | Common clock and reset, wired unmodified to the core and both bridges. |
| Instruction Wishbone master | outputs `iwbm_adr_o`, `iwbm_stb_o`, `iwbm_cyc_o`, `iwbm_sel_o`, `iwbm_we_o`, `iwbm_cti_o`, `iwbm_bte_o`, `iwbm_dat_o`; inputs `iwbm_err_i`, `iwbm_ack_i`, `iwbm_dat_i`, `iwbm_rty_i` | Instruction fetch bus (address, strobe, cycle, byte select, write enable, cycle type, burst type, write data; error, acknowledge, read data, retry). Connects only to the instruction bridge. |
| Data Wishbone master | the corresponding `dwbm_*` ports | Load/store bus with the same signal meanings. Connects only to the data bridge. |
| Interrupts | `irq_i` | 32 external interrupt lines, to the core. |
| Debug | `du_addr_i`, `du_stb_i`, `du_dat_i`, `du_we_i`, `du_dat_o`, `du_ack_o`, `du_stall_i`, `du_stall_o` | Debug unit access (address, strobe, write data, write enable, read data, acknowledge) and stall request/status. Connected directly to the same-named core ports. |
| Trace | `traceport_exec_valid_o`, `_pc_o`, `_jb_o`, `_jal_o`, `_jr_o`, `_jbtarget_o`, `_insn_o`, `_wbdata_o`, `_wbreg_o`, `_wben_o` (all prefixed `traceport_exec`) | Execution trace: valid, PC, jump/branch flags, jump target, instruction, writeback data, register and enable. Driven directly by the same-named core outputs, even when `FEATURE_TRACEPORT_EXEC` is "NONE" (the core determines their values). |
| Multicore | `multicore_coreid_i`, `multicore_numcores_i` | Core identifier and core count, to the core. |
| Snoop | `snoop_adr_i`, `snoop_en_i` | Snoop address and enable, to the core. |

## Submodules and connections

### Core: `mor1kx_cpu` (instance name `mor1kx_cpu`)

**Direct connections.** Each of these core ports connects to the top-level port of the same name:

- `clk`, `rst`, `irq_i`;
- all eight `du_*` ports;
- all ten `traceport_exec_*` ports;
- `multicore_coreid_i`, `multicore_numcores_i`;
- `snoop_adr_i`, `snoop_en_i`.

**Instruction bus**, between the core and the instruction bridge through internal wires:

| Core port | Direction at core | Width | Bridge port |
|---|---|---|---|
| `ibus_adr_o` | out | `OPTION_OPERAND_WIDTH` | `cpu_adr_i` |
| `ibus_req_o` | out | 1 | `cpu_req_i` |
| `ibus_burst_o` | out | 1 | `cpu_burst_i` |
| `ibus_ack_i` | in | 1 | `cpu_ack_o` |
| `ibus_err_i` | in | 1 | `cpu_err_o` |
| `ibus_dat_i` | in | `OR1K_INSN_WIDTH` (32) | `cpu_dat_o` |

The internal instruction read-data wire is declared `OPTION_OPERAND_WIDTH` wide, and its low `OR1K_INSN_WIDTH` bits are used at both ends.

**Data bus**, between the core and the data bridge:

| Core port | Direction at core | Width | Bridge port |
|---|---|---|---|
| `dbus_adr_o` | out | `OPTION_OPERAND_WIDTH` | `cpu_adr_i` (bits 31:0) |
| `dbus_dat_o` | out | `OPTION_OPERAND_WIDTH` | `cpu_dat_i` |
| `dbus_req_o` | out | 1 | `cpu_req_i` |
| `dbus_we_o` | out | 1 | `cpu_we_i` |
| `dbus_bsel_o` | out | 4 | `cpu_bsel_i` |
| `dbus_burst_o` | out | 1 | `cpu_burst_i` |
| `dbus_ack_i` | in | 1 | `cpu_ack_o` |
| `dbus_err_i` | in | 1 | `cpu_err_o` |
| `dbus_dat_i` | in | `OPTION_OPERAND_WIDTH` | `cpu_dat_o` |

**Core SPR bus outputs.** `spr_bus_addr_o` (16 bits), `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` (`OPTION_OPERAND_WIDTH`) and `spr_sr_o` (16 bits) go to internal wires with no consumer. They do not reach any top-level port.

**External SPR slave inputs.** These core inputs are explicitly left **unconnected**: `spr_bus_dat_X_i` and `spr_bus_ack_X_i` for X in {`dmmu`, `immu`, `mac`, `pmu`, `pcu`, `fpu`}. Do not tie them to constants or drive them from anything.

### Instruction bridge: `mor1kx_bus_if_wb32` (instance name `ibus_bridge`, inside `bus_gen`)

- Parameters: `BUS_IF_TYPE` = `IBUS_WB_TYPE`, and `BURST_LENGTH` as above.
- `clk` and `rst` come from the top level.
- CPU side: as in the instruction bus table, plus these constants for the read-only port:
  - `cpu_dat_i`: all zeros, `OPTION_OPERAND_WIDTH` bits;
  - `cpu_we_i`: 0;
  - `cpu_bsel_i`: binary 1111.
- Wishbone side: each `wbm_*` port connects to the matching `iwbm_*` top-level port (for example, `wbm_adr_o` to `iwbm_adr_o` and `wbm_rty_i` to `iwbm_rty_i`).

### Data bridge: `mor1kx_bus_if_wb32` (instance name `dbus_bridge`, inside `bus_gen`)

- Parameters: `BUS_IF_TYPE` = `DBUS_WB_TYPE`, and `BURST_LENGTH` as above.
- `clk` and `rst` come from the top level.
- CPU side: as in the data bus table, with no constant tie-offs.
- Wishbone side: each `wbm_*` port connects to the matching `dwbm_*` top-level port.

## Behaviour and timing

| Outputs | Source |
|---|---|
| all `iwbm_*_o` | directly from `ibus_bridge` |
| all `dwbm_*_o` | directly from `dbus_bridge` |
| `du_dat_o`, `du_ack_o`, `du_stall_o` | directly from the core |
| all `traceport_exec_*_o` | directly from the core |

- Whether each output is registered or combinational, its reset value, and its response to `ack`, `err` and `rty` are exactly those of the driving submodule with the parameters above.
- The wrapper adds zero cycles of latency in either direction.
- The two Wishbone interfaces share only `clk` and `rst` at the bridge level. Any interaction between them goes through the core.

## Corner cases

- Random or protocol-violating stimulus (unsolicited `ack`, simultaneous `ack`/`err`/`rty`, mid-operation reset, arbitrary debug or snoop activity) must be passed straight to the submodules, with no filtering at the top level.
- The retry inputs go only to their respective bridge's `wbm_rty_i`.
- The original has an additional block under `ifdef FORMAL` that attaches Wishbone property checkers to the two masters. It drives no outputs and is not required.
- The `mor1kx-defines.v` include in the header supplies `OR1K_INSN_WIDTH` and `OR1K_RESET_VECTOR`.

## Where it is used

`mor1kx` is the top module of this design configuration, and nothing in the design instantiates it. All its inputs are driven externally by the surrounding system or testbench. During grading, every input, including `rst`, is randomized each cycle as described in the task.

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
