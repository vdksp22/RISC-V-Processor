
`timescale 1ns/1ps

module assembler_integration_tb;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

    integer passed;
    integer failed;

    // Load the assembler-generated machine code
    riscv_cpu #(
        .INIT_FILE("programs/label_test.hex")
    ) DUT (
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

    initial begin
        passed = 0;
        failed = 0;
        reset = 1;

        // ==========================================
        // TEST 1: VERIFY MACHINE CODE LOADING
        // ==========================================

        #1;

        if (DUT.IMEM.memory[0] === 32'h00300293 &&
            DUT.IMEM.memory[1] === 32'hFFF28293 &&
            DUT.IMEM.memory[2] === 32'hFE029EE3 &&
            DUT.IMEM.memory[3] === 32'h00028463 &&
            DUT.IMEM.memory[4] === 32'h0040006F &&
            DUT.IMEM.memory[5] === 32'h00100313) begin

            $display("PASS: Assembler machine code loaded correctly");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Machine code loading mismatch");
            failed = failed + 1;
        end

        // ==========================================
        // TEST 2: EXECUTE ASSEMBLED PROGRAM
        // ==========================================

        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 0;

        // Allow the pipeline and loop to complete
        repeat (40) @(posedge clk);
        #1;

        if (DUT.REG_FILE.registers[5] === 32'd0) begin
            $display("PASS: Loop completed, x5 = 0");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Expected x5 = 0, got %0d",
                     DUT.REG_FILE.registers[5]);
            failed = failed + 1;
        end

        if (DUT.REG_FILE.registers[6] === 32'd1) begin
            $display("PASS: Branch reached done label, x6 = 1");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Expected x6 = 1, got %0d",
                     DUT.REG_FILE.registers[6]);
            failed = failed + 1;
        end

        // ==========================================
        // FINAL SUMMARY
        // ==========================================

        $display("--------------------------------");
        $display("ASSEMBLER INTEGRATION TEST");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL ASSEMBLER INTEGRATION TESTS PASSED!");
        else
            $display("ASSEMBLER INTEGRATION TEST FAILED!");

        $finish;
    end

endmodule
