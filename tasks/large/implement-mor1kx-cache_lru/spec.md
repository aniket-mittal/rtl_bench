# Implement `mor1kx_cache_lru` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_cache_lru`, removed. `mor1kx_cache_lru.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_cache_lru` is used.

It is instantiated in `design/mor1kx_dcache.v` (module `mor1kx_dcache`), `design/mor1kx_icache.v` (module `mor1kx_icache`).

Graded at parameter values: `NUMWAYS = 2` (the defaults in the header). The module only has to be correct at these values.

## Module `mor1kx_cache_lru`

## Purpose

This is the combinational helper for true least-recently-used (LRU) replacement in a set-associative cache. It takes the stored LRU history of one set and a vector of the ways being accessed. It produces:

- the current LRU way,
- the updated history,
- the LRU way after the update.

The module holds no state and has no clock or reset. History storage is the responsibility of the instantiating cache. All outputs are purely combinational functions of `current` and `access`, with zero latency. There must be no latches and no dependence on previous input values.

## Parameters

| Name | Meaning |
|---|---|
| `NUMWAYS` | Number of cache ways (greater than 1). Default 2, and **graded at 2**. |
| `WIDTH` | Local parameter, `NUMWAYS*(NUMWAYS-1)/2`: one history bit per unordered pair of ways. It is 1 when `NUMWAYS` = 2. |

## Ports

| Port | Direction | Meaning |
|---|---|---|
| `current` | input | Present LRU history, as pairwise age bits. |
| `access` | input | One bit per way; a set bit means that way is being accessed. Normally zero or one-hot, but any value is possible. |
| `update` | output | New history after applying `access`, encoded like `current`. |
| `lru_pre` | output | Per-way flag of the LRU way according to `current`, ignoring `access`. |
| `lru_post` | output | Per-way flag of the LRU way according to `update`. |

The outputs are declared `reg` in the header only so they can be assigned from combinational procedural logic. They are not registered.

## Behaviour

### History encoding (general `NUMWAYS`)

Each history bit belongs to a pair of ways (i, j) with i < j. A value of **1 means way i is older (less recently used) than way j**. A value of 0 means way j is older than way i.

Pairs are packed from bit 0 upward in the order (0,1), (0,2), …, (0,N−1), (1,2), …, (1,N−1), …, (N−2,N−1). Here N = `NUMWAYS`. For N = 4, bits 0 to 5 are the pairs 01, 02, 03, 12, 13, 23.

Conceptually this defines an N×N relation older(a,b):

- For a < b, older(a,b) is the pair's history bit.
- For a > b, older(a,b) is the inverse of the bit for pair (b,a).
- The diagonal older(a,a) is always 1.

### `lru_pre`

`lru_pre[w]` is the AND of older(w,k) over all k, using `current`. In other words, way w is flagged if it is older than every other way.

### `update`

Accesses make a way the most recently used: it becomes younger than every other way. If several `access` bits are set, they are applied one after another in **ascending way order**, so a higher-numbered accessed way ends up more recent than a lower-numbered one.

The resulting bit for pair (i, j), with i < j, has this priority:

1. If `access[j]` is set, the bit is 1.
2. Otherwise, if `access[i]` is set, the bit is 0.
3. Otherwise, the bit keeps its value from `current`.

Pairs in which neither way is accessed are unchanged. With `access` = 0, `update` equals `current`.

### `lru_post`

`lru_post` is computed exactly like `lru_pre`, but from the updated history (`update`).

## Exact function for `NUMWAYS` = 2

`WIDTH` = 1, and let c = `current[0]`.

- `lru_pre[0]` = c
- `lru_pre[1]` = NOT c
- `update[0]` = `access[1]` OR (c AND NOT `access[0]`)
- `lru_post[0]` = `update[0]`
- `lru_post[1]` = NOT `update[0]`

| `access` | `update` | `lru_post` (bits [1:0]) |
|---|---|---|
| 00 | c | {NOT c, c} |
| 01 (way 0) | 0 | 10 |
| 10 (way 1) | 1 | 01 |
| 11 (both) | 1 | 01 |

`lru_pre` (bits [1:0]) is 01 when c = 1 and 10 when c = 0, regardless of `access`.

## Corner cases

- **Multiple access bits** (not one-hot) are legal inputs and must follow the ascending-order rule above. For two ways, `access` = 11 behaves like an access to way 1 alone.
- **One-hot outputs:** for two ways, `lru_pre` and `lru_post` are always exactly one-hot.
- **Larger `NUMWAYS`:** some histories are cyclic (inconsistent). In that case no way is older than all others, and the LRU vector is all zeros. No fix-up or default is applied. More than one bit can never be set.
- **Reset:** there is none, and outputs depend only on the present inputs.
- **Formal-only assertions:** the original has checks under a formal-verification define (`NUMWAYS` > 1, one-hot LRU outputs, and optionally an assumption that `access` is zero or one-hot). They do not affect outputs and need not be reproduced.

## Timing

There are no handshakes or pipeline stages. A change on `current` or `access` is reflected on the outputs in the same cycle. There is no combinational path from any output back into the module's own computation of `lru_pre`, which depends on `current` only.

## Submodules

None. The module is self-contained. A parameterised implementation (loops over ways and pairs) is appropriate.

## Where it is used

Both instances are named `u_lru`, sit inside a generate branch used when the cache has at least 2 ways, and leave `lru_post` unconnected.

| Instantiating module | `NUMWAYS` | `current` | `access` | `update` | `lru_pre` |
|---|---|---|---|---|---|
| `mor1kx_dcache` (`design/mor1kx_dcache.v`) | `OPTION_DCACHE_WAYS` | `current_lru_history` | `access` | `next_lru_history` | `current_lru` |
| `mor1kx_icache` (`design/mor1kx_icache.v`) | `OPTION_ICACHE_WAYS` | `current_lru_history` | `access` | `next_lru_history` | `lru` |

In each cache, `current_lru_history` is the history of the set being worked on, and `access` is the cache's per-way access vector. `next_lru_history` is the value intended to be stored back as that set's history, and the `lru_pre` connection identifies the replacement victim way. The exact logic driving these signals is in the two cache files. The module's behaviour does not depend on it.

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
