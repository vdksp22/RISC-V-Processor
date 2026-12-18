#pragma once

#include <array>
#include <cstdint>
#include <cstddef>


struct DecodedInstruction {
    uint8_t opcode;
    uint8_t rd;
    uint8_t funct3;
    uint8_t rs1;
    uint8_t rs2;
    uint8_t funct7;
};

class RiscVReferenceModel {

public:

void execute_instruction(uint32_t instruction);
uint32_t get_pc() const;
bool evaluate_branch(
    uint32_t operand_a,
    uint32_t operand_b,
    uint8_t funct3
) const;

uint32_t calculate_next_pc(
    uint32_t instruction,
    uint32_t current_pc,
    uint32_t operand_a,
    uint32_t operand_b
) const;
uint32_t load_memory(uint32_t address, uint8_t funct3) const;

void store_memory(
    uint32_t address,
    uint32_t value,
    uint8_t funct3
);
uint32_t execute_alu(
    uint32_t operand_a,
    uint32_t operand_b,
    uint8_t alu_control
) const;
uint32_t generate_immediate(uint32_t instruction) const;
DecodedInstruction decode_instruction(uint32_t instruction) const;
    static constexpr std::size_t REGISTER_COUNT = 32;
    static constexpr std::size_t MEMORY_SIZE = 1024;

    RiscVReferenceModel();

    void reset();

    uint32_t read_register(uint8_t index) const;

    void write_register(uint8_t index, uint32_t value);

private:

    std::array<uint32_t, REGISTER_COUNT> registers{};
    std::array<uint8_t, MEMORY_SIZE> memory{};

    uint32_t pc = 0;
};
