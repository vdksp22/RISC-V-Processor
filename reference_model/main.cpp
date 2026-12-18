
#include "reference_model.hpp"

#include <cassert>
#include <iostream>

int main() {

    RiscVReferenceModel model;

    // Test 1: Register file
    model.write_register(5, 100);
    assert(model.read_register(5) == 100);

    model.write_register(0, 999);
    assert(model.read_register(0) == 0);

    std::cout << "Register tests passed\n";

    // Test 2: ALU
    assert(model.execute_alu(10, 5, 0b0000) == 15);
    assert(model.execute_alu(10, 5, 0b0001) == 5);
    assert(model.execute_alu(10, 5, 0b0010) == 0);
    assert(model.execute_alu(10, 5, 0b0011) == 15);
    assert(model.execute_alu(10, 5, 0b0100) == 15);

    std::cout << "ALU tests passed\n";

    // Test 3: Memory
    model.store_memory(0, 0x12345678, 0b010);
    assert(model.load_memory(0, 0b010) == 0x12345678);

    model.store_memory(4, 0x000000FF, 0b000);
    assert(model.load_memory(4, 0b100) == 0xFF);

    std::cout << "Memory tests passed\n";

    // Test 4: Branch comparison
    assert(model.evaluate_branch(10, 10, 0b000));
    assert(model.evaluate_branch(10, 5, 0b001));
    assert(model.evaluate_branch(5, 10, 0b100));
    assert(model.evaluate_branch(10, 5, 0b101));

    std::cout << "Branch tests passed\n";

    // Test 5: Instruction execution
    model.reset();

    // ADDI x5, x0, 10
    model.execute_instruction(0x00A00293);
    assert(model.read_register(5) == 10);
    assert(model.get_pc() == 4);

    // ADDI x6, x5, 5
    model.execute_instruction(0x00528313);
    assert(model.read_register(6) == 15);
    assert(model.get_pc() == 8);

    // ADD x7, x5, x6
    model.execute_instruction(0x006283B3);
    assert(model.read_register(7) == 25);
    assert(model.get_pc() == 12);

    // LUI x8, 0x12345
    model.execute_instruction(0x12345437);
    assert(model.read_register(8) == 0x12345000);
    assert(model.get_pc() == 16);

    // AUIPC x9, 0x1
    // Current PC = 16, so result = 16 + 4096
    model.execute_instruction(0x00001497);
    assert(model.read_register(9) == 0x00001010);
    assert(model.get_pc() == 20);

    // JAL x10, +8
    // Link address = 24, target PC = 28
    model.execute_instruction(0x0080056F);
    assert(model.read_register(10) == 24);
    assert(model.get_pc() == 28);

    // Set x1 to 64 for the JALR test
    model.write_register(1, 64);

    // JALR x11, 4(x1)
    // Link address = 32, target PC = 68
    model.execute_instruction(0x004085E7);
    assert(model.read_register(11) == 32);
    assert(model.get_pc() == 68);

    std::cout << "Instruction execution tests passed\n";

    // Test 6: Load, Store and Branch execution
    model.reset();

    // ADDI x1, x0, 64
    model.execute_instruction(0x04000093);

    // ADDI x2, x0, 42
    model.execute_instruction(0x02A00113);

    // SW x2, 0(x1)
    model.execute_instruction(0x0020A023);

    // LW x3, 0(x1)
    model.execute_instruction(0x0000A183);

    assert(model.read_register(3) == 42);

    // BEQ x3, x2, +8
    model.execute_instruction(0x00218463);

    assert(model.get_pc() == 24);
    // ADDI x5, x0, 7
    model.execute_instruction(0x00700293);

    assert(model.read_register(5) == 7);
    assert(model.read_register(4) == 0);
    assert(model.get_pc() == 28);
    std::cout << "Load, Store and Branch execution tests passed\n";

    std::cout << "\nAll reference model tests passed!\n";

    return 0;
}
