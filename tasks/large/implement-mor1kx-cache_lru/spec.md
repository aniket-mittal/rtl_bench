# Implement `mor1kx_cache_lru` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_cache_lru`, removed. `mor1kx_cache_lru.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_cache_lru` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_dcache.v` (module `mor1kx_dcache`), `design/mor1kx_icache.v` (module `mor1kx_icache`).

Graded at parameter values: `NUMWAYS = 2` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_cache_lru` computes least-recently-used (LRU) replacement information for a set-associative cache with `NUMWAYS` ways. Given the stored age history of one set and a vector of ways being accessed, it reports:

- which way is least recently used before the access,
- the new history after the access,
- which way is least recently used after the access.

It stores nothing. The surrounding cache holds the history.

## Parameters

| Parameter | Meaning |
|---|---|
| `NUMWAYS` | Number of cache ways (greater than 1; default 2). Grading uses `NUMWAYS` = 2. |
| `WIDTH` (localparam) | `NUMWAYS*(NUMWAYS-1)/2`, one history bit per unordered pair of ways. It is 1 when `NUMWAYS` = 2. |

## Ports

| Port | Direction | Meaning |
|---|---|---|
| `current` | in | Existing age history of the set |
| `access` | in | Bit n set means way n is being accessed |
| `update` | out | History after applying `access` to `current`, in the same format as `current` |
| `lru_pre` | out | One bit per way, marking the least recently used way according to `current` |
| `lru_post` | out | One bit per way, marking the least recently used way according to `update` |

## Behaviour and timing contract

- The block is purely combinational. It has no clock, reset, handshake, stall or flush.
- All outputs respond in the same cycle (zero latency) and depend only on the present values of `current` and `access`. There is no dependence on earlier cycles and no reset value.
- `lru_pre` depends only on `current`. `access` has no effect on it.
- `update` and `lru_post` depend on both inputs.
- Every output is fully defined for every input combination. No output is ever held.

## Port encodings

### History format (`current`, `update`)

Each bit belongs to a pair of ways (i, j) with i < j. Pairs are packed from bit 0 upward in the order (0,1), (0,2), …, (0,N−1), (1,2), …, (1,N−1), …, (N−2,N−1), where N = `NUMWAYS`. The bit index of pair (i, j) is i·N − i·(i+1)/2 + (j − i − 1).

- Bit = 1: way i is older (less recently used) than way j.
- Bit = 0: way j is older than way i.

### `lru_pre` and `lru_post`

Bit k of `lru_pre` is 1 exactly when, according to `current`, way k is older than every other way. This requires every pair (k, j) with j > k to have its bit equal to 1, and every pair (i, k) with i < k to have its bit equal to 0.

`lru_post` follows the identical rule applied to `update`.

### `update`

For each pair (i, j) with i < j, in priority order:

1. If `access[j]` is 1, the pair's bit in `update` is 1 (j becomes newer than i). This applies even if `access[i]` is also 1.
2. Otherwise, if `access[i]` is 1, the bit is 0 (i becomes newer than j).
3. Otherwise, the bit equals the corresponding bit of `current`.

### Complete behaviour for `NUMWAYS` = 2

`current` and `update` are 1 bit wide. `access`, `lru_pre` and `lru_post` are 2 bits wide.

| `access` | `update` | `lru_post` |
|---|---|---|
| 2'b00 | `current` | same value as `lru_pre` |
| 2'b01 (way 0) | 0 | 2'b10 |
| 2'b10 (way 1) | 1 | 2'b01 |
| 2'b11 (both) | 1 | 2'b01 |

| `current` | `lru_pre` |
|---|---|
| 0 | 2'b10 |
| 1 | 2'b01 |

## Corner cases

- **No access:** `update` equals `current`, and `lru_post` equals `lru_pre`.
- **Multiple `access` bits:** this is not expected in normal use, but it must behave as defined above. The result is as if the accessed ways were touched one after another in ascending index order, so the highest-indexed accessed way ends up newest. With all ways accessed, every `update` bit is 1 and way 0 is reported in `lru_post`.
- **`NUMWAYS` = 2:** `lru_pre` and `lru_post` are always exactly one-hot.
- **`NUMWAYS` > 2:** `current` can encode a cyclic, inconsistent ordering in which no way is older than all others. The corresponding LRU output is then all zeros. No more than one bit can ever be set. No error correction or fallback is applied.
- **Example (`NUMWAYS` = 4):** `current` = 6'b110100 with `access` = 4'b0100 gives `lru_pre` = 4'b0100, `update` = 6'b011110 and `lru_post` = 4'b0010.

## Where it is used

Both instances set `NUMWAYS` from the cache's way-count option and exist only when that option is at least 2.

| File (module) | `NUMWAYS` | `current` driven by | `access` driven by | `update` goes to | `lru_pre` goes to | `lru_post` |
|---|---|---|---|---|---|---|
| `design/mor1kx_dcache.v` (`mor1kx_dcache`) | `OPTION_DCACHE_WAYS` | `current_lru_history` | `access` | `next_lru_history` | `current_lru` | unconnected |
| `design/mor1kx_icache.v` (`mor1kx_icache`) | `OPTION_ICACHE_WAYS` | `current_lru_history` | `access` | `next_lru_history` | `lru` | unconnected |

In each cache, `current_lru_history` is the parent's LRU history for the set in question, and `access` is the parent's per-way access indication. `next_lru_history` is the new history for the parent to store, and the `lru_pre` connection identifies the replacement candidate. `lru_post` must still be implemented correctly, because it is compared during grading.

---

## Files

Edit: `mor1kx_cache_lru.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_icache.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_cache_lru`

| port | dir | width | note |
|---|---|---|---|
| `current` | in | 1 |  |
| `access` | in | 2 |  |
| `update` | out | 1 | |
| `lru_pre` | out | 2 | |
| `lru_post` | out | 2 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_cache_lru.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_icache.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
