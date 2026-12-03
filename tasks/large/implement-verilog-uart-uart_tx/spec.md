# Implement `uart_tx` in verilog_uart

This folder holds a large design, alexforencich/verilog-uart (https://github.com/alexforencich/verilog-uart), with the body of one module, `uart_tx`, removed. `uart_tx.v` keeps only the module header: its parameters and ports. Design the body so the module behaves exactly as specified below.

The rest of the design is in `design/` and is read-only: read it to see how `uart_tx` is used. You may instantiate modules from `design/`.

It is instantiated in `design/uart.v` (module `uart`).

Graded at parameter values: `DATA_WIDTH = 8` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`uart_tx` is a UART transmitter. It takes one `DATA_WIDTH`-bit word from an AXI-Stream-style input and sends it serially on `txd` as one start bit (0), `DATA_WIDTH` data bits LSB first, and one stop bit (1). There is no parity. In the design it is the transmit half of the `uart` module.

## Parameters

| Name | Meaning |
|---|---|
| `DATA_WIDTH` | Number of data bits per frame and width of `s_axis_tdata`. Default 8, and graded at 8. |

## Ports

- **Clock and reset:** `clk` (all activity is on the rising edge) and `rst` (synchronous, active high).
- **Data input:** `s_axis_tdata` (word to send), `s_axis_tvalid` (word offered), `s_axis_tready` (ready indication, with the quirk described below).
- **Serial output:** `txd`, which idles high.
- **Status:** `busy`, high while a frame is in progress.
- **Configuration:** `prescale`, an unsigned 16-bit bit-time setting.

## Behaviour and timing contract

All three outputs change only on rising edges of `clk`. None depends combinationally on any input.

### Reset

At any edge with `rst`=1, the outputs become `s_axis_tready`=0, `txd`=1 and `busy`=0. Reset overrides everything, including a simultaneous `s_axis_tvalid`. It aborts any frame in progress, and nothing of that frame resumes. The power-up values before any edge are the same. The first edge with `rst`=0 after reset is a *free edge*.

### Free edges

A free edge is a non-reset edge at which no frame is still in progress: after reset, or after the stop interval of the previous frame has fully elapsed.

- **If `s_axis_tvalid`=0:** after the edge, `s_axis_tready`=1, `busy`=0 and `txd`=1. The next edge is also free.
- **If `s_axis_tvalid`=1:** a frame starts, **regardless of the current value of `s_axis_tready`**. `s_axis_tdata` is captured at this edge. After the edge, `txd`=0, `busy`=1, and `s_axis_tready` is the **inverse** of its value just before the edge.
  - Normally ready was 1, so it drops to 0.
  - If ready was 0 (the first edge after reset, or the first free edge after a frame), the word is still accepted, and ready then reads 1 for exactly one cycle.
  - During that one-cycle pulse a frame is already in progress. A coincident `s_axis_tvalid`=1 transfers nothing, and the data then presented is ignored.

### During a frame

At every non-reset edge after the accepting edge, until the next free edge, `s_axis_tready` becomes or stays 0 and `busy` stays 1. `s_axis_tvalid` and `s_axis_tdata` have no effect.

### Frame timing

Let the accepting edge be edge E0. Each bit value appears on `txd` just after its starting edge and holds until the next bit's starting edge.

1. **Start bit (0):** begins at E0 and lasts L cycles, where L is computed from `prescale` as sampled at E0.
2. **Data bits:** bits 0, 1, …, `DATA_WIDTH`−1 of the captured word follow in order. Each lasts L cycles, with L computed from `prescale` sampled at the edge where that bit begins.
3. **Stop bit (1):** begins when the last data bit ends. Let P be `prescale` sampled at that edge. The stop interval occupies 8·P+1 cycles: the first free edge is exactly 8·P+1 edges after the edge that began the stop bit.

At that free edge, `busy` falls and ready rises if `s_axis_tvalid`=0. If `s_axis_tvalid`=1, the next start bit begins immediately, `busy` stays 1 without a gap, and ready pulses to 1 as described above.

With constant `prescale`=P≥1 and `DATA_WIDTH`=8, back-to-back frames start every 80·P+1 cycles.

## Port encodings

For start and data bits, with `prescale` read as unsigned:

| `prescale` | Start/data bit length L (cycles) | Stop interval before next free edge (cycles) |
|---|---|---|
| P ≥ 1 | 8·P (no truncation, up to 524280) | 8·P+1 |
| 0 | 524288 (2^19, from wraparound of 8·0−1 in 19 bits) | 1 |

## Corner cases

- `prescale` changes between bit-starting edges have no effect. Only its value at each bit's starting edge matters, so different bits of one frame may have different lengths.
- With `prescale`=0 at the stop-bit edge, the very next edge is free.
- `s_axis_tvalid` need not be held. A single-cycle assertion on a free edge is accepted, and assertions on other edges are lost.
- While idle with `s_axis_tvalid`=0, ready stays 1 indefinitely.
- Random resets may cut a frame at any point. If `s_axis_tvalid`=1 on the first non-reset edge, a new frame starts there and ready reads 1 for the following cycle.

## Where it is used

`design/uart.v` (module `uart`) instantiates it once, passing `DATA_WIDTH` through. `clk`, `rst`, `s_axis_tdata`, `s_axis_tvalid` and `prescale` come directly from the `uart` module's signals of the same names, and `prescale` is shared with `uart_rx`. `s_axis_tready` and `txd` connect to the same-named `uart` signals, and `busy` drives `tx_busy`.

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
