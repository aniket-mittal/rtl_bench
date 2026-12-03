# Implement `serv_rf_ram_if` in serv

This folder holds a large design, olofk/serv (https://github.com/olofk/serv), with the body of one module, `serv_rf_ram_if`, removed. `serv_rf_ram_if.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `serv_rf_ram_if` is used. You may instantiate modules from `design/`.

It is instantiated in `design/serv_rf_top.v` (module `serv_rf_top`).

Graded at parameter values: `width = 2`, `W = 1`, `reset_strategy = "MINI"`, `csr_regs = 4`, `B = 0`, `raw = 6`, `l2w = 1`, `aw = 10` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`serv_rf_ram_if` connects SERV's bit-serial register-file accesses to a synchronous RAM that is `width` bits wide. It serves two read streams and two write streams, one bit per cycle each, by time-multiplexing them onto one RAM read port and one RAM write port. Registers include the GPRs, followed by the CSRs.

## Parameters

| Parameter | Graded value | Meaning |
|---|---|---|
| `width` | 2 | RAM data width |
| `W` | 1 | Serial datapath width |
| `reset_strategy` | "MINI" | "MINI" resets the minimum needed for control; "NONE" relies on startup values |
| `csr_regs` | 4 | Number of CSRs stored after the GPRs; no effect on port behaviour |
| `B` | 0 | MSB index of serial data (`W`−1) |
| `raw` | 6 | Register number width |
| `l2w` | 1 | log2(`width`) |
| `aw` | 10 | RAM address width |

Only the graded configuration is specified below.

## Ports

- **Clock and reset:** `i_clk` (rising edge); `i_rst` (synchronous, active high).
- **Requests:** `i_rreq` starts a read access, `i_wreq` starts a write access, and `o_ready` is the grant.
- **Serial write:** `i_wreg0`/`i_wreg1` are register numbers, `i_wen0`/`i_wen1` are write enables, and `i_wdata0`/`i_wdata1` are serial data, LSB first.
- **Serial read:** `i_rreg0`/`i_rreg1` are register numbers; `o_rdata0`/`o_rdata1` are serial data, LSB first.
- **RAM:** `o_waddr`, `o_wdata`, `o_wen` form the write port. `o_raddr`, `o_ren` form the read port, and `i_rdata` is the read data. The RAM normally returns data the cycle after the address.

## Behaviour and timing contract

### Access phase (timing reference)

"Cycle n" is the interval ending in a rising edge; inputs "in cycle n" are those sampled at that edge. Each cycle has a phase P(n), from 0 to 31, fixed entirely by earlier port events.

Let m be the most recent cycle before n in which `i_rst`, `i_wreq` or `i_rreq` was 1. Then P(n) = (S + n − m − 1) mod 32, where:

| Inputs in cycle m (priority order) | S |
|---|---|
| `i_rst`=1 | 0 |
| else `i_wreq`=1 (with or without `i_rreq`) | 2 |
| else `i_rreq`=1 | 0 |

The phase runs and wraps continuously, whether or not an access is in progress. "Odd cycle" means a cycle with odd P.

### `o_ready` (combinational from `i_wreq`)

`o_ready` in cycle n is 1 if `i_wreq`(n)=1. It is also 1 if `i_rreq`(n−2)=1 and `i_rst` was 0 in both cycles n−2 and n−1. Otherwise it is 0. So a read is granted exactly two cycles after its request, and a write is granted in the same cycle. Back-to-back read requests each produce their own grant, unless reset removes it.

### `o_raddr` (combinational from the register numbers)

`o_raddr` = {R, floor(P(n)/2) as 4 bits}. R is the current `i_rreg1` in odd cycles and the current `i_rreg0` in even cycles. It is driven at all times, regardless of `o_ren`.

### `o_ren` (changes only after a clock edge)

Consider the most recent cycle k before n in which `i_rst`=1, or `i_rreq`=1, or P(k)=31. `o_ren`(n) = 1 only if `i_rreq`(k)=1 and `i_rst`(k)=0; otherwise it is 0.

So reading is enabled from the cycle after `i_rreq` until the phase next completes 31 or reset occurs. `i_wreq` alone does not change the enable directly, but by restarting the phase it can postpone the end.

### `o_rdata0` (changes only after a clock edge)

Apply the first matching rule:
1. If cycle n−1 was odd: `i_rdata`[0] as it was in cycle n−1.
2. Else if cycle n−2 was odd: `i_rdata`[1] as it was in cycle n−2.
3. Else: 0.

### `o_rdata1`

- If cycle n−1 was odd: the current `i_rdata`[0] (combinational).
- Otherwise: `i_rdata`[1] as it was in the most recent cycle j < n for which cycle j−1 was odd. The value is held until the next such cycle.

Neither read output depends on `o_ren`.

### `o_waddr` (combinational from the register numbers)

`o_waddr` = {V, (floor(P(n)/2) − 2) mod 16}. V is the current `i_wreg1` in odd cycles and the current `i_wreg0` in even cycles.

### `o_wdata` (registered data, selected by phase)

Written as {bit1, bit0}:
- Odd cycle n: {`i_wdata1`(n−2), `i_wdata1`(n−3)}.
- Even cycle n: {`i_wdata0`(n−1), `i_wdata0`(n−2)}.

### `o_wen`

- Odd cycle n: equals `i_wen1` as sampled in the most recent odd cycle before n.
- Even cycle n with cycle n−1 odd: equals `i_wen0`(n−1).
- Even cycle n with cycle n−1 even: 0.

Write enables presented in even cycles are ignored. `o_wen` does not depend on `i_wreq`, so it follows these rules at all times.

## Port encodings

A RAM address is register number × 16 + 2-bit chunk index (0–15). Chunk c holds register bits [2c+1:2c]. All 64 register numbers are passed through unchanged. No arithmetic or range checking is applied to them.

## Corner cases

- Requests are never refused or queued. A new request in any cycle, including mid-access or back-to-back, restarts the phase from the next cycle.
- With `i_rreq` and `i_wreq` together, S=2, read enable is turned on, `o_ready` is 1 immediately, and a grant also follows two cycles later.
- Reset affects only the phase, `o_ren` and the delayed read grant, and takes effect after the edge. In the following cycle P=0, `o_ren`=0 and `o_ready`=`i_wreq`.
- Reset does not mask `i_wreq` on `o_ready`.
- Reset does **not** clear read data, write data history, sampled write enables, or the dependence on earlier cycles' parity. The rules above continue to apply across reset, so `o_wen` can be 1 during reset or just after it.
- After a restart, "cycle n−1 was odd" refers to the phase that cycle actually had before the restart.

## Where it is used

`design/serv_rf_top.v` (module `serv_rf_top`) instantiates it with `width`=`RF_WIDTH`, and passes `reset_strategy`, `csr_regs` and `W`. `i_clk` and `i_rst` come from the top-level `clk` and `i_rst`. The requests, register numbers, write enables and write data come from the `serv_top` CPU, which also receives `o_ready` and the serial read data. The RAM-side ports connect to `serv_rf_ram`, which supplies `i_rdata`.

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
