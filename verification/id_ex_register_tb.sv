
`timescale 1ns/1ps

module id_ex_register_tb;

    reg clk, reset, flush;

    reg [31:0] pc_in, pc_plus_4_in;
    reg [31:0] read_data1_in, read_data2_in, immediate_in;
    reg [4:0] rs1_in, rs2_in, rd_in;
    reg [2:0] funct3_in;

    reg reg_write_in, mem_read_in, mem_write_in;
    reg alu_src_in, branch_in, jump_in, jalr_in;

    reg [3:0] alu_ctrl_in;
    reg [1:0] alu_a_select_in, result_select_in;

    wire [31:0] pc_out, pc_plus_4_out;
    wire [31:0] read_data1_out, read_data2_out, immediate_out;
    wire [4:0] rs1_out, rs2_out, rd_out;
    wire [2:0] funct3_out;

    wire reg_write_out, mem_read_out, mem_write_out;
    wire alu_src_out, branch_out, jump_out, jalr_out;

    wire [3:0] alu_ctrl_out;
    wire [1:0] alu_a_select_out, result_select_out;

    id_ex_register DUT (
        .clk(clk), .reset(reset), .flush(flush),

        .pc_in(pc_in),
        .pc_plus_4_in(pc_plus_4_in),
        .read_data1_in(read_data1_in),
        .read_data2_in(read_data2_in),
        .immediate_in(immediate_in),

        .rs1_in(rs1_in),
        .rs2_in(rs2_in),
        .rd_in(rd_in),
        .funct3_in(funct3_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src_in(alu_src_in),
        .branch_in(branch_in),
        .jump_in(jump_in),
        .jalr_in(jalr_in),

        .alu_ctrl_in(alu_ctrl_in),
        .alu_a_select_in(alu_a_select_in),
        .result_select_in(result_select_in),

        .pc_out(pc_out),
        .pc_plus_4_out(pc_plus_4_out),
        .read_data1_out(read_data1_out),
        .read_data2_out(read_data2_out),
        .immediate_out(immediate_out),

        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .alu_src_out(alu_src_out),
        .branch_out(branch_out),
        .jump_out(jump_out),
        .jalr_out(jalr_out),

        .alu_ctrl_out(alu_ctrl_out),
        .alu_a_select_out(alu_a_select_out),
        .result_select_out(result_select_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 0;
        flush = 0;

        pc_in = 32'h100;
        pc_plus_4_in = 32'h104;
        read_data1_in = 32'h11111111;
        read_data2_in = 32'h22222222;
        immediate_in = 32'h00000020;

        rs1_in = 5'd5;
        rs2_in = 5'd6;
        rd_in = 5'd7;
        funct3_in = 3'b010;

        reg_write_in = 1;
        mem_read_in = 1;
        mem_write_in = 0;
        alu_src_in = 1;
        branch_in = 0;
        jump_in = 1;
        jalr_in = 1;

        alu_ctrl_in = 4'b0000;
        alu_a_select_in = 2'b01;
        result_select_in = 2'b10;

        // Test 1: Asynchronous reset
        #2 reset = 1;
        #1;

        if ({pc_out, pc_plus_4_out, read_data1_out,
             read_data2_out, immediate_out,
             rs1_out, rs2_out, rd_out, funct3_out,
             reg_write_out, mem_read_out, mem_write_out,
             alu_src_out, branch_out, jump_out, jalr_out,
             alu_ctrl_out, alu_a_select_out, result_select_out}
             !== 193'b0)
            $fatal(1, "FAIL: Reset");

        $display("PASS: Reset");

        // Test 2: Normal signal transfer
        #2 reset = 0;
        @(posedge clk);
        #1;

        if ({pc_out, pc_plus_4_out, read_data1_out,
             read_data2_out, immediate_out,
             rs1_out, rs2_out, rd_out, funct3_out,
             reg_write_out, mem_read_out, mem_write_out,
             alu_src_out, branch_out, jump_out, jalr_out,
             alu_ctrl_out, alu_a_select_out, result_select_out}
             !==
            {pc_in, pc_plus_4_in, read_data1_in,
             read_data2_in, immediate_in,
             rs1_in, rs2_in, rd_in, funct3_in,
             reg_write_in, mem_read_in, mem_write_in,
             alu_src_in, branch_in, jump_in, jalr_in,
             alu_ctrl_in, alu_a_select_in, result_select_in})
            $fatal(1, "FAIL: Normal transfer");

        $display("PASS: Normal signal transfer");

        // Test 3: Flush inserts a bubble
        @(negedge clk);
        flush = 1;
        @(posedge clk);
        #1;

        if ({pc_out, pc_plus_4_out, read_data1_out,
             read_data2_out, immediate_out,
             rs1_out, rs2_out, rd_out, funct3_out,
             reg_write_out, mem_read_out, mem_write_out,
             alu_src_out, branch_out, jump_out, jalr_out,
             alu_ctrl_out, alu_a_select_out, result_select_out}
             !== 193'b0)
            $fatal(1, "FAIL: Flush");

        $display("PASS: Flush");

        $display("PASS: All ID/EX register tests passed!");
        $finish;
    end

endmodule
