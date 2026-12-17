
`timescale 1ns/1ps

module branch_integration_tb;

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
            repeat (18) @(posedge clk);
            #1;
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;
        reset = 1;

        // ==========================================
        // TEST 1: BEQ TAKEN
        // ==========================================

        clear_program();

        // BEQ x0, x0, +12
        DUT.IMEM.memory[0] = 32'h00000663;

        // Wrong-path instructions
        DUT.IMEM.memory[1] = 32'h06300513; // ADDI x10, x0, 99
        DUT.IMEM.memory[2] = 32'h05800593; // ADDI x11, x0, 88

        // Branch destination: PC = 12
        DUT.IMEM.memory[3] = 32'h00C00613; // ADDI x12, x0, 12

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[12] === 32'd12 &&
            DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[11] === 32'd0) begin
            $display("PASS: BEQ taken and wrong-path instructions flushed");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: BEQ taken");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 2: BEQ NOT TAKEN
        // ==========================================

        clear_program();

        // ADDI x1, x0, 1
        DUT.IMEM.memory[0] = 32'h00100093;

        // BEQ x0, x1, +12
        DUT.IMEM.memory[1] = 32'h00100663;

        // These must execute because BEQ is not taken
        DUT.IMEM.memory[2] = 32'h00A00513; // ADDI x10, x0, 10
        DUT.IMEM.memory[3] = 32'h00B00593; // ADDI x11, x0, 11
        DUT.IMEM.memory[4] = 32'h00C00613; // ADDI x12, x0, 12

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[10] === 32'd10 &&
            DUT.REG_FILE.registers[11] === 32'd11 &&
            DUT.REG_FILE.registers[12] === 32'd12) begin
            $display("PASS: BEQ not taken and sequential instructions executed");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: BEQ not taken");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 3: BNE TAKEN
        // ==========================================

        clear_program();

        // ADDI x1, x0, 1
        DUT.IMEM.memory[0] = 32'h00100093;

        // BNE x0, x1, +12
        DUT.IMEM.memory[1] = 32'h00101663;

        // Wrong-path instructions
        DUT.IMEM.memory[2] = 32'h06300513; // ADDI x10, x0, 99
        DUT.IMEM.memory[3] = 32'h05800593; // ADDI x11, x0, 88

        // Branch destination: PC = 16
        DUT.IMEM.memory[4] = 32'h00C00613; // ADDI x12, x0, 12

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[12] === 32'd12 &&
            DUT.REG_FILE.registers[10] === 32'd0 &&
            DUT.REG_FILE.registers[11] === 32'd0) begin
            $display("PASS: BNE taken and wrong-path instructions flushed");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: BNE taken");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 4: BLT TAKEN
        // ==========================================

        clear_program();

        // ADDI x1, x0, 1
        DUT.IMEM.memory[0] = 32'h00100093;

        // ADDI x2, x0, 2
        DUT.IMEM.memory[1] = 32'h00200113;

        // BLT x1, x2, +12
        DUT.IMEM.memory[2] = 32'h0020C663;

        // Wrong-path instructions
        DUT.IMEM.memory[3] = 32'h06300693; // ADDI x13, x0, 99
        DUT.IMEM.memory[4] = 32'h05800713; // ADDI x14, x0, 88

        // Branch destination: PC = 20
        DUT.IMEM.memory[5] = 32'h00F00793; // ADDI x15, x0, 15

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[15] === 32'd15 &&
            DUT.REG_FILE.registers[13] === 32'd0 &&
            DUT.REG_FILE.registers[14] === 32'd0) begin
            $display("PASS: BLT taken and wrong-path instructions flushed");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: BLT taken");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 5: BRANCH WITH FORWARDED OPERANDS
        // ==========================================

        clear_program();

        // ADDI x1, x0, 5
        DUT.IMEM.memory[0] = 32'h00500093;

        // ADDI x2, x0, 5
        DUT.IMEM.memory[1] = 32'h00500113;

        // BEQ x1, x2, +12
        DUT.IMEM.memory[2] = 32'h00208663;

        // Wrong-path instructions
        DUT.IMEM.memory[3] = 32'h06300813; // ADDI x16, x0, 99
        DUT.IMEM.memory[4] = 32'h05800893; // ADDI x17, x0, 88

        // Branch destination: PC = 20
        DUT.IMEM.memory[5] = 32'h01200913; // ADDI x18, x0, 18

        reset_cpu();
        run_program();

        if (DUT.REG_FILE.registers[18] === 32'd18 &&
            DUT.REG_FILE.registers[16] === 32'd0 &&
            DUT.REG_FILE.registers[17] === 32'd0) begin
            $display("PASS: Branch used forwarded operands correctly");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Branch operand forwarding");
            failed = failed + 1;
        end

        // ==========================================
        // FINAL SUMMARY
        // ==========================================

        $display("--------------------------------");
        $display("BRANCH INTEGRATION TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL BRANCH INTEGRATION TESTS PASSED!");
        else
            $display("BRANCH INTEGRATION TESTS FAILED!");

        $finish;
    end

endmodule
