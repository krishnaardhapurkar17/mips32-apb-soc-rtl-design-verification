from collections import Counter
from dataclasses import dataclass

MASK32 = 0xFFFF_FFFF


def signed32(value: int) -> int:
    value &= MASK32
    return value - (1 << 32) if value & (1 << 31) else value


def sign_extend16(value: int) -> int:
    value &= 0xFFFF
    return value - 0x1_0000 if value & 0x8000 else value


@dataclass(frozen=True)
class Commit:
    pc: int
    instruction: int
    register_write: bool = False
    register: int = 0
    register_data: int = 0
    memory_write: bool = False
    memory_address: int = 0
    memory_data: int = 0


class MipsReferenceModel:
    """Architectural step model; intentionally independent of pipeline timing."""

    def __init__(self) -> None:
        self.pc = 0
        self.registers = [0] * 32
        self.coverage: Counter[str] = Counter()

    def step(self, program: dict[int, int], memory: dict[int, int]) -> Commit:
        pc = self.pc
        instruction = program.get(pc, 0) & MASK32
        opcode = (instruction >> 26) & 0x3F
        rs = (instruction >> 21) & 0x1F
        rt = (instruction >> 16) & 0x1F
        rd = (instruction >> 11) & 0x1F
        funct = instruction & 0x3F
        immediate = instruction & 0xFFFF
        a = self.registers[rs]
        b = self.registers[rt]
        signed_a = signed32(a)
        signed_b = signed32(b)
        next_pc = (pc + 4) & MASK32
        write_register = False
        destination = 0
        result = 0
        write_memory = False
        memory_address = 0
        memory_data = 0

        if instruction == 0:
            self.coverage["NOP"] += 1
        elif opcode == 0:
            operations = {
                0x20: ("ADD", signed_a + signed_b, True),
                0x21: ("ADDU", (a + b) & MASK32, False),
                0x22: ("SUB", signed_a - signed_b, True),
                0x23: ("SUBU", (a - b) & MASK32, False),
                0x24: ("AND", a & b, False),
                0x25: ("OR", a | b, False),
                0x26: ("XOR", a ^ b, False),
                0x27: ("NOR", ~(a | b) & MASK32, False),
                0x2A: ("SLT", int(signed_a < signed_b), False),
            }
            if funct in (0x00, 0x02, 0x03):
                shamt = (instruction >> 6) & 0x1F
                name = {0x00: "SLL", 0x02: "SRL", 0x03: "SRA"}[funct]
                if funct == 0x00:
                    result = (b << shamt) & MASK32
                elif funct == 0x02:
                    result = (b >> shamt) & MASK32
                else:
                    result = (signed_b >> shamt) & MASK32
                destination = rd
                write_register = True
                self.coverage[name] += 1
            elif funct == 0x08:
                next_pc = a
                self.coverage["JR"] += 1
            else:
                if funct not in operations:
                    raise AssertionError(
                        f"unsupported instruction 0x{instruction:08x} at 0x{pc:08x}"
                    )
                name, raw_result, check_overflow = operations[funct]
                result = raw_result & MASK32
                if check_overflow and not -(1 << 31) <= raw_result < (1 << 31):
                    raise OverflowError(f"{name} overflow at 0x{pc:08x}")
                destination = rd
                write_register = True
                self.coverage[name] += 1
        elif opcode == 0x08:
            raw_result = signed_a + sign_extend16(immediate)
            result = raw_result & MASK32
            if not -(1 << 31) <= raw_result < (1 << 31):
                raise OverflowError(f"ADDI overflow at 0x{pc:08x}")
            destination = rt
            write_register = True
            self.coverage["ADDI"] += 1
        elif opcode == 0x0C:
            result = a & immediate
            destination = rt
            write_register = True
            self.coverage["ANDI"] += 1
        elif opcode == 0x0D:
            result = a | immediate
            destination = rt
            write_register = True
            self.coverage["ORI"] += 1
        elif opcode == 0x0A:
            result = int(signed_a < sign_extend16(immediate))
            destination = rt
            write_register = True
            self.coverage["SLTI"] += 1
        elif opcode == 0x0E:
            result = a ^ immediate
            destination = rt
            write_register = True
            self.coverage["XORI"] += 1
        elif opcode in (0x23, 0x2B):
            memory_address = (a + sign_extend16(immediate)) & MASK32
            if memory_address & 0x3:
                raise ValueError(f"unaligned access at 0x{pc:08x}")
            if not 0x1000 <= memory_address <= 0x1FFC:
                raise ValueError(f"data address outside reference RAM: 0x{memory_address:08x}")
            if opcode == 0x23:
                result = memory.get(memory_address, 0) & MASK32
                destination = rt
                write_register = True
                self.coverage["LW"] += 1
            else:
                write_memory = True
                memory_data = b
                memory[memory_address] = b
                self.coverage["SW"] += 1
        elif opcode in (0x04, 0x05):
            equal = a == b
            taken = equal if opcode == 0x04 else not equal
            name = "BEQ" if opcode == 0x04 else "BNE"
            self.coverage[f"{name}_{'TAKEN' if taken else 'NOT_TAKEN'}"] += 1
            if taken:
                next_pc = (pc + 4 + (sign_extend16(immediate) << 2)) & MASK32
        elif opcode in (0x02, 0x03):
            next_pc = (((pc + 4) & 0xF000_0000) |
                       ((instruction & 0x03FF_FFFF) << 2)) & MASK32
            name = "J" if opcode == 0x02 else "JAL"
            self.coverage[name] += 1
            if opcode == 0x03:
                destination = 31
                write_register = True
                result = (pc + 8) & MASK32
        else:
            raise AssertionError(
                f"unsupported instruction 0x{instruction:08x} at 0x{pc:08x}"
            )

        if write_register and destination != 0:
            self.registers[destination] = result
        self.registers[0] = 0
        self.pc = next_pc
        return Commit(
            pc=pc,
            instruction=instruction,
            register_write=write_register and destination != 0,
            register=destination,
            register_data=result,
            memory_write=write_memory,
            memory_address=memory_address,
            memory_data=memory_data,
        )
