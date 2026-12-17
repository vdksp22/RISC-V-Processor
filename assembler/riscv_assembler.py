import re
# RISC-V Assembler
# Phase 5 - Register Mapping

REGISTER_MAP = {
    "zero": 0,
    "ra": 1,
    "sp": 2,
    "gp": 3,
    "tp": 4,
    "t0": 5,
    "t1": 6,
    "t2": 7,
    "s0": 8,
    "fp": 8,
    "s1": 9,
    "a0": 10,
    "a1": 11,
    "a2": 12,
    "a3": 13,
    "a4": 14,
    "a5": 15,
    "a6": 16,
    "a7": 17,
    "s2": 18,
    "s3": 19,
    "s4": 20,
    "s5": 21,
    "s6": 22,
    "s7": 23,
    "s8": 24,
    "s9": 25,
    "s10": 26,
    "s11": 27,
    "t3": 28,
    "t4": 29,
    "t5": 30,
    "t6": 31
}


def get_register_number(register):
    register = register.strip().lower()

    if register in REGISTER_MAP:
        return REGISTER_MAP[register]

    if register.startswith("x"):
        try:
            number = int(register[1:])
            if 0 <= number <= 31:
                return number
        except ValueError:
            pass

    raise ValueError(f"Invalid RISC-V register: {register}")


# R-type instruction encoding

R_TYPE_INSTRUCTIONS = {
    "add":  (0b000, 0b0000000),
    "sub":  (0b000, 0b0100000),
    "sll":  (0b001, 0b0000000),
    "slt":  (0b010, 0b0000000),
    "sltu": (0b011, 0b0000000),
    "xor":  (0b100, 0b0000000),
    "srl":  (0b101, 0b0000000),
    "sra":  (0b101, 0b0100000),
    "or":   (0b110, 0b0000000),
    "and":  (0b111, 0b0000000)
}


def encode_r_type(instruction, rd, rs1, rs2):
    instruction = instruction.lower()

    if instruction not in R_TYPE_INSTRUCTIONS:
        raise ValueError(f"Unsupported R-type instruction: {instruction}")

    rd = get_register_number(rd)
    rs1 = get_register_number(rs1)
    rs2 = get_register_number(rs2)

    funct3, funct7 = R_TYPE_INSTRUCTIONS[instruction]

    opcode = 0b0110011

    machine_code = (
        (funct7 << 25) |
        (rs2 << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (rd << 7) |
        opcode
    )

    return machine_code


# I-type arithmetic instruction encoding

I_TYPE_INSTRUCTIONS = {
    "addi": (0b000, 0b0010011),
    "slti": (0b010, 0b0010011),
    "sltiu": (0b011, 0b0010011),
    "xori": (0b100, 0b0010011),
    "ori":  (0b110, 0b0010011),
    "andi": (0b111, 0b0010011)
}


def encode_i_type(instruction, rd, rs1, immediate):
    instruction = instruction.lower()

    if instruction not in I_TYPE_INSTRUCTIONS:
        raise ValueError(f"Unsupported I-type instruction: {instruction}")

    rd = get_register_number(rd)
    rs1 = get_register_number(rs1)

    if not -2048 <= immediate <= 2047:
        raise ValueError("I-type immediate must be between -2048 and 2047")

    funct3, opcode = I_TYPE_INSTRUCTIONS[instruction]

    imm = immediate & 0xFFF

    machine_code = (
        (imm << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (rd << 7) |
        opcode
    )

    return machine_code


# S-type store instruction encoding

S_TYPE_INSTRUCTIONS = {
    "sb": (0b000, 0b0100011),
    "sh": (0b001, 0b0100011),
    "sw": (0b010, 0b0100011)
}


def encode_s_type(instruction, rs2, immediate, rs1):
    instruction = instruction.lower()

    if instruction not in S_TYPE_INSTRUCTIONS:
        raise ValueError(f"Unsupported S-type instruction: {instruction}")

    rs1 = get_register_number(rs1)
    rs2 = get_register_number(rs2)

    if not -2048 <= immediate <= 2047:
        raise ValueError("S-type immediate must be between -2048 and 2047")

    funct3, opcode = S_TYPE_INSTRUCTIONS[instruction]

    imm = immediate & 0xFFF

    imm_11_5 = (imm >> 5) & 0x7F
    imm_4_0 = imm & 0x1F

    machine_code = (
        (imm_11_5 << 25) |
        (rs2 << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (imm_4_0 << 7) |
        opcode
    )

    return machine_code


U_TYPE_INSTRUCTIONS = {
    "lui": 0b0110111,
    "auipc": 0b0010111
}

def encode_u_type(instruction, rd, immediate):
    instruction = instruction.lower()

    if instruction not in U_TYPE_INSTRUCTIONS:
        raise ValueError(f"Unsupported U-type instruction: {instruction}")

    rd = get_register_number(rd)

    if not -524288 <= immediate <= 1048575:
        raise ValueError("U-type immediate must fit in 20 bits")

    imm = immediate & 0xFFFFF
    opcode = U_TYPE_INSTRUCTIONS[instruction]

    machine_code = (
        (imm << 12) |
        (rd << 7) |
        opcode
    )

    return machine_code

LOAD_INSTRUCTIONS = {
    "lb":  0b000,
    "lh":  0b001,
    "lw":  0b010,
    "lbu": 0b100,
    "lhu": 0b101
}

def encode_load(instruction, rd, immediate, rs1):
    instruction = instruction.lower()

    if instruction not in LOAD_INSTRUCTIONS:
        raise ValueError(f"Unsupported load instruction: {instruction}")

    rd = get_register_number(rd)
    rs1 = get_register_number(rs1)

    if not -2048 <= immediate <= 2047:
        raise ValueError("Load immediate must be between -2048 and 2047")

    funct3 = LOAD_INSTRUCTIONS[instruction]
    opcode = 0b0000011
    imm = immediate & 0xFFF

    machine_code = (
        (imm << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (rd << 7) |
        opcode
    )

    return machine_code


SHIFT_INSTRUCTIONS = {
    "slli": (0b001, 0b0000000),
    "srli": (0b101, 0b0000000),
    "srai": (0b101, 0b0100000)
}

def encode_shift_type(instruction, rd, rs1, shamt):
    instruction = instruction.lower()

    if instruction not in SHIFT_INSTRUCTIONS:
        raise ValueError(f"Unsupported shift instruction: {instruction}")

    rd = get_register_number(rd)
    rs1 = get_register_number(rs1)

    if not 0 <= shamt <= 31:
        raise ValueError("Shift amount must be between 0 and 31")

    funct3, funct7 = SHIFT_INSTRUCTIONS[instruction]
    opcode = 0b0010011

    machine_code = (
        (funct7 << 25) |
        (shamt << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (rd << 7) |
        opcode
    )

    return machine_code


B_TYPE_INSTRUCTIONS = {
    "beq":  (0b000, 0b1100011),
    "bne":  (0b001, 0b1100011),
    "blt":  (0b100, 0b1100011),
    "bge":  (0b101, 0b1100011),
    "bltu": (0b110, 0b1100011),
    "bgeu": (0b111, 0b1100011)
}

def encode_b_type(instruction, rs1, rs2, immediate):
    instruction = instruction.lower()

    if instruction not in B_TYPE_INSTRUCTIONS:
        raise ValueError(f"Unsupported branch instruction: {instruction}")

    rs1 = get_register_number(rs1)
    rs2 = get_register_number(rs2)

    if not -4096 <= immediate <= 4094:
        raise ValueError("Branch offset must be between -4096 and 4094")

    if immediate % 2 != 0:
        raise ValueError("Branch offset must be even")

    funct3, opcode = B_TYPE_INSTRUCTIONS[instruction]
    imm = immediate & 0x1FFF

    imm_12 = (imm >> 12) & 0x1
    imm_10_5 = (imm >> 5) & 0x3F
    imm_4_1 = (imm >> 1) & 0xF
    imm_11 = (imm >> 11) & 0x1

    machine_code = (
        (imm_12 << 31) |
        (imm_10_5 << 25) |
        (rs2 << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (imm_4_1 << 8) |
        (imm_11 << 7) |
        opcode
    )

    return machine_code


def encode_j_type(rd, immediate):
    rd = get_register_number(rd)

    if not -1048576 <= immediate <= 1048574:
        raise ValueError("JAL offset must be between -1048576 and 1048574")

    if immediate % 2 != 0:
        raise ValueError("JAL offset must be even")

    opcode = 0b1101111
    imm = immediate & 0x1FFFFF

    imm_20 = (imm >> 20) & 0x1
    imm_10_1 = (imm >> 1) & 0x3FF
    imm_11 = (imm >> 11) & 0x1
    imm_19_12 = (imm >> 12) & 0xFF

    machine_code = (
        (imm_20 << 31) |
        (imm_10_1 << 21) |
        (imm_11 << 20) |
        (imm_19_12 << 12) |
        (rd << 7) |
        opcode
    )

    return machine_code


def parse_memory_operand(operand):
    match = re.fullmatch(r"\s*(-?\d+)\s*\(\s*([^)]+)\s*\)\s*", operand)

    if not match:
        raise ValueError(f"Invalid memory operand: {operand}")

    immediate = int(match.group(1))
    base_register = match.group(2).strip()

    return immediate, base_register


def encode_jalr(rd, immediate, rs1):
    rd = get_register_number(rd)
    rs1 = get_register_number(rs1)

    if not -2048 <= immediate <= 2047:
        raise ValueError("JALR immediate must be between -2048 and 2047")

    imm = immediate & 0xFFF

    machine_code = (
        (imm << 20) |
        (rs1 << 15) |
        (0b000 << 12) |
        (rd << 7) |
        0b1100111
    )

    return machine_code


def parse_instruction(line):
    line = line.split("#", 1)[0].strip()

    if not line:
        return None

    parts = line.replace(",", " ").split()

    instruction = parts[0].lower()
    operands = parts[1:]

    # R-type instructions
    if instruction in R_TYPE_INSTRUCTIONS:
        if len(operands) != 3:
            raise ValueError("R-type requires 3 operands")

        return encode_r_type(instruction, *operands)

    # I-type arithmetic instructions
    if instruction in I_TYPE_INSTRUCTIONS:
        if len(operands) != 3:
            raise ValueError("I-type requires 3 operands")

        return encode_i_type(
            instruction,
            operands[0],
            operands[1],
            int(operands[2], 0)
        )

    # Shift-immediate instructions
    if instruction in SHIFT_INSTRUCTIONS:
        if len(operands) != 3:
            raise ValueError("Shift instruction requires 3 operands")

        return encode_shift_type(
            instruction,
            operands[0],
            operands[1],
            int(operands[2], 0)
        )

    # Load instructions
    if instruction in LOAD_INSTRUCTIONS:
        if len(operands) != 2:
            raise ValueError("Load instruction requires 2 operands")

        immediate, rs1 = parse_memory_operand(operands[1])

        return encode_load(
            instruction,
            operands[0],
            immediate,
            rs1
        )

    # Store instructions
    if instruction in S_TYPE_INSTRUCTIONS:
        if len(operands) != 2:
            raise ValueError("Store instruction requires 2 operands")

        immediate, rs1 = parse_memory_operand(operands[1])

        return encode_s_type(
            instruction,
            operands[0],
            immediate,
            rs1
        )

    # U-type instructions
    if instruction in U_TYPE_INSTRUCTIONS:
        if len(operands) != 2:
            raise ValueError("U-type requires 2 operands")

        return encode_u_type(
            instruction,
            operands[0],
            int(operands[1], 0)
        )

    # B-type branch instructions
    if instruction in B_TYPE_INSTRUCTIONS:
        if len(operands) != 3:
            raise ValueError("Branch instruction requires 3 operands")

        return encode_b_type(
            instruction,
            operands[0],
            operands[1],
            int(operands[2], 0)
        )

    # JAL instruction
    if instruction == "jal":
        if len(operands) != 2:
            raise ValueError("JAL requires 2 operands")

        return encode_j_type(
            operands[0],
            int(operands[1], 0)
        )

    # JALR instruction
    if instruction == "jalr":
        if len(operands) != 2:
            raise ValueError("JALR requires 2 operands")

        immediate, rs1 = parse_memory_operand(operands[1])

        return encode_jalr(
            operands[0],
            immediate,
            rs1
        )

    raise ValueError(f"Unsupported instruction: {instruction}")


def assemble_lines(lines):
    labels = {}
    instructions = []
    pc = 0

    # PASS 1: Find labels and instruction addresses
    for line_number, line in enumerate(lines, start=1):
        line = line.split("#", 1)[0].strip()

        if not line:
            continue

        # Check whether the line contains a label
        match = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):", line)

        if match:
            label = match.group(1)

            if label in labels:
                raise ValueError(f"Duplicate label: {label}")

            labels[label] = pc
            line = line[match.end():].strip()

        # A label-only line does not contain an instruction
        if not line:
            continue

        instructions.append((pc, line, line_number))
        pc += 4

    machine_codes = []

    # PASS 2: Resolve labels and encode instructions
    for pc, line, line_number in instructions:
        parts = line.replace(",", " ").split()

        instruction = parts[0].lower()

        # Resolve branch labels
        if instruction in B_TYPE_INSTRUCTIONS:
            if len(parts) != 4:
                raise ValueError(
                    f"Invalid branch at line {line_number}"
                )

            target = parts[3]

            if target in labels:
                offset = labels[target] - pc
                line = (
                    f"{parts[0]} {parts[1]}, "
                    f"{parts[2]}, {offset}"
                )

            elif not re.fullmatch(r"-?(0[xX][0-9a-fA-F]+|\d+)", target):
                raise ValueError(f"Unknown label: {target}")

        # Resolve JAL labels
        elif instruction == "jal":
            if len(parts) != 3:
                raise ValueError(
                    f"Invalid JAL at line {line_number}"
                )

            target = parts[2]

            if target in labels:
                offset = labels[target] - pc
                line = f"{parts[0]} {parts[1]}, {offset}"

            elif not re.fullmatch(r"-?(0[xX][0-9a-fA-F]+|\d+)", target):
                raise ValueError(f"Unknown label: {target}")

        try:
            machine_code = parse_instruction(line)
        except (ValueError, IndexError) as error:
            raise ValueError(
                f"Error at line {line_number}: {error}"
            ) from error

        machine_codes.append(machine_code)

    return machine_codes, labels


def assemble_file(input_path, output_path):
    with open(input_path, "r", encoding="utf-8") as source:
        lines = source.readlines()

    machine_codes, labels = assemble_lines(lines)

    with open(output_path, "w", encoding="utf-8") as output:
        for code in machine_codes:
            output.write(f"{code:08X}\n")

    return machine_codes, labels

if __name__ == "__main__":
    print("RISC-V Register Mapping Test")

    test_registers = ["zero", "ra", "sp", "t0", "a0", "s1", "x5", "x31"]

    for register in test_registers:
        print(f"{register} -> x{get_register_number(register)}")

    print("\nR-type Instruction Encoding Test")

    r_tests = [
        ("add", "x5", "x1", "x2"),
        ("sub", "x6", "x1", "x2"),
        ("and", "x7", "x3", "x4"),
        ("or", "x8", "x3", "x4"),
        ("xor", "x9", "x3", "x4")
    ]

    for instruction, rd, rs1, rs2 in r_tests:
        code = encode_r_type(instruction, rd, rs1, rs2)
        print(f"{instruction} {rd}, {rs1}, {rs2} -> 0x{code:08X}")

    print("\nI-type Instruction Encoding Test")

    i_tests = [
        ("addi", "x5", "x1", 10),
        ("andi", "x6", "x2", 15),
        ("ori", "x7", "x3", 20),
        ("xori", "x8", "x4", 5),
        ("addi", "x9", "x1", -1)
    ]

    for instruction, rd, rs1, immediate in i_tests:
        code = encode_i_type(instruction, rd, rs1, immediate)
        print(f"{instruction} {rd}, {rs1}, {immediate} -> 0x{code:08X}")

    print("\nS-type Instruction Encoding Test")

    s_tests = [
        ("sw", "x5", 8, "x2"),
        ("sb", "x6", -4, "x3"),
        ("sh", "x7", 12, "x4")
    ]

    for instruction, rs2, immediate, rs1 in s_tests:
        code = encode_s_type(instruction, rs2, immediate, rs1)
        print(
            f"{instruction} {rs2}, {immediate}({rs1})"
            f" -> 0x{code:08X}"
        )
    
    print("\nU-type Instruction Encoding Test")

    u_tests = [
        ("lui", "x5", 0x12345),
        ("auipc", "x6", 0xABCDE),
        ("lui", "x7", -1)
    ]   

    for instruction, rd, immediate in u_tests:
        code = encode_u_type(instruction, rd, immediate)
        print(
            f"{instruction} {rd}, {immediate}"
            f" -> 0x{code:08X}"
        )

    
    print("\nLoad Instruction Encoding Test")

    load_tests = [
        ("lw", "x5", 0, "x2"),
        ("lb", "x6", 4, "x3"),
        ("lh", "x7", -2, "x4"),
        ("lbu", "x8", 8, "x5"),
        ("lhu", "x9", 12, "x6")
    ]

    for instruction, rd, immediate, rs1 in load_tests:
        code = encode_load(instruction, rd, immediate, rs1)
        print(
            f"{instruction} {rd}, {immediate}({rs1})"
            f" -> 0x{code:08X}"
        )

    
    print("\nShift-immediate Instruction Encoding Test")

    shift_tests = [
        ("slli", "x5", "x1", 3),
        ("srli", "x6", "x2", 4),
        ("srai", "x7", "x3", 7)
    ]

    for instruction, rd, rs1, shamt in shift_tests:
        code = encode_shift_type(instruction, rd, rs1, shamt)
        print(
            f"{instruction} {rd}, {rs1}, {shamt}"
            f" -> 0x{code:08X}"
        )

    print("\nB-type Branch Instruction Encoding Test")

    branch_tests = [
        ("beq", "x1", "x2", 16),
        ("bne", "x3", "x4", -4),
        ("blt", "x5", "x6", 32),
        ("bge", "x7", "x8", 8),
        ("bltu", "x9", "x10", 20),
        ("bgeu", "x11", "x12", -16)
    ]

    for instruction, rs1, rs2, immediate in branch_tests:
        code = encode_b_type(instruction, rs1, rs2, immediate)
        print(
            f"{instruction} {rs1}, {rs2}, {immediate}"
            f" -> 0x{code:08X}"
        )

    print("\nJ-type Instruction Encoding Test")

    jump_tests = [
        ("x1", 16),
        ("x5", -4),
        ("x10", 2048),
        ("x0", 0)
    ]

    for rd, immediate in jump_tests:
        code = encode_j_type(rd, immediate)
        print(
            f"jal {rd}, {immediate}"
            f" -> 0x{code:08X}"
        )


    print("\nAssembly Parser Test")

    assembly_tests = [
        "addi x5, x1, 10",
        "add x6, x5, x2",
        "sw x6, 8(x2)",
        "lw x7, 8(x2)",
        "lui x8, 0x12345",
        "beq x1, x2, 16",
        "jal x1, 16",
        "jalr x5, 0(x1)"
    ]

    for line in assembly_tests:
        code = parse_instruction(line)

        print(f"{line:<25} -> 0x{code:08X}")


    print("\nTwo-Pass Assembler Label Test")

    label_program = [
        "addi x5, x0, 3",
        "loop:",
        "addi x5, x5, -1",
        "bne x5, x0, loop",
        "beq x5, x0, done",
        "jal x0, done",
        "done:",
        "addi x6, x0, 1"
    ]

    machine_codes, labels = assemble_lines(label_program)

    print("\nLabel Addresses:")

    for label, address in labels.items():
        print(f"{label} -> {address}")

    print("\nAssembled Machine Code:")

    for index, code in enumerate(machine_codes):
        print(f"Address {index * 4:04X}: 0x{code:08X}")


    print("\nMachine Code File Generation Test")

    codes, labels = assemble_file(
        "programs/label_test.asm",
        "programs/label_test.hex"
    )

    print("Assembly completed successfully.")
    print(f"Instructions generated: {len(codes)}")
    print("Output file: programs/label_test.hex")
