
module mem_wb_register_tb;

    reg clk, reset;

    reg [31:0] memory_data_in;
    reg [31:0] alu_result_in;
    reg [31:0] pc_plus_4_in;
    reg [31:0] immediate_in;

    reg [4:0] rd_in;
    reg reg_write_in;
    reg [1:0] result_select_in;

    wire [31:0] memory_data_out;
    wire [31:0] alu_result_out;
    wire [31:0] pc_plus_4_out;
    wire [31:0] immediate_out;

    wire [4:0] rd_out;
    wire reg_write_out;
    wire [1:0] result_select_out;

    integer errors = 0;

    mem_wb_register dut (
        .clk(clk),
        .reset(reset),

        .memory_data_in(memory_data_in),
        .alu_result_in(alu_result_in),
        .pc_plus_4_in(pc_plus_4_in),
        .immediate_in(immediate_in),

        .rd_in(rd_in),
        .reg_write_in(reg_write_in),
        .result_select_in(result_select_in),

        .memory_data_out(memory_data_out),
        .alu_result_out(alu_result_out),
        .pc_plus_4_out(pc_plus_4_out),
        .immediate_out(immediate_out),

        .rd_out(rd_out),
        .reg_write_out(reg_write_out),
        .result_select_out(result_select_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        memory_data_in = 0;
        alu_result_in = 0;
        pc_plus_4_in = 0;
        immediate_in = 0;
        rd_in = 0;
        reg_write_in = 0;
        result_select_in = 0;

        #2;

        if ({memory_data_out, alu_result_out, pc_plus_4_out,
             immediate_out, rd_out, reg_write_out,
             result_select_out} !== 136'b0) begin
            $display("FAIL: Reset");
            errors = errors + 1;
        end
        else
            $display("PASS: Reset");

        reset = 0;

        memory_data_in = 32'hDEADBEEF;
        alu_result_in = 32'h12345678;
        pc_plus_4_in = 32'h00001004;
        immediate_in = 32'h00000ABC;
        rd_in = 5'd15;
        reg_write_in = 1;
        result_select_in = 2'b10;

        @(posedge clk);
        #1;

        if ({memory_data_out, alu_result_out, pc_plus_4_out,
             immediate_out, rd_out, reg_write_out,
             result_select_out}
            !==
            {32'hDEADBEEF, 32'h12345678, 32'h00001004,
             32'h00000ABC, 5'd15, 1'b1, 2'b10}) begin
            $display("FAIL: Signal transfer");
            errors = errors + 1;
        end
        else
            $display("PASS: Signal transfer");

        if (errors == 0)
            $display("PASS: All MEM/WB register tests passed!");
        else
            $display("FAIL: %0d test(s) failed", errors);

        $finish;
    end

endmodule
