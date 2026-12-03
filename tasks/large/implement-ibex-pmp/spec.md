# Implement `ibex_pmp` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_pmp`, removed. `ibex_pmp.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_pmp` is used.

It is instantiated in `design/ibex_core.v` (module `ibex_core`).

Graded at parameter values: `DmBaseAddr = 437321728`, `DmAddrMask = 4095`, `PMPGranularity = 0`, `PMPNumChan = 3`, `PMPNumRegions = 4` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_pmp` is the RISC-V Physical Memory Protection (PMP) checker, including the Smepmp (`mseccfg` MML/MMWP) extensions and a Debug Module bypass. For each of `PMPNumChan` independent access channels, it compares the request address against `PMPNumRegions` PMP entries and decides whether the access must be rejected.

The module is **purely combinational**. It has no clock, reset, registers or state. Each output depends only on the current inputs, with zero cycles of latency and no handshake. There is nothing to reset, and random reset in the testbench has no effect.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `DmBaseAddr` | Base address of the Debug Module window | 437321728 (0x1A110000) |
| `DmAddrMask` | Offset mask of that window (bits ignored in the window compare) | 4095 (0x00000FFF) |
| `PMPGranularity` | Granularity G: 0 = 4 bytes, 1 = 8, 2 = 16, and so on | 0 |
| `PMPNumChan` | Number of access channels | 3 |
| `PMPNumRegions` | Number of PMP entries | 4 |

## Ports

### Packing order

All multi-element ports are flattened with **element 0 in the most significant position**:

- Region r (0 … N−1, N = `PMPNumRegions`) occupies the slice starting at bit (N−1−r)·W of `csr_pmp_cfg_i` (W = 6) and `csr_pmp_addr_i` (W = 34).
- Channel c (0 … C−1, C = `PMPNumChan`) occupies the slice starting at bit (C−1−c)·W of `priv_mode_i` (W = 2), `pmp_req_addr_i` (W = 34) and `pmp_req_type_i` (W = 2).
- `pmp_req_err_o` is declared with an ascending range `[0:C−1]`. Index c is channel c, so channel 0 is the leftmost (MSB) bit.

### CSR configuration inputs

- `csr_pmp_cfg_i`: one 6-bit configuration per region.

  | Bits within the entry | Field |
  |---|---|
  | 5 | L (lock) |
  | 4:3 | A (mode): 0 = OFF, 1 = TOR, 2 = NA4, 3 = NAPOT |
  | 2 | X (execute) |
  | 1 | W (write) |
  | 0 | R (read) |

- `csr_pmp_addr_i`: one 34-bit address per region. Bit positions correspond directly to physical address bits [33:0].
- `csr_pmp_mseccfg_i`: bit 0 = MML, bit 1 = MMWP, bit 2 = RLB. RLB has **no effect** in this module.

### Mode and request inputs

- `debug_mode_i`: the hart is in debug mode. It is common to all channels.
- `priv_mode_i`: privilege per channel. 3 = M-mode. All other values (0 = U, 1 = S, 2 = unused) are treated identically as "not M".
- `pmp_req_addr_i`: 34-bit request address per channel.
- `pmp_req_type_i`: access type per channel. 0 = EXEC, 1 = WRITE, 2 = READ. 3 is unused, but its behaviour is defined by the rules below.

### Output

- `pmp_req_err_o`: per channel, 1 = access denied.

## Behaviour

Each channel is evaluated independently, and all channels share the region configuration.

### Address matching (per channel c, region r)

All PMP comparisons use address bits [33 : G+2], which is [33:2] when graded. Lower bits of request and region addresses are ignored. All magnitude comparisons are unsigned.

**Mode OFF (0):** never matches.

**Mode NA4 (2):** matches when request bits [33:2] equal the region's own address bits [33:2].

**Mode NAPOT (3):** matches when request and region address are equal on all *unmasked* bits of [33:2]. With G = 0:

- Bit 2 is never compared.
- Bit b, for 3 ≤ b ≤ 33, is compared only if region address bits [b−1 : 2] are **not** all ones.
- So with k consecutive ones starting at bit 2 of the region address, bits 2 through 2+k are ignored and all higher bits are compared.
- If bits [32:2] are all ones, nothing is compared and every address matches, whatever bit 33 holds.

**Mode TOR (1):** matches when lower ≤ request < upper, on bits [33:2].

- Upper is region r's own address.
- Lower is 0 for r = 0. Otherwise it is the raw address register of region r−1, whatever that region's mode or lock, with no NAPOT masking.
- If lower ≥ upper, nothing matches.

For G > 0 (not graded):

- The comparisons narrow to [33:G+2].
- The NAPOT mask for compared bit b (b ≥ G+2) is cleared when region address bits [b−1 : G+1] are all ones.
- NA4 and TOR use the same narrowed comparison.

### Basic permission (per channel, region)

The basic permission is true when any of these holds:

- the type is EXEC (0) and X = 1;
- the type is WRITE (1) and W = 1;
- the type is READ (2) and R = 1.

It is false for type 3.

### Region permission verdict (per channel, region)

**When MML = 0:**

- In M-mode, the access is allowed if L = 0 **or** the basic permission is true. An unlocked region therefore allows every type in M-mode, including type 3.
- In non-M modes, the access is allowed only if the basic permission is true. L is irrelevant.

**When MML = 1**, apply the first case that fits:

1. **R = 0 and W = 1** (shared region encodings), selected by L and X:

   | L | X | M-mode may | Non-M may |
   |---|---|---|---|
   | 0 | 0 | READ, WRITE | READ |
   | 0 | 1 | READ, WRITE | READ, WRITE |
   | 1 | 0 | EXEC | EXEC |
   | 1 | 1 | EXEC, READ | EXEC |

2. **L, R, W and X all 1:** only READ is allowed, in any privilege mode.
3. **All other encodings:** the access is allowed only if the basic permission is true **and** L matches the privilege. That means L = 1 for M-mode and L = 0 for non-M.

In both MML cases 1 and 2, type 3 is never allowed.

### Priority and default (per channel)

- The **lowest-numbered matching region** alone decides. The channel faults if that region's verdict is "not allowed". Higher-numbered matching regions are ignored, even if they would allow the access.
- If **no region matches**, the channel faults if any of these holds:
  - MMWP = 1;
  - the privilege is not M (value ≠ 3);
  - MML = 1 and the type is EXEC (0).
- Otherwise an unmatched access is allowed. This includes type 3 in M-mode with MMWP = 0.

### Debug Module override (per channel)

The channel is in the debug window when `debug_mode_i` = 1 and (request address bits [31:0] AND NOT `DmAddrMask`) equals `DmBaseAddr`.

- Request bits [33:32] are **ignored** in this test.
- With the graded values, the window is any address whose bits [31:12] equal 0x1A110.

`pmp_req_err_o[c]` is 0 if the channel is in the debug window. Otherwise it equals the fault result from the priority and default rules. The override applies for every access type and privilege.

## Timing

All outputs are combinational, in the same cycle as the inputs. No history matters.

## Corner cases

- A TOR region 0 has lower bound 0.
- A TOR region uses the previous region's address even if that region is OFF or NAPOT.
- NA4 and NAPOT never use the previous region's address.
- NAPOT with region address bit 2 = 0 gives an 8-byte region (bit 2 ignored, bits 33:3 compared).
- A matching region overrides the default in both directions. For example, MMWP does not deny an access that a matching region allows.
- When `debug_mode_i` = 0, the Debug Module address range has no special treatment.

## Submodules

None. The module instantiates no other design modules. Types and encodings correspond to those in `ibex_pkg`.

## Where it is used

`design/ibex_core.v`, module `ibex_core`, instantiates it as `pmp_i`, inside the generate branch used when PMP is enabled. All five parameters are passed through from the core.

| Port | Connected to |
|---|---|
| `csr_pmp_cfg_i` | `csr_pmp_cfg` |
| `csr_pmp_addr_i` | `csr_pmp_addr` |
| `csr_pmp_mseccfg_i` | `csr_pmp_mseccfg` |
| `debug_mode_i` | `debug_mode` |
| `priv_mode_i` | `pmp_priv_lvl` |
| `pmp_req_addr_i` | `pmp_req_addr` |
| `pmp_req_type_i` | `pmp_req_type` |
| `pmp_req_err_o` | `pmp_req_err` |

The three channels are indexed by the package constants `PMP_I`, `PMP_I2` (two instruction fetch checks) and `PMP_D` (data access). The CSR signals come from the core's CSR block. In the branch without PMP, `pmp_req_err` is tied to 0 on all three channels. See `ibex_core` for the exact expressions driving each channel's address, type and privilege. The module treats all channels identically.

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
