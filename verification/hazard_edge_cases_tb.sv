
`timescale 1ns/1ps

module hazard_edge_cases_tb;

    reg mem_read_ex;
    reg [4:0] rd_ex;
    reg [4:0] rs1_id, rs2_id;
    reg uses_rs1, uses_rs2;

    wire pc_write;
    wire if_id_write;
    wire stall;

    integer passed = 0;
    integer failed = 0;

    hazard_detection_unit DUT (
        .mem_read_ex(mem_read_ex),
        .rd_ex(rd_ex),
        .rs1_id(rs1_id),
        .rs2_id(rs2_id),
        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .stall(stall)
    );

    initial begin

        // Initialize inputs
        mem_read_ex = 0;
        rd_ex = 0;
        rs1_id = 0;
        rs2_id = 0;
        uses_rs1 = 0;
        uses_rs2 = 0;

        #10;

        // TEST 1: Dependency through rs1
        mem_read_ex = 1;
        rd_ex = 5;
        rs1_id = 5;
        uses_rs1 = 1;

        #10;

        if (stall && !pc_write && !if_id_write) begin
            $display("PASS: Load dependency through rs1");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Load dependency through rs1");
            failed = failed + 1;
        end

        // TEST 2: Dependency through rs2
        rs1_id = 0;
        rs2_id = 6;
        rd_ex = 6;
        uses_rs1 = 0;
        uses_rs2 = 1;

        #10;

        if (stall && !pc_write && !if_id_write) begin
            $display("PASS: Load dependency through rs2");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Load dependency through rs2");
            failed = failed + 1;
        end

        // TEST 3: Store data dependency through rs2
        rs2_id = 7;
        rd_ex = 7;
        uses_rs2 = 1;

        #10;

        if (stall) begin
            $display("PASS: Load dependency in store data");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Load dependency in store data");
            failed = failed + 1;
        end

        // TEST 4: Different destination and source registers
        rd_ex = 8;
        rs1_id = 5;
        rs2_id = 6;
        uses_rs1 = 1;
        uses_rs2 = 1;

        #10;

        if (!stall && pc_write && if_id_write) begin
            $display("PASS: No unnecessary stall for different registers");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Unexpected stall for different registers");
            failed = failed + 1;
        end

        // TEST 5: Matching field but source is not used
        rd_ex = 5;
        rs1_id = 5;
        rs2_id = 0;
        uses_rs1 = 0;
        uses_rs2 = 0;

        #10;

        if (!stall && pc_write && if_id_write) begin
            $display("PASS: No stall when matching source is unused");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Unnecessary stall for unused source");
            failed = failed + 1;
        end

        // Summary
        $display("--------------------------------");
        $display("HAZARD EDGE CASE SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL HAZARD EDGE CASES PASSED!");
        else
            $display("HAZARD EDGE CASES FAILED!");

        $finish;
    end

endmodule
