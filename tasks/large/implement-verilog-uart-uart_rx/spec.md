# Implement `uart_rx` in verilog_uart

This folder holds a large design, alexforencich/verilog-uart (https://github.com/alexforencich/verilog-uart), with the body of one module, `uart_rx`, removed. `uart_rx.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `uart_rx` is used. You may instantiate modules from `design/`.

It is instantiated in `design/uart.v` (module `uart`).

Graded at parameter values: `DATA_WIDTH = 8` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`uart_rx` is the receive half of a UART. It watches the serial line `rxd` for a frame consisting of a low start bit, `DATA_WIDTH` data bits sent LSB first, and a high stop bit (no parity). It delivers each good word on an AXI-Stream style output and reports activity, overrun and framing errors.

## Parameters

| Name | Meaning |
|---|---|
| `DATA_WIDTH` | Number of data bits per frame and width of `m_axis_tdata`. Default and graded value: 8. |

## Ports

- **Clock and reset:** `clk` (all activity is on the rising edge); `rst` (synchronous, active high).
- **Stream output:** `m_axis_tdata` (received word), `m_axis_tvalid` (word pending), `m_axis_tready` (consumer accepts).
- **Serial input:** `rxd` (idle high).
- **Status:** `busy` (reception in progress), `overrun_error` and `frame_error` (event pulses).
- **Configuration:** `prescale` (16-bit unsigned; one bit time is nominally 8 × `prescale` clocks).

## Behaviour and timing contract

All outputs change only after a rising edge of `clk`. No output depends combinationally on any input.

### Reset

At any edge with `rst`=1, `m_axis_tdata`, `m_axis_tvalid`, `busy`, `overrun_error` and `frame_error` all become 0, and any reception is abandoned. Reset overrides everything else. The power-up values are the same.

### Line observation delay

`rxd` takes effect one edge late. Define the *line value* L at edge k as the `rxd` value sampled at edge k−1, or 1 if `rst` was 1 at edge k−1. All references to L below mean this value. At the first edge after power-up, L is 1. Consequently, a frame can never start at the first non-reset edge after reset.

### Reception sequence (non-reset edges)

1. **Looking for a start.** After reset, the receiver is looking at every edge. An edge T at which it is looking and L=0 starts a frame, and `busy` becomes 1. An edge at which it is looking and L=1 makes `busy` 0. From T on, it stops looking until the frame ends.
2. **Start check.** This occurs at edge V = T + G0. If L=1, it is a false start: the frame ends, with no data and no error. If L=0, reception continues. Only L at V matters; line activity between T and V is ignored.
3. **Data samples.** There are `DATA_WIDTH` sample edges. The first is G after V, and each later one is G after the previous one. L at the i-th sample (i = 0 … `DATA_WIDTH`−1) is bit i of the word.
4. **Stop sample.** This occurs G after the last data sample, and the frame ends here. L=1 delivers the word. L=0 is a framing error.

L is ignored at all other edges during a frame.

### Interval lengths

| Interval | `prescale` used (value at that edge) | Length in clocks, P ≥ 1 | Length, P = 0 |
|---|---|---|---|
| G0 (T to V) | at T | 4P − 1 | 524287 |
| G (V to first data sample) | at V | 8P | 524288 |
| G (data sample to next data or stop sample) | at the earlier data sample | 8P | 524288 |

Here P is the `prescale` value at the stated edge. Each interval is fixed when it begins, so changes to `prescale` at other edges have no effect. The P=0 values result from 19-bit wraparound.

### End of frame, `busy`, back-to-back frames

At the edge that ends a frame (false start, good stop or bad stop), `busy` stays 1. The receiver is looking again from the very next edge:

- If L=0 at that next edge, it is a new T and `busy` stays high without a gap.
- Otherwise `busy` falls after that edge.

A line held low after a framing error therefore starts a new frame immediately.

### Stream output

- **Good stop sample:** after that edge, `m_axis_tdata` holds the new word and `m_axis_tvalid` is 1.
- **Handshake:** otherwise, at any edge where `m_axis_tvalid`=1 and `m_axis_tready`=1, `m_axis_tvalid` becomes 0. If not accepted, it stays 1 indefinitely.
- **Data hold:** `m_axis_tdata` changes only on a good stop sample or reset. It keeps its value after acceptance, during later receptions, and after false starts or framing errors. Partially received bits are never visible.
- **No backpressure on the line:** `m_axis_tready` never delays or alters reception.

### Error flags

- `overrun_error` is 1 for exactly the cycle after a good stop sample edge at which `m_axis_tvalid` was already 1. This applies **even if `m_axis_tready` was 1 at that edge**. The new word overwrites `m_axis_tdata`, and `m_axis_tvalid` stays 1.
- `frame_error` is 1 for exactly the cycle after a stop sample edge with L=0. The bad word is discarded. An earlier pending word is unaffected, apart from a normal handshake at that edge.
- Both flags are 0 at all other times.

## Port encodings

- `rxd`: 0 is a start bit or data 0; 1 is idle, stop or data 1.
- `m_axis_tdata`: the first received data bit is bit 0.
- `prescale`: unsigned. Every value is accepted, including 0, which behaves as in the table above.

## Corner cases

- With `prescale`=1, G0 = 3 and G = 8.
- A handshake and a good stop sample on the same edge leave `m_axis_tvalid`=1 with the new data, and also pulse `overrun_error`.
- `m_axis_tready` while `m_axis_tvalid`=0 has no effect, including on the delivery edge. A new word is always visible for at least one cycle unless reset intervenes.
- Reset on a would-be delivery or error edge suppresses it.
- A large `prescale` captured at an interval start keeps the receiver busy for that full interval unless reset occurs.

## Where it is used

`design/uart.v` (module `uart`) instantiates it, passing its own `DATA_WIDTH` through. `clk`, `rst`, `rxd`, `prescale` and `m_axis_tready` are driven by the same-named signals of `uart`, and the `m_axis_tdata`/`m_axis_tvalid` outputs connect to the same-named signals there. `busy`, `overrun_error` and `frame_error` drive `rx_busy`, `rx_overrun_error` and `rx_frame_error`.

---

## Files

Edit: `uart_rx.v`. Only these files are graded.
Read-only (restored before grading): `design/uart.v`, `design/uart_tx.v`.

## Interface of `uart_rx`

| port | dir | width | note |
|---|---|---|---|
| `clk` | in | 1 | clock, rising edge |
| `rst` | in | 1 | reset, active high |
| `m_axis_tready` | in | 1 |  |
| `rxd` | in | 1 |  |
| `prescale` | in | 16 |  |
| `m_axis_tdata` | out | 8 | |
| `m_axis_tvalid` | out | 1 | |
| `busy` | out | 1 | |
| `overrun_error` | out | 1 | |
| `frame_error` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v uart_rx.v design/uart.v design/uart_tx.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
