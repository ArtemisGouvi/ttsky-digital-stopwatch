# SPDX-FileCopyrightText: © 2026 Artemis Gouvi
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

@cocotb.test()
async def test_project(dut):
    dut._log.info("Starting MM:SS stopwatch verification")

    clock = Clock(dut.clk, 100, unit="ns")
    cocotb.start_soon(clock.start())

    # Reset sequence
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    # Verify initial state: min_tens = 0 with DP active (0b10111111)
    assert int(dut.uo_out.value) == 0b10111111, f"Reset state mismatch: {bin(int(dut.uo_out.value))}"

    # Enable start (bit 0) and sim_mode (bit 4) -> 17
    dut.ui_in.value = 17

    # Advance 605 seconds (10:05) -> 605 * 16 = 9680 clock cycles
    await ClockCycles(dut.clk, 9681)

    # Q1: min_tens = 1, DP = 1 (0b10000110)
    assert int(dut.uo_out.value) == 0b10000110, f"Expected 1. (min_tens), got {bin(int(dut.uo_out.value))}"

    # Q2 (+4 cycles): min_ones = 0, DP = 1 (0b10111111)
    await ClockCycles(dut.clk, 4)
    assert int(dut.uo_out.value) == 0b10111111, f"Expected 0. (min_ones), got {bin(int(dut.uo_out.value))}"

    # Q3 (+4 cycles): sec_tens = 0, DP = 0 (0b00111111)
    await ClockCycles(dut.clk, 4)
    assert int(dut.uo_out.value) == 0b00111111, f"Expected 0 (sec_tens), got {bin(int(dut.uo_out.value))}"

    # Q4 (+4 cycles): sec_ones = 5, DP = 0 (0b01101101)
    await ClockCycles(dut.clk, 4)
    assert int(dut.uo_out.value) == 0b01101101, f"Expected 5 (sec_ones), got {bin(int(dut.uo_out.value))}"

    dut._log.info("MM:SS rollover and multiplexing checks passed")
