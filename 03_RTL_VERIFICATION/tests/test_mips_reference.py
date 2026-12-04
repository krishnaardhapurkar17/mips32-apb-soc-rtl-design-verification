import pytest

from model.mips_reference import MipsReferenceModel
from tests.programs import (
    comprehensive_instruction_program,
    directed_program,
    encode_i,
    encode_r,
)


def test_reference_model_program_results():
    program, final_pc = directed_program()
    model = MipsReferenceModel()
    memory = {}
    commits = []
    while True:
        commit = model.step(program, memory)
        commits.append(commit)
        if commit.pc == final_pc:
            break

    assert model.registers[0] == 0
    assert model.registers[3] == 13
    assert model.registers[10] == 13
    assert model.registers[11] == 16
    assert model.registers[13] == 77
    assert model.registers[14] == 88
    assert model.registers[15] == 0
    assert memory[0x1000] == 13
    assert model.coverage["BEQ_NOT_TAKEN"] == 1
    assert model.coverage["BNE_TAKEN"] == 1


def test_reference_model_rejects_overflow_and_unknown_instruction():
    model = MipsReferenceModel()
    model.registers[1] = 0x7FFF_FFFF
    with pytest.raises(OverflowError):
        model.step({0: encode_i(0x08, 1, 1, 1)}, {})

    with pytest.raises(AssertionError, match="unsupported instruction"):
        MipsReferenceModel().step({0: 0xFC00_0000}, {})


def test_reference_model_checks_unaligned_access():
    program = {0: encode_i(0x23, 0, 1, 1)}
    with pytest.raises(ValueError, match="unaligned"):
        MipsReferenceModel().step(program, {})


def test_reference_model_add_sub_encodings_are_independent():
    program = {
        0: encode_i(0x08, 0, 1, 21),
        4: encode_i(0x08, 0, 2, 4),
        8: encode_r(1, 2, 3, 0x20),
        12: encode_r(3, 2, 4, 0x22),
    }
    model = MipsReferenceModel()
    for _ in range(4):
        model.step(program, {})
    assert model.registers[3:5] == [25, 21]


def test_comprehensive_instruction_reference_model():
    program, final_pc = comprehensive_instruction_program()
    model = MipsReferenceModel()
    memory = {}
    for _ in range(40):
        commit = model.step(program, memory)
        if commit.pc == final_pc:
            break
    else:
        pytest.fail("comprehensive program did not reach final PC")

    for name in (
        "ADDU", "SUBU", "NOR", "SLT", "SLL", "SRL", "SRA",
        "SLTI", "XORI", "J", "JAL", "JR",
    ):
        assert model.coverage[name] > 0
