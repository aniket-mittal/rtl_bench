# Implement `ibex_if_stage` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_if_stage`, removed. `ibex_if_stage.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_if_stage` is used and which submodules you can instantiate (`ibex_branch_predict`, `ibex_compressed_decoder`, `ibex_dummy_instr`, `ibex_icache`, `ibex_prefetch_buffer`, `prim_buf`, `prim_secded_inv_39_32_dec`).

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `DmHaltAddr = 437323776`, `DmExceptionAddr = 437323784`, `DummyInstructions = 1'b0`, `ICache = 1'b0`, `RV32ZC = 3`, `ICacheECC = 1'b0`, `ICacheTweakInfection = 1'b0`, `BusSizeECC = 32`, `TagSizeECC = 22`, `LineSizeECC = 64`, `PCIncrCheck = 1'b0`, `ResetAll = 1'b0`, `RndCnstLfsrSeed = 32'b10101100010100110011101111110100`, `RndCnstLfsrPerm = 160'b0001111000110101111011001011101001000110011111111101000110110001001011101001010110000001010100101100000001001111101001000011100001111000101010001101101011101101`, `BranchPredictor = 1'b0`, `MemECC = 1'b0`, `MemDataWidth = 32` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_if_stage` is the instruction fetch stage of the Ibex RISC-V core. It:

- selects the next fetch address on PC redirects (boot, jump/branch, exception/interrupt/debug, returns);
- fetches instructions through a prefetch buffer (or an optional instruction cache);
- expands compressed instructions;
- combines bus and PMP fetch errors;
- holds the IF/ID pipeline registers that feed the ID stage.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| DmHaltAddr | 437323776 (0x1A110800) | Target PC for debug halt entry |
| DmExceptionAddr | 437323784 (0x1A110808) | Target PC for an exception in debug mode |
| DummyInstructions | 0 | Enables random dummy instruction insertion (`ibex_dummy_instr`) |
| ICache | 0 | 1 selects `ibex_icache`; 0 selects `ibex_prefetch_buffer` |
| RV32ZC | 3 | Compressed extension set (Zca+Zcb+Zcmp); passed to the compressed decoder |
| ICacheECC | 0 | ICache ECC enable (ICache only) |
| ICacheTweakInfection | 0 | ICache hardening option (ICache only) |
| BusSizeECC | 32 | ICache bus width including ECC |
| TagSizeECC | 22 | Tag RAM word width |
| LineSizeECC | 64 | Data RAM line width |
| PCIncrCheck | 0 | Enables the sequential-PC consistency checker |
| ResetAll | 0 | 1 resets all data flops; 0 leaves data flops without reset. Also passed to submodules |
| RndCnstLfsrSeed | 32'b10101100010100110011101111110100 | Dummy-instruction LFSR seed (unused here) |
| RndCnstLfsrPerm | 160'b0001111000110101111011001011101001000110011111111101000110110001001011101001010110000001010100101100000001001111101001000011100001111000101010001101101011101101 | Dummy-instruction LFSR permutation (unused here) |
| BranchPredictor | 0 | Enables the static branch predictor and skid buffer |
| MemECC | 0 | Enables fetch data integrity checking |
| MemDataWidth | 32 | Instruction memory data width |

Only the behaviour for the graded values is required, and it is what is specified below. With these values the optional features are absent.

## Ports

**Clock, reset and control**
- `clk_i`, `rst_ni`: clock and asynchronous active-low reset.
- `boot_addr_i`: boot base address. Only bits [31:8] are used.
- `req_i`: instruction fetch request enable.

**Instruction memory bus**
- `instr_req_o`, `instr_addr_o`: request and address.
- `instr_gnt_i`: grant.
- `instr_rvalid_i`, `instr_rdata_i`, `instr_bus_err_i`: response valid, data and error.
- `instr_intg_err_o`: data integrity error.

**ICache RAM and scrambling**
- `ic_tag_*`, `ic_data_*`: tag and data RAM request, write, address, write data and read data. The read data is packed across 2 ways.
- `ic_scr_key_valid_i`, `ic_scr_key_req_o`: scramble key handshake.
- `icache_enable_i`, `icache_inval_i`, `icache_ecc_error_o`: cache enable, invalidate and ECC error.

**IF/ID outputs**
- `instr_valid_id_o`: the ID stage holds a valid instruction.
- `instr_new_id_o`: an instruction was loaded into ID on the last edge.
- `instr_rdata_id_o`, `instr_rdata_alu_id_o`: two copies of the (decompressed) instruction.
- `instr_rdata_c_id_o`, `instr_expanded_id_o`: the raw low 16 bits of the fetched word.
- `instr_is_compressed_id_o`: the instruction is compressed.
- `instr_gets_expanded_id_o`: Zcmp expansion status. Encoding: 0 not expanded, 1 expanded, 2 expanded-commit, 3 expanded-last.
- `instr_bp_taken_o`: predicted taken.
- `instr_fetch_err_o`, `instr_fetch_err_plus2_o`: fetch error, and error attributed to the second halfword.
- `illegal_c_insn_id_o`: illegal compressed instruction.
- `dummy_instr_id_o`: the instruction is a dummy.
- `pc_id_o`: PC of the instruction in ID.

**IF status**
- `pc_if_o`: current IF PC.
- `pmp_err_if_i`: PMP error for `pc_if_o`.
- `pmp_err_if_plus2_i`: PMP error for `pc_if_o`+2.
- `if_busy_o`: fetch unit busy.
- `pc_mismatch_alert_o`: PC consistency alert.

**Redirect and pipeline control**
- `instr_valid_clear_i`: clear the ID valid bit.
- `pc_set_i`, `pc_mux_i`: redirect strobe and target select.
- `nt_branch_mispredict_i`, `nt_branch_addr_i`: not-taken mispredict redirect and its address.
- `exc_pc_mux_i`: exception target select.
- `exc_cause`: 7 bits. [6] internal interrupt, [5] external interrupt, [4:0] lower cause.
- `branch_target_ex_i`, `csr_mepc_i`, `csr_depc_i`, `csr_mtvec_i`: redirect target sources.
- `csr_mtvec_init_o`: tells the CSR file to initialise mtvec.
- `id_in_ready_i`: ID can accept an instruction.
- `dummy_instr_en_i`, `dummy_instr_mask_i`, `dummy_instr_seed_en_i`, `dummy_instr_seed_i`: dummy-instruction controls.

## Behaviour

### Constant and unused signals

These outputs are constant 0 (all bits):
- `instr_intg_err_o`
- `ic_tag_req_o`, `ic_tag_write_o`, `ic_tag_addr_o` (8 bits), `ic_tag_wdata_o`
- `ic_data_req_o`, `ic_data_write_o`, `ic_data_addr_o` (8 bits), `ic_data_wdata_o`
- `ic_scr_key_req_o`, `icache_ecc_error_o`
- `instr_bp_taken_o`, `dummy_instr_id_o`, `pc_mismatch_alert_o`

`dummy_instr_id_o` is declared `reg` in the header but must still be constant 0.

These inputs have no effect: all the `ic_*` inputs, `icache_enable_i`, `icache_inval_i`, all `dummy_instr_*` inputs, `boot_addr_i[7:0]`, `csr_mtvec_i[7:0]` and `exc_cause[5]`.

### Exception target (combinational, internal)

The vector index is `exc_cause[4:0]`, except that it is 5'b11111 (the NMI vector) when `exc_cause[6]` is 1.

| `exc_pc_mux_i` | Exception target |
|---|---|
| 0 (exception) | {`csr_mtvec_i[31:8]`, 8'h00} |
| 1 (IRQ) | {`csr_mtvec_i[31:8]`, 1'b0, index[4:0], 2'b00} |
| 2 (debug halt) | DmHaltAddr |
| 3 (debug exception) | DmExceptionAddr |

### Redirect target (combinational, internal)

| `pc_mux_i` | Target |
|---|---|
| 0 (boot) | {`boot_addr_i[31:8]`, 8'h80} |
| 1 (jump) | `branch_target_ex_i` |
| 2 (exception) | exception target above |
| 3 (eret) | `csr_mepc_i` |
| 4 (dret) | `csr_depc_i` |
| 5, 6, 7 | same as boot (5 is the branch-predictor select, and there is no predictor) |

`csr_mtvec_init_o` = `pc_set_i` AND (`pc_mux_i` == 0). It is combinational.

### Fetch unit interface (internal)

- **Branch strobe** to the fetch unit: `pc_set_i` OR `nt_branch_mispredict_i`.
- **Branch address:**
  - If `pc_set_i` is 1, it is the redirect target with bit 0 forced to 0. `pc_set_i` has priority.
  - Otherwise it is `nt_branch_addr_i`, passed unmodified (bit 0 is not cleared here).
- **Fetch valid** (called FV below): the fetch unit's `valid_o` AND NOT `nt_branch_mispredict_i`. `pc_set_i` does not gate FV.
- **Fetch ready** (to the fetch unit): `id_in_ready_i` AND the decoder's current (unregistered) `gets_expanded_o` is neither 1 nor 2. Values 0 and 3 allow ready. It is not gated by `pc_set_i` or by FV.
- **Memory error** into the fetch unit: `instr_bus_err_i`, not qualified by anything here.

`instr_req_o` and `instr_addr_o` come straight from the fetch unit. `if_busy_o` is its `busy_o`. `pc_if_o` is its `addr_o`.

### Fetch errors (combinational, internal)

Let U = `pc_if_o[1]` AND NOT (decoder `is_compressed_o`) AND `pmp_err_if_plus2_i`.

- IF error = fetch unit `err_o` OR `pmp_err_if_i` OR U.
- IF error-plus2 = (U OR fetch unit `err_plus2_o`) AND NOT `pmp_err_if_i`.

### Sequential logic: valid and new flags

Define LOAD = FV AND `id_in_ready_i` AND NOT `pc_set_i`.

Both flags are flops with asynchronous reset (`rst_ni` low) to 0, updated on the rising edge of `clk_i`. Name them `instr_valid_id_q` and `instr_new_id_q`.

| Register / output | Next value |
|---|---|
| `instr_valid_id_o` | LOAD OR (current value AND NOT `instr_valid_clear_i`) |
| `instr_new_id_o` | LOAD |

So a load wins over a simultaneous clear. `pc_set_i` blocks a new load but does not by itself clear an already valid flag.

### Sequential logic: IF/ID data registers

These have **no reset**. They are clocked only on the rising edge of `clk_i`, with enable LOAD. LOAD is not gated by `rst_ni`, so if LOAD is true at a clock edge during reset, they still capture. Otherwise they hold.

| Output (registered) | Captured value |
|---|---|
| `instr_rdata_id_o` | decoder `instr_o` |
| `instr_rdata_alu_id_o` | decoder `instr_o` |
| `instr_rdata_c_id_o` | fetch unit `rdata_o[15:0]` (raw) |
| `instr_expanded_id_o` | fetch unit `rdata_o[15:0]` (raw) |
| `instr_is_compressed_id_o` | decoder `is_compressed_o` |
| `instr_gets_expanded_id_o` | decoder `gets_expanded_o` |
| `illegal_c_insn_id_o` | decoder `illegal_instr_o` |
| `instr_fetch_err_o` | IF error |
| `instr_fetch_err_plus2_o` | IF error-plus2 |
| `pc_id_o` | `pc_if_o` |

## Timing

- An instruction presented by the fetch unit with LOAD true appears on the ID outputs in the next cycle. In that cycle `instr_valid_id_o` and `instr_new_id_o` are 1.
- `instr_new_id_o` is a one-cycle indication per load. It stays high across back-to-back loads.
- `instr_valid_id_o` stays set until a cycle with `instr_valid_clear_i` = 1 and no load.
- Redirects reach the fetch unit combinationally in the same cycle.
- While the decoder reports expansion status 1 or 2, the fetch unit is not advanced, but LOAD can still occur. Successive micro-ops of one Zcmp instruction are therefore loaded with the same PC and raw halfword.

## Corner cases

- **`pc_set_i` and `nt_branch_mispredict_i` together:** the branch strobe is set, the `pc_set_i` address is used, FV is 0, and there is no load.
- **`nt_branch_mispredict_i` alone:** FV is 0, so there is no load and the decoder's valid input is low. Fetch ready still follows its formula.
- **Fetch error with FV:** the instruction is still loaded (with the error flag), but the decoder's `valid_i` is low.
- **PMP errors:** they do not affect the decoder's `valid_i`, FV, LOAD or fetch ready.
- **Illegal or unused selects:** handled as listed in the tables above.

## Submodules (reuse from the read-only design files)

**`ibex_prefetch_buffer`**: instance `prefetch_buffer_i` (in the original, inside a generate block named `gen_prefetch_buffer`), parameter `ResetAll`.

| Port | Connection |
|---|---|
| `clk_i`, `rst_ni`, `req_i` | same-named module inputs |
| `branch_i`, `addr_i` | branch strobe and branch address |
| `ready_i` | fetch ready |
| `valid_o` | raw valid (gated to form FV) |
| `rdata_o` [31:0], `addr_o` [31:0], `err_o`, `err_plus2_o` | used as described above |
| `instr_req_o`, `instr_addr_o`, `instr_gnt_i`, `instr_rvalid_i` | same-named module ports |
| `instr_rdata_i` | `instr_rdata_i[31:0]` |
| `instr_err_i` | `instr_bus_err_i` |
| `busy_o` | `if_busy_o` |

**`ibex_compressed_decoder`**: instance `compressed_decoder_i`, parameters `RV32ZC` and `ResetAll`. It holds state for Zcmp expansion.

| Port | Connection |
|---|---|
| `clk_i`, `rst_ni` | module clock and reset |
| `valid_i` | FV AND NOT fetch unit `err_o` |
| `id_in_ready_i` | `id_in_ready_i` AND NOT `pc_set_i` |
| `instr_i` | fetch unit `rdata_o` (all 32 bits) |
| `flush_expanded_i` | `pc_set_i` AND (`pc_mux_i` == 2) |
| `instr_o`, `is_compressed_o`, `gets_expanded_o` [1:0], `illegal_instr_o` | used as described above |

No other submodules are needed for the graded configuration.

## Where it is used

`design/ibex_core.v`, module `ibex_core`, instantiates it as `if_stage_i` and passes all parameters through.

- `clk_i`, `rst_ni`, `boot_addr_i` and the instruction bus ports connect to the core's ports. `instr_bus_err_i` is driven by the core's `instr_err_i`.
- `req_i` is driven by the core's gated fetch request, `instr_req_gated`.
- `instr_intg_err_o` drives `instr_intg_err`.
- The ICache RAM and key ports connect to the same-named core ports.
- The ID outputs drive the correspondingly named core signals (`instr_valid_id`, `instr_rdata_id`, `instr_bp_taken_id`, `instr_fetch_err`, `pc_if`, `pc_id`, and so on).
- `pmp_err_if_i` and `pmp_err_if_plus2_i` come from the PMP request error bits for the I and I2 channels.
- `instr_valid_clear_i` is driven by `instr_valid_clear`. The remaining redirect, CSR and control inputs are driven by the core's ID-stage/controller and CSR logic; see the instantiation in that file.

---

## Files

Edit: `ibex_if_stage.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_if_stage`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `boot_addr_i` | in | 32 |  |
| `req_i` | in | 1 |  |
| `instr_gnt_i` | in | 1 |  |
| `instr_rvalid_i` | in | 1 |  |
| `instr_rdata_i` | in | 32 |  |
| `instr_bus_err_i` | in | 1 |  |
| `ic_tag_rdata_i` | in | 44 |  |
| `ic_data_rdata_i` | in | 128 |  |
| `ic_scr_key_valid_i` | in | 1 |  |
| `pmp_err_if_i` | in | 1 |  |
| `pmp_err_if_plus2_i` | in | 1 |  |
| `instr_valid_clear_i` | in | 1 |  |
| `pc_set_i` | in | 1 |  |
| `pc_mux_i` | in | 3 |  |
| `nt_branch_mispredict_i` | in | 1 |  |
| `nt_branch_addr_i` | in | 32 |  |
| `exc_pc_mux_i` | in | 2 |  |
| `exc_cause` | in | 7 |  |
| `dummy_instr_en_i` | in | 1 |  |
| `dummy_instr_mask_i` | in | 3 |  |
| `dummy_instr_seed_en_i` | in | 1 |  |
| `dummy_instr_seed_i` | in | 32 |  |
| `icache_enable_i` | in | 1 |  |
| `icache_inval_i` | in | 1 |  |
| `branch_target_ex_i` | in | 32 |  |
| `csr_mepc_i` | in | 32 |  |
| `csr_depc_i` | in | 32 |  |
| `csr_mtvec_i` | in | 32 |  |
| `id_in_ready_i` | in | 1 |  |
| `instr_req_o` | out | 1 | |
| `instr_addr_o` | out | 32 | |
| `instr_intg_err_o` | out | 1 | |
| `ic_tag_req_o` | out | 2 | |
| `ic_tag_write_o` | out | 1 | |
| `ic_tag_addr_o` | out | 8 | |
| `ic_tag_wdata_o` | out | 22 | |
| `ic_data_req_o` | out | 2 | |
| `ic_data_write_o` | out | 1 | |
| `ic_data_addr_o` | out | 8 | |
| `ic_data_wdata_o` | out | 64 | |
| `ic_scr_key_req_o` | out | 1 | |
| `instr_valid_id_o` | out | 1 | |
| `instr_new_id_o` | out | 1 | |
| `instr_rdata_id_o` | out | 32 | |
| `instr_rdata_alu_id_o` | out | 32 | |
| `instr_rdata_c_id_o` | out | 16 | |
| `instr_is_compressed_id_o` | out | 1 | |
| `instr_gets_expanded_id_o` | out | 2 | |
| `instr_expanded_id_o` | out | 16 | |
| `instr_bp_taken_o` | out | 1 | |
| `instr_fetch_err_o` | out | 1 | |
| `instr_fetch_err_plus2_o` | out | 1 | |
| `illegal_c_insn_id_o` | out | 1 | |
| `dummy_instr_id_o` | out | 1 | |
| `pc_if_o` | out | 32 | |
| `pc_id_o` | out | 32 | |
| `icache_ecc_error_o` | out | 1 | |
| `csr_mtvec_init_o` | out | 1 | |
| `pc_mismatch_alert_o` | out | 1 | |
| `if_busy_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_if_stage.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
