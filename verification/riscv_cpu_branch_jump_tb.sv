
`timescale 1ns/1ps

module riscv_cpu_branch_jump_tb;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

    integer passed;
    integer failed;

    riscv_cpu DUT (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    // Clock: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Run one instruction and check the resulting PC
    task test_instruction;
        input [31:0] instruction;
        input [31:0] expected_pc;
        input [8*20:1] test_name;

        begin
            // Reset CPU
            reset = 1;
            DUT.IMEM.memory[0] = instruction;

            repeat (2) @(posedge clk);
            @(negedge clk);
            reset = 0;

            // Allow instruction to pass through IF, ID and EX
            repeat (3) @(posedge clk);
            #1;

            if (debug_pc === expected_pc) begin
                $display("PASS: %0s | PC = %h",
                         test_name, debug_pc);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | Expected PC = %h, Actual PC = %h",
                         test_name, expected_pc, debug_pc);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        reset = 1;
        passed = 0;
        failed = 0;

        // Initialize instruction memory
        for (integer i = 0; i < 256; i = i + 1)
            DUT.IMEM.memory[i] = 32'h00000013;

        // Test 1: BEQ x0, x0, +8
        test_instruction(
            32'h00000463,
            32'h00000008,
            "BEQ"
        );

        // Test 2: JAL x0, +8
        test_instruction(
            32'h0080006F,
            32'h00000008,
            "JAL"
        );

        // Test 3: JALR x0, x0, +12
        test_instruction(
            32'h00C00067,
            32'h0000000C,
            "JALR"
        );

        $display("--------------------------------");
        $display("Branch/Jump Test Summary");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL BRANCH/JUMP TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule
