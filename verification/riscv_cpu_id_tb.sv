
module riscv_cpu_id_tb;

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

        // Allow instruction memory initialization to finish.
        #1;

        // ADDI x5, x0, 10
        // Machine code: 00A00293
        DUT.IMEM.memory[0] = 32'h00A00293;

        // Release reset.
        #11;
        reset = 0;

        // First clock: instruction enters IF/ID.
        @(posedge clk);
        #1;

        if (debug_instruction !== 32'h00A00293)
            $fatal(1, "FAIL: Instruction fetch");

        // Second clock: decoded instruction enters ID/EX.
        @(posedge clk);
        #1;

        if (DUT.ID_EX.rd_out !== 5'd5)
            $fatal(1, "FAIL: Destination register");

        if (DUT.ID_EX.rs1_out !== 5'd0)
            $fatal(1, "FAIL: Source register");

        if (DUT.ID_EX.immediate_out !== 32'd10)
            $fatal(1, "FAIL: Immediate generation");

        if (DUT.ID_EX.alu_ctrl_out !== 4'b0000)
            $fatal(1, "FAIL: ALU control");

        if (DUT.ID_EX.reg_write_out !== 1'b1)
            $fatal(1, "FAIL: Register write control");

        if (DUT.ID_EX.alu_src_out !== 1'b1)
            $fatal(1, "FAIL: ALU source control");

        $display("PASS: Instruction fetch");
        $display("PASS: Destination register decoding");
        $display("PASS: Source register decoding");
        $display("PASS: Immediate generation");
        $display("PASS: ALU control decoding");
        $display("PASS: Register write control");
        $display("PASS: ALU source control");

        $display("All IF + ID tests passed!");

        $finish;
    end

endmodule
