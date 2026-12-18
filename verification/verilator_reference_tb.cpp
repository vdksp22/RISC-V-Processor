#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>

#include "verilated.h"
#include "Vverilator_wrapper.h"
#include "../reference_model/reference_model.hpp"

double sc_time_stamp() {
    return 0.0;
}
int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);

    // Load assembled instructions.
    std::ifstream file("programs/label_test.hex");
    if (!file) {
        std::cerr << "ERROR: Cannot open label_test.hex\n";
        return 1;
    }

    std::vector<uint32_t> instructions;
    std::string line;

    while (file >> line) {
        instructions.push_back(
            static_cast<uint32_t>(std::stoul(line, nullptr, 16))
        );
    }

    // Execute the program in the C++ reference model.
    RiscVReferenceModel reference;

    while (reference.get_pc() / 4 < instructions.size()) {
        uint32_t index = reference.get_pc() / 4;
        reference.execute_instruction(instructions[index]);
    }

    // Initialize the Verilator RTL model.
    Vverilator_wrapper rtl;

    rtl.clk = 0;
    rtl.reset = 1;
    rtl.eval();

    rtl.clk = 1;
    rtl.eval();

    rtl.clk = 0;
    rtl.eval();

    rtl.reset = 0;

    // Run the pipelined RTL for 40 clock cycles.
    for (int cycle = 0; cycle < 40; cycle++) {
        rtl.clk = 0;
        rtl.eval();

        rtl.clk = 1;
        rtl.eval();

        rtl.clk = 0;
        rtl.eval();
    }

    // Compare all 32 architectural registers.
    bool passed = true;

    for (int i = 0; i < 32; i++) {
        uint32_t expected = reference.read_register(i);
        uint32_t actual = rtl.debug_registers[i];

        if (expected != actual) {
            std::cout << "REGISTER MISMATCH x" << i
                      << ": expected 0x" << std::hex << expected
                      << ", got 0x" << actual << std::dec << "\n";
            passed = false;
        }
    }

    // Compare all 256 data-memory words.
    for (int i = 0; i < 256; i++) {
        uint32_t expected = reference.load_memory(i * 4, 2);
        uint32_t actual = rtl.debug_memory[i];

        if (expected != actual) {
            std::cout << "MEMORY MISMATCH at word " << i
                      << ": expected 0x" << std::hex << expected
                      << ", got 0x" << actual << std::dec << "\n";
            passed = false;
        }
    }

    if (passed) {
        std::cout << "Reference PC: 0x" << std::hex
                  << reference.get_pc() << std::dec << "\n";
        std::cout << "Register comparison: PASSED\n";
        std::cout << "Memory comparison: PASSED\n";
        std::cout << "RTL vs C++ reference model: PASSED\n";
    }

    rtl.final();
    return passed ? 0 : 1;
}
