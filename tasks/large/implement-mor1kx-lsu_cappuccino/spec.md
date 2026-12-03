# Implement `mor1kx_lsu_cappuccino` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_lsu_cappuccino`, removed. `mor1kx_lsu_cappuccino.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_lsu_cappuccino` is used and which submodules you can instantiate (`mor1kx_dcache`, `mor1kx_dmmu`, `mor1kx_store_buffer`).

It is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`).

Graded at parameter values: `FEATURE_DATACACHE = "NONE"`, `OPTION_OPERAND_WIDTH = 32`, `OPTION_DCACHE_BLOCK_WIDTH = 5`, `OPTION_DCACHE_SET_WIDTH = 9`, `OPTION_DCACHE_WAYS = 2`, `OPTION_DCACHE_LIMIT_WIDTH = 32`, `OPTION_DCACHE_SNOOP = "NONE"`, `FEATURE_DMMU = "NONE"`, `FEATURE_DMMU_HW_TLB_RELOAD = "NONE"`, `OPTION_DMMU_SET_WIDTH = 6`, `OPTION_DMMU_WAYS = 1`, `FEATURE_STORE_BUFFER = "ENABLED"`, `OPTION_STORE_BUFFER_DEPTH_WIDTH = 8`, `FEATURE_ATOMIC = "ENABLED"` (the defaults in the header). The module only has to be correct at these values.

## `mor1kx_lsu_cappuccino` specification

## Purpose

This is the load/store unit of the Cappuccino pipeline. It works on the load or store in the control (memory) stage and does the following:

- Runs single-beat data-bus reads for loads.
- Queues stores into a store buffer and drains the buffer onto the data bus.
- Aligns and extends load data.
- Detects alignment and bus-error exceptions.
- Implements the load-linked / store-conditional (atomic) reservation.
- Stalls `msync` while stores are being written out.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| FEATURE_DATACACHE | "NONE" | Include a data cache |
| OPTION_OPERAND_WIDTH | 32 | Data and address width |
| OPTION_DCACHE_BLOCK_WIDTH | 5 | log2 of the cache line size in bytes |
| OPTION_DCACHE_SET_WIDTH | 9 | log2 of the number of cache sets |
| OPTION_DCACHE_WAYS | 2 | Cache associativity |
| OPTION_DCACHE_LIMIT_WIDTH | 32 | Cacheable address range width |
| OPTION_DCACHE_SNOOP | "NONE" | Bus snooping |
| FEATURE_DMMU | "NONE" | Include a data MMU |
| FEATURE_DMMU_HW_TLB_RELOAD | "NONE" | Hardware TLB reload |
| OPTION_DMMU_SET_WIDTH | 6 | DMMU sets (log2) |
| OPTION_DMMU_WAYS | 1 | DMMU ways |
| FEATURE_STORE_BUFFER | "ENABLED" (any value other than "NONE") | Use a FIFO store buffer |
| OPTION_STORE_BUFFER_DEPTH_WIDTH | 8 | log2 of the store buffer depth |
| FEATURE_ATOMIC | "ENABLED" (any value other than "NONE") | Atomic load/store support |

Only this configuration is graded, and everything below describes it. With no cache and no MMU:

- All cache "ack", "refill", "snoop hit" and "access" conditions are permanently false.
- All TLB miss, page fault and TLB reload conditions are permanently false.
- The MMU "physical address" is the constant 0.
- Snooping never has any effect.

## Ports

**Clock and reset:** `clk`; `rst` (active high).

**Pipeline control**
- `padv_execute_i`: the execute stage advances.
- `padv_ctrl_i`: the control stage advances.
- `pipeline_flush_i`: flush the pipeline.

**Operation (control stage)**
- `ctrl_op_lsu_load_i`, `ctrl_op_lsu_store_i`: load or store.
- `ctrl_op_lsu_atomic_i`: the access is atomic.
- `ctrl_op_msync_i`: memory sync.
- `ctrl_lsu_length_i`: 00 byte, 01 halfword, 10 word (11 is unused).
- `ctrl_lsu_zext_i`: zero-extend load data.
- `ctrl_lsu_adr_i`: effective address.
- `ctrl_rfb_i`: store operand.
- `ctrl_epcr_i`: exception PC to carry with a store.

**Execute stage (cache only, unused here):** `exec_lsu_adr_i`, `exec_op_lsu_load_i`, `exec_op_lsu_store_i`, `exec_op_lsu_atomic_i`.

**Results and status**
- `lsu_result_o`: load data.
- `lsu_valid_o`: the LSU operation is complete.
- `lsu_except_dbus_o`, `lsu_except_align_o`, `lsu_except_dtlb_miss_o`, `lsu_except_dpagefault_o`: exceptions.
- `store_buffer_err_o`: the bus error came from a buffered store.
- `store_buffer_epcr_o`: PC read out of the store buffer.
- `atomic_flag_set_o`, `atomic_flag_clear_o`: store-conditional outcome.
- `msync_stall_o`: stall for `msync`.
- `dc_hit_o`: cache hit.

**SPR bus:** `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i`; replies `spr_bus_dat_dc_o`/`spr_bus_ack_dc_o` (cache) and `spr_bus_dat_dmmu_o`/`spr_bus_ack_dmmu_o` (MMU).

**Mode:** `dc_enable_i`, `dmmu_enable_i`, `supervisor_mode_i`.

**Data bus:** `dbus_adr_o`, `dbus_req_o`, `dbus_dat_o`, `dbus_bsel_o`, `dbus_we_o`, `dbus_burst_o`, `dbus_err_i`, `dbus_ack_i`, `dbus_dat_i`.

**Snoop:** `snoop_adr_i`, `snoop_en_i` (no effect here).

## Behaviour

### Constant outputs

The following are all 0: `dc_hit_o`, `dbus_burst_o`, `spr_bus_dat_dc_o`, `spr_bus_ack_dc_o`, `spr_bus_dat_dmmu_o`, `spr_bus_ack_dmmu_o`, `lsu_except_dtlb_miss_o`, `lsu_except_dpagefault_o`.

These inputs affect nothing: all `exec_*` inputs, all `spr_bus_*` inputs, `dc_enable_i`, `supervisor_mode_i`, `snoop_adr_i` and `snoop_en_i`. `dmmu_enable_i` **does** matter (see below).

### Internal combinational signals

**Byte select** (here called `dbus_bsel`, big-endian), from the length and `ctrl_lsu_adr_i[1:0]`:

| Length | Address bits | `dbus_bsel` |
|---|---|---|
| 00 | adr[1:0] = 0 / 1 / 2 / 3 | 1000 / 0100 / 0010 / 0001 |
| 01 | adr[1] = 0 / 1 (adr[0] ignored) | 1100 / 0011 |
| 10 or 11 | any | 1111 |

**Store data** (`lsu_sdat`):
- Length 00: `ctrl_rfb_i[7:0]` replicated four times.
- Length 01: `ctrl_rfb_i[15:0]` replicated twice.
- Length 10 or 11: `ctrl_rfb_i` unchanged.

**Match address** (`dc_adr_match`):
- If `dmmu_enable_i` = 1, it is all zeros.
- Otherwise it is `ctrl_lsu_adr_i` with bits [1:0] forced to 0.

It is used as the store buffer write address (`store_buffer_wadr`) and as the reservation address.

**Other terms**
- `ctrl_op_lsu` = load OR store.
- `align_err` = (length == 10 AND adr[1:0] ≠ 0) OR (length == 01 AND adr[0] = 1). Length 00 and 11 never fault.
- `except_align` = `ctrl_op_lsu` AND `align_err`.
- `dbus_stall` = `except_align` OR `except_dbus` (the register below, **not** `store_buffer_err_o`) OR `pipeline_flush_i`.

### Combinational outputs

- `lsu_except_align_o` = `except_align` AND NOT `pipeline_flush_i`.
- `lsu_except_dbus_o` = `except_dbus` OR `store_buffer_err_o`.
- `msync_stall_o` = `ctrl_op_msync_i` AND state == WRITE.
- `lsu_ack` (internal):
  - If `ctrl_op_lsu_store_i` OR state == WRITE: it is `write_done` when `ctrl_op_lsu_atomic_i` = 1, else `store_buffer_write`.
  - Otherwise it is the registered `dbus_ack`.
- `lsu_valid_o` = `lsu_ack` OR `access_done`. It is not qualified by there being an LSU operation.
- `dbus_adr_o` = register `dbus_adr`.
- `dbus_dat_o` = register `dbus_dat`.
- `dbus_we_o` = `dbus_we` AND (NOT `dbus_atomic` OR `atomic_reserve`). An atomic store whose reservation was lost therefore goes out as a read.

### Load result

`lsu_result_o` is combinational from the register `dbus_dat` and the **current** control inputs.

1. Compute `aligned` = `dbus_dat` shifted left by 8 × `ctrl_lsu_adr_i[1:0]` bits, zero filled, truncated to 32 bits.
2. Select by {`ctrl_lsu_zext_i`, `ctrl_lsu_length_i`}:

| Selector | Result |
|---|---|
| 100 | zero-extended `aligned[31:24]` |
| 101 | zero-extended `aligned[31:16]` |
| 000 | sign-extended `aligned[31:24]` |
| 001 | sign-extended `aligned[31:16]` |
| 010, 011, 110, 111 | `aligned` |

## Sequential logic

All registers are clocked on the rising edge of `clk`. Where marked **(R)**, the register has reset value 0, and its sensitivity list uses the `` `OR_ASYNC_RST `` macro from `mor1kx-defines.v` after `posedge clk`, with `rst` tested first. Keeping the register names used here is recommended, to help equivalence matching.

### Simple registers

Conditions are listed in priority order. If none applies, the register holds.

| Register | Rules |
|---|---|
| `access_done` (R) | `padv_execute_i` → 0; else `lsu_ack` → 1 |
| `except_dbus` (R) | `dbus_err_i` → 1; else (`padv_execute_i` OR `pipeline_flush_i`) → 0 |
| `store_buffer_err_o` (R, output) | `pipeline_flush_i` → 0; else (`dbus_err_i` AND `dbus_we_o`) → 1 |
| `dbus_err` (R) | every cycle takes `dbus_err_i` |
| `store_buffer_write_pending` (plain synchronous reset to 0) | (`store_buffer_write` OR `pipeline_flush_i`) → 0; else (`ctrl_op_lsu_store_i` AND `padv_ctrl_i` AND NOT `dbus_stall` AND `store_buffer_full`) → 1 |

### Store buffer request

`store_buffer_write` is combinational:
((`ctrl_op_lsu_store_i` AND `padv_ctrl_i`) OR `store_buffer_write_pending`) AND NOT `store_buffer_full` AND NOT `dbus_stall`.

`store_buffer_read` is combinational, the OR of:
- state == IDLE AND (`store_buffer_write` OR NOT `store_buffer_empty`)
- state == WRITE AND (`dbus_ack_i` OR NOT `dbus_req_o`) AND (NOT `store_buffer_empty` OR `store_buffer_write`) AND NOT `last_write`
- state == WRITE AND `last_write` AND `store_buffer_write`

Neither signal is explicitly gated by `rst`.

### Bus state machine

The states are IDLE (suggested encoding 0), READ (1) and WRITE (2), in a 3-bit `state` register. Any other encoding is unreachable and should go to IDLE.

The registers owned by this process are `state`, `dbus_req_o`, `dbus_we`, `dbus_adr`, `dbus_dat`, `dbus_bsel_o`, `dbus_atomic`, `last_write`, `dbus_ack` and `write_done`.

**Reset behaviour (important):** this process is purely synchronous (no async macro). `rst` **only forces the next `state` to IDLE**, overriding everything else for `state`. All the other registers still follow the rules of the *current* state during reset cycles. For example, a qualifying load in IDLE during reset still sets `dbus_req_o`, and WRITE during reset can still set `write_done`. None of them has a reset value.

**Every cycle:** `dbus_ack` and `write_done` become 0 unless set below. So both are single-cycle pulses.

#### IDLE

Defaults: `dbus_req_o` = 0, `dbus_we` = 0, `dbus_adr` = 0, `dbus_bsel_o` = 1111, `dbus_atomic` = 0, `last_write` = 0. `dbus_dat` holds.

Then, in priority order:

1. If `dbus_err_i` OR `dbus_err`: stay in IDLE.
2. Else if `store_buffer_write` OR NOT `store_buffer_empty`: go to WRITE. The defaults still apply this edge.
3. Else if `ctrl_op_lsu` AND NOT `dbus_ack` AND NOT `except_dbus` AND NOT `access_done` AND NOT `pipeline_flush_i`:
   - If `except_align`: nothing beyond the defaults.
   - Otherwise `dbus_adr` takes 0 when `dmmu_enable_i` = 1, else the full `ctrl_lsu_adr_i` (low bits kept). This happens even if the operation is not a load.
   - If also `ctrl_op_lsu_load_i`: `dbus_req_o` = 1, `dbus_bsel_o` = `dbus_bsel`, go to READ.

#### READ

- `dbus_ack` takes `dbus_ack_i`.
- `dbus_dat` takes `dbus_dat_i`, every cycle in this state.
- If `dbus_ack_i` OR `dbus_err_i`: `dbus_req_o` = 0 and go to IDLE.
- Everything else holds. A flush does not abort a read.

#### WRITE

All conditions use the current (old) register values. Later items override earlier ones.

1. `dbus_req_o` = 1 and `dbus_we` = 1.
2. If NOT `dbus_req_o` OR (`dbus_ack_i` AND NOT `last_write`): load from the store buffer outputs:
   - `dbus_bsel_o` = `store_buffer_bsel`
   - `dbus_adr` = `store_buffer_radr`
   - `dbus_dat` = `store_buffer_dat`
   - `dbus_atomic` = `store_buffer_atomic`
   - `last_write` = `store_buffer_empty`
3. If `store_buffer_write`: `last_write` = 0.
4. If (`last_write` AND `dbus_ack_i`) OR `dbus_err_i`:
   - `dbus_req_o` = 0 and `dbus_we` = 0.
   - Additionally, only if NOT `store_buffer_write`: go to IDLE and set `write_done` = 1.
   - With `store_buffer_write`, stay in WRITE.

### Atomic logic

**`atomic_reserve` (R)**, in priority order:
1. `pipeline_flush_i` → 0.
2. Else → 0 if either:
   - `ctrl_op_lsu_store_i` AND `ctrl_op_lsu_atomic_i` AND `write_done`, or
   - NOT `ctrl_op_lsu_atomic_i` AND `store_buffer_write` AND `dc_adr_match` == `atomic_addr`.
3. Else → 1 if `ctrl_op_lsu_load_i` AND `ctrl_op_lsu_atomic_i` AND `padv_ctrl_i`.
4. Else hold.

**`atomic_addr`** (no reset): takes `dc_adr_match` when `ctrl_op_lsu_load_i` AND `ctrl_op_lsu_atomic_i` AND `padv_ctrl_i`. It is not gated by flush or reset.

**`swa_success`** (combinational) = `ctrl_op_lsu_store_i` AND `ctrl_op_lsu_atomic_i` AND `atomic_reserve` AND `dbus_adr` == `atomic_addr` (full-width compare).

**Flag outputs** are registered, have no reset, and follow this priority:

| Output | `padv_ctrl_i` | else if `write_done` | else |
|---|---|---|---|
| `atomic_flag_set_o` | 0 | `swa_success` AND `lsu_valid_o` | hold |
| `atomic_flag_clear_o` | 0 | NOT `swa_success` AND `lsu_valid_o` AND `ctrl_op_lsu_atomic_i` AND `ctrl_op_lsu_store_i` | hold |

## Timing

- **Load:** a qualifying load seen in IDLE raises `dbus_req_o` in the next cycle (READ). In the cycle after `dbus_ack_i`, `dbus_req_o` is 0, the state is IDLE, `dbus_ack` = 1, `lsu_valid_o` = 1 and the result is available. `access_done` then holds `lsu_valid_o` high until the edge with `padv_execute_i`.
- **Non-atomic store:** it completes in the same cycle that `store_buffer_write` is high. If the buffer is full, it is remembered in `store_buffer_write_pending` and completes later.
- **Drain:** the first WRITE cycle has `dbus_req_o` = 0 and loads the first entry. The request appears in the following cycle. Each ack that is not the last loads the next entry, and the request stays high.
- **Atomic store:** it completes on the `write_done` pulse, in the cycle after the drain finishes. The atomic flags update at the end of that cycle, so they are visible one cycle later.
- **Bus error:** `lsu_except_dbus_o` rises the cycle after `dbus_err_i`. `dbus_err` also blocks IDLE from starting anything for that following cycle.

## Corner cases

- In IDLE with `dbus_err_i` or `dbus_err` high, `store_buffer_read` can still be asserted even though the FSM stays in IDLE. Keep this behaviour.
- While state == WRITE, a load in the control stage gets `lsu_ack` from the store path (`store_buffer_write`, or `write_done` if atomic), not from `dbus_ack`.
- Load and store may both be asserted. Apply each formula literally: the store selects the ack path, and the load condition can still start READ.
- With `dmmu_enable_i` = 1, load addresses, buffered store addresses and reservation addresses are all 0. Alignment checks still use `ctrl_lsu_adr_i`.

## Submodules

Reuse `mor1kx_store_buffer` (instance name `mor1kx_store_buffer`) with parameters DEPTH_WIDTH = OPTION_STORE_BUFFER_DEPTH_WIDTH and OPTION_OPERAND_WIDTH = OPTION_OPERAND_WIDTH.

| Submodule port | Connected to |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `pc_i` | `ctrl_epcr_i` |
| `adr_i` | `dc_adr_match` (`store_buffer_wadr`) |
| `dat_i` | `lsu_sdat` |
| `bsel_i` | combinational `dbus_bsel` |
| `atomic_i` | `ctrl_op_lsu_atomic_i` |
| `write_i` | `store_buffer_write` |
| `read_i` | `store_buffer_read` |
| `pc_o` | `store_buffer_epcr_o` |
| `adr_o` | `store_buffer_radr` |
| `dat_o` | `store_buffer_dat` |
| `bsel_o` | `store_buffer_bsel` (4 bits) |
| `atomic_o` | `store_buffer_atomic` |
| `full_o` | `store_buffer_full` |
| `empty_o` | `store_buffer_empty` |

`mor1kx_dcache` and `mor1kx_dmmu` are not instantiated in the graded configuration.

## Where it is used

The module is instantiated in `design/mor1kx_cpu_cappuccino.v` (module `mor1kx_cpu_cappuccino`), with all parameters passed through. Its inputs are driven as follows:

| LSU port | CPU signal |
|---|---|
| `padv_execute_i`, `padv_ctrl_i` | `padv_execute_o`, `padv_ctrl_o` |
| `exec_lsu_adr_i` | `adder_result_o` |
| `ctrl_lsu_adr_i`, `ctrl_rfb_i`, `ctrl_epcr_i` | `ctrl_lsu_adr_o`, `ctrl_rfb_o`, `ctrl_epcr_o` |
| `exec_op_lsu_load_i`, `exec_op_lsu_store_i`, `exec_op_lsu_atomic_i` | `execute_op_lsu_load_o`, `execute_op_lsu_store_o`, `execute_op_lsu_atomic_o` |
| `ctrl_op_lsu_load_i`, `ctrl_op_lsu_store_i`, `ctrl_op_lsu_atomic_i`, `ctrl_op_msync_i` | `ctrl_op_lsu_load_o`, `ctrl_op_lsu_store_o`, `ctrl_op_lsu_atomic_o`, `ctrl_op_msync_o` |
| `ctrl_lsu_length_i`, `ctrl_lsu_zext_i` | `ctrl_lsu_length_o`, `ctrl_lsu_zext_o` |
| `pipeline_flush_i` | `pipeline_flush_o` |
| `dc_enable_i`, `dmmu_enable_i`, `supervisor_mode_i` | `spr_sr_o` bits DCE, DME, SM |
| `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i` | `spr_bus_addr_o[15:0]`, `spr_bus_we_o`, `spr_bus_stb_o`, `spr_bus_dat_o` |

The SPR replies drive `spr_bus_dat_dc_i`, `spr_bus_ack_dc_i`, `spr_bus_dat_dmmu_i` and `spr_bus_ack_dmmu_i`. The remaining ports connect to CPU signals of the same name.

---

## Files

Edit: `mor1kx_lsu_cappuccino.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_lsu_cappuccino`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `padv_execute_i` | in | 1 |  |
| `padv_ctrl_i` | in | 1 |  |
| `exec_lsu_adr_i` | in | 32 |  |
| `ctrl_lsu_adr_i` | in | 32 |  |
| `ctrl_rfb_i` | in | 32 |  |
| `exec_op_lsu_load_i` | in | 1 |  |
| `exec_op_lsu_store_i` | in | 1 |  |
| `exec_op_lsu_atomic_i` | in | 1 |  |
| `ctrl_op_lsu_load_i` | in | 1 |  |
| `ctrl_op_lsu_store_i` | in | 1 |  |
| `ctrl_op_lsu_atomic_i` | in | 1 |  |
| `ctrl_op_msync_i` | in | 1 |  |
| `ctrl_lsu_length_i` | in | 2 |  |
| `ctrl_lsu_zext_i` | in | 1 |  |
| `ctrl_epcr_i` | in | 32 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `dc_enable_i` | in | 1 |  |
| `dmmu_enable_i` | in | 1 |  |
| `supervisor_mode_i` | in | 1 |  |
| `dbus_err_i` | in | 1 |  |
| `dbus_ack_i` | in | 1 |  |
| `dbus_dat_i` | in | 32 |  |
| `pipeline_flush_i` | in | 1 |  |
| `snoop_adr_i` | in | 32 |  |
| `snoop_en_i` | in | 1 |  |
| `store_buffer_epcr_o` | out | 32 | |
| `lsu_result_o` | out | 32 | |
| `lsu_valid_o` | out | 1 | |
| `lsu_except_dbus_o` | out | 1 | |
| `lsu_except_align_o` | out | 1 | |
| `lsu_except_dtlb_miss_o` | out | 1 | |
| `lsu_except_dpagefault_o` | out | 1 | |
| `store_buffer_err_o` | out | 1 | |
| `atomic_flag_set_o` | out | 1 | |
| `atomic_flag_clear_o` | out | 1 | |
| `msync_stall_o` | out | 1 | |
| `spr_bus_dat_dc_o` | out | 32 | |
| `spr_bus_ack_dc_o` | out | 1 | |
| `spr_bus_dat_dmmu_o` | out | 32 | |
| `spr_bus_ack_dmmu_o` | out | 1 | |
| `dc_hit_o` | out | 1 | |
| `dbus_adr_o` | out | 32 | |
| `dbus_req_o` | out | 1 | |
| `dbus_dat_o` | out | 32 | |
| `dbus_bsel_o` | out | 4 | |
| `dbus_we_o` | out | 1 | |
| `dbus_burst_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_lsu_cappuccino.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
