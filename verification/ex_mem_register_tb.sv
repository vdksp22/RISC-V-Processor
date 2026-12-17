
module ex_mem_register_tb;

    reg clk, reset;

    reg [31:0] alu_result_in, write_data_in;
    reg [31:0] pc_plus_4_in, immediate_in;
    reg [4:0] rd_in;
    reg [2:0] funct3_in;

    reg reg_write_in, mem_read_in, mem_write_in;
    reg [1:0] result_select_in;

    wire [31:0] alu_result_out, write_data_out;
    wire [31:0] pc_plus_4_out, immediate_out;
    wire [4:0] rd_out;
    wire [2:0] funct3_out;

    wire reg_write_out, mem_read_out, mem_write_out;
    wire [1:0] result_select_out;

    integer errors = 0;

    ex_mem_register dut (
        .clk(clk),
        .reset(reset),

        .alu_result_in(alu_result_in),
        .write_data_in(write_data_in),
        .pc_plus_4_in(pc_plus_4_in),
        .immediate_in(immediate_in),

        .rd_in(rd_in),
        .funct3_in(funct3_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),

        .result_select_in(result_select_in),

        .alu_result_out(alu_result_out),
        .write_data_out(write_data_out),
        .pc_plus_4_out(pc_plus_4_out),
        .immediate_out(immediate_out),

        .rd_out(rd_out),
        .funct3_out(funct3_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),

        .result_select_out(result_select_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        alu_result_in = 0;
        write_data_in = 0;
        pc_plus_4_in = 0;
        immediate_in = 0;
        rd_in = 0;
        funct3_in = 0;
        reg_write_in = 0;
        mem_read_in = 0;
        mem_write_in = 0;
        result_select_in = 0;

        #2;

        if ({alu_result_out, write_data_out, pc_plus_4_out,
             immediate_out, rd_out, funct3_out, reg_write_out,
             mem_read_out, mem_write_out, result_select_out} !== 141'b0) begin
            $display("FAIL: Reset");
            errors = errors + 1;
        end
        else
            $display("PASS: Reset");

        reset = 0;

        alu_result_in = 32'h12345678;
        write_data_in = 32'hABCDEF01;
        pc_plus_4_in = 32'h00001004;
        immediate_in = 32'h00000ABC;
        rd_in = 5'd10;
        funct3_in = 3'b010;

        reg_write_in = 1;
        mem_read_in = 1;
        mem_write_in = 0;
        result_select_in = 2'b01;

        @(posedge clk);
        #1;

        if ({alu_result_out, write_data_out, pc_plus_4_out,
             immediate_out, rd_out, funct3_out, reg_write_out,
             mem_read_out, mem_write_out, result_select_out}
            !==
            {32'h12345678, 32'hABCDEF01, 32'h00001004,
             32'h00000ABC, 5'd10, 3'b010, 1'b1,
             1'b1, 1'b0, 2'b01}) begin
            $display("FAIL: Signal transfer");
            errors = errors + 1;
        end
        else
            $display("PASS: Signal transfer");

        if (errors == 0)
            $display("PASS: All EX/MEM register tests passed!");
        else
            $display("FAIL: %0d test(s) failed", errors);

        $finish;
    end

endmodule
