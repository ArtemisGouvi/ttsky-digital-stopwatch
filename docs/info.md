## How it works

This design implements a synchronous **MM:SS digital stopwatch (00:00 to 59:59)** in Verilog targeting the Tiny Tapeout SKY130A shuttle.

- **Clock Divider:** Scales the 10 MHz system clock down to a 1 Hz tick using a 24-bit counter (`div_limit = 9,999,999`). Two auxiliary modes (`fast_10x` and `sim_mode`) reduce the division ratio for hardware demonstrations and RTL/gate-level verification.
- **BCD Counter Chain:** Four cascaded 4-bit BCD registers (`sec_ones`, `sec_tens`, `min_ones`, `min_tens`) implement modulo-60 counting for seconds and minutes.
- **Time-Division Multiplexing:** To drive all four digits over a single 7-segment display, each second is split into four equal time slots (`t_q1`–`t_q3`). The decimal point (`uo_out`) acts as a unit indicator (lit during minutes, off during seconds).

## How to test

1. Assert `rst_n = 0` and release to `1` to clear the registers to `00:00`.
2. Set `ui_in[0] = 1` to start counting.
3. Observe `uo_out[6:0]`: the two minutes digits appear during the first half of each second with the decimal point (`uo_out[7]`) active, followed by the two seconds digits with the decimal point off.
4. Set `ui_in[0] = 0` to pause, or pulse `ui_in[1] = 1` to reset to `00:00`.

## External hardware

No external components are required; the circuit interfaces directly with the on-board 7-segment display and DIP switches of the Tiny Tapeout demo board.
