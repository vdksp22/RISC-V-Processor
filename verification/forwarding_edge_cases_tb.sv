
`timescale 1ns/1ps

module forwarding_edge_cases_tb;

    reg [4:0] rs1_ex, rs2_ex;
    reg [4:0] rd_mem, rd_wb;
    reg reg_write_mem, reg_write_wb;

    wire [1:0] forward_a, forward_b;

    integer passed = 0;
    integer failed = 0;

    forwarding_unit DUT (
        .rs1_ex(rs1_ex),
        .rs2_ex(rs2_ex),
        .rd_mem(rd_mem),
        .reg_write_mem(reg_write_mem),
        .rd_wb(rd_wb),
        .reg_write_wb(reg_write_wb),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    initial begin

        // Initialize inputs
        rs1_ex = 0;
        rs2_ex = 0;
        rd_mem = 0;
        rd_wb = 0;
        reg_write_mem = 0;
        reg_write_wb = 0;

        #10;

        // TEST 1: EX/MEM priority over MEM/WB
        rs1_ex = 5;
        rd_mem = 5;
        rd_wb = 5;
        reg_write_mem = 1;
        reg_write_wb = 1;

        #10;

        if (forward_a === 2'b10) begin
            $display("PASS: EX/MEM priority");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: EX/MEM priority");
            failed = failed + 1;
        end

        // TEST 2: MEM/WB fallback
        rd_mem = 8;
        rd_wb = 5;

        #10;

        if (forward_a === 2'b01) begin
            $display("PASS: MEM/WB fallback");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: MEM/WB fallback");
            failed = failed + 1;
        end

        // TEST 3: Never forward from x0
        rs1_ex = 0;
        rd_mem = 0;
        rd_wb = 0;
        reg_write_mem = 1;
        reg_write_wb = 1;

        #10;

        if (forward_a === 2'b00) begin
            $display("PASS: x0 forwarding excluded");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: x0 forwarding exclusion");
            failed = failed + 1;
        end

        // TEST 4: Both operands forwarded simultaneously
        rs1_ex = 5;
        rs2_ex = 6;
        rd_mem = 5;
        rd_wb = 6;
        reg_write_mem = 1;
        reg_write_wb = 1;

        #10;

        if (forward_a === 2'b10 && forward_b === 2'b01) begin
            $display("PASS: Simultaneous dual forwarding");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Simultaneous dual forwarding");
            failed = failed + 1;
        end

        // Summary
        $display("--------------------------------");
        $display("FORWARDING EDGE CASE SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL FORWARDING EDGE CASES PASSED!");
        else
            $display("FORWARDING EDGE CASES FAILED!");

        $finish;
    end

endmodule
