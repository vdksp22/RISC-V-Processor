
`timescale 1ns/1ps

module memory_path_tb;

    // Data memory signals
    reg clk;
    reg mem_read, mem_write;
    reg [31:0] address, write_data;
    reg [2:0] funct3;
    wire [31:0] read_data;

    // Forwarding mux signals
    reg [31:0] original_data, mem_data, wb_data;
    reg [1:0] forward_select;
    wire [31:0] forwarded_data;

    // ALU operand mux signals
    reg [31:0] register_data, immediate;
    reg alu_src;
    wire [31:0] alu_operand_b;

    // Writeback mux signals
    reg [31:0] alu_result, memory_data, pc_plus_4;
    reg [1:0] result_select;
    wire [31:0] writeback_data;

    data_memory DM (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .funct3(funct3),
        .read_data(read_data)
    );

    forwarding_mux FM (
        .original_data(original_data),
        .mem_data(mem_data),
        .wb_data(wb_data),
        .forward_select(forward_select),
        .forwarded_data(forwarded_data)
    );

    alu_operand_mux AM (
        .register_data(register_data),
        .immediate(immediate),
        .alu_src(alu_src),
        .alu_operand_b(alu_operand_b)
    );

    writeback_mux WM (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .pc_plus_4(pc_plus_4),
        .immediate(immediate),
        .result_select(result_select),
        .writeback_data(writeback_data)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;

        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;
        funct3 = 3'b010;

        original_data = 0;
        mem_data = 0;
        wb_data = 0;
        forward_select = 0;

        register_data = 0;
        immediate = 0;
        alu_src = 0;

        alu_result = 0;
        memory_data = 0;
        pc_plus_4 = 0;
        result_select = 0;

        // DATA MEMORY TESTS

        // Test 1: Write a word to memory
        address = 32'd4;
        write_data = 32'h12345678;
        mem_write = 1;

        @(posedge clk);
        #1;

        mem_write = 0;
        $display("PASS: Data memory write");

        // Test 2: Read the stored word
        mem_read = 1;
        #1;

        if (read_data !== 32'h12345678)
            $fatal(1, "FAIL: Data memory read");

        $display("PASS: Data memory read");

        // Test 3: Read disabled
        mem_read = 0;
        #1;

        if (read_data !== 32'b0)
            $fatal(1, "FAIL: Read disabled");

        $display("PASS: Read disabled");

        // Test 4: Unaligned read returns zero
        address = 32'd5;
        mem_read = 1;
        #1;

        if (read_data !== 32'b0)
            $fatal(1, "FAIL: Unaligned read");

        $display("PASS: Unaligned read protection");

        // FORWARDING MUX TESTS

        original_data = 32'd10;
        mem_data = 32'd20;
        wb_data = 32'd30;

        // Test 5: Original register data
        forward_select = 2'b00;
        #1;

        if (forwarded_data !== 32'd10)
            $fatal(1, "FAIL: Original forwarding data");

        $display("PASS: Original forwarding data");

        // Test 6: EX/MEM forwarded data
        forward_select = 2'b10;
        #1;

        if (forwarded_data !== 32'd20)
            $fatal(1, "FAIL: EX/MEM forwarding");

        $display("PASS: EX/MEM forwarding");

        // Test 7: MEM/WB forwarded data
        forward_select = 2'b01;
        #1;

        if (forwarded_data !== 32'd30)
            $fatal(1, "FAIL: MEM/WB forwarding");

        $display("PASS: MEM/WB forwarding");

        // ALU OPERAND MUX TESTS

        register_data = 32'd15;
        immediate = 32'd25;

        // Test 8: Select register data
        alu_src = 0;
        #1;

        if (alu_operand_b !== 32'd15)
            $fatal(1, "FAIL: Register operand selection");

        $display("PASS: Register operand selection");

        // Test 9: Select immediate
        alu_src = 1;
        #1;

        if (alu_operand_b !== 32'd25)
            $fatal(1, "FAIL: Immediate operand selection");

        $display("PASS: Immediate operand selection");

        // WRITEBACK MUX TESTS

        alu_result = 32'd100;
        memory_data = 32'd200;
        pc_plus_4 = 32'd300;
        immediate = 32'd400;

        // Test 10: ALU result
        result_select = 2'b00;
        #1;

        if (writeback_data !== 32'd100)
            $fatal(1, "FAIL: ALU writeback");

        $display("PASS: ALU writeback");

        // Test 11: Memory result
        result_select = 2'b01;
        #1;

        if (writeback_data !== 32'd200)
            $fatal(1, "FAIL: Memory writeback");

        $display("PASS: Memory writeback");

        // Test 12: PC + 4 result
        result_select = 2'b10;
        #1;

        if (writeback_data !== 32'd300)
            $fatal(1, "FAIL: PC+4 writeback");

        $display("PASS: PC+4 writeback");

        // Test 13: Immediate result
        result_select = 2'b11;
        #1;

        if (writeback_data !== 32'd400)
            $fatal(1, "FAIL: Immediate writeback");

        $display("PASS: Immediate writeback");

        $display("PASS: All memory path tests passed!");

        $finish;
    end

endmodule
