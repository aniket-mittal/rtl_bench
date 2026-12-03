# Implement `serv_rf_ram_if` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_rf_ram_if`, removed. `serv_rf_ram_if.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_rf_ram_if` is used.

It is instantiated in `design/serv_rf_top.v` (module `serv_rf_top`).

Graded at parameter values: `width = 2`, `W = 1`, `reset_strategy = "MINI"`, `csr_regs = 4`, `B = 0`, `raw = 6`, `l2w = 1`, `aw = 10` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_rf_ram_if` connects the bit-serial SERV core to a register file held in a synchronous SRAM with `width`-bit words. The core sees two serial read streams and two serial write streams of `W` bits per cycle. This module:

- deserializes the two write streams into `width`-bit words and time-multiplexes them onto one RAM write port;
- time-multiplexes reads of two registers onto one RAM read port and serializes the returned words;
- sequences both with a free-running cycle counter that is realigned by the read and write requests, and produces `o_ready`.

## Parameters

| Name | Graded value | Meaning |
|---|---|---|
| `width` | 2 | RAM data width |
| `W` | 1 | Serial datapath width, in bits per cycle |
| `reset_strategy` | "MINI" | Any value other than "NONE" enables the synchronous reset of the control registers listed below. "NONE" ignores `i_rst`. |
| `csr_regs` | 4 | Number of CSR registers stored after the GPRs. It has no effect on this module's logic. |
| `B` | 0 | MSB index of the serial data ports (`W`−1) |
| `raw` | 6 | Register address width |
| `l2w` | 1 | log2 of `width`; need not be used |
| `aw` | 10 | RAM address width: 6 register bits plus 4 chunk-index bits |

Derived quantities at the graded values: the ratio `width`/`W` is 2. The cycle counter is 5 bits wide (MSB index 4 − log2(`W`)). One 32-bit register occupies 16 RAM words of 2 bits each. Only this configuration is graded.

## Ports

**Clock and reset**
- `i_clk`: clock. All state updates on its rising edge.
- `i_rst`: synchronous, active-high reset.

**Core-side handshake**
- `i_wreq`: request to start a write sequence.
- `i_rreq`: request to start a read sequence.
- `o_ready`: tells the core that the requested sequence may proceed.

**Core-side write**
- `i_wreg0`, `i_wreg1`: destination register numbers for write channels 0 and 1.
- `i_wen0`, `i_wen1`: write enables for the two channels.
- `i_wdata0`, `i_wdata1`: serial write data, LSB first.

**Core-side read**
- `i_rreg0`, `i_rreg1`: source register numbers.
- `o_rdata0`, `o_rdata1`: serial read data, LSB first.

**RAM side**
- `o_waddr`, `o_wdata`, `o_wen`: RAM write port.
- `o_raddr`, `o_ren`: RAM read port.
- `i_rdata`: RAM read data. The attached RAM is synchronous, so data arrives the cycle after the address. This module just samples `i_rdata` at the times below.

## State

Using these register names is recommended, since it helps equivalence matching.

| Register | Bits | Reset by `i_rst`? | Role |
|---|---|---|---|
| `rcnt` | 5 | yes, to 0 | cycle counter |
| `rgate` | 1 | yes, to 0 | read-enable window |
| `rreq_r` | 1 | yes, to 0 | `i_rreq` delayed one cycle |
| `rgnt` | 1 | yes, to 0 | `rreq_r` delayed one cycle |
| `rtrig1` | 1 | **no** | `rcnt[0]` delayed one cycle |
| `wen0_r`, `wen1_r` | 1 each | **no** | latched write enables |
| `wdata0_r` | 2 | **no** | channel 0 write shift register |
| `wdata1_r` | 3 | **no** | channel 1 write shift register |
| `rdata0` | 2 | **no** | channel 0 read shift register |
| `rdata1` | 1 | **no** | channel 1 read holding bit |

Registers marked "no" behave identically whether or not `i_rst` is asserted. They need no initial values.

## Behaviour: sequential

All right-hand sides use the values from before the clock edge.

**`rcnt`**, in priority order (highest first):
1. `i_rst`: becomes 0.
2. `i_wreq`: becomes 2, including when `i_rreq` is also high.
3. `i_rreq`: becomes 0.
4. Otherwise: `rcnt` + 1, wrapping from 31 to 0. It never stops.

**`rgate`**
1. `i_rst`: becomes 0.
2. Else, if `i_rreq` is high or `rcnt` = 31: takes the value of `i_rreq`.
3. Else: holds.

`i_wreq` has no direct effect on `rgate`. It affects it only by changing `rcnt`.

**`rreq_r` and `rgnt`**: `rreq_r` takes `i_rreq`, and `rgnt` takes `rreq_r`. Both become 0 under `i_rst`.

**`rtrig1`**: takes `rcnt[0]` every cycle.

**`wen0_r` and `wen1_r`**: when `rcnt[0]` = 1, they take `i_wen0` and `i_wen1` respectively. Otherwise they hold.

**`wdata0_r`**: every cycle it shifts right by one, and `i_wdata0` enters at bit 1.

**`wdata1_r`**: every cycle it shifts right by one, and `i_wdata1` enters at bit 2.

**`rdata0`**
- When `rcnt[0]` = 1: loads all of `i_rdata`.
- Otherwise: shifts right by one, with 0 entering at bit 1.

**`rdata1`**: when `rtrig1` = 1, takes `i_rdata[1]`. Otherwise it holds.

## Behaviour: outputs

All outputs are combinational functions of the current state and inputs.

Define the 5-bit value `wcnt` = (`rcnt` − 4) mod 32. This means `wcnt[0]` equals `rcnt[0]`, and `wcnt[4:1]` = (`rcnt[4:1]` − 2) mod 16.

| Output | Value |
|---|---|
| `o_ready` | `rgnt` OR `i_wreq` (combinational path from `i_wreq`, also active during reset) |
| `o_waddr` | upper 6 bits: `i_wreg1` if `rcnt[0]` = 1, else `i_wreg0`. Lower 4 bits: `wcnt[4:1]`. |
| `o_wdata` | `wdata1_r[1:0]` if `rcnt[0]` = 1, else `wdata0_r[1:0]`. Bit 2 of `wdata1_r`, the newest bit, is not included. |
| `o_wen` | (`rtrig1` AND `wen0_r`) OR (`rcnt[0]` AND `wen1_r`) |
| `o_raddr` | upper 6 bits: `i_rreg1` if `rcnt[0]` = 1, else `i_rreg0`. Lower 4 bits: `rcnt[4:1]`, without the −2 offset. |
| `o_ren` | `rgate` |
| `o_rdata0` | `rdata0[0]` |
| `o_rdata1` | `i_rdata[0]` if `rtrig1` = 1 (combinational pass-through), else `rdata1` |

## Timing (undisturbed sequences)

**Read, with `i_rreq` pulsed in cycle T**

| Cycle | `rcnt` | Activity |
|---|---|---|
| T+1 | 0 | `o_ren` = 1; address is {`i_rreg0`, chunk 0} |
| T+2 | 1 | `o_ready` = 1; address is {`i_rreg1`, chunk 0}; `i_rdata` (register 0 word) is loaded into `rdata0` at the end of the cycle |
| T+3 | 2 | `o_rdata0` is bit 0 of register 0; `o_rdata1` = `i_rdata[0]`, bit 0 of register 1; `rdata1` captures `i_rdata[1]` |
| T+4 | 3 | `o_rdata0` and `o_rdata1` give bit 1; the next register 0 word is loaded |

The pattern repeats every 2 cycles. `o_ren` stays high through the cycle where `rcnt` = 31 and falls afterwards, unless `i_rreq` is high in that cycle.

**Write, with `i_wreq` pulsed in cycle T**

| Cycle | `rcnt` / `wcnt` | Activity |
|---|---|---|
| T | any | `o_ready` = 1 immediately |
| T+1 | 2 / 30 | first serial bit (bit 0) is on `i_wdata0` and `i_wdata1` |
| T+2 | 3 / 31 | bit 1 is presented; the write enables are latched at the end of the cycle |
| T+3 | 4 / 0 | channel 0 write: address {`i_wreg0`, 0}, data {bit 1, bit 0}, enabled by `wen0_r` |
| T+4 | 5 / 1 | channel 1 write: address {`i_wreg1`, 0}, data {bit 1, bit 0} of stream 1, enabled by `wen1_r` |

This continues with the next chunk every 2 cycles. The write enables are re-latched on every odd count. There is no separate stop condition: writing continues for as long as the latched enables are set.

## Corner cases

- Requests may arrive in any cycle, including back to back or mid-sequence, and always reload `rcnt` as above. Holding a request high keeps `rcnt` at the reload value.
- `rreq_r` and `rgnt` are a plain two-stage delay of `i_rreq`, so every high cycle of `i_rreq` produces a grant two cycles later unless reset intervenes. This is independent of `i_wreq`.
- Reset overrides requests for `rcnt`, `rgate`, `rreq_r` and `rgnt`. The datapath registers and `rtrig1` keep updating during reset, based on the pre-edge `rcnt` and `rtrig1`.
- `o_wen`, `o_wdata`, `o_waddr`, `o_raddr` and `o_rdata1` are not gated by reset, `rgate` or any request.
- `o_wen` can be driven by both terms at once, for example after a counter reload leaves `rtrig1` = 1 while `rcnt[0]` = 1. The address and data selection still follows `rcnt[0]` alone, so channel 1 is selected in that case.
- The register number inputs are not registered. Changes appear on the addresses in the same cycle.

## Submodules

None. All logic is local to this module.

## Where it is used

`design/serv_rf_top.v` (module `serv_rf_top`) instantiates it as `rf_ram_if`.

- **Parameters:** it overrides `width` (from `RF_WIDTH`), `reset_strategy` (from `RESET_STRATEGY`), `csr_regs` (from `CSR_REGS`) and `W`. The others keep their defaults.
- **Clock and reset:** `i_clk` is driven by `clk`, and `i_rst` by `i_rst`.
- **Core side:** `i_wreq`, `i_rreq` and `o_ready` connect to `rf_wreq`, `rf_rreq` and `rf_ready`. The register numbers, write enables and serial data connect to the like-named nets (`wreg0`/`wreg1`, `wen0`/`wen1`, `wdata0`/`wdata1`, `rreg0`/`rreg1`, `rdata0`/`rdata1`), which are shared with the `serv_top` instance `cpu`.
- **RAM side:** `o_waddr`, `o_wdata`, `o_wen`, `o_raddr`, `o_ren` and `i_rdata` connect through `waddr`, `wdata`, `wen`, `raddr`, `ren` and `rdata` to the `serv_rf_ram` instance `rf_ram`.

---

## Files

Edit: `serv_rf_ram_if.v`. Only these files are graded.
Read-only (restored before grading): `design/serv_aligner.v`, `design/serv_alu.v`, `design/serv_bufreg.v`, `design/serv_bufreg2.v`, `design/serv_compdec.v`, `design/serv_csr.v`, `design/serv_ctrl.v`, `design/serv_debug.v`, `design/serv_decode.v`, `design/serv_immdec.v`, `design/serv_mem_if.v`, `design/serv_rf_if.v`, `design/serv_rf_ram.v`, `design/serv_rf_top.v`, `design/serv_state.v`, `design/serv_top.v`.

## Interface of `serv_rf_ram_if`

| port | dir | width | note |
|---|---|---|---|
| `i_clk` | in | 1 | clock, rising edge |
| `i_rst` | in | 1 | reset, active high |
| `i_wreq` | in | 1 |  |
| `i_rreq` | in | 1 |  |
| `i_wreg0` | in | 6 |  |
| `i_wreg1` | in | 6 |  |
| `i_wen0` | in | 1 |  |
| `i_wen1` | in | 1 |  |
| `i_wdata0` | in | 1 |  |
| `i_wdata1` | in | 1 |  |
| `i_rreg0` | in | 6 |  |
| `i_rreg1` | in | 6 |  |
| `i_rdata` | in | 2 |  |
| `o_ready` | out | 1 | |
| `o_rdata0` | out | 1 | |
| `o_rdata1` | out | 1 | |
| `o_waddr` | out | 10 | |
| `o_wdata` | out | 2 | |
| `o_wen` | out | 1 | |
| `o_raddr` | out | 10 | |
| `o_ren` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v serv_rf_ram_if.v design/serv_aligner.v design/serv_alu.v design/serv_bufreg.v design/serv_bufreg2.v design/serv_compdec.v design/serv_csr.v design/serv_ctrl.v design/serv_debug.v design/serv_decode.v design/serv_immdec.v design/serv_mem_if.v design/serv_rf_if.v design/serv_rf_ram.v design/serv_rf_top.v design/serv_state.v design/serv_top.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
