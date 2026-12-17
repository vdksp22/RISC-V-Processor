module writeback_mux_tb;

    reg [31:0] alu_result;
    reg [31:0] memory_data;
    reg [31:0] pc_plus_4;
    reg [31:0] immediate;
    reg [1:0] result_select;

    wire [31:0] writeback_data;

    writeback_mux dut (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .pc_plus_4(pc_plus_4),
        .immediate(immediate),
        .result_select(result_select),
        .writeback_data(writeback_data)
    );

    initial begin

        alu_result = 32'h11111111;
        memory_data = 32'h22222222;
        pc_plus_4 = 32'h33333333;
        immediate = 32'h44444444;

        // Test ALU result
        result_select = 2'b00;
        #1;
        if (writeback_data !== 32'h11111111)
            $fatal(1, "ALU result test failed");

        // Test memory data
        result_select = 2'b01;
        #1;
        if (writeback_data !== 32'h22222222)
            $fatal(1, "Memory data test failed");

        // Test PC + 4
        result_select = 2'b10;
        #1;
        if (writeback_data !== 32'h33333333)
            $fatal(1, "PC + 4 test failed");

        // Test immediate
        result_select = 2'b11;
        #1;
        if (writeback_data !== 32'h44444444)
            $fatal(1, "Immediate test failed");

        $display("PASS: All writeback multiplexer tests passed!");

        $finish;

    end

endmodule
