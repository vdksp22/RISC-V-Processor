
module riscv_cpu_ex_tb;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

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

        #1;

        // ADDI x5, x0, 10
        DUT.IMEM.memory[0] = 32'h00A00293;

        #11;
        reset = 0;

        // Fetch instruction
        @(posedge clk);
        #1;

        // Decode instruction and transfer it into ID/EX
        @(posedge clk);
        #1;

        if (DUT.alu_operand_a !== 32'd0)
            $fatal(1, "FAIL: ALU operand A");

        if (DUT.alu_operand_b !== 32'd10)
            $fatal(1, "FAIL: ALU operand B");

        if (DUT.ex_alu_ctrl !== 4'b0000)
            $fatal(1, "FAIL: ALU control");

        if (DUT.alu_result !== 32'd10)
            $fatal(1, "FAIL: ALU result");

        $display("PASS: ALU operand A");
        $display("PASS: ALU operand B");
        $display("PASS: ALU control");
        $display("PASS: ALU result");

        $display("All EX-stage ALU tests passed!");

        $finish;
    end

endmodule
