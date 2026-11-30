![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# Tiny Tapeout SKY130A — Digital Stopwatch (`00:00` – `59:59`)

- **Top-level module:** `tt_um_artemisgouvi_stopwatch`
- **Author:** Artemis Gκouvi
- **Target Technology:** SkyWater 130nm (`SKY130A`) — 1×1 Tile (`10 MHz` clock)

## Overview

This repository contains the RTL design, Cocotb verification testbench, physical implementation artifacts, and technical documentation for a synchronous **MM:SS digital stopwatch (00:00 to 59:59)** targeting the Tiny Tapeout SKY130A shuttle.

## Repository Structure

- `src/project.v`: Synthesizable Verilog RTL source code (`tt_um_artemisgouvi_stopwatch`).
- `test/tb.v` & `test/test.py`: Cocotb / Icarus Verilog testbench verifying reset, BCD rollover (`00:59` → `01:00` → `10:05`), and 4-phase 7-segment display multiplexing.
- `info.yaml`: Tiny Tapeout project configuration and pinout mapping.
- `docs/info.md`: Functional description and hardware testing instructions.
- `report.pdf`: Complete technical report including simulation waveforms, physical layout views, and verification metrics.

## Documentation

Read the detailed datasheet and testing instructions in [docs/info.md](docs/info.md).
