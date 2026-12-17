module riscv_cpu_if_tb;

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

        #12;
        reset = 0;

        // First instruction fetch
        #1;
        if (debug_pc !== 32'h00000000)
            $fatal(1, "FAIL: Initial PC is incorrect");

        @(posedge clk);
        #1;

        if (debug_pc !== 32'h00000004)
            $fatal(1, "FAIL: PC did not increment to 4");

        if (debug_instruction !== 32'h00000013)
            $fatal(1, "FAIL: Expected NOP instruction");

        $display("PASS: Initial PC reset");
        $display("PASS: PC increments by 4");
        $display("PASS: Instruction memory fetch");

        @(posedge clk);
        #1;

        if (debug_pc !== 32'h00000008)
            $fatal(1, "FAIL: Second PC increment incorrect");

        $display("PASS: Sequential instruction fetch");

        $display("All IF-stage tests passed!");
        $finish;
    end

endmodule
