# Implement `uart_rx` in verilog_uart

This folder holds a large design, alexforencich/verilog-uart (https://github.com/alexforencich/verilog-uart), with the body of one module, `uart_rx`, removed. `uart_rx.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `uart_rx` is used.

It is instantiated in `design/uart.v` (module `uart`).

Graded at parameter values: `DATA_WIDTH = 8` (the defaults in the header). The module only has to be correct at these values.

## Purpose

`uart_rx` is a UART receiver with an AXI-Stream-style output. It watches the serial line `rxd` and detects a start bit. It then samples DATA_WIDTH data bits (LSB first) and one stop bit, timed from `prescale`, with a nominal bit period of 8 × `prescale` clock cycles. A good word is presented on `m_axis_*`. There is no parity. It is the receive half of the `uart` module.

## Parameters

| Parameter | Meaning | Graded value |
|---|---|---|
| DATA_WIDTH | Number of data bits per frame, and width of `m_axis_tdata` | 8 |

## Ports

| Group | Port | Direction | Meaning |
|---|---|---|---|
| Clock/reset | `clk` | in | All state updates on the rising edge |
| | `rst` | in | Synchronous, active-high reset |
| AXI output | `m_axis_tdata` | out | Last successfully received word |
| | `m_axis_tvalid` | out | A word is pending |
| | `m_axis_tready` | in | Consumer accepts the word |
| UART | `rxd` | in | Serial input, idle high |
| Status | `busy` | out | Reception in progress |
| | `overrun_error` | out | One-cycle pulse: a new word completed while `m_axis_tvalid` was still high |
| | `frame_error` | out | One-cycle pulse: the stop bit sampled low |
| Config | `prescale` | in | 16-bit unsigned; bit period / 8. It is not latched; its current value is used at each timer load |

## Behaviour

All outputs are driven directly from registers. There is no combinational path from any input to any output.

### Registers

| Register | Width | Power-up value | Value on `rst` | Drives |
|---|---|---|---|---|
| tdata register | DATA_WIDTH | 0 | 0 | `m_axis_tdata` |
| tvalid register | 1 | 0 | 0 | `m_axis_tvalid` |
| busy register | 1 | 0 | 0 | `busy` |
| overrun register | 1 | 0 | 0 | `overrun_error` |
| frame-error register | 1 | 0 | 0 | `frame_error` |
| rxd sample `rxd_q` | 1 | **1** | **1** | internal |
| timer `T` | **19** | 0 | 0 | internal |
| bit counter `N` | **4** | 0 | 0 | internal |
| shift register `D` | DATA_WIDTH | 0 | **not reset (holds)** | internal |

Declare these initial values in the register declarations. `D` must not change while `rst` is high.

### Updates on a rising edge with `rst` high

Reset overrides everything else. Each register takes the value in the "Value on `rst`" column.

### Updates on a rising edge with `rst` low

All conditions below use the register values from **before** the edge.

**Unconditional or default actions:**
- `rxd_q` takes `rxd`. All decisions below use the old `rxd_q`, never `rxd` directly.
- `overrun_error` and `frame_error` take 0 unless set by the stop-bit case below.
- If `m_axis_tvalid` and `m_axis_tready` are both 1, tvalid takes 0, unless the good-stop case below sets it in the same cycle. The set wins.

**Then exactly one of the following applies, in this priority order.**

**1. Timer running (`T` > 0):** `T` decrements by 1. `N`, `D`, `busy` and tdata hold.

**2. `T` = 0 and `N` > DATA_WIDTH+1 (start-bit confirmation; N = 10 normally, and any value 10–15 takes this branch):**
- If `rxd_q` = 0: `N` decrements by 1 and `T` takes LOAD_BIT.
- If `rxd_q` = 1 (false start): `N` takes 0 and `T` takes 0.
- In both cases `busy` and `D` hold.

**3. `T` = 0 and 1 < `N` ≤ DATA_WIDTH+1 (data bit; N = 9 down to 2):**
- `N` decrements by 1 and `T` takes LOAD_BIT.
- `D` shifts right by one: the new MSB is `rxd_q`, bits [DATA_WIDTH-2:0] take old bits [DATA_WIDTH-1:1], and the old LSB is discarded.

**4. `T` = 0 and `N` = 1 (stop bit):**
- `N` takes 0. `T` stays 0. `busy` holds.
- If `rxd_q` = 1 (good stop):
  - tdata takes `D`.
  - tvalid takes 1.
  - `overrun_error` takes the old value of `m_axis_tvalid`, **regardless of `m_axis_tready`**.
- If `rxd_q` = 0: `frame_error` takes 1. tdata is unchanged, and tvalid follows only the handshake rule.

**5. `T` = 0 and `N` = 0 (idle):**
- If `rxd_q` = 0 (start detected):
  - `T` takes LOAD_START.
  - `N` takes DATA_WIDTH+2 (10).
  - `D` takes 0.
  - `busy` takes 1.
- Otherwise `busy` takes 0. `T`, `N` and `D` hold.

### Timer load values

Both are computed with `prescale` zero-extended to at least 19 bits before shifting, so no upper bits are lost. The result is then kept modulo 2^19.

- LOAD_BIT = 8·`prescale` − 1
- LOAD_START = 4·`prescale` − 2

When `prescale` = 0, these wrap to 0x7FFFF and 0x7FFFE respectively. No clamping or special case applies. For `prescale` ≥ 1 there is no wrap; for example, `prescale` = 1 gives 7 and 2.

## Timing

- `rxd` has one register of delay (`rxd_q`) before it is used. There is no further synchronizer.
- Let edge E0 be the idle-state edge that sees `rxd_q` = 0, and let P = `prescale` ≥ 1, held constant:
  - The start confirmation happens at E0 + (4P − 1).
  - Data bit k (k = 0 … 7) is sampled at E0 + (4P − 1) + (k+1)·8P.
  - The stop bit is evaluated at E0 + (4P − 1) + 9·8P.
- `busy` is high from the cycle after E0.
- `m_axis_tvalid`, `m_axis_tdata`, `overrun_error` and `frame_error` update in the cycle after the stop-bit edge. The error pulses last exactly one cycle.
- After a stop bit or a false start, `busy` stays high for one more cycle. At the next edge the block is idle with `T` = 0:
  - If `rxd_q` = 1, `busy` falls.
  - If `rxd_q` = 0, a new frame starts immediately and `busy` stays high.
- Handshake: `m_axis_tvalid` stays high until an edge with `m_axis_tready` = 1 or until reset. `m_axis_tready` does not stall reception.

## Corner cases

- An unconsumed word is overwritten by the next good word. tvalid stays high and `overrun_error` pulses.
- If the old word is accepted on the same edge that a new good word completes, tvalid stays high with the new data, and `overrun_error` **still pulses**.
- `m_axis_tdata` keeps its value after the handshake. It changes only on a good stop bit or reset.
- A framing error does not touch tdata. A line held low after a framing error is detected as a new start on the next idle edge.
- Changes to `prescale` do not affect a countdown already in progress.
- `rst` during a frame aborts it. `D` keeps its contents, but it is cleared at the next start detection.

## Submodules

None.

## Where it is used

`design/uart.v`, module `uart`, instantiates it as `uart_rx_inst`, passing DATA_WIDTH through.

| `uart_rx` port | Connection in `uart` |
|---|---|
| `clk`, `rst` | Same-named signals |
| `m_axis_tdata`, `m_axis_tvalid`, `m_axis_tready` | Same-named signals |
| `rxd` | `rxd` |
| `prescale` | `prescale` |
| `busy` | `rx_busy` |
| `overrun_error` | `rx_overrun_error` |
| `frame_error` | `rx_frame_error` |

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
