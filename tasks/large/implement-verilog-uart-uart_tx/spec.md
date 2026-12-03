# Implement `uart_tx` in verilog_uart

This folder holds a large design, alexforencich/verilog-uart (https://github.com/alexforencich/verilog-uart), with the body of one module, `uart_tx`, removed. `uart_tx.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `uart_tx` is used.

It is instantiated in `design/uart.v` (module `uart`).

Graded at parameter values: `DATA_WIDTH = 8` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`uart_tx` is a UART transmitter. It takes a parallel word from an AXI-Stream-style input and serialises it on `txd` as one start bit (0), `DATA_WIDTH` data bits (LSB first) and one stop bit (1), with no parity. Bit timing comes from the run-time `prescale` input: one bit period is nominally `prescale × 8` clock cycles. It is the transmit half of the `uart` top module.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| `DATA_WIDTH` | Number of data bits per frame and width of `s_axis_tdata` | 8 |

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock/reset | `clk` | in | All state updates on the rising edge. |
| | `rst` | in | Synchronous, active-high reset. |
| AXI input | `s_axis_tdata` | in | Word to transmit. |
| | `s_axis_tvalid` | in | Word is valid. |
| | `s_axis_tready` | out | Ready flag (registered; see the handshake quirk below). |
| UART | `txd` | out | Serial output, idles high. |
| Status | `busy` | out | High while a frame is in progress. |
| Configuration | `prescale` | in | Bit period divided by 8. It is not latched per frame. |

## Behaviour

All three outputs come directly from registers. There is no combinational path from any input to any output.

### State

| Register | Width | Power-up (declaration initial value) | Value on `rst` | Role |
|---|---|---|---|---|
| ready flag | 1 | 0 | 0 | drives `s_axis_tready` |
| txd flag | 1 | 1 | 1 | drives `txd` |
| busy flag | 1 | 0 | 0 | drives `busy` |
| shift register | `DATA_WIDTH`+1 (9) | 0 | **not reset (holds)** | data bits plus a leading 1 |
| delay counter | 19 | 0 | 0 | cycles left before the next action |
| bit counter | 4 | 0 | 0 | frame progress; 0 means idle |

Give every register the power-up value listed above.

### Update rules

On each rising edge, exactly one of the following cases applies, in this priority order. Any register not mentioned in a case holds its value. All conditions and right-hand sides use the values from before the edge.

**1. `rst` = 1.** Apply the reset values above. The shift register holds. `s_axis_tvalid` is ignored.

**2. Delay counter ≠ 0.**
- Ready flag becomes 0.
- Delay counter decrements by 1.
- `txd`, `busy`, the bit counter and the shift register hold.

**3. Delay counter = 0 and bit counter = 0 (idle).**
- If `s_axis_tvalid` = 0:
  - Ready flag becomes 1.
  - Busy becomes 0.
  - Everything else holds.
- If `s_axis_tvalid` = 1 (accept a word). This happens **regardless of the current ready flag**:
  - Ready flag becomes the **inverse of its current value**.
  - Delay counter becomes (`prescale` × 8 − 1), computed without losing upper bits and truncated to 19 bits. For `prescale` = 0 this wraps to all ones (524287).
  - Bit counter becomes `DATA_WIDTH` + 1 (9).
  - Shift register becomes {1, `s_axis_tdata`}: the constant 1 is the MSB and the data is in the low bits.
  - `txd` becomes 0 (start bit).
  - Busy becomes 1.

**4. Delay counter = 0 and bit counter > 1 (send the next data bit).**
- Bit counter decrements by 1.
- Delay counter becomes (`prescale` × 8 − 1), with the same 19-bit wrap rule, using the current `prescale`.
- `txd` takes shift register bit 0.
- The shift register shifts right by one, with 0 entering at the MSB.
- Ready and busy flags hold.

**5. Delay counter = 0 and bit counter = 1 (start the stop bit).**
- Bit counter becomes 0.
- Delay counter becomes `prescale` × 8 (19 bits, **no** minus 1).
- `txd` becomes 1.
- The ready flag, busy flag and shift register hold.

## Timing

Let P be `prescale`, held constant and at least 1.

- A word is accepted at edge E (case 3 with `s_axis_tvalid` = 1). From the following cycle, `txd` = 0 and `busy` = 1.
- The start bit lasts 8P cycles.
- Each of the 8 data bits, LSB first, lasts 8P cycles.
- The stop bit is high for 8P cycles of countdown plus one further cycle, in which the idle case is evaluated, for 8P + 1 cycles in total.
- At the edge ending that cycle, one of two things happens:
  - With no valid word, `busy` falls and `s_axis_tready` rises. Both then stay that way while idle, and `txd` stays high.
  - With `s_axis_tvalid` = 1, the next frame starts immediately and `busy` stays high without a gap.
- The minimum spacing between accept edges is therefore 80P + 1 cycles.

### Handshake behaviour

- **Normal case (ready already high in idle):** the word is captured at the edge where valid and ready are both high. Ready is low in the next cycle.
- **Ready low in idle with valid high** (the first cycle after reset, or the evaluation cycle at the end of a stop bit): the word is captured at that edge anyway, and ready goes **high for the following cycle**, which is the first cycle of the start bit. At the next edge, case 2 clears it. Data present during that ready-high cycle is not captured.
- Ready is never raised in the middle of a frame otherwise.

## Corner cases

- **`prescale` = 0 at accept or at a data-bit boundary:** the delay counter loads 524287, so that bit lasts 524288 cycles.
- **`prescale` = 0 at the stop-bit boundary (case 5):** the delay counter loads 0, so the very next cycle is evaluated as idle and the stop bit lasts 1 cycle.
- **`prescale` changing mid-frame:** it only matters at the edges that load the delay counter (cases 3, 4 and 5). Changes during a countdown have no effect on that countdown.
- **Large `prescale`:** 65535 × 8 fits in 19 bits, so nothing is truncated.
- **Reset mid-frame:** the frame is aborted. In the next cycle `txd` = 1, `busy` = 0 and `s_axis_tready` = 0.
- **First edge after reset release with no valid word:** ready becomes 1.
- **`s_axis_tdata` and `s_axis_tvalid` outside the idle case:** they are ignored.

## Submodules

None. The module instantiates nothing.

## Where it is used

`design/uart.v` (module `uart`) instantiates it as `uart_tx_inst`, passing `DATA_WIDTH` through.

| Port of `uart_tx` | Connection in `uart` |
|---|---|
| `clk`, `rst` | `clk`, `rst` |
| `s_axis_tdata`, `s_axis_tvalid`, `s_axis_tready` | the top-level signals of the same names |
| `txd` | `txd` |
| `busy` | `tx_busy` |
| `prescale` | `prescale`, which is also shared with the receiver `uart_rx` |

---

## Files

Edit: `uart_tx.v`. Only these files are graded.
Read-only (restored before grading): `design/uart.v`, `design/uart_rx.v`.

## Interface of `uart_tx`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `s_axis_tdata` | in | 8 |  |
| `s_axis_tvalid` | in | 1 |  |
| `prescale` | in | 16 |  |
| `s_axis_tready` | out | 1 | |
| `txd` | out | 1 | |
| `busy` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v uart_tx.v design/uart.v design/uart_rx.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
