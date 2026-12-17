
`timescale 1ns/1ps

module riscv_cpu_datapath_tb;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

    integer passed;
    integer failed;
    integer i;

    riscv_cpu DUT (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    // 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Clear instruction memory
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

    // Allow pipeline instructions to complete
    task run_program;
        begin
            repeat (18) @(posedge clk);
            #1;
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;
        reset = 1;

        // ==========================================
        // TEST 1: BEQ BRANCH AND PIPELINE FLUSH
        // ==========================================

        clear_program();

        // BEQ x0, x0, +12
        DUT.IMEM.memory[0] = 32'h00000663;

        // Wrong-path instructions
        DUT.IMEM.memory[1] = 32'h06300513; // ADDI x10, x0, 99
        DUT.IMEM.memory[2] = 32'h05800613; // ADDI x12, x0, 88

        // Branch destination: PC = 12
        DUT.IMEM.memory[3] = 32'h00700593; // ADDI x11, x0, 7

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[11] === 32'd7) begin
            $display("PASS: BEQ reached branch destination");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: BEQ destination instruction did not execute");
            failed = failed + 1;
        end

        if (DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[12] === 32'd0) begin
            $display("PASS: BEQ flushed wrong-path instructions");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: BEQ wrong-path instruction executed");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 2: JAL AND PIPELINE FLUSH
        // ==========================================

        clear_program();

        // JAL x0, +12
        DUT.IMEM.memory[0] = 32'h00C0006F;

        // Wrong-path instructions
        DUT.IMEM.memory[1] = 32'h06300713; // ADDI x14, x0, 99
        DUT.IMEM.memory[2] = 32'h05800793; // ADDI x15, x0, 88

        // Jump destination: PC = 12
        DUT.IMEM.memory[3] = 32'h00D00693; // ADDI x13, x0, 13

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[13] === 32'd13) begin
            $display("PASS: JAL reached jump destination");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JAL destination instruction did not execute");
            failed = failed + 1;
        end

        if (DUT.REG_FILE.registers[14] === 32'd0 &&
            DUT.REG_FILE.registers[15] === 32'd0) begin
            $display("PASS: JAL flushed wrong-path instructions");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JAL wrong-path instruction executed");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 3: JALR AND PIPELINE FLUSH
        // ==========================================

        clear_program();

        // ADDI x1, x0, 16
        DUT.IMEM.memory[0] = 32'h01000093;

        // JALR x0, x1, 0
        DUT.IMEM.memory[1] = 32'h00008067;

        // Wrong-path instructions
        DUT.IMEM.memory[2] = 32'h04D00813; // ADDI x16, x0, 77
        DUT.IMEM.memory[3] = 32'h05800893; // ADDI x17, x0, 88

        // JALR destination: PC = 16
        DUT.IMEM.memory[4] = 32'h00F00793; // ADDI x15, x0, 15

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[15] === 32'd15) begin
            $display("PASS: JALR reached register-based destination");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JALR destination instruction did not execute");
            failed = failed + 1;
        end

        if (DUT.REG_FILE.registers[16] === 32'd0 &&
            DUT.REG_FILE.registers[17] === 32'd0) begin
            $display("PASS: JALR flushed wrong-path instructions");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: JALR wrong-path instruction executed");
            failed = failed + 1;
        end

        // ==========================================
        // FINAL SUMMARY
        // ==========================================

        $display("--------------------------------");
        $display("BRANCH AND JUMP TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL BRANCH AND JUMP TESTS PASSED!");
        else
            $display("BRANCH AND JUMP TESTS FAILED!");

        $finish;
    end

endmodule
