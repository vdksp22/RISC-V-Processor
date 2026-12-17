
module control_unit_extended_tb;

    reg [6:0] opcode;

    wire [1:0] alu_a_select;
    wire [1:0] result_select;
    wire jalr;
    wire uses_rs1;
    wire uses_rs2;

    integer errors = 0;

    control_unit dut (
        .opcode(opcode),
        .alu_a_select(alu_a_select),
        .result_select(result_select),
        .jalr(jalr),
        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2)
    );

    task check_control;
        input [6:0] op;
        input [1:0] expected_alu_a;
        input [1:0] expected_result;
        input expected_jalr;
        input expected_rs1;
        input expected_rs2;

        begin
            opcode = op;
            #1;

            if ({alu_a_select, result_select, jalr,
                 uses_rs1, uses_rs2} !==
                {expected_alu_a, expected_result, expected_jalr,
                 expected_rs1, expected_rs2}) begin

                $display("FAIL: Opcode %b", op);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Opcode %b", op);
            end
        end
    endtask

    initial begin

        // R-type
        check_control(7'b0110011, 2'b00, 2'b00, 0, 1, 1);

        // I-type arithmetic
        check_control(7'b0010011, 2'b00, 2'b00, 0, 1, 0);

        // Load
        check_control(7'b0000011, 2'b00, 2'b01, 0, 1, 0);

        // Store
        check_control(7'b0100011, 2'b00, 2'b00, 0, 1, 1);

        // Branch
        check_control(7'b1100011, 2'b00, 2'b00, 0, 1, 1);

        // JAL
        check_control(7'b1101111, 2'b00, 2'b10, 0, 0, 0);

        // JALR
        check_control(7'b1100111, 2'b00, 2'b10, 1, 1, 0);

        // LUI
        check_control(7'b0110111, 2'b10, 2'b11, 0, 0, 0);

        // AUIPC
        check_control(7'b0010111, 2'b01, 2'b00, 0, 0, 0);

        // Invalid instruction
        check_control(7'b0000000, 2'b00, 2'b00, 0, 0, 0);

        if (errors == 0)
            $display("PASS: All extended control unit tests passed!");
        else
            $display("FAIL: %0d test(s) failed", errors);

        $finish;

    end

endmodule
