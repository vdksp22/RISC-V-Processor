
module forwarding_integration_tb;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

    integer errors;

    riscv_cpu DUT (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        errors = 0;

        // Initialize instruction memory with NOPs
        for (integer i = 0; i < 256; i = i + 1)
            DUT.IMEM.memory[i] = 32'h00000013;

        // ADDI x5, x0, 10
        DUT.IMEM.memory[0] = 32'h00A00293;

        // NOP: create one-cycle gap
        DUT.IMEM.memory[1] = 32'h00000013;

        // ADD x6, x5, x5
        DUT.IMEM.memory[2] = 32'h00528333;

        // Allow reset to take effect
        #12;
        reset = 0;

        // Run enough cycles for both instructions to complete
        repeat (12) @(posedge clk);

        #1;

        $display("x5 = %0d", DUT.REG_FILE.registers[5]);
        $display("x6 = %0d", DUT.REG_FILE.registers[6]);

        if (DUT.REG_FILE.registers[5] !== 32'd10) begin
            $display("FAIL: x5 expected 10");
            errors = errors + 1;
        end

        if (DUT.REG_FILE.registers[6] !== 32'd20) begin
            $display("FAIL: x6 expected 20");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL MEM/WB FORWARDING TESTS PASSED");
        else
            $display("MEM/WB FORWARDING TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule
