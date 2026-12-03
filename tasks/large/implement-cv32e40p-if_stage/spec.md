# Implement `cv32e40p_if_stage` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_if_stage`, removed. `cv32e40p_if_stage.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_if_stage` is used. You may instantiate modules from `design/`.

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `COREV_PULP = 1`, `PULP_OBI = 0`, `PULP_SECURE = 0`, `FPU = 0`, `ZFINX = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

This is the instruction fetch stage of the CV32E40P core. It fetches 32-bit words from instruction memory, redirects fetching on PC changes, extracts 16-bit or 32-bit instructions (at any halfword alignment) from the word stream, expands compressed instructions, and presents one instruction at a time, with its PC, to the decode stage.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `COREV_PULP` | PULP extensions, including hardware-loop redirection of fetch | 1 |
| `PULP_OBI` | Legacy PULP OBI bus behaviour | 0 |
| `PULP_SECURE` | Secure/user-mode support; no direct effect on this block's port behaviour | 0 |
| `FPU` | Affects which compressed floating-point encodings are legal | 0 |
| `ZFINX` | Floating point in integer registers; also affects compressed decoding | 0 |

## Ports

- **Clock and reset:** `clk` (rising edge) and `rst_n` (asynchronous, active low).
- **Target sources:** `boot_addr_i`, `dm_halt_addr_i`, `dm_exception_addr_i`, `m_trap_base_addr_i`, `u_trap_base_addr_i` (upper 24 bits of a trap base), `mepc_i`, `uepc_i`, `depc_i`, `jump_target_id_i`, `jump_target_ex_i`, `hwlp_target_i`.
- **Redirect control:** `pc_set_i` (redirect now), `pc_mux_i`, `exc_pc_mux_i`, `trap_addr_mux_i`, `m_exc_vec_pc_mux_i` and `u_exc_vec_pc_mux_i` (vector index), and `hwlp_jump_i` (hardware-loop jump).
- **Instruction memory (OBI-style):** `instr_req_o`, `instr_addr_o`, `instr_gnt_i`, `instr_rvalid_i`, `instr_rdata_i`. `instr_err_i` and `instr_err_pmp_i` are unsupported error inputs.
- **To decode:** `instr_valid_id_o`, `instr_rdata_id_o` (expanded instruction), `is_compressed_id_o`, `illegal_c_insn_id_o`, `pc_id_o`, `is_fetch_failed_o`.
- **Pipeline control:** `req_i` (fetch enable), `halt_if_i`, `id_ready_i`, `clear_instr_valid_i`.
- **Other:** `pc_if_o` (PC of the instruction currently on offer), `csr_mtvec_init_o`, `if_busy_o`, `perf_imiss_o`.

## Behaviour and timing contract, at the ports

### Terms

In a given cycle, *word available* means a fetched, non-stale instruction word can be used. It may come from earlier buffered responses, or combinationally from `instr_rdata_i` in the cycle of `instr_rvalid_i` (zero-latency bypass). No word is available while `pc_set_i` = 1, or while responses belonging to requests made obsolete by a redirect are still being discarded.

An *advance* is a cycle with word available, `id_ready_i` = 1 and `halt_if_i` = 0.

### Combinational outputs

- `csr_mtvec_init_o` = `pc_set_i` AND (`pc_mux_i` = 0).
- `perf_imiss_o` = 1 exactly when no word is available and `pc_set_i` = 0.
- `instr_req_o` and `instr_addr_o` can respond in the same cycle to `req_i`, `pc_set_i` and the target inputs.
- `if_busy_o` is 1 while a fetch request is being presented or accepted requests still await responses.
- `is_fetch_failed_o` is registered, resets to 0 and is always 0.

### Instruction memory side

- Addresses are word aligned (`instr_addr_o[1:0]` = 0).
- New fetching requires `req_i` = 1. Sequential requests step by 4, and prefetching is bounded by limited buffering that covers both stored words and outstanding requests.
- A request is accepted when `instr_req_o` and `instr_gnt_i` are both 1. Responses arrive in order, flagged by `instr_rvalid_i`.
- Once presented but not granted, a request stays asserted with a stable address until granted, even if a redirect arrives meanwhile. The redirect target is requested afterwards, and the obsolete response is discarded.
- A redirect (`pc_set_i` = 1) discards all buffered words and the responses of older requests. Fetching restarts at the target's word address. Back-to-back redirects are allowed, and the latest wins.
- `hwlp_jump_i` redirects subsequent fetching to `hwlp_target_i` without the full flush semantics of `pc_set_i`: the instruction stream up to the loop-end instruction is preserved.
- The exact cycle-level request, buffering, discard and hardware-loop behaviour, including under protocol-violating random `instr_gnt_i`/`instr_rvalid_i`, must be identical to the CV32E40P instruction prefetch behaviour for these parameter values, as defined by the design sources.
- `instr_err_i` and `instr_err_pmp_i` produce no error indication toward decode.

### `pc_if_o` and instruction extraction

- `pc_if_o` is registered and resets to 0.
- The cycle after `pc_set_i` = 1, it equals the selected target with bit 0 cleared. This has priority over everything else and ignores `halt_if_i`, `id_ready_i` and `req_i`.
- The instruction at `pc_if_o` is compressed if its lowest two bits are not `11`. Instructions are taken from the little-endian halfword stream, so a 32-bit instruction at a PC with bit 1 set spans two successive words.
- On an advance that delivers an instruction, `pc_if_o` increases by 2 (compressed) or 4.
- After a redirect to a halfword address (bit 1 = 1) holding the start of a 32-bit instruction, the first advance delivers nothing: it takes in the first word and leaves `pc_if_o` unchanged. A later advance delivers the assembled instruction.
- Some advances deliver an instruction from already-received halfwords and do not use up the offered word. This still requires a word to be available.
- A word is used up only if `req_i` = 1 during an advance and extraction needs it. With `req_i` = 0, delivery and PC update still follow the advance rule, but the word stays offered.
- A `hwlp_jump_i` pulse makes the PC following the current (loop-end) instruction equal `hwlp_target_i` instead of the sequential value. If no advance occurs in the pulse cycle, this is remembered, with the target, until it takes effect. `pc_set_i` overrides it. Exact alignment interactions follow the design's CV32E40P instruction alignment behaviour.

### Decode-side registered outputs

All reset to 0 and change only at a clock edge (or on reset).

1. If an advance delivers an instruction, then after the edge:
   - `instr_valid_id_o` = 1 and `is_fetch_failed_o` = 0.
   - `pc_id_o` equals that cycle's `pc_if_o`.
   - `instr_rdata_id_o`, `is_compressed_id_o` and `illegal_c_insn_id_o` describe that instruction.
2. Otherwise, if `clear_instr_valid_i` = 1, `instr_valid_id_o` and `is_fetch_failed_o` become 0. All other decode outputs hold.
3. Otherwise, all hold.

Delivery therefore has priority over clear. Latency from an advance to the decode outputs is one cycle. `req_i` does not gate this capture.

## Port encodings

### Redirect target by `pc_mux_i`

| `pc_mux_i` | Target |
|---|---|
| 0 (boot) | {`boot_addr_i[31:2]`, 00} |
| 1 (fence.i) | `pc_id_o` + 4, modulo 2^32 |
| 2 (jump) | `jump_target_id_i` |
| 3 (branch) | `jump_target_ex_i` |
| 4 (exception) | trap target below |
| 5 (mret) | `mepc_i` |
| 6 (uret) | `uepc_i` |
| 7 (dret) | `depc_i` |
| 8 (hardware loop) | `hwlp_target_i` |
| 9–15 | same as boot |

Bit 0 of every target is cleared.

### Trap target

`trap_addr_mux_i` = 1 selects `u_trap_base_addr_i` and `u_exc_vec_pc_mux_i`. Values 0, 2 and 3 select the machine inputs.

| `exc_pc_mux_i` | Trap target |
|---|---|
| 0 (exception) | {base[23:0], 8'h00} |
| 1 (interrupt) | {base[23:0], 0, index[4:0], 00} |
| 2 (debug halt) | {`dm_halt_addr_i[31:2]`, 00} |
| 3 (debug exception) | {`dm_exception_addr_i[31:2]`, 00} |
| 4–7 | same as 0 |

### Instruction expansion

- For a 32-bit instruction: `instr_rdata_id_o` is the unchanged 32 bits, and both flags are 0.
- For a compressed instruction: `is_compressed_id_o` = 1, and `instr_rdata_id_o` is its RV32C expansion to 32 bits. `illegal_c_insn_id_o` marks illegal or reserved encodings.
- The mapping must be bit-exact with the design's CV32E40P RVC expansion definition for `FPU` = 0 and `ZFINX` = 0. This includes the data output for illegal encodings and any dependence on the upper 16 bits.

## Corner cases

- With `pc_set_i` = 1, no instruction is delivered, `perf_imiss_o` = 0, and `clear_instr_valid_i` still acts.
- Target selection inputs matter for redirection only when `pc_set_i` = 1. `hwlp_target_i` also matters with `hwlp_jump_i`.
- A fence.i target uses the value of `pc_id_o` before that edge.
- `halt_if_i` or `id_ready_i` = 0 blocks delivery and sequential PC change, but not memory responses or prefetching.
- Reset clears all history, including pending redirects, buffered words and hardware-loop jumps.

## Where it is used

It is instantiated once, as `if_stage_i` in `design/cv32e40p_core.v` (module `cv32e40p_core`):

- **Core inputs:** `clk`, `rst_ni` (to `rst_n`), the boot and debug addresses, `instr_rvalid_i` and `instr_rdata_i`.
- **CSR file values:** `mtvec`, `utvec`, `mepc`, `uepc` and `depc`.
- **Decode/controller signals:** `req_i` (`instr_req_int`), the PC and trap selectors, vector indices, `pc_set`, `clear_instr_valid`, `halt_if`, `id_ready` and the jump target. The EX stage supplies the branch target.
- **Hardware-loop logic:** `hwlp_jump` and `hwlp_target`.
- **PMP path:** `instr_gnt_i` and `instr_err_pmp_i` come from it, and the request and address outputs go to it.
- **Constant:** `instr_err_i` is tied to 0.

---

## Files

Edit: `cv32e40p_if_stage.v`. Only these files are graded.
Read-only (restored before grading): `design/cv32e40p_aligner.v`, `design/cv32e40p_alu.v`, `design/cv32e40p_alu_div.v`, `design/cv32e40p_apu_disp.v`, `design/cv32e40p_clock_gate.v`, `design/cv32e40p_compressed_decoder.v`, `design/cv32e40p_controller.v`, `design/cv32e40p_core.v`, `design/cv32e40p_cs_registers.v`, `design/cv32e40p_decoder.v`, `design/cv32e40p_ex_stage.v`, `design/cv32e40p_ff_one.v`, `design/cv32e40p_fifo.v`, `design/cv32e40p_hwloop_regs.v`, `design/cv32e40p_id_stage.v`, `design/cv32e40p_int_controller.v`, `design/cv32e40p_load_store_unit.v`, `design/cv32e40p_mult.v`, `design/cv32e40p_obi_interface.v`, `design/cv32e40p_popcnt.v`, `design/cv32e40p_prefetch_buffer.v`, `design/cv32e40p_prefetch_controller.v`, `design/cv32e40p_register_file.v`, `design/cv32e40p_sleep_unit.v`.

## Interface of `cv32e40p_if_stage`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst_n` | in | 1 | reset, active low |
| `m_trap_base_addr_i` | in | 24 |  |
| `u_trap_base_addr_i` | in | 24 |  |
| `trap_addr_mux_i` | in | 2 |  |
| `boot_addr_i` | in | 32 |  |
| `dm_exception_addr_i` | in | 32 |  |
| `dm_halt_addr_i` | in | 32 |  |
| `req_i` | in | 1 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_err_i` | in | 1 |  |
| `instr_err_pmp_i` | in | 1 |  |
| `clear_instr_valid_i` | in | 1 |  |
| `pc_set_i` | in | 1 |  |
| `mepc_i` | in | 32 |  |
| `uepc_i` | in | 32 |  |
| `depc_i` | in | 32 |  |
| `pc_mux_i` | in | 4 |  |
| `exc_pc_mux_i` | in | 3 |  |
| `m_exc_vec_pc_mux_i` | in | 5 |  |
| `u_exc_vec_pc_mux_i` | in | 5 |  |
| `jump_target_id_i` | in | 32 |  |
| `jump_target_ex_i` | in | 32 |  |
| `hwlp_jump_i` | in | 1 |  |
| `hwlp_target_i` | in | 32 |  |
| `halt_if_i` | in | 1 |  |
| `id_ready_i` | in | 1 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `instr_valid_id_o` | out | 1 | |
| `instr_rdata_id_o` | out | 32 | |
| `is_compressed_id_o` | out | 1 | |
| `illegal_c_insn_id_o` | out | 1 | |
| `pc_if_o` | out | 32 | |
| `pc_id_o` | out | 32 | |
| `is_fetch_failed_o` | out | 1 | |
| `csr_mtvec_init_o` | out | 1 | |
| `if_busy_o` | out | 1 | |
| `perf_imiss_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cv32e40p_if_stage.v design/cv32e40p_aligner.v design/cv32e40p_alu.v design/cv32e40p_alu_div.v design/cv32e40p_apu_disp.v design/cv32e40p_clock_gate.v design/cv32e40p_compressed_decoder.v design/cv32e40p_controller.v design/cv32e40p_core.v design/cv32e40p_cs_registers.v design/cv32e40p_decoder.v design/cv32e40p_ex_stage.v design/cv32e40p_ff_one.v design/cv32e40p_fifo.v design/cv32e40p_hwloop_regs.v design/cv32e40p_id_stage.v design/cv32e40p_int_controller.v design/cv32e40p_load_store_unit.v design/cv32e40p_mult.v design/cv32e40p_obi_interface.v design/cv32e40p_popcnt.v design/cv32e40p_prefetch_buffer.v design/cv32e40p_prefetch_controller.v design/cv32e40p_register_file.v design/cv32e40p_sleep_unit.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
