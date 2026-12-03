# Implement `ibex_pmp` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_pmp`, removed. `ibex_pmp.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_pmp` is used. You may instantiate modules from `design/`.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `DmBaseAddr = 437321728`, `DmAddrMask = 4095`, `PMPGranularity = 0`, `PMPNumChan = 3`, `PMPNumRegions = 4` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_pmp` is the RISC-V Physical Memory Protection checker, including the Smepmp (`mseccfg`) extensions. For each of several independent access channels, it decides whether an access (address, access type, privilege level) must be rejected, based on the PMP region configuration. It also exempts Debug Module accesses made in debug mode.

## Parameters

| Name | Graded value | Meaning |
|---|---|---|
| `DmBaseAddr` | 437321728 (0x1A110000) | Debug Module base address |
| `DmAddrMask` | 4095 (0xFFF) | Address bits that are offsets within the Debug Module window |
| `PMPGranularity` | 0 | Region granularity; 0 means 4-byte granularity |
| `PMPNumChan` | 3 | Number of access channels |
| `PMPNumRegions` | 4 | Number of PMP regions |

## Ports

**Packing order matters: index 0 occupies the most significant slot.**

| Port | Meaning |
|---|---|
| `csr_pmp_cfg_i` | 6 bits per region. Region r is at bits `[(PMPNumRegions-1-r)*6 +: 6]`, so region 0 is `[23:18]` and region 3 is `[5:0]` |
| `csr_pmp_addr_i` | 34 bits per region, same ordering: region 0 is `[135:102]` |
| `csr_pmp_mseccfg_i` | Machine security configuration |
| `debug_mode_i` | 1 when the hart is in debug mode |
| `priv_mode_i` | 2 bits per channel. Channel 0 is `[5:4]`, channel 2 is `[1:0]` |
| `pmp_req_addr_i` | 34-bit physical byte address per channel. Channel 0 is `[101:68]`, channel 2 is `[33:0]` |
| `pmp_req_type_i` | 2-bit access type per channel. Channel 0 is `[5:4]`, channel 2 is `[1:0]` |
| `pmp_req_err_o` | One bit per channel, declared `[0:PMPNumChan-1]`. `pmp_req_err_o[c]` belongs to channel c; 1 means access denied |

## Behaviour and timing contract

The block is purely combinational. It has no clock, reset, handshake or history. Each `pmp_req_err_o[c]` is a function of the current inputs with zero latency. There is no request-valid input: every channel is evaluated continuously. Channels are independent and share only the region configuration, `csr_pmp_mseccfg_i` and `debug_mode_i`.

For each channel, in order of precedence:

1. **Debug exemption:** if `debug_mode_i` is 1 and (address bits `[31:0]` AND NOT `DmAddrMask`) equals `DmBaseAddr`, the error is 0. Address bits `[33:32]` are ignored by this test. Access type, privilege and PMP settings do not matter.
2. **Region match:** otherwise, the lowest-numbered region that matches the address alone decides. The error is 1 if that region does not permit the access. Higher-numbered matching regions have no effect, whether they would allow or deny.
3. **No match:** the error is 1 if any of these holds: `mseccfg` MMWP is 1; the channel privilege is not 3; or `mseccfg` MML is 1 and the access type is 0 (execute). Otherwise it is 0.

## Port encodings

**Region configuration (6 bits):** bit 5 = L (lock), bits 4:3 = mode, bit 2 = X, bit 1 = W, bit 0 = R.

**`csr_pmp_mseccfg_i`:** bit 2 = RLB (no effect on this block), bit 1 = MMWP, bit 0 = MML.

**Access type:** 0 = execute, 1 = write, 2 = read, 3 = reserved.

**Privilege:** 3 = M-mode. Values 0, 1 and 2 (including the reserved 2) all behave as non-M.

### Address matching

All comparisons are unsigned and use address bits `[33:2]`. Bits `[1:0]` of request and region addresses are ignored by region matching. Let A be the request address and P_r the address of region r.

| Mode | Name | Region r matches when |
|---|---|---|
| 0 | OFF | Never |
| 1 | TOR | L_r ≤ A[33:2] < P_r[33:2], where L_0 = 0 and, for r > 0, L_r = P_(r-1)[33:2]. The previous region's address is used whatever its mode |
| 2 | NA4 | A[33:2] equals P_r[33:2] |
| 3 | NAPOT | Let k be the number of consecutive 1s in P_r starting at bit 2 and going upward. A and P_r must agree on bits `[33:k+3]`; lower bits are ignored. If that range is empty, every address matches |

For NAPOT, k = 0 gives an 8-byte region and each further trailing 1 doubles the size. If bits `[32:2]` of P_r are all 1, every address matches, whatever bit 33 is.

### Permission of the deciding region

The "basic grant" is true for type 0 with X=1, type 1 with W=1, or type 2 with R=1. It is always false for type 3.

**MML = 0:**
- M-mode: allowed if L=0 or the basic grant is true.
- Non-M: allowed only if the basic grant is true.

**MML = 1**, first applicable case:

- **R=0, W=1** (shared region):

| L | X | Allowed accesses |
|---|---|---|
| 0 | 0 | Read in any mode; write in M only |
| 0 | 1 | Read and write in any mode |
| 1 | 0 | Execute in any mode |
| 1 | 1 | Execute in any mode; read in M only |

- **L=R=W=X=1:** read only, in any mode.
- **Otherwise:** allowed only if the basic grant is true, and L=1 for M-mode or L=0 for non-M.

## Corner cases

- A TOR region whose lower bound is greater than or equal to its upper bound matches nothing.
- Type 3 in a deciding region is denied, except in M-mode with MML=0 and L=0, where it is allowed.
- Type 3 with no matching region follows the no-match rule. It is therefore allowed in M-mode when MMWP=0, even if MML=1.
- With MML=0, the combination R=0, W=1 has no special meaning.
- MMWP does not override a matching region.
- The debug exemption requires `debug_mode_i`. The address window alone grants nothing.

## Where it is used

`design/ibex_core.v` (module `ibex_core`) instantiates this block when PMP is enabled. When PMP is disabled, the core instead treats all three error results as 0.

- The region configuration, region addresses and `mseccfg` value come from the core's control and status registers.
- `debug_mode_i` is the core's debug-mode status.
- Channel 0 checks instruction fetches.
- Channel 1 is the second instruction-fetch check, for the following halfword (fetch address + 2), used for instructions that straddle a word boundary.
- Channel 2 checks data loads and stores.
- The instruction channels carry type 0 and the instruction-side privilege. The data channel carries type 1 or 2 and the load/store privilege.
- The error results are fed back to the instruction fetch and load/store paths to raise access faults.

---

## Files

Edit: `ibex_pmp.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_compressed_decoder.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_pmp`

| port | dir | width | note |
|---|---|---|---|
| `csr_pmp_cfg_i` | in | 24 |  |
| `csr_pmp_addr_i` | in | 136 |  |
| `csr_pmp_mseccfg_i` | in | 3 |  |
| `debug_mode_i` | in | 1 |  |
| `priv_mode_i` | in | 6 |  |
| `pmp_req_addr_i` | in | 102 |  |
| `pmp_req_type_i` | in | 6 |  |
| `pmp_req_err_o` | out | 3 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_pmp.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_compressed_decoder.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
