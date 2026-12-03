# Implement `uart` in verilog_uart

This folder holds a large design, alexforencich/verilog-uart (https://github.com/alexforencich/verilog-uart), with the body of one module, `uart`, removed. `uart.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `uart` is used. You may instantiate modules from `design/`.

It is the top module of this design configuration.

Graded at parameter values: `DATA_WIDTH = 8` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`uart` is a full-duplex UART with byte-stream (AXI-Stream style) interfaces. The transmitter serializes words from `s_axis` onto `txd`. The receiver deserializes `rxd` into words on `m_axis`. The frame format is 1 start bit (0), `DATA_WIDTH` data bits sent LSB first, and 1 stop bit (1), with no parity. The two directions are fully independent and share only `clk`, `rst` and `prescale`.

## Parameters

| Parameter | Meaning |
|---|---|
| `DATA_WIDTH` | Data bits per frame and width of both streams. Graded at 8. |

## Ports

- `clk`: all activity is on the rising edge.
- `rst`: synchronous, active-high reset.
- `s_axis_tdata/tvalid/tready`: words to transmit.
- `m_axis_tdata/tvalid/tready`: received words.
- `rxd`, `txd`: serial input and output; the line idles at 1.
- `tx_busy`, `rx_busy`: direction active.
- `rx_overrun_error`, `rx_frame_error`: receive event pulses.
- `prescale`: unsigned bit-time control. The nominal bit time is 8×`prescale` cycles.

## Behaviour and timing contract

All outputs change only after a rising edge. None depends combinationally on any input.

**Reset.** After any edge with `rst`=1: `txd`=1, `s_axis_tready`=0, `m_axis_tvalid`=0, `m_axis_tdata`=0, and both busy and both error outputs are 0. Any frame in progress, in either direction, is abandoned. Power-up values are the same.

### Interval lengths

`prescale` is not latched per frame. Each interval uses the value P present at the edge that **begins** that interval. Changes during an interval have no effect on it.

| Interval | P ≥ 1 | P = 0 |
|---|---|---|
| N(P): TX start and data bits; RX sample spacing | 8P | 524288 |
| T(P): TX stop period | 8P+1 | 1 |
| H(P): RX start detection to start check | 4P−1 | 524287 |

(P = 0 behaves as 19-bit wraparound. The full 16-bit range of P must work without truncating 8P.)

### Transmitter

An edge is **TX-available** if `rst`=0 and no transmit frame is still in progress. This includes the edge on which a frame's stop period expires.

- At a TX-available edge with `s_axis_tvalid`=1, a frame starts and `s_axis_tdata` at that edge is captured. This happens **regardless of the current value of `s_axis_tready`**. After the edge, `s_axis_tready` is the inverse of its value before the edge. So if it was 1, it drops. If it was 0 (first edge after reset, or an immediate back-to-back start), it pulses high for the one following cycle, and no second word is taken then.
- At a TX-available edge with `s_axis_tvalid`=0, `s_axis_tready` becomes 1, `tx_busy` becomes 0 and `txd` stays 1.
- During a frame, `s_axis_tready` is 0 from the edge after the starting edge onward (apart from the one-cycle pulse just described, which precedes that edge). `s_axis_tvalid` and `s_axis_tdata` are ignored.

Frame timing, from starting edge E:
1. After E, `txd`=0 and `tx_busy`=1. The start bit lasts N(P) cycles.
2. Data bits 0 through 7 of the captured word follow, each lasting N(P) with P taken at its own first edge.
3. Then `txd`=1 for T(P), with P taken at the edge where the stop bit begins.
4. The edge ending that period is TX-available. If `s_axis_tvalid`=1 there, the next frame starts immediately and `tx_busy` stays 1. Otherwise `tx_busy` falls.

With constant P ≥ 1, `tx_busy` lasts 80P+1 cycles for a single frame.

### Receiver

The receiver always evaluates `rxd` one cycle late. The "line value at edge k" is `rxd` as sampled at edge k−1, or 1 if edge k−1 had `rst`=1.

- **Hunting** (after reset, or after a frame ends): at an edge D where the line value is 0, a frame begins and `rx_busy` becomes 1. Otherwise `rx_busy` becomes 0.
- **Start check**, at edge D + H(P), with P taken at D. If the line value is 1, it is a false start: the frame is dropped with no output or error. Hunting resumes on the next edge, so `rx_busy` falls after that edge unless the line value there is 0, which begins a new frame. If the line value is 0, continue.
- **Data**: 8 samples follow, each N(P) after the previous sample point (the first is measured from the start check), with P taken at that previous point. They give bits 0 through 7.
- **Stop sample**: N(P) after the bit-7 sample, with P taken at the bit-7 sample edge. Call this edge S. Hunting resumes at edge S+1, with no wait for the rest of the stop bit. `rx_busy` is still 1 after S and falls after S+1 unless a new frame is detected there.

At S:
- **Line value 1:** `m_axis_tdata` takes the received word and `m_axis_tvalid` becomes 1. `rx_overrun_error` is 1 for the following cycle if `m_axis_tvalid` was 1 before the edge.
- **Line value 0:** `rx_frame_error` is 1 for the following cycle. The word is discarded, and `m_axis_tdata` is unchanged.

Both error outputs are 0 in all other cycles.

### Receive handshake

An edge with `m_axis_tvalid` and `m_axis_tready` both 1 clears `m_axis_tvalid`, unless a good stop sample occurs on that same edge. In that case `m_axis_tvalid` stays 1 with the new data, and overrun **is still flagged**, even though the old word was accepted. A new word overwrites an unaccepted one. `m_axis_tdata` holds its value except at good stop samples and reset. Backpressure never stalls reception.

## Port encodings

There are no opcodes. On the wire, the order is start 0, `tdata[0]` … `tdata[7]`, stop 1.

## Corner cases

- Under random inputs, large `prescale` values make intervals very long. `rst` is then the usual way a frame ends.
- A `prescale` of 0 at the start of the TX stop bit gives a one-cycle stop period.
- `rxd` is examined only while hunting and at the sample edges. Glitches elsewhere are ignored.
- `rst` overrides every simultaneous event, including handshakes, frame start and stop sample.

## Where it is used

This is the top module of the design configuration. Its ports are the design's external interface.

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
