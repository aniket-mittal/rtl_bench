# Implement `mor1kx_icache` in mor1kx

This folder holds a large design, openrisc/mor1kx (https://github.com/openrisc/mor1kx), with the body of one module, `mor1kx_icache`, removed. `mor1kx_icache.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `mor1kx_icache` is used. You may instantiate modules from `design/`.

It is instantiated in `design/mor1kx_fetch_cappuccino.v` (module `mor1kx_fetch_cappuccino`).

Graded at parameter values: `OPTION_OPERAND_WIDTH = 32`, `OPTION_ICACHE_BLOCK_WIDTH = 5`, `OPTION_ICACHE_SET_WIDTH = 9`, `OPTION_ICACHE_WAYS = 2`, `OPTION_ICACHE_LIMIT_WIDTH = 32` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`mor1kx_icache` is the instruction cache of the mor1kx fetch unit. It is a set-associative cache that looks up CPU fetch addresses, returns instructions on hits, requests line refills on misses, accepts refill words from the instruction bus (forwarding them to the CPU during the refill), and invalidates sets on an SPR write to ICBIR.

## Parameters

Values below are for the graded configuration.

| Parameter | Meaning |
|---|---|
| OPTION_OPERAND_WIDTH = 32 | Address and data width |
| OPTION_ICACHE_BLOCK_WIDTH = 5 | log2 of line bytes: 32-byte lines of 8 words |
| OPTION_ICACHE_SET_WIDTH = 9 | log2 of the number of sets: 512 |
| OPTION_ICACHE_WAYS = 2 | Ways per set (way 0, way 1), 8 KiB each |
| OPTION_ICACHE_LIMIT_WIDTH = 32 | Number of low address bits that are cacheable and compared |

Address fields: word = bits [4:2], set = bits [13:5], tag = bits [31:14]. Bits [1:0] are ignored.

## Ports

**Clock and reset:** `clk` (rising edge), `rst`.

**Control and status:**
- `ic_imem_err_i`: instruction bus error; aborts the current activity.
- `ic_access_i`: the fetch unit is currently using the cache.
- `refill_o`: a line refill is in progress.
- `refill_req_o`: a refill is wanted or in progress.
- `refill_done_o`: the refill-completion indication (defined below).
- `invalidate_o`: an invalidate request is decoded on the SPR bus.
- `cache_hit_o`: tag match.

**CPU:**
- `cpu_adr_i`: address presented to the cache arrays, one cycle ahead of its result.
- `cpu_adr_match_i`: address compared in the current cycle.
- `cpu_req_i`: fetch request.
- `cpu_ack_o`: `cpu_dat_o` is valid.
- `cpu_dat_o`: instruction.

**Refill:** `wradr_i` (address of the refill word), `wrdat_i` (the word), `we_i` (word valid this cycle).

**SPR:** `spr_bus_addr_i`, `spr_bus_we_i`, `spr_bus_stb_i`, `spr_bus_dat_i`, `spr_bus_dat_o`, `spr_bus_ack_o`.

## Behaviour and timing contract

### Cache contents and read timing

Each set holds, per way, a valid bit, an 18-bit tag and 8 data words, plus one replacement bit per set naming the next victim way.

Both arrays are read on every rising edge, unconditionally, using `cpu_adr_i` (set for tags and replacement choice; set and word for data). The result, called the *looked-up entry* and *looked-up data*, is what is seen during the following cycle. A read coinciding with a write to the same location at that edge returns the **old** contents. There is no bypass.

Way w *matches* when its looked-up valid bit is 1 and its looked-up tag equals `cpu_adr_match_i[31:14]`. `cache_hit_o` is the OR of the two matches. It is combinational in `cpu_adr_match_i` and is not gated by any activity, request or reset input. Both ways may match.

### Activities

In every cycle the cache is doing exactly one of: resting, looking up, refilling, or invalidating. The activity for the next cycle is decided at the rising edge, with this priority:

1. `rst`: resting.
2. Otherwise `ic_imem_err_i`: resting.
3. Otherwise, if `invalidate_o` is 1 and the cache is not refilling: invalidating.
4. Otherwise it depends on the current activity:
   - **Resting:** looking up if `cpu_req_i`, else resting.
   - **Looking up:** if `ic_access_i` is 0, resting. If `ic_access_i`, `cpu_req_i` and not `cache_hit_o`, refilling (a *miss launch*). Otherwise continue looking up.
   - **Refilling:** resting after a cycle with `we_i` and `refill_done_o` both 1; otherwise continue. `ic_access_i` and `cpu_req_i` do not matter.
   - **Invalidating:** resting (when `invalidate_o` is 0).

Reset follows the design's `` `OR_ASYNC_RST `` convention from the defines; use that macro for reset sensitivity.

### Received words and `refill_done_o`

Word k is *received* in cycle n if some earlier refilling cycle m < n had `we_i`=1 and `wradr_i[4:2]`=k, with no miss launch at or after m and before n. A miss launch therefore empties the set of received words.

`refill_done_o` is 1 exactly when word (`wradr_i[4:2]` + 1) mod 8 is received. It is combinational in `wradr_i` and **not** gated by `refill_o` or `we_i`. After a refill ends or is aborted, it keeps reflecting the received words until the next miss launch. A normal 8-beat wrapping burst, starting at any word, therefore raises it during the 8th beat.

The emptying on a miss-launch condition (looking up, `ic_access_i`, `cpu_req_i`, no hit) happens even if `rst`, `ic_imem_err_i` or `invalidate_o` overrides the move to refilling in that cycle. Likewise, a `we_i` word in a refilling cycle is still recorded and written if that cycle is also aborted. Reset does not itself clear the received words or the cache arrays.

### Outputs

- `refill_o`: 1 exactly while refilling (changes only after an edge or reset).
- `refill_req_o`: `refill_o` OR (looking up AND `cpu_req_i` AND NOT `cache_hit_o`). Combinational; not gated by `ic_access_i`.
- *Forward hit*: refilling, AND `cpu_adr_match_i[31:5]` = `wradr_i[31:5]`, AND word `cpu_adr_match_i[4:2]` was already received as of the **previous** cycle. So a word written in cycle m can first be forwarded in cycle m+2.
- `cpu_ack_o`: (looking up AND `cache_hit_o`) OR (forward hit AND `ic_access_i`). Combinational. A lookup hit acks even if `ic_access_i` or `cpu_req_i` is 0. A tag hit during refill alone does not ack.
- `cpu_dat_o`: way w is *selected* if it matches, or if there is a forward hit and w is the victim of the current refill. If way 1 is selected, output way 1's looked-up data; else if way 0 is selected, way 0's. Otherwise it is don't-care (X). Selection is independent of `cpu_ack_o`.
- `invalidate_o`: `spr_bus_stb_i` AND `spr_bus_we_i` AND (`spr_bus_addr_i` = ICBIR). Purely combinational, in every activity, including reset.
- `spr_bus_ack_o`: registered. After an edge it is 1 if `rst` was 0 and either the ending cycle was invalidating, or (`invalidate_o` AND NOT `refill_o` AND NOT `ic_imem_err_i`). Otherwise 0. Reset value is 0. A one-cycle request therefore gives two cycles of ack.
- `spr_bus_dat_o`: always 0.

### Cache updates (all take effect at the rising edge, even during `rst` or error)

**Looking up with `cache_hit_o`=1** (regardless of `ic_access_i` or `cpu_req_i`): the whole looked-up entry (both ways' valid bits and tags) is written into set `cpu_adr_match_i[13:5]`, even if it was read from a different set. Its replacement bit is changed so the victim is the non-matching way. If both ways match, the victim becomes way 0. Data is not written.

**Miss launch:** the victim is the way named by the looked-up replacement bit in that cycle. The whole looked-up entry is also remembered for completion. This victim applies for the whole refill.

**Refilling with `we_i`=1:** `wrdat_i` is written to the victim way at set and word `wradr_i[13:2]`. The tags change as follows, written to set `wradr_i[13:5]`:
- If no word is yet received (first word): write the *current cycle's* looked-up entry with the victim's valid bit cleared and the replacement bit unchanged.
- If `refill_done_o`=1 (last word): write the entry remembered at the miss launch, with the victim replaced by valid=1 and tag `wradr_i[31:14]`. The replacement bit now names the other way.
- Otherwise: no tag write.

**Invalidating** (each such cycle): both ways of the target set become invalid and its replacement bit names **way 1**. The target set is `spr_bus_dat_i[13:5]` as sampled at the most recent earlier edge where `invalidate_o` was 1, `refill_o` was 0, and `rst` and `ic_imem_err_i` were 0.

Resting cycles write nothing.

## Port encodings

| Item | Value |
|---|---|
| ICBIR SPR address | `` `OR1K_SPR_ICBIR_ADDR `` (16'h2002) |
| ICBIR write data | Any address in the line; only bits [13:5] are used |
| Instruction width | `` `OR1K_INSN_WIDTH `` (32) |

All other SPR addresses, and SPR reads, are ignored.

## Corner cases

- An invalidate request during refill is ignored (no ack, target not sampled). If it is still held after the refill ends, it is then accepted, including from the resting cycle.
- Holding `invalidate_o` keeps the cache invalidating. Each cycle's write uses the target sampled at the preceding edge, so changing data takes effect one cycle later.
- `ic_imem_err_i` during an invalidating cycle still yields ack in the next cycle, and that cycle's invalidation still happens.
- Refill words may arrive in any order and may repeat. Completion depends only on the `refill_done_o` rule. The first word can never also be the last.
- `wradr_i` may change line during a refill. Each write uses its own cycle's `wradr_i`, and received words are tracked by word index only.

## Where it is used

It is instantiated in `design/mor1kx_fetch_cappuccino.v` (module `mor1kx_fetch_cappuccino`). There:
- `cpu_adr_i` is driven by `ic_addr`, `cpu_adr_match_i` by `ic_addr_match`, `cpu_req_i` by `ic_req`, and `ic_access_i` by `ic_access`.
- `wradr_i`, `wrdat_i` and `we_i` come from `ibus_adr`, `ibus_dat_i` and `ibus_ack_i`.
- `ic_imem_err_i` is driven by `imem_err`.
- The SPR inputs come from the core's SPR bus, and `rst` and `clk` from the fetch unit.
- `cache_hit_o` drives `ic_hit_o`; the other outputs feed the `ic_*` signals and the SPR return signals.

---

## Files

Edit: `mor1kx_icache.v`. Only these files are graded.
Read-only (restored before grading): `00_defines.v`, `design/mor1kx.v`, `design/mor1kx_branch_prediction.v`, `design/mor1kx_branch_predictor_gshare.v`, `design/mor1kx_branch_predictor_saturation_counter.v`, `design/mor1kx_branch_predictor_simple.v`, `design/mor1kx_bus_if_wb32.v`, `design/mor1kx_cache_lru.v`, `design/mor1kx_cfgrs.v`, `design/mor1kx_cpu.v`, `design/mor1kx_cpu_cappuccino.v`, `design/mor1kx_cpu_espresso.v`, `design/mor1kx_cpu_prontoespresso.v`, `design/mor1kx_ctrl_cappuccino.v`, `design/mor1kx_ctrl_espresso.v`, `design/mor1kx_ctrl_prontoespresso.v`, `design/mor1kx_dcache.v`, `design/mor1kx_decode.v`, `design/mor1kx_decode_execute_cappuccino.v`, `design/mor1kx_dmmu.v`, `design/mor1kx_execute_alu.v`, `design/mor1kx_execute_ctrl_cappuccino.v`, `design/mor1kx_fetch_cappuccino.v`, `design/mor1kx_fetch_espresso.v`, `design/mor1kx_fetch_prontoespresso.v`, `design/mor1kx_fetch_tcm_prontoespresso.v`, `design/mor1kx_immu.v`, `design/mor1kx_lsu_cappuccino.v`, `design/mor1kx_lsu_espresso.v`, `design/mor1kx_pcu.v`, `design/mor1kx_pic.v`, `design/mor1kx_rf_cappuccino.v`, `design/mor1kx_rf_espresso.v`, `design/mor1kx_simple_dpram_sclk.v`, `design/mor1kx_store_buffer.v`, `design/mor1kx_ticktimer.v`, `design/mor1kx_true_dpram_sclk.v`, `design/mor1kx_wb_mux_cappuccino.v`, `design/mor1kx_wb_mux_espresso.v`, `design/pfpu32_addsub.v`, `design/pfpu32_cmp.v`, `design/pfpu32_f2i.v`, `design/pfpu32_i2f.v`, `design/pfpu32_muldiv.v`, `design/pfpu32_rnd.v`, `design/pfpu32_top.v`, `mor1kx-defines.v`, `mor1kx-sprs.v`, `mor1kx_utils.vh`.

## Interface of `mor1kx_icache`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `ic_imem_err_i` | in | 1 |  |
| `ic_access_i` | in | 1 |  |
| `cpu_adr_i` | in | 32 |  |
| `cpu_adr_match_i` | in | 32 |  |
| `cpu_req_i` | in | 1 |  |
| `wradr_i` | in | 32 |  |
| `wrdat_i` | in | 32 |  |
| `we_i` | in | 1 |  |
| `spr_bus_addr_i` | in | 16 |  |
| `spr_bus_we_i` | in | 1 |  |
| `spr_bus_stb_i` | in | 1 |  |
| `spr_bus_dat_i` | in | 32 |  |
| `refill_o` | out | 1 | |
| `refill_req_o` | out | 1 | |
| `refill_done_o` | out | 1 | |
| `invalidate_o` | out | 1 | |
| `cache_hit_o` | out | 1 | |
| `cpu_ack_o` | out | 1 | |
| `cpu_dat_o` | out | 32 | |
| `spr_bus_dat_o` | out | 32 | |
| `spr_bus_ack_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v mor1kx_icache.v 00_defines.v design/mor1kx.v design/mor1kx_branch_prediction.v design/mor1kx_branch_predictor_gshare.v design/mor1kx_branch_predictor_saturation_counter.v design/mor1kx_branch_predictor_simple.v design/mor1kx_bus_if_wb32.v design/mor1kx_cache_lru.v design/mor1kx_cfgrs.v design/mor1kx_cpu.v design/mor1kx_cpu_cappuccino.v design/mor1kx_cpu_espresso.v design/mor1kx_cpu_prontoespresso.v design/mor1kx_ctrl_cappuccino.v design/mor1kx_ctrl_espresso.v design/mor1kx_ctrl_prontoespresso.v design/mor1kx_dcache.v design/mor1kx_decode.v design/mor1kx_decode_execute_cappuccino.v design/mor1kx_dmmu.v design/mor1kx_execute_alu.v design/mor1kx_execute_ctrl_cappuccino.v design/mor1kx_fetch_cappuccino.v design/mor1kx_fetch_espresso.v design/mor1kx_fetch_prontoespresso.v design/mor1kx_fetch_tcm_prontoespresso.v design/mor1kx_immu.v design/mor1kx_lsu_cappuccino.v design/mor1kx_lsu_espresso.v design/mor1kx_pcu.v design/mor1kx_pic.v design/mor1kx_rf_cappuccino.v design/mor1kx_rf_espresso.v design/mor1kx_simple_dpram_sclk.v design/mor1kx_store_buffer.v design/mor1kx_ticktimer.v design/mor1kx_true_dpram_sclk.v design/mor1kx_wb_mux_cappuccino.v design/mor1kx_wb_mux_espresso.v design/pfpu32_addsub.v design/pfpu32_cmp.v design/pfpu32_f2i.v design/pfpu32_i2f.v design/pfpu32_muldiv.v design/pfpu32_rnd.v design/pfpu32_top.v mor1kx-defines.v mor1kx-sprs.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
