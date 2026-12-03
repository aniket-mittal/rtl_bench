# Implement `ibex_controller` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_controller`, removed. `ibex_controller.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_controller` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_id_stage.v` (module `ibex_id_stage`).

Graded at parameter values: `WritebackStage = 1'b1`, `BranchPredictor = 1'b0`, `MemECC = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_controller` is the control unit of the Ibex ID/EX stage. It sequences boot, instruction execution, pipeline flushes, synchronous exceptions, interrupts and NMI, debug entry and exit, and WFI sleep. It steers the fetch stage, issues CSR save and restore strobes, and tracks debug mode and NMI mode.

## Parameters

| Parameter | Meaning (graded value) |
|---|---|
| `WritebackStage` | A writeback stage exists, so load/store errors belong to the writeback instruction (1) |
| `BranchPredictor` | Branch prediction support (0): `instr_bp_taken_i` and `branch_not_set_i` have no effect, and `nt_branch_mispredict_o` is always 0 |
| `MemECC` | Internal NMI on memory integrity errors (0): `mem_resp_intg_err_i` is ignored, and the only NMI is `irq_nm_ext_i` |

## Ports

- **Clock and reset:** `clk_i`; `rst_ni` (asynchronous, active low).
- **Decoded instruction:** `*_insn_i` and `csr_pipe_flush_i` flag the instruction type. `instr_valid_i`, `instr_i`, `instr_compressed_i`, `instr_is_compressed_i`, `pc_id_i`, `instr_fetch_err_i` and `instr_fetch_err_plus2_i` describe it. `instr_gets_expanded_i` is its expansion status.
- **Pipeline:** `stall_id_i`, `stall_wb_i`, `ready_wb_i` and `instr_exec_i` are inputs. `id_in_ready_o`, `instr_valid_clear_o`, `flush_id_o`, `controller_run_o` and `ctrl_busy_o` are outputs.
- **Fetch:** `instr_req_o`, `pc_set_o`, `pc_mux_o`, `exc_pc_mux_o`, `nt_branch_mispredict_o`.
- **Exceptions and CSRs:** `lsu_addr_last_i`, `load_err_i`, `store_err_i`, `priv_mode_i`; `exc_cause_o`, `csr_mtval_o`, the `csr_save_*` and `csr_restore_*` strobes, `wb_exception_o`, `id_exception_o`.
- **Branches:** `branch_set_i`, `jump_set_i`; `perf_tbranch_o`, `perf_jump_o`.
- **Interrupts:** `irq_pending_i`, `irqs_i`, `irq_nm_ext_i`, `csr_mstatus_mie_i`; `nmi_mode_o`.
- **Debug:** `debug_req_i`, `debug_single_step_i`, `debug_ebreakm_i`, `debug_ebreaku_i`, `trigger_match_i`; `debug_mode_o`, `debug_mode_entering_o`, `debug_cause_o`, `debug_csr_save_o`.

## Behaviour and timing contract

All outputs respond combinationally to current inputs and port history. `debug_mode_o`, `nmi_mode_o` and `debug_cause_o` change only at clock edges (or on reset). "prev(x)" means the value of x in the preceding cycle. Every history value is 0 while `rst_ni`=0 and in the first cycle after release.

### Conditions

- **EbrkDbg:** `debug_ebreakm_i` if `priv_mode_i`=3, `debug_ebreaku_i` if it is 0, otherwise false.
- **IdExcReq:** false in a Service cycle. Otherwise `illegal_insn_i` (**not** qualified by valid), or `instr_valid_i` and any of `ecall_insn_i`, `ebrk_insn_i`, `instr_fetch_err_i`.
- **Special:** IdExcReq, `load_err_i`, `store_err_i`, or `instr_valid_i` with any of `mret_insn_i`, `dret_insn_i`, `wfi_insn_i`, `csr_pipe_flush_i`.
- **StepSeen:** the value of (`debug_single_step_i` and not `debug_mode_o`) at the latest cycle since reset, including this one, that had `instr_valid_i`=1; 0 if there was none.
- **DbgReqNow:** (`debug_req_i` or StepSeen), not `debug_mode_o`, and `instr_gets_expanded_i` neither 1 nor 2.
- **DbgTake:** DbgReqNow, or (`trigger_match_i`, not `debug_mode_o`, expansion neither 1 nor 2).
- **IrqTake:** not `debug_mode_o`, not `debug_single_step_i`, not `nmi_mode_o`, `instr_gets_expanded_i`≠2, and (`irq_nm_ext_i`, or `irq_pending_i` with (`csr_mstatus_mie_i` or `priv_mode_i`=0)).
- **EbrkSelected** (evaluated in any cycle): `instr_valid_i` and `ebrk_insn_i`; none of prev(`store_err_i`), prev(`load_err_i`); not (`instr_valid_i` and (`instr_fetch_err_i` or `ecall_insn_i`)); and not prev(`illegal_insn_i`). prev(`illegal_insn_i`) counts as 0 if the preceding cycle was a Service cycle.

### Always-valid outputs

- `wb_exception_o` = `load_err_i` | `store_err_i` | prev(`load_err_i`) | prev(`store_err_i`).
- `id_exception_o` = IdExcReq and not `wb_exception_o`.
- `id_in_ready_o` is 1 only if `stall_id_i`=0, `stall_wb_i`=0, `instr_exec_i`=1, and the cycle kind does not block it.
- `instr_valid_clear_o` = `flush_id_o`, or (no stall input high, and not (Run cycle with Special)).
- `debug_cause_o` is chosen from the preceding cycle, first match: `trigger_match_i` → 2; EbrkSelected and EbrkDbg → 1; `debug_req_i` → 3; StepSeen → 4; otherwise 0. Reset value 0.

### Default output values

Unless a cycle kind says otherwise: `instr_req_o`=1, `ctrl_busy_o`=1, `exc_pc_mux_o`=1, and `pc_mux_o`, `pc_set_o`, `exc_cause_o`, `csr_mtval_o`, all CSR strobes (including `debug_csr_save_o`), `flush_id_o`, `controller_run_o`, `debug_mode_entering_o` and both perf outputs are 0.

### Cycle kinds (port-visible behaviour and what follows)

**Boot.** While in reset, and in the first cycle after release: `instr_req_o`=0, `pc_set_o`=1, `pc_mux_o`=0. The next cycle has `instr_req_o`=1, `pc_set_o`=1, `pc_mux_o`=0. Then a Wait cycle follows.

**Wait.** Default outputs. `id_in_ready_o` is also blocked by IrqTake or DbgTake. Next, first match: DbgTake → Fetch-side debug entry; IrqTake → Interrupt entry; `id_in_ready_o`=1 → Run; else Wait.

**Run.** `controller_run_o`=1, `pc_mux_o`=1. `pc_set_o` = `branch_set_i` | `jump_set_i`; `perf_tbranch_o`=`branch_set_i`; `perf_jump_o`=`jump_set_i`. None of these is qualified by anything else. `id_in_ready_o` is blocked by Special, DbgTake or IrqTake. Next:
- If Special: Service when `ready_wb_i` or `wb_exception_o`, else Run.
- Otherwise, if no stall, `instr_valid_i`=0 and `ready_wb_i`=1: DbgTake → Fetch-side debug entry; else IrqTake → Interrupt entry.
- Otherwise Run.

**Interrupt entry** (one cycle, then Run). `pc_mux_o`=2, `exc_pc_mux_o`=1. Only if IrqTake still holds in this cycle: `pc_set_o`, `csr_save_if_o` and `csr_save_cause_o` are 1, and `exc_cause_o` is set by priority:
1. `irq_nm_ext_i` → 0x3F; `nmi_mode_o` becomes 1 next cycle.
2. Any of `irqs_i[14:0]` → 0x30 + the lowest set index.
3. `irqs_i[15]` (external) → 0x2B.
4. `irqs_i[17]` (software) → 0x23.
5. Otherwise (timer, `irqs_i[16]` is not examined) → 0x27.

**Fetch-side debug entry** (one cycle, then Run). `pc_mux_o`=2, `exc_pc_mux_o`=2. `pc_set_o`, `flush_id_o`, `csr_save_if_o`, `csr_save_cause_o`, `debug_csr_save_o` and `debug_mode_entering_o` are 1. `debug_mode_o` is 1 from the next cycle. This happens even if the request has gone away.

**ID-side (ebreak) debug entry** (one cycle, then Run). `pc_mux_o`=2, `exc_pc_mux_o`=2; `pc_set_o`, `flush_id_o` and `debug_mode_entering_o` are 1. If EbrkDbg and not `debug_mode_o`, then `csr_save_id_o`, `csr_save_cause_o` and `debug_csr_save_o` are 1. `debug_mode_o` is 1 next cycle.

**Service** (one cycle). `id_in_ready_o`=0. `flush_id_o`=1 except for a diverted ebreak.

*Exception case:* prev(IdExcReq), prev(`load_err_i`) or prev(`store_err_i`). Base outputs: `pc_set_o`=1, `pc_mux_o`=2, `exc_pc_mux_o` = 3 if `debug_mode_o` else 0, `csr_save_cause_o`=1. `csr_save_wb_o`=prev(`load_err_i`|`store_err_i`) and `csr_save_id_o` is its inverse. Cause is the first matching row, using current inputs unless marked prev:

| # | Condition | `exc_cause_o` | `csr_mtval_o` |
|---|---|---|---|
| 1 | prev(`store_err_i`) | 0x07 | `lsu_addr_last_i` |
| 2 | prev(`load_err_i`) | 0x05 | `lsu_addr_last_i` |
| 3 | valid and `instr_fetch_err_i` | 0x01 | `pc_id_i`, plus 2 (mod 2^32) if `instr_fetch_err_plus2_i` |
| 4 | prev(`illegal_insn_i`) | 0x02 | zero-extended `instr_compressed_i` if `instr_is_compressed_i`, else `instr_i` |
| 5 | valid and `ecall_insn_i` | 0x0B if `priv_mode_i`=3, else 0x08 | 0 |
| 6a | valid and `ebrk_insn_i`, **not diverted** (`debug_mode_o`=0 and not EbrkDbg) | 0x03 | 0 |
| 6b | valid and `ebrk_insn_i`, **diverted** (`debug_mode_o` or EbrkDbg) | **0** | **0** |
| 7 | none (inputs changed) | 0 | 0 |

In row 6b, `pc_set_o`, `csr_save_id_o`, `csr_save_wb_o`, `csr_save_cause_o` and `flush_id_o` are all 0. `pc_mux_o` stays 2 and `exc_pc_mux_o` stays as in the base outputs. The next cycle is ID-side debug entry.

*Non-exception case*, first match, each qualified by `instr_valid_i`:
- `mret_insn_i`: `pc_set_o`=1, `pc_mux_o`=3, `csr_restore_mret_id_o`=1; `nmi_mode_o` is 0 next cycle.
- `dret_insn_i`: `pc_set_o`=1, `pc_mux_o`=4, `csr_restore_dret_id_o`=1; `debug_mode_o` is 0 next cycle.
- `wfi_insn_i`: default PC outputs; Sleep follows.
- Otherwise: only the flush.

*Next cycle:* if prev(DbgReqNow) and not (EbrkSelected and EbrkDbg), then Fetch-side debug entry, overriding any other successor. Current-cycle CSR and PC outputs, and the mode clearing above, are unaffected. Otherwise ID-side debug entry (row 6b), Sleep (wfi), or Run.

**Sleep.** `instr_req_o`=0, `flush_id_o`=1, `id_in_ready_o`=0. In the first sleep cycle `ctrl_busy_o`=0 unconditionally, and another sleep cycle follows. In each later sleep cycle, wake = `irq_nm_ext_i` | `irq_pending_i` | `debug_req_i` | `debug_mode_o` | `debug_single_step_i`. `ctrl_busy_o`=wake. A Wait cycle follows if wake, otherwise sleep continues.

`debug_mode_o` and `nmi_mode_o` reset to 0 and change only as stated above.

## Port encodings

| Port | Values |
|---|---|
| `pc_mux_o` | 0 boot, 1 jump, 2 exception, 3 mret, 4 dret |
| `exc_pc_mux_o` | 0 exception, 1 interrupt, 2 debug halt, 3 exception in debug |
| `debug_cause_o` | 0 none, 1 ebreak, 2 trigger, 3 halt request, 4 step |
| `priv_mode_i` | 3 M, 0 U; 1 and 2 behave as neither |
| `instr_gets_expanded_i` | 0 and 3 impose no blocking; 1 blocks debug entry; 2 blocks debug entry and interrupts |

## Corner cases

- A lone `illegal_insn_i` with `instr_valid_i`=0 still counts as IdExcReq, and so as Special.
- A load/store error enters Service even with `instr_valid_i`=0, because `wb_exception_o` is then 1.
- When DbgTake and IrqTake are both true, debug wins.
- `dret_insn_i` is honoured outside debug mode.
- `instr_exec_i`=0 affects only `id_in_ready_o`, and therefore leaving Wait.

## Where it is used

It is instantiated as `controller_i` in `design/ibex_id_stage.v` (module `ibex_id_stage`). The decoder and ID-stage logic drive the instruction-type, flush, branch and jump inputs. The IF/ID register signals drive the instruction, PC and fetch-error inputs. The load/store unit supplies the error and address inputs. CSR and interrupt signals reach it through ID-stage ports.

---

## Files

Edit: `ibex_controller.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_controller`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `illegal_insn_i` | in | 1 |  |
| `ecall_insn_i` | in | 1 |  |
| `mret_insn_i` | in | 1 |  |
| `dret_insn_i` | in | 1 |  |
| `wfi_insn_i` | in | 1 |  |
| `ebrk_insn_i` | in | 1 |  |
| `csr_pipe_flush_i` | in | 1 |  |
| `instr_valid_i` | in | 1 |  |
| `instr_i` | in | 32 |  |
| `instr_compressed_i` | in | 16 |  |
| `instr_is_compressed_i` | in | 1 |  |
| `instr_gets_expanded_i` | in | 2 |  |
| `instr_bp_taken_i` | in | 1 |  |
| `instr_fetch_err_i` | in | 1 |  |
| `instr_fetch_err_plus2_i` | in | 1 |  |
| `pc_id_i` | in | 32 |  |
| `instr_exec_i` | in | 1 |  |
| `lsu_addr_last_i` | in | 32 |  |
| `load_err_i` | in | 1 |  |
| `store_err_i` | in | 1 |  |
| `mem_resp_intg_err_i` | in | 1 |  |
| `branch_set_i` | in | 1 |  |
| `branch_not_set_i` | in | 1 |  |
| `jump_set_i` | in | 1 |  |
| `csr_mstatus_mie_i` | in | 1 |  |
| `irq_pending_i` | in | 1 |  |
| `irqs_i` | in | 18 |  |
| `irq_nm_ext_i` | in | 1 |  |
| `debug_req_i` | in | 1 |  |
| `debug_single_step_i` | in | 1 |  |
| `debug_ebreakm_i` | in | 1 |  |
| `debug_ebreaku_i` | in | 1 |  |
| `trigger_match_i` | in | 1 |  |
| `priv_mode_i` | in | 2 |  |
| `stall_id_i` | in | 1 |  |
| `stall_wb_i` | in | 1 |  |
| `ready_wb_i` | in | 1 |  |
| `ctrl_busy_o` | out | 1 | |
| `instr_valid_clear_o` | out | 1 | |
| `id_in_ready_o` | out | 1 | |
| `controller_run_o` | out | 1 | |
| `instr_req_o` | out | 1 | |
| `pc_set_o` | out | 1 | |
| `pc_mux_o` | out | 3 | |
| `nt_branch_mispredict_o` | out | 1 | |
| `exc_pc_mux_o` | out | 2 | |
| `exc_cause_o` | out | 7 | |
| `wb_exception_o` | out | 1 | |
| `id_exception_o` | out | 1 | |
| `nmi_mode_o` | out | 1 | |
| `debug_cause_o` | out | 3 | |
| `debug_csr_save_o` | out | 1 | |
| `debug_mode_o` | out | 1 | |
| `debug_mode_entering_o` | out | 1 | |
| `csr_save_if_o` | out | 1 | |
| `csr_save_id_o` | out | 1 | |
| `csr_save_wb_o` | out | 1 | |
| `csr_restore_mret_id_o` | out | 1 | |
| `csr_restore_dret_id_o` | out | 1 | |
| `csr_save_cause_o` | out | 1 | |
| `csr_mtval_o` | out | 32 | |
| `flush_id_o` | out | 1 | |
| `perf_jump_o` | out | 1 | |
| `perf_tbranch_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_controller.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
