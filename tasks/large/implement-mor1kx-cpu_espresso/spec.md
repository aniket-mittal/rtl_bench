# Implement `mor1kx_cpu_espresso` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_cpu_espresso`, removed. `mor1kx_cpu_espresso.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_cpu_espresso` is used and which submodules you can instantiate (`mor1kx_ctrl_espresso`, `mor1kx_decode`, `mor1kx_execute_alu`, `mor1kx_fetch_espresso`, `mor1kx_lsu_espresso`, `mor1kx_rf_espresso`, `mor1kx_wb_mux_espresso`).

It is instantiated in `design/mor1kx_cpu.v` (module `mor1kx_cpu`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `FEATURE_DATACACHE = "NONE"`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `FEATURE_INSTRUCTIONCACHE = "NONE"`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `FEATURE_IMMU = "NONE"`, `FEATURE_IMMU_HW_TLB_RELOAD = "NONE"`, `FEATURE_TIMER = "ENABLED"`, `FEATURE_DEBUGUNIT = "NONE"`, `FEATURE_PERFCOUNTERS = "NONE"`, `FEATURE_MAC = "NONE"`, `FEATURE_SYSCALL = "ENABLED"`, `FEATURE_TRAP = "ENABLED"`, `FEATURE_RANGE = "ENABLED"`, `FEATURE_PIC = "ENABLED"`, `OPTION_PIC_TRIGGER = "LEVEL"`, `OPTION_PIC_NMI_WIDTH = 0`, `FEATURE_DSX = "ENABLED"`, `FEATURE_FASTCONTEXTS = "NONE"`, `FEATURE_OVERFLOW = "ENABLED"`, `FEATURE_CARRY_FLAG = "ENABLED"`, `OPTION_RF_ADDR_WIDTH = 5`, `OPTION_RF_WORDS = 32`, `OPTION_RESET_PC = 256`, `FEATURE_MULTIPLIER = "THREESTAGE"`, `FEATURE_DIVIDER = "SERIAL"`, `FEATURE_ADDC = "ENABLED"`, `FEATURE_SRA = "ENABLED"`, `FEATURE_ROR = "NONE"`, `FEATURE_EXT = "NONE"`, `FEATURE_CMOV = "ENABLED"`, `FEATURE_FFL1 = "ENABLED"`, `FEATURE_MSYNC = "ENABLED"`, `FEATURE_PSYNC = "NONE"`, `FEATURE_CSYNC = "NONE"`, `FEATURE_CUST1 = "NONE"`, `FEATURE_CUST2 = "NONE"`, `FEATURE_CUST3 = "NONE"`, `FEATURE_CUST4 = "NONE"`, `FEATURE_CUST5 = "NONE"`, `FEATURE_CUST6 = "NONE"`, `FEATURE_CUST7 = "NONE"`, `FEATURE_CUST8 = "NONE"`, `OPTION_SHIFTER = "BARREL"`, `FEATURE_MULTICORE = "NONE"`, `FEATURE_TRACEPORT_EXEC = "NONE"` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_cpu_espresso` is the CPU core of the "espresso" mor1kx pipeline variant. It is a **purely structural wrapper** that instantiates seven existing design modules (fetch, decode, execute ALU, load/store unit, writeback mux, register file, control) and wires them to each other and to the top-level ports.

The wrapper has **no registers, state machines or glue logic of its own**. All cycle-by-cycle behaviour, including reset, handshakes, exceptions and unusual encodings, comes from the submodules. Reproducing the original therefore means reproducing the parameter passing and connectivity below exactly. Do not add gating, inversion, registering, reset logic or tie-offs beyond what is listed.

## Parameters

### Meaning

| Parameter(s) | Meaning |
|---|---|
| `OPTION_OPERAND_WIDTH` | Data and address width (32) |
| `FEATURE_DATACACHE`, `OPTION_DCACHE_BLOCK_WIDTH`, `OPTION_DCACHE_SET_WIDTH`, `OPTION_DCACHE_WAYS` | Data cache presence and geometry (used by ctrl for configuration registers) |
| `FEATURE_INSTRUCTIONCACHE`, `OPTION_ICACHE_BLOCK_WIDTH`, `OPTION_ICACHE_SET_WIDTH`, `OPTION_ICACHE_WAYS` | Instruction cache presence and geometry |
| `FEATURE_DMMU`, `FEATURE_IMMU`, `FEATURE_DMMU_HW_TLB_RELOAD`, `FEATURE_IMMU_HW_TLB_RELOAD` | MMU options |
| `FEATURE_TIMER`, `FEATURE_PIC`, `OPTION_PIC_TRIGGER`, `OPTION_PIC_NMI_WIDTH` | Tick timer and interrupt controller options |
| `FEATURE_DEBUGUNIT`, `FEATURE_PERFCOUNTERS`, `FEATURE_MAC`, `FEATURE_MULTICORE` | Optional units |
| `FEATURE_SYSCALL`, `FEATURE_TRAP`, `FEATURE_RANGE` | Optional exceptions |
| `FEATURE_DSX`, `FEATURE_FASTCONTEXTS`, `FEATURE_OVERFLOW`, `FEATURE_CARRY_FLAG` | Delay-slot exception bit, fast contexts, overflow and carry flag options |
| `OPTION_RF_ADDR_WIDTH`, `OPTION_RF_WORDS` | Register file address width and depth |
| `OPTION_RESET_PC` | Reset program counter |
| `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER`, `OPTION_SHIFTER` | Multiplier, divider and shifter implementations |
| `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_EXT`, `FEATURE_CMOV`, `FEATURE_FFL1`, `FEATURE_MSYNC`, `FEATURE_PSYNC`, `FEATURE_CSYNC`, `FEATURE_CUST1`…`FEATURE_CUST8` | Optional instructions |
| `FEATURE_TRACEPORT_EXEC` | Trace port option; unused in this module |

The graded values are the header defaults: width 32; data cache, instruction cache, DMMU, IMMU, both HW TLB reloads, debug unit, performance counters, MAC, fast contexts, ROR, EXT, PSYNC, CSYNC, CUST1–8, multicore and traceport are `"NONE"`; timer, syscall, trap, range, PIC, DSX, overflow, carry flag, ADDC, SRA, CMOV, FFL1 and MSYNC are `"ENABLED"`; PIC trigger `"LEVEL"`; NMI width 0; cache block/set/ways 5/9/2 for both caches; RF address width 5, 32 words; reset PC 256; multiplier `"THREESTAGE"`; divider `"SERIAL"`; shifter `"BARREL"`.

### Passing to submodules

Each parameter is passed by its own name. Pass **only** these; every other submodule parameter keeps the submodule's default, even if this wrapper has a parameter of the same name.

| Submodule | Parameters overridden |
|---|---|
| `mor1kx_fetch_espresso` | `OPTION_OPERAND_WIDTH`, `OPTION_RF_ADDR_WIDTH`, `OPTION_RESET_PC` |
| `mor1kx_decode` | `OPTION_OPERAND_WIDTH`, `OPTION_RESET_PC`, `OPTION_RF_ADDR_WIDTH`, `FEATURE_SYSCALL`, `FEATURE_TRAP`, `FEATURE_RANGE`, `FEATURE_MAC`, `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER`, `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_EXT`, `FEATURE_CMOV`, `FEATURE_FFL1`, `FEATURE_MSYNC`, `FEATURE_PSYNC`, `FEATURE_CSYNC`, `FEATURE_CUST1`…`8` |
| `mor1kx_execute_alu` | `OPTION_OPERAND_WIDTH`, `FEATURE_MULTIPLIER`, `FEATURE_DIVIDER`, `FEATURE_ADDC`, `FEATURE_SRA`, `FEATURE_ROR`, `FEATURE_EXT`, `FEATURE_CMOV`, `FEATURE_FFL1`, `FEATURE_CUST1`…`8`, `OPTION_SHIFTER` |
| `mor1kx_lsu_espresso` | `OPTION_OPERAND_WIDTH` |
| `mor1kx_wb_mux_espresso` | `OPTION_OPERAND_WIDTH` |
| `mor1kx_rf_espresso` | `OPTION_OPERAND_WIDTH`, `OPTION_RF_ADDR_WIDTH`, `OPTION_RF_WORDS` |
| `mor1kx_ctrl_espresso` | `OPTION_OPERAND_WIDTH`, `OPTION_RESET_PC`, `FEATURE_PIC`, `FEATURE_TIMER`, `OPTION_PIC_TRIGGER`, `OPTION_PIC_NMI_WIDTH`, `FEATURE_DSX`, `FEATURE_FASTCONTEXTS`, `FEATURE_OVERFLOW`, `FEATURE_DATACACHE`, `OPTION_DCACHE_BLOCK_WIDTH`, `OPTION_DCACHE_SET_WIDTH`, `OPTION_DCACHE_WAYS`, `FEATURE_DMMU`, `FEATURE_INSTRUCTIONCACHE`, `OPTION_ICACHE_BLOCK_WIDTH`, `OPTION_ICACHE_SET_WIDTH`, `OPTION_ICACHE_WAYS`, `FEATURE_IMMU`, `FEATURE_DEBUGUNIT`, `FEATURE_PERFCOUNTERS`, `FEATURE_MAC`, `FEATURE_MULTICORE`, `FEATURE_SYSCALL`, `FEATURE_TRAP`, `FEATURE_RANGE` |

## Ports

| Group | Ports | Meaning |
|---|---|---|
| Clock/reset | `clk`, `rst` | Single clock and reset, fed unmodified to every submodule that has them |
| Instruction bus | `ibus_adr_o`, `ibus_req_o`, `ibus_burst_o` | Fetch address, request, burst indication |
| | `ibus_ack_i`, `ibus_err_i`, `ibus_dat_i` | Acknowledge, bus error, instruction word |
| Data bus | `dbus_adr_o`, `dbus_dat_o`, `dbus_req_o`, `dbus_bsel_o`, `dbus_we_o`, `dbus_burst_o` | Load/store address, write data, request, byte selects, write enable, burst |
| | `dbus_ack_i`, `dbus_err_i`, `dbus_dat_i` | Acknowledge, bus error, read data |
| Interrupts | `irq_i` | External interrupt lines |
| Debug | `du_addr_i`, `du_stb_i`, `du_dat_i`, `du_we_i` | Debug-unit SPR access address, strobe, write data, write enable |
| | `du_dat_o`, `du_ack_o` | Debug read data and acknowledge |
| | `du_stall_i`, `du_stall_o` | Stall request from the debugger, and stall indication from the CPU |
| External SPR bus | `spr_bus_addr_o`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` | SPR access to external units |
| | `spr_bus_dat_X_i`, `spr_bus_ack_X_i`, X ∈ {`dmmu`, `immu`, `mac`, `pmu`, `pcu`, `fpu`} | Read data and acknowledge from each external unit |
| Status | `spr_sr_o` | Low 16 bits of the supervision register, driven by ctrl |
| Multicore | `multicore_coreid_i` | Core identifier, passed to ctrl |

## Behaviour: structure and connectivity

### Instances

There is exactly one instance of each of the seven modules above. **Each instance name equals its module name** (e.g. instance `mor1kx_rf_espresso`). All connections are by named port.

### Top-level outputs (each driven directly by one submodule output of the same name)

| Driver | Top outputs |
|---|---|
| fetch | `ibus_adr_o`, `ibus_req_o`, `ibus_burst_o` |
| LSU | `dbus_adr_o`, `dbus_dat_o`, `dbus_req_o`, `dbus_bsel_o`, `dbus_we_o`, `dbus_burst_o` |
| ctrl | `du_dat_o`, `du_ack_o`, `du_stall_o`, `spr_bus_addr_o`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o`, `spr_sr_o` |

### Top-level inputs

- **fetch:** `clk`, `rst`, `ibus_err_i`, `ibus_ack_i`, `ibus_dat_i`, `du_stall_i`.
- **LSU:** `clk`, `rst`, `dbus_err_i`, `dbus_ack_i`, `dbus_dat_i`.
- **ctrl:** `clk`, `rst`, `irq_i`, `du_addr_i`, `du_stb_i`, `du_dat_i`, `du_we_i`, `du_stall_i`, all twelve `spr_bus_dat_*_i` / `spr_bus_ack_*_i` ports, `multicore_coreid_i`.
- **decode, ALU, wb mux, RF:** `clk`, `rst`.

Each connects to the submodule port of the same name.

### Internal nets

In the tables below, a "source" is an internal net named after the producing submodule's output port. The one exception is the fetch output `decode_insn_o`, which drives the net `insn_fetch_to_decode` (width `` `OR1K_INSN_WIDTH ``). Declare every net at full width, since implicit 1-bit nets would be wrong.

| Producer | Outputs used or exposed internally (width; 1 bit unless noted; W = `OPTION_OPERAND_WIDTH`, A = `OPTION_RF_ADDR_WIDTH`) |
|---|---|
| fetch | `decode_insn_o`, `next_fetch_done_o`, `fetch_rfa_adr_o` (A), `fetch_rfb_adr_o` (A), `pc_fetch_o` (W), `pc_fetch_next_o` (W), `decode_except_ibus_err_o`, `fetch_advancing_o` |
| decode | `decode_opc_alu_o` and `decode_opc_alu_secondary_o` (`` `OR1K_ALU_OPC_WIDTH ``), `decode_imm16_o` (`` `OR1K_IMM_WIDTH ``), `decode_immediate_o` (W), `decode_immediate_sel_o`, `decode_immjbr_upper_o` (10), `decode_rfd_adr_o`, `decode_rfa_adr_o`, `decode_rfb_adr_o` (A), `decode_rf_wb_o`, `decode_op_{jbr,jr,jal,bf,bnf,brcond,branch,alu,lsu_load,lsu_store,mfspr,mtspr,rfe,setflag,add,mul,mul_signed,mul_unsigned,div,div_signed,div_unsigned,shift,ffl1,movhi,ext,msync}_o`, `decode_lsu_length_o` (2), `decode_lsu_zext_o`, `decode_op_fpu_o` (`` `OR1K_FPUOP_WIDTH ``), `decode_adder_do_sub_o`, `decode_adder_do_carry_o`, `decode_except_{illegal,syscall,trap}_o`, `decode_opc_insn_o` (`` `OR1K_OPCODE_WIDTH ``) |
| ALU | `flag_set_o`, `flag_clear_o`, `carry_set_o`, `carry_clear_o`, `overflow_set_o`, `overflow_clear_o`, `fpcsr_o` (`` `OR1K_FPCSR_WIDTH ``), `fpcsr_set_o`, `alu_result_o` (W), `alu_valid_o`, `mul_result_o` (W), `adder_result_o` (W) |
| LSU | `lsu_result_o` (W), `lsu_valid_o`, `lsu_except_dbus_o`, `lsu_except_align_o` |
| wb mux | `rf_result_o` (W) |
| RF | `rfa_o`, `rfb_o` (W) |
| ctrl | `flag_o`, `carry_o`, `spr_npc_o`, `spr_ppc_o`, `mfspr_dat_o` (W), `ctrl_mfspr_we_o`, `pipeline_flush_o`, `padv_fetch_o`, `padv_decode_o`, `padv_execute_o`, `fetch_take_exception_branch_o`, `exception_taken_o`, `execute_waiting_o`, `stepping_o`, `du_restart_pc_o` (W), `du_restart_o`, `ctrl_branch_target_o` (W), `ctrl_branch_occur_o`, `rf_we_o` |

Some of these have no consumer inside this module: `decode_rfa_adr_o`, `decode_rfb_adr_o`, `decode_op_{bf,bnf,brcond,branch,rfe,msync}_o`, `fpcsr_o`, `fpcsr_set_o`, `mul_result_o`, `spr_npc_o` and `ctrl_mfspr_we_o`. The decode output `decode_op_lsu_atomic_o` is left explicitly unconnected. Note that `decode_op_rfe_o` does **not** feed ctrl; ctrl gets the opcode through `ctrl_opc_insn_i`.

### Submodule inputs fed from internal nets

**fetch**

| Input | Source |
|---|---|
| `padv_i` | `padv_fetch_o` |
| `branch_occur_i` | `ctrl_branch_occur_o` |
| `branch_dest_i` | `ctrl_branch_target_o` |
| `du_restart_i` | `du_restart_o` |
| `du_restart_pc_i` | `du_restart_pc_o` |
| `fetch_take_exception_branch_i` | `fetch_take_exception_branch_o` |
| `execute_waiting_i` | `execute_waiting_o` |
| `stepping_i` | `stepping_o` |

The fetch input `pipeline_flush_i` is not part of the connection list. Fetch has no `pc_decode_o` connection.

**decode:** `decode_insn_i` ← `insn_fetch_to_decode`.

**ALU**

| Input | Source |
|---|---|
| `padv_decode_i`, `decode_valid_i` | `padv_decode_o` (both) |
| `padv_execute_i` | `padv_execute_o` |
| `pipeline_flush_i` | `pipeline_flush_o` |
| `opc_alu_i`, `opc_alu_secondary_i` | `decode_opc_alu_o`, `decode_opc_alu_secondary_o` |
| `imm16_i` | `decode_imm16_o` |
| `immediate_i`, `decode_immediate_i` | `decode_immediate_o` (both) |
| `immediate_sel_i`, `decode_immediate_sel_i` | `decode_immediate_sel_o` (both) |
| `decode_op_mul_i`, `op_mul_i` | `decode_op_mul_o` (both) |
| `op_X_i` for X ∈ {alu, add, mul_signed, mul_unsigned, div, div_signed, div_unsigned, shift, ffl1, setflag, mtspr, mfspr, movhi, ext, fpu, jbr, jr} | `decode_op_X_o` |
| `fpu_round_mode_i` | constant 2'b00 |
| `immjbr_upper_i` | `decode_immjbr_upper_o` |
| `pc_execute_i` | `spr_ppc_o` |
| `adder_do_sub_i`, `adder_do_carry_i` | `decode_adder_do_sub_o`, `decode_adder_do_carry_o` |
| `rfa_i`, `decode_rfa_i` | `rfa_o` (both) |
| `rfb_i`, `decode_rfb_i` | `rfb_o` (both) |
| `flag_i`, `carry_i` | `flag_o`, `carry_o` |

**LSU**

| Input | Source |
|---|---|
| `padv_fetch_i` | `padv_fetch_o` |
| `lsu_adr_i` | `adder_result_o` |
| `rfb_i` | `rfb_o` |
| `op_lsu_load_i`, `op_lsu_store_i` | `decode_op_lsu_load_o`, `decode_op_lsu_store_o` |
| `lsu_length_i`, `lsu_zext_i` | `decode_lsu_length_o`, `decode_lsu_zext_o` |
| `exception_taken_i` | `exception_taken_o` |
| `du_restart_i`, `stepping_i` | `du_restart_o`, `stepping_o` |
| `next_fetch_done_i` | `next_fetch_done_o` |

**wb mux**

| Input | Source |
|---|---|
| `alu_result_i`, `lsu_result_i` | `alu_result_o`, `lsu_result_o` |
| `ppc_i` | `spr_ppc_o` |
| `pc_fetch_next_i` | `pc_fetch_next_o` |
| `spr_i` | `mfspr_dat_o` |
| `op_jal_i`, `op_lsu_load_i`, `op_mfspr_i` | `decode_op_jal_o`, `decode_op_lsu_load_o`, `decode_op_mfspr_o` |

**RF**

| Input | Source |
|---|---|
| `rfd_adr_i` | `decode_rfd_adr_o` (from **decode**) |
| `rfa_adr_i`, `rfb_adr_i` | `fetch_rfa_adr_o`, `fetch_rfb_adr_o` (from **fetch**) |
| `rf_we_i` | `rf_we_o` |
| `rf_re_i` | `fetch_advancing_o` |
| `result_i` | `rf_result_o` |

**ctrl**

| Input | Source |
|---|---|
| `ctrl_alu_result_i` | `alu_result_o` |
| `ctrl_rfb_i` | `rfb_o` |
| `ctrl_flag_set_i`, `ctrl_flag_clear_i` | `flag_set_o`, `flag_clear_o` |
| `ctrl_opc_insn_i` | `decode_opc_insn_o` |
| `pc_fetch_i` | `pc_fetch_o` |
| `fetch_advancing_i` | `fetch_advancing_o` |
| `except_ibus_err_i`, `except_illegal_i`, `except_syscall_i`, `except_trap_i` | the matching `decode_except_*_o` |
| `except_dbus_i`, `except_align_i` | `lsu_except_dbus_o`, `lsu_except_align_o` |
| `next_fetch_done_i` | `next_fetch_done_o` |
| `alu_valid_i`, `lsu_valid_i` | `alu_valid_o`, `lsu_valid_o` |
| `op_lsu_load_i`, `op_lsu_store_i`, `op_jr_i`, `op_jbr_i` | the matching `decode_op_*_o` |
| `rf_wb_i` | `decode_rf_wb_o` |
| `carry_set_i`, `carry_clear_i`, `overflow_set_i`, `overflow_clear_i` | the matching ALU outputs |
| `spr_bus_dat_dc_i`, `spr_bus_ack_dc_i`, `spr_bus_dat_ic_i`, `spr_bus_ack_ic_i` | **left unconnected** (explicit empty connection; do not tie off) |

## Timing and corner cases

- The wrapper adds zero latency. Every path between ports and submodules is a direct wire, so all latencies and handshakes are those of the submodules.
- The graded testbench randomizes all inputs, including `rst`, every cycle. Because there is no wrapper logic, no input is qualified or filtered here.
- Debug inputs are still wired to ctrl and fetch although `FEATURE_DEBUGUNIT` is `"NONE"`. External SPR inputs are likewise wired regardless of feature settings.
- `FEATURE_CARRY_FLAG`, `FEATURE_TRACEPORT_EXEC`, `FEATURE_DMMU_HW_TLB_RELOAD` and `FEATURE_IMMU_HW_TLB_RELOAD` affect nothing in this module.

## Simulation debug helpers (no effect on outputs)

The original also provides two hierarchical-access helpers for the design's debug monitor, both marked "verilator public":

- A function `get_gpr` with a 5-bit register number argument `gpr_num`, returning W bits. If `rf_we_o` is high it returns `rf_result_o`, whatever the register number. Otherwise it returns entry `gpr_num` of the memory `mem` inside instance `rfa` of `mor1kx_rf_espresso`.
- A task `set_gpr` with arguments `gpr_num` (5 bits) and `gpr_value` (W bits). It writes the value into that entry of `mem` in both the `rfa` and `rfb` instances inside the register file. It must be excluded from synthesis, using both an `ifndef SYNTHESIS` guard and translate_off/on comments.

## Where it is used

`design/mor1kx_cpu.v`, module `mor1kx_cpu`, instantiates this module under the instance name `mor1kx_cpu`.

- It passes the wrapper's parameters through by identical names. The shown parameter list omits `FEATURE_DMMU_HW_TLB_RELOAD`, `FEATURE_IMMU_HW_TLB_RELOAD` and `FEATURE_TRACEPORT_EXEC`, so those keep their defaults.
- Ports are connected to identically named signals of the parent (the excerpt available to me shows this for the instruction and data bus outputs). Check that file for the full port hookup.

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
