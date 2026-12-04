import json
import os
import random

import cocotb
from cocotb.triggers import Timer

from model.apb_reference import ApbReferenceModel


async def cycle(dut, model):
    dut.PCLK.value = 0
    await Timer(5, unit="ns")
    dut.PCLK.value = 1
    await Timer(5, unit="ns")
    model.tick()


def value(signal) -> int:
    return int(signal.value)


async def reset(dut, model):
    dut.PCLK.value = 0
    dut.PRESETn.value = 0
    dut.PSEL.value = 0
    dut.PENABLE.value = 0
    dut.PWRITE.value = 0
    dut.PADDR.value = 0
    dut.PWDATA.value = 0
    dut.gpio_input_i.value = 0
    for _ in range(3):
        await cycle(dut, model)
    dut.PRESETn.value = 1
    for _ in range(2):
        await cycle(dut, model)


async def transfer(dut, model, address, write, data=0, gpio_input=0):
    dut.PCLK.value = 0
    dut.PSEL.value = 1
    dut.PENABLE.value = 0
    dut.PWRITE.value = int(write)
    dut.PADDR.value = address
    dut.PWDATA.value = data
    await Timer(5, unit="ns")
    dut.PCLK.value = 1
    await Timer(5, unit="ns")
    model.tick()

    dut.PCLK.value = 0
    dut.PENABLE.value = 1
    await Timer(1, unit="ns")
    held = (address, int(write), data)
    waits = 0
    while not value(dut.PREADY):
        assert (
            value(dut.PADDR),
            value(dut.PWRITE),
            value(dut.PWDATA),
            value(dut.PSEL),
            value(dut.PENABLE),
        ) == (held[0], held[1], held[2], 1, 1), "APB controls changed during wait"
        dut.PCLK.value = 1
        await Timer(5, unit="ns")
        model.tick()
        dut.PCLK.value = 0
        await Timer(5, unit="ns")
        waits += 1
        if waits > 8:
            raise AssertionError(f"APB timeout at 0x{address:08x}")

    read_data = value(dut.PRDATA)
    error = value(dut.PSLVERR)
    if write:
        expected_success = model.can_write(address, data)
    else:
        expected_success, expected_data = model.read(address, gpio_input)
        assert read_data == expected_data, (
            f"APB read 0x{address:08x}: expected 0x{expected_data:08x}, "
            f"got 0x{read_data:08x}"
        )
    expected_error = not expected_success
    assert error == int(expected_error), (
        f"APB error at 0x{address:08x}: expected {expected_error}, got {error}"
    )

    dut.PCLK.value = 1
    await Timer(5, unit="ns")
    model.tick()
    if write and expected_success:
        assert model.write(address, data)
    dut.PCLK.value = 0
    dut.PSEL.value = 0
    dut.PENABLE.value = 0
    dut.PWRITE.value = 0
    await Timer(1, unit="ns")
    assert waits == 2, f"expected two wait cycles, observed {waits}"
    return read_data, error


async def idle_cycles(dut, model, count):
    for _ in range(count):
        await cycle(dut, model)


@cocotb.test()
async def apb_reference_model_and_protocol_checks(dut):
    model = ApbReferenceModel()
    await reset(dut, model)
    assert value(dut.gpio_output_o) == 0
    assert value(dut.gpio_direction_o) == 0
    assert value(dut.uart_tx_o) == 1
    assert value(dut.irq_o) == 0

    rng = random.Random(0xA11CE)
    accesses = 0
    for address in (0x0000_0000, 0x0000_0004):
        for _ in range(12):
            data = rng.getrandbits(32)
            await transfer(dut, model, address, True, data)
            accesses += 1
            observed, error = await transfer(dut, model, address, False)
            assert error == 0 and observed == data
            accesses += 1
        if address == 0:
            assert value(dut.gpio_output_o) == model.gpio_data
        else:
            assert value(dut.gpio_direction_o) == model.gpio_direction

    gpio_input = 0x1C0F_FEE0
    dut.gpio_input_i.value = gpio_input
    await idle_cycles(dut, model, 3)
    observed, error = await transfer(
        dut, model, 0x0000_0008, False, gpio_input=gpio_input
    )
    assert error == 0 and observed == gpio_input

    _, error = await transfer(dut, model, 0x0000_0300, False)
    assert error == 1
    _, error = await transfer(dut, model, 0x0000_0001, True, 0xFFFF_FFFF)
    assert error == 1

    await transfer(dut, model, 0x0000_0204, True, 3)
    await transfer(dut, model, 0x0000_0208, True, 5)
    await idle_cycles(dut, model, 8)
    observed, error = await transfer(dut, model, 0x0000_020C, False)
    assert error == 0 and observed == int(model.timer_expired) == 1
    assert value(dut.irq_o) == 1
    await transfer(dut, model, 0x0000_020C, True, 1)
    assert value(dut.irq_o) == 0

    await transfer(dut, model, 0x0000_010C, True, 4)
    await transfer(dut, model, 0x0000_0108, True, 1)
    await transfer(dut, model, 0x0000_0100, True, 0xA6)
    assert value(dut.uart_tx_o) == 0
    for bit in range(8):
        await idle_cycles(dut, model, 4)
        assert value(dut.uart_tx_o) == ((0xA6 >> bit) & 1), (
            f"UART data bit {bit} mismatch"
        )
    await idle_cycles(dut, model, 4)
    assert value(dut.uart_tx_o) == 1
    await idle_cycles(dut, model, 4)
    assert value(dut.uart_busy_o) == 0

    await transfer(dut, model, 0x0000_0100, True, 0x55)
    _, error = await transfer(dut, model, 0x0000_0100, True, 0xFF)
    assert error == 1
    await idle_cycles(dut, model, 44)
    observed, error = await transfer(dut, model, 0x0000_0104, False)
    assert error == 0 and observed == 2

    results_dir = os.path.join("..", "results")
    os.makedirs(results_dir, exist_ok=True)
    with open(
        os.path.join(results_dir, "apb_coverage.json"), "w", encoding="utf-8"
    ) as coverage_file:
        json.dump(
            {
                "seed": 0xA11CE,
                "gpio_register_accesses": accesses,
                "wait_state_cycles_per_transfer": 2,
                "slaves_exercised": ["GPIO", "UART", "timer"],
                "errors_exercised": ["unmapped", "unaligned", "UART busy"],
            },
            coverage_file,
            indent=2,
            sort_keys=True,
        )
        coverage_file.write("\n")
