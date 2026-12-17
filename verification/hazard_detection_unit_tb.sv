
module hazard_detection_unit_tb;

    reg mem_read_ex;
    reg [4:0] rd_ex;
    reg [4:0] rs1_id;
    reg [4:0] rs2_id;

    reg uses_rs1;
    reg uses_rs2;

    wire pc_write;
    wire if_id_write;
    wire stall;

    hazard_detection_unit dut (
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

    integer errors = 0;

    task check_hazard;
        input load_read;
        input [4:0] load_rd;
        input [4:0] source1;
        input [4:0] source2;
        input use1;
        input use2;
        input expected_pc_write;
        input expected_if_id_write;
        input expected_stall;

        begin
            mem_read_ex = load_read;
            rd_ex = load_rd;
            rs1_id = source1;
            rs2_id = source2;
            uses_rs1 = use1;
            uses_rs2 = use2;

            #1;

            if (pc_write !== expected_pc_write ||
                if_id_write !== expected_if_id_write ||
                stall !== expected_stall) begin

                $display("FAIL: Hazard test");
                errors = errors + 1;
            end
            else begin
                $display("PASS: Hazard test");
            end
        end
    endtask

    initial begin

        // Original five tests
        check_hazard(1, 5, 5, 2, 1, 1, 0, 0, 1);
        check_hazard(1, 6, 1, 6, 1, 1, 0, 0, 1);
        check_hazard(1, 5, 1, 2, 1, 1, 1, 1, 0);
        check_hazard(0, 5, 5, 2, 1, 1, 1, 1, 0);
        check_hazard(1, 0, 0, 0, 1, 1, 1, 1, 0);

        // New tests

        // ADDI: rs2 is not used, so no stall
        check_hazard(1, 6, 1, 6, 1, 0, 1, 1, 0);

        // LUI: neither source register is used
        check_hazard(1, 5, 5, 5, 0, 0, 1, 1, 0);

        // Dependency through rs1 only
        check_hazard(1, 5, 5, 2, 1, 0, 0, 0, 1);

        // Dependency through rs2 only
        check_hazard(1, 6, 1, 6, 0, 1, 0, 0, 1);

        if (errors == 0)
            $display("PASS: All 9 hazard detection tests passed!");
        else
            $display("FAIL: %0d test(s) failed", errors);

        $finish;

    end

endmodule
