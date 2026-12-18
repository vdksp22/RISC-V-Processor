#include "reference_model.hpp"

RiscVReferenceModel::RiscVReferenceModel() {
    reset();
}

void RiscVReferenceModel::reset() {

    registers.fill(0);
    memory.fill(0);

    pc = 0;
}

uint32_t RiscVReferenceModel::read_register(uint8_t index) const {

    if (index == 0 || index >= REGISTER_COUNT) {
        return 0;
    }

    return registers[index];
}

void RiscVReferenceModel::write_register(uint8_t index, uint32_t value) {

    if (index == 0 || index >= REGISTER_COUNT) {
        return;
    }

    registers[index] = value;
}

DecodedInstruction RiscVReferenceModel::decode_instruction(
    uint32_t instruction) const {

    DecodedInstruction decoded{};

    decoded.opcode = instruction & 0x7F;
    decoded.rd     = (instruction >> 7) & 0x1F;
    decoded.funct3 = (instruction >> 12) & 0x07;
    decoded.rs1    = (instruction >> 15) & 0x1F;
    decoded.rs2    = (instruction >> 20) & 0x1F;
    decoded.funct7 = (instruction >> 25) & 0x7F;

    return decoded;
}

uint32_t RiscVReferenceModel::generate_immediate(
    uint32_t instruction) const {

    uint32_t opcode = instruction & 0x7F;
    uint32_t imm = 0;

    switch (opcode) {

        // I-type
        case 0x13:
        case 0x03:
        case 0x67:
            imm = (instruction >> 20) & 0xFFF;

            if (imm & 0x800)
                imm |= 0xFFFFF000;

            break;

        // S-type
        case 0x23:
            imm = ((instruction >> 25) << 5) |
                  ((instruction >> 7) & 0x1F);

            if (imm & 0x800)
                imm |= 0xFFFFF000;

            break;

        // B-type
        case 0x63:
            imm = (((instruction >> 31) & 0x1) << 12) |
                  (((instruction >> 7) & 0x1) << 11) |
                  (((instruction >> 25) & 0x3F) << 5) |
                  (((instruction >> 8) & 0xF) << 1);

            if (imm & 0x1000)
                imm |= 0xFFFFE000;

            break;

        // U-type
        case 0x37:
        case 0x17:
            imm = instruction & 0xFFFFF000;
            break;

        // J-type
        case 0x6F:
            imm = (((instruction >> 31) & 0x1) << 20) |
                  (((instruction >> 12) & 0xFF) << 12) |
                  (((instruction >> 20) & 0x1) << 11) |
                  (((instruction >> 21) & 0x3FF) << 1);

            if (imm & 0x100000)
                imm |= 0xFFE00000;

            break;

        default:
            imm = 0;
            break;
    }

    return imm;
}

uint32_t RiscVReferenceModel::execute_alu(
    uint32_t operand_a,
    uint32_t operand_b,
    uint8_t alu_control) const {

    uint32_t shift_amount = operand_b & 0x1F;

    switch (alu_control) {

        case 0b0000: // ADD
            return operand_a + operand_b;

        case 0b0001: // SUB
            return operand_a - operand_b;

        case 0b0010: // AND
            return operand_a & operand_b;

        case 0b0011: // OR
            return operand_a | operand_b;

        case 0b0100: // XOR
            return operand_a ^ operand_b;

        case 0b0101: // SLL
            return operand_a << shift_amount;

        case 0b0110: // SRL
            return operand_a >> shift_amount;

        case 0b0111: // SRA
            return static_cast<uint32_t>(
                static_cast<int32_t>(operand_a) >> shift_amount
            );

        case 0b1000: // SLT - signed comparison
            return static_cast<int32_t>(operand_a) <
                   static_cast<int32_t>(operand_b);

        case 0b1001: // SLTU - unsigned comparison
            return operand_a < operand_b;

        default:
            return 0;
    }
}

uint32_t RiscVReferenceModel::load_memory(
    uint32_t address,
    uint8_t funct3) const {

    if (address >= MEMORY_SIZE)
        return 0;

    switch (funct3) {

        case 0b000: { // LB
            int8_t value = static_cast<int8_t>(memory[address]);
            return static_cast<uint32_t>(static_cast<int32_t>(value));
        }

        case 0b001: { // LH
            if (address % 2 != 0 || address + 1 >= MEMORY_SIZE)
                return 0;

            uint16_t value =
                memory[address] |
                (static_cast<uint16_t>(memory[address + 1]) << 8);

            int16_t signed_value = static_cast<int16_t>(value);

            return static_cast<uint32_t>(
                static_cast<int32_t>(signed_value)
            );
        }

        case 0b010: { // LW
            if (address % 4 != 0 || address + 3 >= MEMORY_SIZE)
                return 0;

            return static_cast<uint32_t>(memory[address]) |
                   (static_cast<uint32_t>(memory[address + 1]) << 8) |
                   (static_cast<uint32_t>(memory[address + 2]) << 16) |
                   (static_cast<uint32_t>(memory[address + 3]) << 24);
        }

        case 0b100: // LBU
            return memory[address];

        case 0b101: { // LHU
            if (address % 2 != 0 || address + 1 >= MEMORY_SIZE)
                return 0;

            return memory[address] |
                   (static_cast<uint32_t>(memory[address + 1]) << 8);
        }

        default:
            return 0;
    }
}

void RiscVReferenceModel::store_memory(
    uint32_t address,
    uint32_t value,
    uint8_t funct3) {

    if (address >= MEMORY_SIZE)
        return;

    switch (funct3) {

        case 0b000: // SB
            memory[address] = value & 0xFF;
            break;

        case 0b001: // SH
            if (address % 2 == 0 && address + 1 < MEMORY_SIZE) {
                memory[address] = value & 0xFF;
                memory[address + 1] = (value >> 8) & 0xFF;
            }
            break;

        case 0b010: // SW
            if (address % 4 == 0 && address + 3 < MEMORY_SIZE) {
                memory[address] = value & 0xFF;
                memory[address + 1] = (value >> 8) & 0xFF;
                memory[address + 2] = (value >> 16) & 0xFF;
                memory[address + 3] = (value >> 24) & 0xFF;
            }
            break;

        default:
            break;
    }
}

bool RiscVReferenceModel::evaluate_branch(
    uint32_t operand_a,
    uint32_t operand_b,
    uint8_t funct3) const {

    switch (funct3) {

        case 0b000: // BEQ
            return operand_a == operand_b;

        case 0b001: // BNE
            return operand_a != operand_b;

        case 0b100: // BLT
            return static_cast<int32_t>(operand_a) <
                   static_cast<int32_t>(operand_b);

        case 0b101: // BGE
            return static_cast<int32_t>(operand_a) >=
                   static_cast<int32_t>(operand_b);

        case 0b110: // BLTU
            return operand_a < operand_b;

        case 0b111: // BGEU
            return operand_a >= operand_b;

        default:
            return false;
    }
}

uint32_t RiscVReferenceModel::calculate_next_pc(
    uint32_t instruction,
    uint32_t current_pc,
    uint32_t operand_a,
    uint32_t operand_b) const {

    uint32_t opcode = instruction & 0x7F;
    uint32_t immediate = generate_immediate(instruction);

    // Conditional branches
    if (opcode == 0x63) {

        if (evaluate_branch(
                operand_a,
                operand_b,
                (instruction >> 12) & 0x07)) {

            return current_pc + immediate;
        }
    }

    // JAL
    else if (opcode == 0x6F) {
        return current_pc + immediate;
    }

    // JALR
    else if (opcode == 0x67) {
        return (operand_a + immediate) & 0xFFFFFFFE;
    }

    return current_pc + 4;
}
uint32_t RiscVReferenceModel::get_pc() const {
    return pc;
}

void RiscVReferenceModel::execute_instruction(uint32_t instruction) {
    DecodedInstruction decoded = decode_instruction(instruction);

    uint32_t old_pc = pc;
    uint32_t next_pc = old_pc + 4;

    uint32_t rs1_value = read_register(decoded.rs1);
    uint32_t rs2_value = read_register(decoded.rs2);
    uint32_t immediate = generate_immediate(instruction);

    uint8_t alu_control = 0;

    switch (decoded.funct3) {
        case 0b000:
            alu_control = (decoded.opcode == 0x33 &&
                           decoded.funct7 == 0x20) ? 1 : 0;
            break;
        case 0b001: alu_control = 5; break;
        case 0b010: alu_control = 8; break;
        case 0b011: alu_control = 9; break;
        case 0b100: alu_control = 4; break;
        case 0b101:
            alu_control = (decoded.funct7 == 0x20) ? 7 : 6;
            break;
        case 0b110: alu_control = 3; break;
        case 0b111: alu_control = 2; break;
    }

    switch (decoded.opcode) {

        // R-type instructions
        case 0x33: {
            uint32_t result = execute_alu(
                rs1_value, rs2_value, alu_control
            );
            write_register(decoded.rd, result);
            break;
        }

        // I-type arithmetic instructions
        case 0x13: {
            uint32_t result = execute_alu(
                rs1_value, immediate, alu_control
            );
            write_register(decoded.rd, result);
            break;
        }

        // Load instructions
        case 0x03: {
            uint32_t address = rs1_value + immediate;
            uint32_t result = load_memory(address, decoded.funct3);
            write_register(decoded.rd, result);
            break;
        }

        // Store instructions
        case 0x23: {
            uint32_t address = rs1_value + immediate;
            store_memory(address, rs2_value, decoded.funct3);
            break;
        }

        // Branch instructions
        case 0x63: {
            if (evaluate_branch(rs1_value, rs2_value, decoded.funct3)) {
                next_pc = old_pc + immediate;
            }
            break;
        }

        // JAL
        case 0x6F: {
            write_register(decoded.rd, old_pc + 4);
            next_pc = old_pc + immediate;
            break;
        }

        // JALR
        case 0x67: {
            write_register(decoded.rd, old_pc + 4);
            next_pc = (rs1_value + immediate) & 0xFFFFFFFE;
            break;
        }

        // LUI
        case 0x37: {
            write_register(decoded.rd, immediate);
            break;
        }

        // AUIPC
        case 0x17: {
            write_register(decoded.rd, old_pc + immediate);
            break;
        }

        default:
            break;
    }

    pc = next_pc;
}