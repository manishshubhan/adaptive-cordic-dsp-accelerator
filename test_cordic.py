"""Cocotb smoke tests for cordic_core. Run with the Tiny Tapeout test flow after adapting its Makefile."""
import math
import cocotb
from cocotb.triggers import Timer


def q312(value):
    return int(round(value * 4096)) & 0xFFFF


def signed16(value):
    value &= 0xFFFF
    return value - 0x10000 if value & 0x8000 else value


async def tick(dut):
    dut.clk.value = 0
    await Timer(5, units="ns")
    dut.clk.value = 1
    await Timer(5, units="ns")


async def run_case(dut, mode, x, y, precision=2):
    dut.start.value = 0
    dut.mode.value = mode
    dut.iter_sel.value = precision
    dut.x_in.value = q312(x)
    dut.y_in.value = q312(y)
    await tick(dut)
    dut.start.value = 1
    await tick(dut)
    dut.start.value = 0
    for _ in range(20):
        await tick(dut)
        if int(dut.done.value):
            break
    assert int(dut.done.value) == 1, "CORDIC did not assert done"
    return signed16(int(dut.x_out.value)) / 4096.0, signed16(int(dut.y_out.value)) / 4096.0


@cocotb.test()
async def rotation_smoke(dut):
    dut.rst_n.value = 0
    dut.start.value = 0
    dut.mode.value = 0
    dut.iter_sel.value = 2
    dut.x_in.value = 0
    dut.y_in.value = 0
    await tick(dut)
    dut.rst_n.value = 1
    x, y = await run_case(dut, 0, 1.0, math.pi / 4)
    assert abs(x - math.sqrt(0.5)) < 0.015, (x, y)
    assert abs(y - math.sqrt(0.5)) < 0.015, (x, y)


@cocotb.test()
async def vectoring_smoke(dut):
    dut.rst_n.value = 0
    dut.start.value = 0
    dut.mode.value = 0
    dut.iter_sel.value = 2
    dut.x_in.value = 0
    dut.y_in.value = 0
    await tick(dut)
    dut.rst_n.value = 1
    x, y = await run_case(dut, 1, 0.6, 0.8)
    assert abs(x - 1.0) < 0.02, (x, y)
    assert abs(y - math.atan2(0.8, 0.6)) < 0.02, (x, y)
