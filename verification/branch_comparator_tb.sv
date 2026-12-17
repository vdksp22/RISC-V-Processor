
module branch_comparator_tb;

    reg [31:0] operand_a;
    reg [31:0] operand_b;
    reg [2:0] funct3;

    wire branch_taken;

    branch_comparator dut (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .funct3(funct3),
        .branch_taken(branch_taken)
    );

    task check_branch;
        input [2:0] operation;
        input [31:0] a;
        input [31:0] b;
        input expected;

        begin
            funct3 = operation;
            operand_a = a;
            operand_b = b;

            #1;

            if (branch_taken !== expected)
                $fatal(1, "FAIL: funct3=%b expected=%b actual=%b",
                       operation, expected, branch_taken);

            $display("PASS: funct3=%b branch_taken=%b",
                     operation, branch_taken);
        end
    endtask

    initial begin

        // BEQ: equal
        check_branch(3'b000, 32'd10, 32'd10, 1'b1);

        // BNE: not equal
        check_branch(3'b001, 32'd10, 32'd20, 1'b1);

        // BLT: signed less than
        check_branch(3'b100, 32'hFFFFFFFF, 32'd1, 1'b1);

        // BGE: signed greater than or equal
        check_branch(3'b101, 32'd10, 32'd10, 1'b1);

        // BLTU: unsigned less than
        check_branch(3'b110, 32'd1, 32'd10, 1'b1);

        // BGEU: unsigned greater than or equal
        check_branch(3'b111, 32'hFFFFFFFF, 32'd1, 1'b1);

        // Negative test: BEQ with unequal values
        check_branch(3'b000, 32'd10, 32'd20, 1'b0);

        // Negative test: signed BLT with positive values in reverse order
        check_branch(3'b100, 32'd20, 32'd10, 1'b0);

        $display("--------------------------------");
        $display("PASS: All branch comparator tests passed!");

        $finish;

    end

endmodule
