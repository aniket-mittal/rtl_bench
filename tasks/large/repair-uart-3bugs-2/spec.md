# UART with AXI4-Stream Interfaces and Runtime Prescaler (`uart`)

## 1. Purpose and architecture

`uart` is a full-duplex asynchronous serial interface. Bytes accepted on an AXI4-Stream sink are serialised onto `txd`. Frames arriving on `rxd` are deserialised and presented on an AXI4-Stream source. The bit rate is set at run time by `prescale`.

The top level (`uart.v`) is purely structural and holds two independent blocks:

| Block | File | Function | Top-level connections |
|---|---|---|---|
| `uart_tx` | `uart_tx.v` | Stream to serial | `s_axis_*`, `txd`, `tx_busy` |
| `uart_rx` | `uart_rx.v` | Serial to stream | `m_axis_*`, `rxd`, `rx_busy`, `rx_overrun_error`, `rx_frame_error` |

The two blocks share only `clk`, `rst` and `prescale`. There is no loopback, FIFO or flow control between them. Each uses a down-counting bit timer and a count of remaining frame phases as its whole control state.

## 2. Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `DATA_WIDTH` | 8 | Data bits per frame and width of both stream data buses |

With the default, the frame format is fixed at **8N1**: one start bit (0), eight data bits sent least-significant bit first, no parity, and one stop bit (1). The line idles high. There are no other optional features.

## 3. Interface

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock. All state changes on the rising edge. |
| `rst` | in | 1 | Synchronous, active-high reset. |
| `s_axis_tdata` | in | 8 | Byte to transmit. |
| `s_axis_tvalid` | in | 1 | Transmit byte is valid. |
| `s_axis_tready` | out | 1 | Transmitter handshake ready. Registered. |
| `m_axis_tdata` | out | 8 | Received byte. Registered. |
| `m_axis_tvalid` | out | 1 | Received byte is available. Registered. |
| `m_axis_tready` | in | 1 | Consumer accepts the received byte. |
| `rxd` | in | 1 | Serial input. |
| `txd` | out | 1 | Serial output. Registered, idles high. |
| `tx_busy` | out | 1 | Transmitter is sending a frame. |
| `rx_busy` | out | 1 | Receiver is processing a frame. |
| `rx_overrun_error` | out | 1 | One-cycle pulse: a new byte arrived while the previous one was still pending. |
| `rx_frame_error` | out | 1 | One-cycle pulse: the stop bit was sampled low. |
| `prescale` | in | 16 | Bit-rate divider. |

A stream transfer occurs on a rising edge where both `tvalid` and `tready` are high. There are no `tlast`, `tkeep` or `tuser` signals. The transmit source is expected to follow AXI4-Stream rules, holding `tvalid` and `tdata` stable until the transfer.

### Bit period

Let P be the value of `prescale`. One serial bit lasts **8 × P clock cycles**, so P = f_clk / (baud × 8). The internal timers are 19 bits wide, so the full 16-bit range of P is usable without truncation. P must be at least 1; P = 0 is not a supported setting. `prescale` is not latched per frame: it is read each time a timer interval is loaded. It should be held constant while either direction is busy.

## 4. Reset and initial state

While `rst` is high at a clock edge:

| State or output | Value |
|---|---|
| `s_axis_tready` | 0 |
| `txd` | 1 |
| `tx_busy` | 0 |
| `m_axis_tdata` | 0 |
| `m_axis_tvalid` | 0 |
| `rx_busy` | 0 |
| `rx_overrun_error`, `rx_frame_error` | 0 |
| Receiver input register | 1 (idle) |
| Both bit timers and bit counters | 0 (idle) |

Power-up initial values match these. The internal shift registers need no particular reset value because they are loaded or cleared at the start of each frame. A reset during a frame abandons it: `txd` returns high and any partial or pending received byte is dropped.

There are no software-accessible registers or register map.

## 5. Transmitter operation

### Internal state
- A bit timer. While it is nonzero it decrements once per cycle and nothing else advances.
- A bit counter. Zero means no further bit transitions are pending.
- A 9-bit shift register holding the data bits with a 1 above them.
- Registered `txd`, `tready` and `busy`.

### Behaviour when the timer is nonzero
`s_axis_tready` is driven low on the next edge, and the timer decrements. `txd` and `tx_busy` hold.

### Idle (timer zero, bit counter zero)
- With `s_axis_tvalid` low, `s_axis_tready` goes (or stays) high and `tx_busy` goes low.
- With `s_axis_tvalid` high, the byte on `s_axis_tdata` is captured on that edge. `txd` goes low (start bit), `tx_busy` goes high, the timer is loaded with 8P − 1, the bit counter with 9, and `s_axis_tready` is **inverted**.

The inversion gives exactly one handshake per byte:
- If `tready` was already high, this edge is the AXI transfer, and `tready` falls.
- If `tready` was low (valid already waiting when the transmitter became free), the byte is captured and `tready` rises for exactly one cycle. The transfer completes on the following edge, after which `tready` is low again. The start bit has already begun during that cycle.

### Sending (timer zero, bit counter nonzero)
- **Counter greater than 1:** the next data bit (LSB first) is shifted onto `txd`, the counter decrements, and the timer is loaded with 8P − 1.
- **Counter equal to 1:** `txd` goes high (stop bit), the counter becomes 0, and the timer is loaded with 8P (not 8P − 1).

### Transmit timing
Let edge E be the capture edge. Times below describe the value visible after the named edge.

| Event | Edge |
|---|---|
| Start bit begins | E |
| Data bit *n* (0–7) begins | E + 8P·(n+1) |
| Stop bit begins | E + 72P |
| Transmitter returns to idle evaluation; a new byte may be captured | E + 80P + 1 |

Start and data bits each last exactly 8P cycles. The stop bit lasts at least 8P + 1 cycles. With a byte waiting, successive start bits are therefore 80P + 1 cycles apart.

`tx_busy` is high from E until edge E + 80P + 1, where it falls if no new byte is waiting. In back-to-back operation it stays high continuously. `s_axis_tready` stays low during a frame (apart from the one-cycle acknowledge described above). With no waiting byte it rises at E + 80P + 1. After reset is released with `tvalid` low, it rises on the first edge.

## 6. Receiver operation

### Input sampling
`rxd` passes through a single register. All receiver decisions use this registered value, so they see the line one cycle late.

### States, identified by the bit counter

| Bit counter | Phase | Action when the timer is zero |
|---|---|---|
| 0 | Idle | `rx_busy` goes low. If the registered input is low: load the timer with 4P − 2, set the counter to 10, clear the data shift register, set `rx_busy`. |
| 10 | Start verification (middle of start bit) | If still low: counter becomes 9, timer 8P − 1. If high (glitch or false start): counter becomes 0, timer stays 0, and nothing is reported. |
| 9 down to 2 | Data bits | Shift the sample into the MSB end of the data register (so the first bit ends up in bit 0), decrement the counter, load 8P − 1. |
| 1 | Stop bit | Counter becomes 0 and the timer is not reloaded. A high sample delivers the byte; a low sample is a framing error. |

While the timer is nonzero it only decrements.

### Receive timing
Let edge F be the first edge at which `rxd` is sampled low.

| Event | Edge |
|---|---|
| Start detected, `rx_busy` rises | F + 1 |
| Start bit verified | F + 4P |
| Data bit *n* (0–7) taken from the registered input | F + 4P + 8P·(n+1) |
| Stop bit evaluated; `m_axis_tvalid` or an error becomes visible | F + 76P |
| `rx_busy` falls, unless a new start is detected | F + 76P + 1 |

Because of the input register, the line value used at a decision edge is the one captured on the preceding edge. This places each sample near mid-bit.

After a rejected start, `rx_busy` falls one cycle after the verification edge. Immediately after the stop-bit decision the receiver is idle again and can detect the next start bit on the following edge, without waiting for the stop bit to finish. If the line is held low (break), it repeatedly starts new frames, each ending in a framing error.

### Output stream and errors
- A good stop bit loads `m_axis_tdata` with the received byte and sets `m_axis_tvalid`.
- `m_axis_tvalid` stays high until an edge where `m_axis_tready` is also high, then clears. `m_axis_tdata` keeps its value until the next good byte or reset. Reception does not depend on `m_axis_tready`.
- **Overrun:** if `m_axis_tvalid` is already high at the edge that delivers a new good byte, `rx_overrun_error` pulses for one cycle. The new byte overwrites the old one and `m_axis_tvalid` stays high. This applies even if `m_axis_tready` is high on that same edge: the old byte transfers, the new one is then presented as valid, and the pulse still occurs.
- Delivery of a new byte takes priority over the handshake clearing `m_axis_tvalid`.
- **Framing error:** a low stop bit makes `rx_frame_error` pulse for one cycle. The byte is discarded, and `m_axis_tdata` is not updated. `m_axis_tvalid` is not set by this frame, although a previously pending byte remains pending unless it is accepted.
- Both error outputs are low in all other cycles. They are not sticky.

## Bugs

This copy of the design has **3 independent bugs**, in different places. Each one on its own makes `uart` behave differently from this spec at its outputs. Find and fix all of them; fixing only some is not enough.

On the public tests (`public_tb.v`), these outputs mismatch: `s_axis_tready`, `txd`, `tx_busy`, `rx_busy`. Not every bug necessarily shows up in the public tests.

Grading compares every output with the correct design, cycle by cycle, over thousands of cycles of random inputs (with occasional resets).

---

## Files

Edit: `uart.v`, `uart_rx.v`, `uart_tx.v`. Only these files are graded.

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

    iverilog -g2012 -s tb -o sim public_tb.v uart.v uart_rx.v uart_tx.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
