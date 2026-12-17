
module alu_tb;

    reg [31:0] operand_a;
    reg [31:0] operand_b;
    reg [3:0] alu_control;

    wire [31:0] alu_result;
    wire zero;

    alu dut (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .alu_control(alu_control),
        .alu_result(alu_result),
        .zero(zero)
    );

    task check_result;
        input [3:0] control;
        input [31:0] a;
        input [31:0] b;
        input [31:0] expected;

        begin
            alu_control = control;
            operand_a = a;
            operand_b = b;

            #1;

            if (alu_result !== expected)
                $fatal(1, "FAIL: control=%b expected=%h actual=%h",
                       control, expected, alu_result);

            if (zero !== (expected == 32'b0))
                $fatal(1, "FAIL: Zero flag incorrect");

            $display("PASS: ALU control=%b result=%h",
                     control, alu_result);
        end
    endtask

    initial begin

        check_result(4'b0000, 32'd10, 32'd5, 32'd15); 
        check_result(4'b0001, 32'd10, 32'd5, 32'd5);
        check_result(4'b0010, 32'hF0, 32'h0F, 32'h00);
        check_result(4'b0011, 32'hF0, 32'h0F, 32'hFF);
        check_result(4'b0100, 32'hF0, 32'h0F, 32'hFF);
        check_result(4'b0101, 32'd1, 32'd4, 32'd16);
        check_result(4'b0110, 32'd32, 32'd2, 32'd8);
        check_result(4'b0111, 32'h80000000, 32'd1, 32'hC0000000);
        check_result(4'b1000, 32'hFFFFFFFF, 32'd1, 32'd1);
        check_result(4'b1001, 32'hFFFFFFFF, 32'd1, 32'd0);

        $display("--------------------------------");
        $display("PASS: All ALU tests passed!");
        $finish;

    end

endmodule
