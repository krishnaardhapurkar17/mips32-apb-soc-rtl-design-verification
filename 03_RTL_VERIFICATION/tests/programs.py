import random


def encode_r(rs: int, rt: int, rd: int, funct: int) -> int:
    return (rs << 21) | (rt << 16) | (rd << 11) | funct


def encode_i(opcode: int, rs: int, rt: int, immediate: int) -> int:
    return (
        (opcode << 26)
        | (rs << 21)
        | (rt << 16)
        | (immediate & 0xFFFF)
    )


def encode_j(opcode: int, address: int) -> int:
    return (opcode << 26) | ((address >> 2) & 0x03FF_FFFF)


def directed_program() -> tuple[dict[int, int], int]:
    words = [
        encode_i(0x08, 0, 1, 10),
        encode_i(0x08, 0, 2, 3),
        encode_r(1, 2, 3, 0x20),
        encode_r(3, 2, 4, 0x22),
        encode_r(3, 1, 5, 0x24),
        encode_r(3, 2, 6, 0x25),
        encode_r(3, 2, 7, 0x26),
        encode_i(0x0C, 3, 8, 7),
        encode_i(0x0D, 8, 9, 0x0100),
        encode_i(0x08, 0, 20, 0x1000),
        encode_i(0x2B, 20, 3, 0),
        encode_i(0x23, 20, 10, 0),
        encode_r(10, 2, 11, 0x20),
        encode_r(10, 3, 12, 0x20),
        encode_i(0x04, 11, 6, 1),
        encode_i(0x05, 11, 6, 1),
        encode_i(0x08, 0, 15, 999),
        encode_i(0x08, 0, 13, 77),
        encode_i(0x04, 13, 13, 1),
        encode_i(0x08, 0, 14, 999),
        encode_i(0x08, 0, 14, 88),
    ]
    return {index * 4: instruction for index, instruction in enumerate(words)}, (len(words) - 1) * 4


def comprehensive_instruction_program() -> tuple[dict[int, int], int]:
    words = [
        encode_i(0x08, 0, 1, -1),
        encode_i(0x08, 0, 2, 2),
        encode_r(1, 2, 3, 0x21),
        encode_r(1, 2, 4, 0x23),
        encode_r(1, 2, 5, 0x27),
        encode_r(1, 2, 6, 0x2A),
        encode_r(0, 2, 7, 0x00),
        encode_r(0, 2, 8, 0x02),
        encode_r(0, 1, 9, 0x03),
        encode_i(0x0A, 1, 10, 0),
        encode_i(0x0E, 1, 11, 0x00FF),
        encode_j(0x03, 56),
        encode_j(0x02, 64),
        encode_j(0x02, 64),
        encode_i(0x08, 0, 12, 77),
        encode_r(31, 0, 0, 0x08),
        encode_i(0x08, 0, 13, 123),
        encode_r(13, 13, 14, 0x20),
        encode_i(0x04, 13, 14, 1),
        encode_i(0x08, 0, 15, 88),
    ]
    return {index * 4: instruction for index, instruction in enumerate(words)}, (len(words) - 1) * 4


def seeded_arithmetic_program(seed: int, operations: int = 24) -> tuple[dict[int, int], int]:
    rng = random.Random(seed)
    words = [
        encode_i(0x08, 0, register, rng.randint(-40, 40))
        for register in range(1, 9)
    ]
    r_functions = (0x20, 0x22, 0x24, 0x25, 0x26)
    i_opcodes = (0x08, 0x0C, 0x0D)
    for _ in range(operations):
        destination = rng.randint(1, 8)
        if rng.randrange(2):
            words.append(
                encode_r(
                    rng.randint(1, 8),
                    rng.randint(1, 8),
                    destination,
                    rng.choice(r_functions),
                )
            )
        else:
            opcode = rng.choice(i_opcodes)
            immediate = rng.randint(-128, 255)
            words.append(
                encode_i(opcode, rng.randint(1, 8), destination, immediate)
            )
    return {index * 4: instruction for index, instruction in enumerate(words)}, (len(words) - 1) * 4
