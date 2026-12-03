# Implement `uart` in verilog_uart

This folder holds a large design, alexforencich/verilog-uart (https://github.com/alexforencich/verilog-uart), with the body of one module, `uart`, removed. `uart.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `uart` is used and which submodules you can instantiate (`uart_rx`, `uart_tx`).

It is the top module of this design configuration; its submodules are in `design/`.

Graded at parameter values: `DATA_WIDTH = 8` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`uart` is the top module of this design configuration. It is a full-duplex UART with AXI-Stream-style byte interfaces, and it is a purely structural wrapper around two existing, independent modules:

- `uart_tx` accepts words on the `s_axis_*` interface and serialises them onto `txd`.
- `uart_rx` deserialises `rxd` and presents received words on the `m_axis_*` interface.

The wrapper adds no registers, logic, gating or synchronisers. The two halves share only `clk`, `rst` and `prescale`. There is no internal loopback.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `DATA_WIDTH` | Data bits per UART frame and width of both stream data buses. Pass it unchanged to both submodules. | 8 |

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk` | Single clock for both halves |
| | `rst` | Reset, active high, synchronous to `clk` |
| Transmit stream (input) | `s_axis_tdata` | Word to transmit |
| | `s_axis_tvalid` | Word is valid |
| | `s_axis_tready` | Transmitter ready/acknowledge |
| Receive stream (output) | `m_axis_tdata` | Received word |
| | `m_axis_tvalid` | Received word is valid |
| | `m_axis_tready` | Consumer accepts the word |
| Serial | `rxd` | Serial input, idle high |
| | `txd` | Serial output, idle high |
| Status | `tx_busy` | Transmitter busy |
| | `rx_busy` | Receiver busy |
| | `rx_overrun_error` | Received word overwrote an unconsumed one |
| | `rx_frame_error` | Bad stop bit |
| Configuration | `prescale` | 16-bit baud divisor, nominally f_clk / (baud × 8), used by both halves |

## Submodules and connections

Instantiate each of the following exactly once, using the read-only source files. Reusing them is the way to obtain exact cycle behaviour and formal equivalence. Suggested instance names are `uart_tx_inst` and `uart_rx_inst`.

### `uart_tx`

| `uart_tx` port or parameter | Connect to |
|---|---|
| `DATA_WIDTH` | `DATA_WIDTH` |
| `clk`, `rst` | `clk`, `rst` |
| `s_axis_tdata`, `s_axis_tvalid`, `s_axis_tready` | same-named top ports |
| `txd` | `txd` |
| `busy` | `tx_busy` |
| `prescale` | `prescale` |

### `uart_rx`

| `uart_rx` port or parameter | Connect to |
|---|---|
| `DATA_WIDTH` | `DATA_WIDTH` |
| `clk`, `rst` | `clk`, `rst` |
| `m_axis_tdata`, `m_axis_tvalid`, `m_axis_tready` | same-named top ports |
| `rxd` | `rxd` |
| `busy` | `rx_busy` |
| `overrun_error` | `rx_overrun_error` |
| `frame_error` | `rx_frame_error` |
| `prescale` | `prescale` |

## Behaviour and timing

Every top-level output is driven directly by the corresponding submodule output, with no added latency. The wrapper itself has no state or reset values.

The summary below is informative and based on the standard form of these library modules. The read-only submodule sources are authoritative, and you do not need to reimplement any of this. All the outputs described are registered.

### Transmitter

- **Reset:** `txd` = 1, `s_axis_tready` = 0, `tx_busy` = 0, and the internal timer and bit count are cleared.
- **Timer running:** while the bit timer is nonzero, it counts down and `s_axis_tready` is driven low.
- **Idle (timer and bit count zero):** `tx_busy` clears and `s_axis_tready` goes high. If `s_axis_tvalid` is high, the word is captured, even if ready was low. In that case ready takes the inverse of its previous value, `txd` goes to 0 (start bit) and `tx_busy` sets.
- **Frame:** one start bit, then `DATA_WIDTH` data bits LSB first, then one stop bit (1). The start and data bits each last 8 × `prescale` cycles. The stop interval is one cycle longer before idle processing resumes.

### Receiver

- **Reset:** `m_axis_tdata` = 0, and `m_axis_tvalid`, `rx_busy` and both error flags are 0.
- **Input sampling:** `rxd` passes through one register before use.
- **Start detection:** when idle, a low sample sets `rx_busy` and waits about half a bit (based on 4 × `prescale`). The start bit is then rechecked. If it is high, reception is abandoned.
- **Data:** bits are sampled every 8 × `prescale` cycles, LSB first.
- **Good stop bit (1):** `m_axis_tdata` loads the word and `m_axis_tvalid` sets. `rx_overrun_error` pulses for one cycle if `m_axis_tvalid` was already high.
- **Bad stop bit (0):** `rx_frame_error` pulses for one cycle and no new word is delivered.
- **Handshake:** `m_axis_tvalid` clears after a cycle with both valid and ready high. A newly completed word takes priority over that clear.

## Corner cases

- `prescale` is not latched by the wrapper. The submodules use its current value each time they load a timer, so changing it mid-frame affects subsequent intervals.
- Illegal or tiny values such as `prescale` = 0 get no special handling at the top level. Timer arithmetic, including any wraparound, is whatever the submodules do.
- Random inputs, mid-frame resets and `s_axis_tvalid` or `s_axis_tdata` changing without a handshake must all pass straight to the submodules. Do not filter or qualify them.
- Transmit and receive may be active simultaneously without interaction.

## Where it is used

`uart` is not instantiated by any other module in this configuration; it is the top. All its inputs are therefore external and unconstrained, and all its outputs are external.

---

## Files

Edit: `uart.v`. Only these files are graded.
Read-only (restored before grading): `design/uart_rx.v`, `design/uart_tx.v`.

## Interface of `uart`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `s_axis_tdata` | in | 8 |  |
| `s_axis_tvalid` | in | 1 |  |
| `m_axis_tready` | in | 1 |  |
| `rxd` | in | 1 |  |
| `prescale` | in | 16 |  |
| `s_axis_tready` | out | 1 | |
| `m_axis_tdata` | out | 8 | |
| `m_axis_tvalid` | out | 1 | |
| `txd` | out | 1 | |
| `tx_busy` | out | 1 | |
| `rx_busy` | out | 1 | |
| `rx_overrun_error` | out | 1 | |
| `rx_frame_error` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v uart.v design/uart_rx.v design/uart_tx.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
