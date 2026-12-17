
module if_id_register_tb;

    reg clk;
    reg reset;
    reg flush;
    reg stall;

    reg [31:0] pc_in;
    reg [31:0] instruction_in;

    wire [31:0] pc_out;
    wire [31:0] instruction_out;

    if_id_register dut (
        .clk(clk),
        .reset(reset),
        .flush(flush),
        .stall(stall),
        .pc_in(pc_in),
        .instruction_in(instruction_in),
        .pc_out(pc_out),
        .instruction_out(instruction_out)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        flush = 0;
        stall = 0;
        pc_in = 0;
        instruction_in = 0;

        // Test 1: Reset
        #2;

        if (pc_out !== 32'b0 ||
            instruction_out !== 32'h00000013)
            $fatal(1, "FAIL: Reset");

        $display("PASS: Reset");

        reset = 0;

        // Test 2: Normal data transfer
        @(negedge clk);
        pc_in = 32'h00000004;
        instruction_in = 32'h00500093;

        @(posedge clk);
        #1;

        if (pc_out !== 32'h00000004 ||
            instruction_out !== 32'h00500093)
            $fatal(1, "FAIL: Normal data transfer");

        $display("PASS: Normal data transfer");

        // Test 3: Stall must hold previous values
        @(negedge clk);
        stall = 1;
        pc_in = 32'h00000008;
        instruction_in = 32'h00700113;

        @(posedge clk);
        #1;

        if (pc_out !== 32'h00000004 ||
            instruction_out !== 32'h00500093)
            $fatal(1, "FAIL: Stall");

        $display("PASS: Stall");

        // Test 4: Flush must insert NOP
        @(negedge clk);
        stall = 0;
        flush = 1;

        @(posedge clk);
        #1;

        if (pc_out !== 32'b0 ||
            instruction_out !== 32'h00000013)
            $fatal(1, "FAIL: Flush");

        $display("PASS: Flush");

        $display("--------------------------------");
        $display("PASS: All IF/ID register tests passed!");

        $finish;

    end

endmodule
