# Implement `cc_mem_to_banks_detailed` in common_cells

This folder holds a large design, pulp-platform/common_cells (https://github.com/pulp-platform/common_cells), with the body of one module, `cc_mem_to_banks_detailed`, removed. `cc_mem_to_banks_detailed.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `cc_mem_to_banks_detailed` is used and which submodules you can instantiate (`cc_fifo`, `cc_stream_fifo`, `cc_stream_fifo_2084E_2BA2C`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `AddrWidth = 1`, `DataWidth = 8`, `WUserWidth = 1`, `RUserWidth = 1`, `NumBanks = 1`, `HideStrb = 1'b0`, `MaxTrans = 1`, `FifoDepth = 1` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`cc_mem_to_banks_detailed` splits one wide memory request port into `NumBanks` narrower bank ports and recombines the bank responses into one wide response. Both directions are buffered per bank by fall-through (zero-latency) stream FIFOs. Optionally (`HideStrb`), writes whose strobe for a bank is all zero are not sent to that bank and are completed internally. The protocol is: request/grant for requests, and a valid-only response (the upstream side cannot back-pressure responses). Reads and writes both receive a response.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `AddrWidth` | byte-address width | 1 |
| `DataWidth` | wide data width (power of two) | 8 |
| `WUserWidth` | request sideband width | 1 |
| `RUserWidth` | response sideband width, per bank | 1 |
| `NumBanks` | number of banks; divides `DataWidth`, and each bank's width is a multiple of 8 | 1 |
| `HideStrb` | suppress zero-strobe writes towards banks | 0 |
| `MaxTrans` | outstanding transactions; only sizes the hidden-write FIFO | 1 |
| `FifoDepth` | depth of each request FIFO and response FIFO (≥1) | 1 |

Derived values: `DataBytes = DataWidth/8`, `BitsPerBank = DataWidth/NumBanks`, `BytesPerBank = BitsPerBank/8`. At the graded values these are 1, 8 and 1. `NumBanks = 1` with `HideStrb = 0` is legal and graded (the original only warns about a single bank).

## Ports

- **Clock and control:** `clk_i`; `rst_ni` (asynchronous, active-low reset); `clr_i` (synchronous, active-high clear).
- **Wide request:** `req_i` (request valid), `gnt_o` (grant), `addr_i` (byte address), `wdata_i`, `strb_i` (one bit per byte), `wuser_i`, `we_i` (1 = write).
- **Wide response:** `rvalid_o`, `rdata_o`, `ruser_o` (one `RUserWidth` field per bank, bank 0 in the LSBs).
- **Bank requests** (bank `i` occupies slice `i` of each vector, bank 0 in the LSBs): `bank_req_o`, `bank_gnt_i`, `bank_addr_o`, `bank_wdata_o`, `bank_strb_o`, `bank_wuser_o`, `bank_we_o`.
- **Bank responses:** `bank_rvalid_i`, `bank_rdata_i`, `bank_ruser_i`. There is no ready signal back to the banks.

## Submodules

Reuse the design's FIFOs. Their internal storage behaviour is visible at the data outputs even when the corresponding valid is low, so a hand-written substitute must match them exactly, including reset and clear behaviour. Read their source in the provided files.

### Request FIFO, one per bank: `cc_stream_fifo`

- In the sv2v-converted file set, the instance used for requests may appear as a type-specialised variant named `cc_stream_fifo_2084E_2BA2C`. It takes extra parameters `data_t_AddrWidth = AddrWidth`, `data_t_DataWidth = DataWidth`, `data_t_NumBanks = NumBanks` and `data_t_WUserWidth = WUserWidth`.
- Parameters: `FallThrough = 1`, `Depth = FifoDepth`, `DataWidth` = width of the request word below (12 bits at the graded values).
- Connections: `clk_i`, `rst_ni`, `clr_i` passed through; `flush_i` tied to 0; `usage_o` unconnected.
- Request word, MSB to LSB: address (`AddrWidth`), write data (`BitsPerBank`), strobe (`BytesPerBank`), wuser (`WUserWidth`), we (1 bit, LSB).
- Input side: `data_i` = bank `i`'s request word, `valid_i` = `req_i & gnt_o`, `ready_o` = `req_ready[i]`.
- Output side: `data_o` drives bank `i`'s `bank_addr_o`, `bank_wdata_o`, `bank_strb_o`, `bank_wuser_o` and `bank_we_o` fields. `valid_o` = internal bank request `i`. `ready_i` = internal bank grant `i`.

### Response FIFO, one per bank: `cc_stream_fifo`

- Parameters: `FallThrough = 1`, `Depth = FifoDepth`, `DataWidth = BitsPerBank + RUserWidth`.
- Clock, reset and clear passed through; `flush_i` = 0; `usage_o` unconnected.
- `data_i` = {bank `i` read data (upper bits), bank `i` ruser (lower bits)}.
- `valid_i` = `bank_rvalid_i[i]`; `ready_o` = `resp_ready[i]`.
- `data_o` drives, in the same order, {`rdata_o` slice `i`, `ruser_o` slice `i`}.
- `valid_o` = `resp_valid[i]`; `ready_i` = `rvalid_o & ~dead_response[i]`.

### Hidden-write FIFO: `cc_fifo`, only when `HideStrb = 1`

- Parameters: `FallThrough = 0`, `Depth = MaxTrans + 1`, `DataWidth = NumBanks`.
- Clock, reset and clear passed through; `flush_i` = 0; `usage_o` unconnected.
- `data_i` = for each bank, `we_i & (that bank's incoming strobe slice == 0)`.
- `push_i` = `req_i & gnt_o`; `pop_i` = `rvalid_o`.
- `full_o` and `empty_o` are used internally. `dead_response` = `data_o` when not empty, else all zeros.

When `HideStrb = 0` (graded), this FIFO does not exist: `dead_response` is all zeros and the FIFO-full term is 0.

## Behaviour

### Request formation (combinational), for each bank `i`

- Address = (`addr_i` with its low `clog2(DataBytes)` bits cleared) + `i * BytesPerBank`, truncated to `AddrWidth`. At the graded values this is simply `addr_i`.
- Write data = `wdata_i` bits `[i*BitsPerBank +: BitsPerBank]`.
- Strobe = `strb_i` bits `[i*BytesPerBank +: BytesPerBank]`.
- wuser = `wuser_i`, replicated to every bank.
- we = `we_i`.

### Grant

`gnt_o` = (all `req_ready` bits are 1) AND (all `resp_ready` bits are 1) AND NOT (hidden-write FIFO full).

`gnt_o` does not depend on `req_i`. All request FIFOs are pushed together, only when `req_i & gnt_o`.

### Bank request outputs

- The data fields (`bank_addr_o`, `bank_wdata_o`, `bank_strb_o`, `bank_wuser_o`, `bank_we_o`) are always the request FIFO's `data_o`. They are not gated by `bank_req_o`.
- With `HideStrb = 0`: `bank_req_o[i]` = request FIFO `valid_o`, and the FIFO `ready_i` = `bank_gnt_i[i]`.
- With `HideStrb = 1`: let "hidden" mean the FIFO output word has we = 1 and strobe = 0. This is evaluated on the FIFO **output**, regardless of valid. If hidden, `bank_req_o[i]` = 0 and FIFO `ready_i` = 1. Otherwise they behave as for `HideStrb = 0`.

### Response outputs

- `rvalid_o` = AND over all banks of (`resp_valid[i] | dead_response[i]`).
- `rdata_o` and `ruser_o` are always the response FIFOs' `data_o`, not gated by `rvalid_o`.
- A response FIFO is popped when `rvalid_o` is 1, unless that bank's response is dead.

## State and timing

All state lives in the FIFOs; the module adds no registers of its own. Reset, `clr_i`, pointer updates and storage contents are exactly those of the submodules.

### Request path (`FifoDepth = 1`)

- **FIFO empty:** `req_ready` = 1. An accepted request (`req_i & gnt_o`) appears on the bank outputs, with `bank_req_o` = 1, in the **same cycle** (combinational fall-through).
  - If `bank_gnt_i` = 1 in that cycle, it is consumed and the FIFO stays empty.
  - Otherwise it is stored. From the next cycle, `bank_req_o` = 1 with the stored fields held.
- **FIFO full:** `req_ready` = 0, so `gnt_o` = 0, even in the cycle where `bank_gnt_i` = 1. The entry pops at that clock edge, and `gnt_o` can be 1 again from the next cycle.
- **Idle output data:** when the FIFO is empty and nothing is being pushed, the data outputs show whatever the FIFO's storage slot holds. This is determined by the submodule (typically 0 after reset, later a previously written word, possibly including one that passed straight through). `bank_gnt_i` with nothing valid has no effect.

### Response path, graded configuration

- `rvalid_o` = response FIFO `valid_o`. It rises in the same cycle as `bank_rvalid_i` (fall-through).
- Because the FIFO is popped by `rvalid_o` itself, a response is consumed in the cycle it arrives. The FIFO therefore never accumulates entries, `resp_ready` stays 1, and in effect `gnt_o` = `req_ready`.
- While `bank_rvalid_i` = 1, `rdata_o`/`ruser_o` equal `bank_rdata_i`/`bank_ruser_i`. While it is 0, they show the response FIFO's storage content as defined by the submodule. **Do not replace this FIFO with plain wires**, or the idle values will mismatch.

### General multi-bank case

Responses arriving early on some banks wait in their FIFOs until every bank is valid or dead. All are then consumed in that cycle. A full response FIFO on any bank blocks `gnt_o`.

## Corner cases

- Responses are not checked against outstanding requests. A `bank_rvalid_i` with no prior request still produces `rvalid_o` (graded configuration). It is accepted in the same cycle as any request activity, independently of it.
- `bank_rvalid_i` while a response FIFO is full is not accepted, and that data is dropped.
- `clr_i` is synchronous. In the cycle it is high, outputs are still computed combinationally from the current state and inputs, including `gnt_o` and fall-through. The clear takes effect at the clock edge and overrides a simultaneous push or pop as the submodule defines.
- `rst_ni` low resets the FIFOs asynchronously. Combinational fall-through paths from the inputs remain active during reset.
- Zero-strobe writes with `HideStrb = 0` are forwarded like any other request.
- With `HideStrb = 1`:
  - The hidden-write FIFO is not fall-through, so a dead flag contributes to `rvalid_o` no earlier than the cycle after the request was accepted.
  - If every bank is dead, `rvalid_o` is 1 without any bank response.
  - Its entry is popped on every `rvalid_o`.

## Where it is used

`cc_mem_to_banks_detailed` is the top module of this design configuration; no other module instantiates it here. All inputs are driven directly and arbitrarily by the testbench: randomised every cycle, with reset asserted for the first two cycles and then about 2% of cycles. No protocol assumptions (such as request stability or matched responses) may be relied on.

---

## Files

Edit: `cc_mem_to_banks_detailed.v`. Only these files are graded.
Read-only (restored before grading): `design/cc_fifo.v`, `design/cc_fifo_599A2_361B4.v`, `design/cc_fifo_88853_0873C.v`, `design/cc_stream_fifo.v`, `design/cc_stream_fifo_2084E_2BA2C.v`.

## Interface of `cc_mem_to_banks_detailed`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `clr_i` | in | 1 |  |
| `req_i` | in | 1 |  |
| `addr_i` | in | 1 |  |
| `wdata_i` | in | 8 |  |
| `strb_i` | in | 1 |  |
| `wuser_i` | in | 1 |  |
| `we_i` | in | 1 |  |
| `bank_gnt_i` | in | 1 |  |
| `bank_rvalid_i` | in | 1 |  |
| `bank_rdata_i` | in | 8 |  |
| `bank_ruser_i` | in | 1 |  |
| `gnt_o` | out | 1 | |
| `rvalid_o` | out | 1 | |
| `rdata_o` | out | 8 | |
| `ruser_o` | out | 1 | |
| `bank_req_o` | out | 1 | |
| `bank_addr_o` | out | 1 | |
| `bank_wdata_o` | out | 8 | |
| `bank_strb_o` | out | 1 | |
| `bank_wuser_o` | out | 1 | |
| `bank_we_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v cc_mem_to_banks_detailed.v design/cc_fifo.v design/cc_fifo_599A2_361B4.v design/cc_fifo_88853_0873C.v design/cc_stream_fifo.v design/cc_stream_fifo_2084E_2BA2C.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
