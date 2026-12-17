
module alu_operand_a_mux_tb;

    reg [31:0] register_data;
    reg [31:0] pc;
    reg [1:0] alu_a_select;

    wire [31:0] alu_operand_a;

    integer errors = 0;

    alu_operand_a_mux dut (
        .register_data(register_data),
        .pc(pc),
        .alu_a_select(alu_a_select),
        .alu_operand_a(alu_operand_a)
    );

    initial begin

        register_data = 32'h12345678;
        pc = 32'h00001000;

        // Test 1: Register data
        alu_a_select = 2'b00;
        #1;

        if (alu_operand_a !== 32'h12345678) begin
            $display("FAIL: Register selection");
            errors = errors + 1;
        end
        else
            $display("PASS: Register selection");

        // Test 2: Program Counter
        alu_a_select = 2'b01;
        #1;

        if (alu_operand_a !== 32'h00001000) begin
            $display("FAIL: PC selection");
            errors = errors + 1;
        end
        else
            $display("PASS: PC selection");

        // Test 3: Constant zero
        alu_a_select = 2'b10;
        #1;

        if (alu_operand_a !== 32'b0) begin
            $display("FAIL: Zero selection");
            errors = errors + 1;
        end
        else
            $display("PASS: Zero selection");

        if (errors == 0)
            $display("PASS: All ALU operand A mux tests passed!");
        else
            $display("FAIL: %0d test(s) failed", errors);

        $finish;
    end

endmodule
