
`timescale 1ns/1ps

module jump_edge_cases_tb;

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

    // Generate 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Initialize instruction memory with NOPs
    task clear_program;
        integer j;
        begin
            for (j = 0; j < 256; j = j + 1)
                DUT.IMEM.memory[j] = 32'h00000013;
        end
    endtask

    // Reset CPU between test scenarios
    task reset_cpu;
        begin
            reset = 1;
            repeat (2) @(posedge clk);
            @(negedge clk);
            reset = 0;
        end
    endtask

    // Allow instructions to complete
    task run_program;
        begin
            repeat (20) @(posedge clk);
            #1;
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;
        reset = 1;

        // ==========================================
        // TEST 1: JAL LINK REGISTER AND FLUSH
        // ==========================================

        clear_program();

        // JAL x5, +12
        // Jump to PC = 12; x5 must receive PC+4 = 4
        DUT.IMEM.memory[0] = 32'h00C002EF;

        // Wrong-path instructions
        DUT.IMEM.memory[1] = 32'h06300513; // ADDI x10, x0, 99
        DUT.IMEM.memory[2] = 32'h05800593; // ADDI x11, x0, 88

        // Destination: PC = 12
        DUT.IMEM.memory[3] = 32'h00C00613; // ADDI x12, x0, 12

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[5] === 32'd4) begin
            $display("PASS: JAL wrote correct return address");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JAL return address");
            failed = failed + 1;
        end

        if (DUT.REG_FILE.registers[12] === 32'd12 &&
            DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[11] === 32'd0) begin
            $display("PASS: JAL destination and flushing");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JAL destination or flushing");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 2: JALR LINK REGISTER AND TARGET
        // ==========================================

        clear_program();

        // ADDI x1, x0, 16
        DUT.IMEM.memory[0] = 32'h01000093;

        // JALR x5, x1, 0
        // Target = 16; return address = 8
        DUT.IMEM.memory[1] = 32'h000082E7;

        // Wrong-path instructions
        DUT.IMEM.memory[2] = 32'h06300513; // ADDI x10, x0, 99
        DUT.IMEM.memory[3] = 32'h05800593; // ADDI x11, x0, 88

        // Destination: PC = 16
        DUT.IMEM.memory[4] = 32'h00D00613; // ADDI x12, x0, 13

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[5] === 32'd8) begin
            $display("PASS: JALR wrote correct return address");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JALR return address");
            failed = failed + 1;
        end

        if (DUT.REG_FILE.registers[12] === 32'd13 &&
            DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[11] === 32'd0) begin
            $display("PASS: JALR target and flushing");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JALR target or flushing");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 3: JALR CLEARS BIT ZERO
        // ==========================================

        clear_program();

        // ADDI x1, x0, 17
        // Odd target address
        DUT.IMEM.memory[0] = 32'h01100093;

        // JALR x0, x1, 0
        // Expected target = 17 & ~1 = 16
        DUT.IMEM.memory[1] = 32'h00008067;

        // Wrong-path instructions
        DUT.IMEM.memory[2] = 32'h04D00513; // ADDI x10, x0, 77
        DUT.IMEM.memory[3] = 32'h05800593; // ADDI x11, x0, 88

        // Destination: PC = 16
        DUT.IMEM.memory[4] = 32'h00E00613; // ADDI x12, x0, 14

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[12] === 32'd14 &&
            DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[11] === 32'd0) begin
            $display("PASS: JALR cleared bit zero and reached PC 16");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JALR bit-zero clearing");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 4: JALR FORWARDED BASE REGISTER
        // ==========================================

        clear_program();

        // ADDI x1, x0, 20
        DUT.IMEM.memory[0] = 32'h01400093;

        // Immediately following JALR x0, x1, 0
        // Must use forwarded x1 = 20
        DUT.IMEM.memory[1] = 32'h00008067;

        // Wrong-path instructions
        DUT.IMEM.memory[2] = 32'h06300513; // ADDI x10, x0, 99
        DUT.IMEM.memory[3] = 32'h05800593; // ADDI x11, x0, 88
        DUT.IMEM.memory[4] = 32'h04D00613; // ADDI x12, x0, 77

        // Destination: PC = 20
        DUT.IMEM.memory[5] = 32'h01200913; // ADDI x18, x0, 18

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[18] === 32'd18 &&
            DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[11] === 32'd0 &&
            DUT.REG_FILE.registers[12] === 32'd0) begin
            $display("PASS: JALR used forwarded base and flushed wrong path");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JALR forwarded base");
            failed = failed + 1;
        end

        // ==========================================
        // FINAL SUMMARY
        // ==========================================

        $display("--------------------------------");
        $display("JUMP EDGE CASE SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL JUMP EDGE CASES PASSED!");
        else
            $display("JUMP EDGE CASES FAILED!");

        $finish;
    end

endmodule
