
module forwarding_unit_tb;

    reg [4:0] rs1_ex;
    reg [4:0] rs2_ex;
    reg [4:0] rd_mem;
    reg reg_write_mem;
    reg [4:0] rd_wb;
    reg reg_write_wb;

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    forwarding_unit dut (
        .rs1_ex(rs1_ex),
        .rs2_ex(rs2_ex),
        .rd_mem(rd_mem),
        .reg_write_mem(reg_write_mem),
        .rd_wb(rd_wb),
        .reg_write_wb(reg_write_wb),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    task check_forwarding;
        input [4:0] source_a;
        input [4:0] source_b;
        input [4:0] memory_rd;
        input memory_write;
        input [4:0] writeback_rd;
        input writeback_write;
        input [1:0] expected_a;
        input [1:0] expected_b;

        begin
            rs1_ex = source_a;
            rs2_ex = source_b;
            rd_mem = memory_rd;
            reg_write_mem = memory_write;
            rd_wb = writeback_rd;
            reg_write_wb = writeback_write;

            #1;

            if (forward_a !== expected_a ||
                forward_b !== expected_b)
                $fatal(1, "FAIL: A expected=%b actual=%b, B expected=%b actual=%b",
                       expected_a, forward_a, expected_b, forward_b);

            $display("PASS: forward_a=%b forward_b=%b",
                     forward_a, forward_b);
        end
    endtask

    initial begin

        // Test 1: EX/MEM forwarding to operand A
        check_forwarding(5, 2, 5, 1, 0, 0, 2'b10, 2'b00);

        // Test 2: EX/MEM forwarding to operand B
        check_forwarding(1, 6, 6, 1, 0, 0, 2'b00, 2'b10);

        // Test 3: MEM/WB forwarding to operand A
        check_forwarding(7, 2, 0, 0, 7, 1, 2'b01, 2'b00);

        // Test 4: MEM/WB forwarding to operand B
        check_forwarding(1, 8, 0, 0, 8, 1, 2'b00, 2'b01);

        // Test 5: EX/MEM has priority over MEM/WB
        check_forwarding(9, 9, 9, 1, 9, 1, 2'b10, 2'b10);

        // Test 6: No dependency, no forwarding
        check_forwarding(3, 4, 5, 1, 6, 1, 2'b00, 2'b00);

        // Test 7: Never forward from x0
        check_forwarding(0, 0, 0, 1, 0, 1, 2'b00, 2'b00);

        $display("--------------------------------");
        $display("PASS: All forwarding unit tests passed!");

        $finish;

    end

endmodule
