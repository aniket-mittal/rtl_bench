# Implement `cv32e40p_if_stage` in cv32e40p

This folder holds a large design, openhwgroup/cv32e40p (https://github.com/openhwgroup/cv32e40p), with the body of one module, `cv32e40p_if_stage`, removed. `cv32e40p_if_stage.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cv32e40p_if_stage` is used and which submodules you can instantiate (`cv32e40p_aligner`, `cv32e40p_compressed_decoder`, `cv32e40p_prefetch_buffer`).

It is instantiated in `design/cv32e40p_core.v` (module `cv32e40p_core`).

Graded at parameter values: `COREV_PULP = 1`, `PULP_OBI = 0`, `PULP_SECURE = 0`, `FPU = 0`, `ZFINX = 0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cv32e40p_if_stage` is the instruction fetch (IF) stage of the CV32E40P core. It:

- selects the redirect (new PC) target, including trap, interrupt and debug vectors;
- drives the instruction memory interface through a prefetch buffer;
- extracts 16/32-bit instructions from the fetched words (aligner) and expands compressed ones (compressed decoder);
- holds the IF/ID pipeline registers.

The module is mostly structural. Its own logic is two target multiplexers, a few handshake equations and the IF/ID registers.

## Parameters

| Parameter | Meaning | Graded value | Use inside this module |
|---|---|---|---|
| `COREV_PULP` | PULP ISA extension (incl. hardware loops) | 1 | passed to the prefetch buffer |
| `PULP_OBI` | legacy PULP OBI behaviour | 0 | passed to the prefetch buffer |
| `PULP_SECURE` | secure/user-mode support | 0 | none |
| `FPU` | FPU present | 0 | passed to the compressed decoder |
| `ZFINX` | float in integer registers | 0 | passed to the compressed decoder |

No parameter changes the multiplexers below. In particular, the URET and hardware-loop selections are always decoded, even with `PULP_SECURE` = 0.

## Ports

**Clock and reset:** `clk` (rising edge); `rst_n` (asynchronous, active low).

**Trap and vector inputs**
- `m_trap_base_addr_i`, `u_trap_base_addr_i`: upper 24 bits of the machine and user trap vector base.
- `trap_addr_mux_i`: selects the machine or user set.
- `m_exc_vec_pc_mux_i`, `u_exc_vec_pc_mux_i`: 5-bit interrupt vector index.
- `exc_pc_mux_i`: kind of exception target.
- `dm_halt_addr_i`, `dm_exception_addr_i`: debug module entry addresses.

**PC redirect inputs**
- `pc_set_i`: redirect fetch this cycle.
- `pc_mux_i`: target selector.
- `boot_addr_i`, `jump_target_id_i`, `jump_target_ex_i`, `mepc_i`, `uepc_i`, `depc_i`: candidate targets.
- `hwlp_jump_i`, `hwlp_target_i`: hardware-loop jump request and target.

**Instruction memory interface:** `instr_req_o`, `instr_addr_o`, `instr_gnt_i`, `instr_rvalid_i`, `instr_rdata_i`, `instr_err_i` (bus error), `instr_err_pmp_i` (PMP error).

**Pipeline control:** `req_i` (fetching enabled), `halt_if_i` (stall IF), `id_ready_i` (ID can accept), `clear_instr_valid_i` (invalidate the IF/ID instruction).

**IF/ID outputs (registered)**
- `instr_valid_id_o`: instruction valid.
- `instr_rdata_id_o`: decompressed instruction.
- `is_compressed_id_o`: the original instruction was 16-bit.
- `illegal_c_insn_id_o`: illegal compressed encoding.
- `pc_id_o`: PC of the instruction.
- `is_fetch_failed_o`: fetch fault flag.

**Other outputs:** `pc_if_o` (current IF PC), `csr_mtvec_init_o` (tells the CSR file to initialise mtvec), `if_busy_o` (prefetcher busy), `perf_imiss_o` (fetch-miss performance event).

## Behaviour

### Trap base and vector index selection (combinational)

`trap_addr_mux_i` = 1 selects `u_trap_base_addr_i` and `u_exc_vec_pc_mux_i`. Every other value (0, 2, 3) selects `m_trap_base_addr_i` and `m_exc_vec_pc_mux_i`. Call the results `base` (24 bits) and `vec` (5 bits).

### Exception target `exc_pc` (combinational)

| `exc_pc_mux_i` | Meaning | `exc_pc` (MSB to LSB) |
|---|---|---|
| 0 | exception | `base`, 8 zero bits |
| 1 | interrupt (vectored) | `base`, one 0 bit, `vec`[4:0], two 0 bits |
| 2 | debug halt | `dm_halt_addr_i`[31:2], 00 |
| 3 | debug exception | `dm_exception_addr_i`[31:2], 00 |
| 4–7 | unused | same as 0 |

### Redirect target `target` (combinational)

| `pc_mux_i` | Meaning | `target` |
|---|---|---|
| 0 | boot | `boot_addr_i`[31:2], 00 |
| 1 | FENCE.I | `pc_id_o` + 4 (current register value, modulo 2^32) |
| 2 | jump (ID) | `jump_target_id_i` |
| 3 | branch (EX) | `jump_target_ex_i` |
| 4 | exception | `exc_pc` |
| 5 | MRET | `mepc_i` |
| 6 | URET | `uepc_i` |
| 7 | DRET | `depc_i` |
| 8 | hardware loop | `hwlp_target_i` |
| 9–15 | unused | same as boot |

Both submodules that take a redirect address receive `target` with **bit 0 forced to 0**; bit 1 is preserved.

### `csr_mtvec_init_o`

It is 1 exactly when `pc_set_i` = 1 and `pc_mux_i` = 0. It is not asserted for the unused codes 9–15, even though they produce the boot target. It does not depend on `req_i`.

### Handshake logic (combinational)

Here `fetch_valid` comes from the prefetch buffer, and `aligner_ready` and `instr_valid` come from the aligner.

| Signal | Value |
|---|---|
| `if_ready` | `fetch_valid` AND `id_ready_i` |
| `if_valid` | `if_ready` AND NOT `halt_if_i` |
| `branch_req` | equal to `pc_set_i`, regardless of `req_i`, stalls or `fetch_valid` |
| `fetch_ready` | `aligner_ready` if (NOT `pc_set_i`) AND `fetch_valid` AND `req_i` AND `if_valid`; otherwise 0 |
| `perf_imiss_o` | (NOT `fetch_valid`) AND (NOT `pc_set_i`) |
| `if_busy_o` | the prefetch buffer's `busy_o` |

`req_i` and `pc_set_i` gate only `fetch_ready` as shown. They do not gate `if_valid`.

### IF/ID registers

All six outputs are flip-flops with asynchronous active-low reset. All reset to 0 (`instr_rdata_id_o` and `pc_id_o` are all zeros).

At each rising edge out of reset, in priority order:

1. **Load**, when `if_valid` AND `instr_valid`:
   - `instr_valid_id_o` becomes 1;
   - `instr_rdata_id_o` takes the compressed decoder's `instr_o`;
   - `is_compressed_id_o` takes its `is_compressed_o`;
   - `illegal_c_insn_id_o` takes its `illegal_instr_o`;
   - `pc_id_o` takes the current `pc_if_o`;
   - `is_fetch_failed_o` becomes 0.
2. **Clear**, otherwise when `clear_instr_valid_i` = 1:
   - `instr_valid_id_o` becomes 0;
   - `is_fetch_failed_o` takes the internal `fetch_failed`, which is the constant 0 (PMP fetch faults are unsupported);
   - all other registers hold.
3. **Hold** otherwise.

As a result, `is_fetch_failed_o` is always 0 in practice.

## Timing

- An instruction accepted by the load condition appears on the IF/ID outputs in the next cycle. It stays there until another load or a clear.
- `branch_req`, `csr_mtvec_init_o` and `perf_imiss_o` react in the same cycle as `pc_set_i`. Redirect effects on `pc_if_o`, `instr_req_o` and `instr_addr_o` follow the submodules' own timing.
- The memory request/grant/rvalid protocol is handled entirely inside the prefetch buffer.

## Corner cases

- A load wins over a simultaneous `clear_instr_valid_i`.
- A load can occur while `pc_set_i` = 1 or `req_i` = 0, if `if_valid` and `instr_valid` are true. Do not add extra gating.
- `halt_if_i` = 1 or `id_ready_i` = 0 prevents loads and forces `fetch_ready` to 0. Clear still works.
- FENCE.I in a cycle that also loads uses the old `pc_id_o` for the target.
- `hwlp_jump_i` and `hwlp_target_i` go to the submodules unmodified (bit 0 is not cleared), independently of `pc_set_i` and `pc_mux_i`.
- Inputs are not constrained: unused selector codes and simultaneous controls must behave as described.

## Submodules

Instantiate these three existing modules. The instance names shown are recommended, as they help equivalence checking.

**`cv32e40p_prefetch_buffer`** (instance `prefetch_buffer_i`), parameters `PULP_OBI` and `COREV_PULP` passed through:

| Submodule port | Connected to |
|---|---|
| `clk`, `rst_n`, `req_i` | same-named ports |
| `branch_i` | `branch_req` |
| `branch_addr_i` | `target` with bit 0 = 0 |
| `hwlp_jump_i`, `hwlp_target_i` | same-named ports |
| `fetch_ready_i` | `fetch_ready` |
| `fetch_valid_o` | `fetch_valid` |
| `fetch_rdata_o` | `fetch_rdata` (32 bits) |
| `instr_req_o`, `instr_addr_o`, `instr_gnt_i`, `instr_rvalid_i`, `instr_rdata_i`, `instr_err_i`, `instr_err_pmp_i` | same-named ports |
| `busy_o` | `if_busy_o` |

**`cv32e40p_aligner`** (instance `aligner_i`), no parameter overrides:

| Submodule port | Connected to |
|---|---|
| `clk`, `rst_n` | same-named ports |
| `fetch_valid_i` | `fetch_valid` |
| `aligner_ready_o` | `aligner_ready` |
| `if_valid_i` | `if_valid` |
| `fetch_rdata_i` | `fetch_rdata` |
| `instr_aligned_o` | `instr_aligned` (32 bits) |
| `instr_valid_o` | `instr_valid` |
| `branch_addr_i` | `target` with bit 0 = 0 |
| `branch_i` | `branch_req` |
| `hwlp_addr_i` | `hwlp_target_i` |
| `hwlp_update_pc_i` | `hwlp_jump_i` |
| `pc_o` | `pc_if_o` |

**`cv32e40p_compressed_decoder`** (instance `compressed_decoder_i`), parameters `FPU` and `ZFINX` passed through:

| Submodule port | Connected to |
|---|---|
| `instr_i` | `instr_aligned` |
| `instr_o` | decompressed instruction, used for the load |
| `is_compressed_o` | used for the load |
| `illegal_instr_o` | used for the load |

## Where it is used

`design/cv32e40p_core.v`, module `cv32e40p_core`, instantiates it as `if_stage_i` and passes all five parameters through.

| Port(s) | Driven by / connected to in the core |
|---|---|
| `rst_n` | `rst_ni` |
| `boot_addr_i`, `dm_exception_addr_i`, `dm_halt_addr_i` | the core inputs of the same names |
| `m_trap_base_addr_i`, `u_trap_base_addr_i` | `mtvec`, `utvec` |
| `trap_addr_mux_i` | `trap_addr_mux` |
| `req_i` | `instr_req_int` |
| `instr_req_o`, `instr_addr_o` | `instr_req_pmp`, `instr_addr_pmp` |
| `instr_gnt_i`, `instr_err_pmp_i` | `instr_gnt_pmp`, `instr_err_pmp` |
| `instr_rvalid_i`, `instr_rdata_i` | core inputs |
| `instr_err_i` | tied to 0 |
| `pc_set_i`, `clear_instr_valid_i` | `pc_set`, `clear_instr_valid` |
| `pc_mux_i`, `exc_pc_mux_i` | `pc_mux_id`, `exc_pc_mux_id` |
| `m_exc_vec_pc_mux_i`, `u_exc_vec_pc_mux_i` | `m_exc_vec_pc_mux_id`, `u_exc_vec_pc_mux_id` |
| `mepc_i`, `uepc_i`, `depc_i` | `mepc`, `uepc`, `depc` |
| `jump_target_id_i`, `jump_target_ex_i` | `jump_target_id`, `jump_target_ex` |
| `hwlp_jump_i`, `hwlp_target_i` | `hwlp_jump`, `hwlp_target` |
| `halt_if_i`, `id_ready_i` | `halt_if`, `id_ready` |
| `instr_valid_id_o`, `instr_rdata_id_o`, `is_compressed_id_o`, `illegal_c_insn_id_o` | `instr_valid_id`, `instr_rdata_id`, `is_compressed_id`, `illegal_c_insn_id` |
| `pc_if_o`, `pc_id_o`, `is_fetch_failed_o` | `pc_if`, `pc_id`, `is_fetch_failed_id` |
| `csr_mtvec_init_o`, `if_busy_o`, `perf_imiss_o` | `csr_mtvec_init`, `if_busy`, `perf_imiss` |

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
