import json
import os
import random

import cocotb
from cocotb.triggers import Timer

from model.mips_reference import MipsReferenceModel
from tests.programs import (
    comprehensive_instruction_program,
    directed_program,
    seeded_arithmetic_program,
)

REGRESSION_RESULTS = {}


def signal_value(signal) -> int:
    return int(signal.value)


async def reset(dut) -> None:
    dut.PCLK.value = 0
    dut.PRESETn.value = 0
    dut.imem_instruction_i.value = 0
    dut.dmem_read_data_i.value = 0
    dut.dmem_ready_i.value = 1
    dut.dmem_error_i.value = 0
    for _ in range(3):
        await Timer(5, unit="ns")
        dut.PCLK.value = 1
        await Timer(5, unit="ns")
        dut.PCLK.value = 0
    dut.PRESETn.value = 1
    await Timer(1, unit="ns")


async def run_scoreboarded_program(
    dut,
    program: dict[int, int],
    final_pc: int,
    seed: int,
    maximum_wait: int,
) -> dict[str, int]:
    await reset(dut)
    model = MipsReferenceModel()
    memory: dict[int, int] = {}
    model_memory: dict[int, int] = {}
    wait_random = random.Random(seed)
    pending_request = None
    wait_remaining = 0
    transaction_count = 0
    wait_cycle_count = 0
    load_stall_count = 0
    branch_flush_count = 0
    retired_count = 0
    final_instruction_retired = False
    last_committed_pc = None
    last_request_completion = None

    for cycle in range(3000):
        dut.PCLK.value = 0
        await Timer(5, unit="ns")

        pc = signal_value(dut.imem_address_o)
        dut.imem_instruction_i.value = program.get(pc, 0)

        request_valid = signal_value(dut.dmem_valid_o)
        request = None
        if request_valid:
            request = (
                signal_value(dut.dmem_write_o),
                signal_value(dut.dmem_address_o),
                signal_value(dut.dmem_write_data_o),
            )
            if pending_request is not None and request != pending_request:
                raise AssertionError(
                    f"CPU changed data request while waiting: {pending_request} -> {request}"
                )
            if pending_request is None:
                transaction_count += 1
                wait_remaining = (
                    maximum_wait if transaction_count == 1
                    else wait_random.randint(0, maximum_wait)
                )
                pending_request = request

            if wait_remaining:
                dut.dmem_ready_i.value = 0
                dut.dmem_read_data_i.value = 0
                dut.dmem_error_i.value = 0
                wait_remaining -= 1
                wait_cycle_count += 1
            else:
                write, address, data = request
                aligned = (address & 3) == 0
                in_ram = 0x1000 <= address <= 0x1FFC
                dut.dmem_ready_i.value = 1
                dut.dmem_error_i.value = int(not aligned or not in_ram)
                dut.dmem_read_data_i.value = memory.get(address, 0)
                last_request_completion = (request, int(not aligned or not in_ram))
                if write and aligned and in_ram:
                    memory[address] = data
                pending_request = None
        else:
            pending_request = None
            dut.dmem_ready_i.value = 1
            dut.dmem_read_data_i.value = 0
            dut.dmem_error_i.value = 0

        if signal_value(dut.debug_load_stall_o):
            load_stall_count += 1
        if signal_value(dut.debug_branch_flush_o):
            branch_flush_count += 1

        if signal_value(dut.commit_valid_o):
            actual_pc = signal_value(dut.commit_pc_o)
            actual_instruction = signal_value(dut.commit_instruction_o)
            expected = model.step(program, model_memory)
            if actual_pc != expected.pc:
                raise AssertionError(
                    f"seed={seed} cycle={cycle}: commit PC "
                    f"expected 0x{expected.pc:08x}, got 0x{actual_pc:08x}"
                )
            if actual_instruction != expected.instruction:
                raise AssertionError(
                    f"seed={seed} PC=0x{actual_pc:08x}: instruction mismatch "
                    f"expected 0x{expected.instruction:08x}, got 0x{actual_instruction:08x}"
                )
            actual_gpr_write = signal_value(dut.commit_register_write_o)
            if actual_gpr_write != int(expected.register_write):
                raise AssertionError(
                    f"seed={seed} PC=0x{actual_pc:08x}: register-write mismatch"
                )
            actual_register = signal_value(dut.commit_register_o)
            if expected.register_write and actual_register != expected.register:
                raise AssertionError(
                    f"seed={seed} PC=0x{actual_pc:08x}: destination mismatch"
                )
            if expected.register_write:
                actual_data = signal_value(dut.commit_register_data_o)
                if actual_data != expected.register_data:
                    raise AssertionError(
                        f"seed={seed} PC=0x{actual_pc:08x}: register data mismatch; "
                        f"r{expected.register} expected 0x{expected.register_data:08x}, "
                        f"got 0x{actual_data:08x}"
                    )

            actual_memory_write = signal_value(dut.commit_memory_write_o)
            if actual_memory_write != int(expected.memory_write):
                raise AssertionError(
                    f"seed={seed} PC=0x{actual_pc:08x}: memory-write mismatch"
                )
            if expected.memory_write:
                if signal_value(dut.commit_memory_address_o) != expected.memory_address:
                    raise AssertionError(
                        f"seed={seed} PC=0x{actual_pc:08x}: store address mismatch"
                    )
                if signal_value(dut.commit_memory_data_o) != expected.memory_data:
                    raise AssertionError(
                        f"seed={seed} PC=0x{actual_pc:08x}: store data mismatch"
                    )

            retired_count += 1
            last_committed_pc = actual_pc
            final_instruction_retired = actual_pc == final_pc

        dut.PCLK.value = 1
        await Timer(5, unit="ns")
        if final_instruction_retired:
            break
    else:
        raise AssertionError(
            f"seed={seed}: program did not retire PC 0x{final_pc:08x}; "
            f"last commit PC={last_committed_pc!r}, model PC=0x{model.pc:08x}, "
            f"fetch=0x{signal_value(dut.imem_address_o):08x}, "
            f"dmem_valid={signal_value(dut.dmem_valid_o)}, "
            f"dmem_address=0x{signal_value(dut.dmem_address_o):08x}, "
            f"dmem_ready={signal_value(dut.dmem_ready_i)}, "
            f"dmem_error={signal_value(dut.dmem_error_i)}, "
            f"halted={signal_value(dut.halted_o)}, "
            f"exception={signal_value(dut.exception_code_o)}, "
            f"last_request={last_request_completion!r}"
        )

    if memory != model_memory:
        raise AssertionError(f"seed={seed}: external/reference memory mismatch")

    return {
        "seed": seed,
        "retired": retired_count,
        "data_transactions": transaction_count,
        "data_wait_cycles": wait_cycle_count,
        "load_use_stalls": load_stall_count,
        "branch_flushes": branch_flush_count,
        **model.coverage,
    }


@cocotb.test()
async def directed_architectural_scoreboard(dut):
    program, final_pc = directed_program()
    result = await run_scoreboarded_program(
        dut, program, final_pc, seed=0xC0FFEE, maximum_wait=3
    )
    REGRESSION_RESULTS["directed"] = result
    assert result["load_use_stalls"] > 0
    assert result["branch_flushes"] > 0
    assert result["data_wait_cycles"] > 0
    assert result["ADD"] > 0 and result["LW"] == 1 and result["SW"] == 1
    dut._log.info("Directed scoreboard summary: %s", result)


@cocotb.test()
async def seeded_arithmetic_scoreboard(dut):
    results = []
    for seed in (0x1234, 0x5EED, 0xC0FFEE):
        program, final_pc = seeded_arithmetic_program(seed)
        result = await run_scoreboarded_program(
            dut, program, final_pc, seed=seed, maximum_wait=0
        )
        results.append(result)
    result_path = os.path.join("..", "results", "cpu_coverage.json")
    os.makedirs(os.path.dirname(result_path), exist_ok=True)
    with open(result_path, "w", encoding="utf-8") as coverage_file:
        json.dump(
            {"directed": REGRESSION_RESULTS.get("directed"), "seeded": results},
            coverage_file,
            indent=2,
            sort_keys=True,
        )
        coverage_file.write("\n")
    dut._log.info("Seeded scoreboard summaries: %s", results)


@cocotb.test()
async def comprehensive_instruction_scoreboard(dut):
    program, final_pc = comprehensive_instruction_program()
    result = await run_scoreboarded_program(
        dut, program, final_pc, seed=0xC0DE, maximum_wait=2
    )
    assert result["ADDU"] == 1
    assert result["SUBU"] == 1
    assert result["NOR"] == 1
    assert result["SLT"] == 1
    assert result["SLL"] == 1
    assert result["SRL"] == 1
    assert result["SRA"] == 1
    assert result["SLTI"] == 1
    assert result["XORI"] == 1
    assert result["JAL"] == 1
    assert result["JR"] == 1
