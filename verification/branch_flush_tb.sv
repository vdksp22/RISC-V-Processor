
module branch_flush_tb;

    reg clk, reset;

    reg [31:0] branch_target;
    reg [31:0] jal_target;
    reg [31:0] jalr_target;

    reg branch_taken, jump, jalr;

    wire [31:0] pc_plus_4;
    wire [31:0] next_pc;
    wire [31:0] pc;

    wire redirect;
    wire [31:0] if_pc;
    wire [31:0] if_instruction;

    reg [31:0] pc_in, instruction_in;

    reg [31:0] id_pc_in, id_pc_plus_4_in;
    reg [31:0] id_read1_in, id_read2_in, id_immediate_in;

    reg [4:0] id_rs1_in, id_rs2_in, id_rd_in;
    reg [2:0] id_funct3_in;

    reg id_reg_write_in, id_mem_read_in, id_mem_write_in;
    reg id_alu_src_in, id_branch_in, id_jump_in, id_jalr_in;

    reg [3:0] id_alu_ctrl_in;
    reg [1:0] id_alu_a_select_in, id_result_select_in;

    wire [31:0] id_pc_out;
    wire [4:0] id_rd_out;
    wire id_reg_write_out;
    wire id_mem_write_out;

    assign pc_plus_4 = pc + 32'd4;

    assign redirect = branch_taken | jump | jalr;

    next_pc_selector NPC (
        .pc_plus_4(pc_plus_4),
        .branch_target(branch_target),
        .jal_target(jal_target),
        .jalr_target(jalr_target),
        .branch_taken(branch_taken),
        .jump(jump),
        .jalr(jalr),
        .next_pc(next_pc)
    );

    program_counter PC (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    if_id_register IF_ID (
        .clk(clk),
        .reset(reset),
        .flush(redirect),
        .stall(1'b0),
        .pc_in(pc_in),
        .instruction_in(instruction_in),
        .pc_out(if_pc),
        .instruction_out(if_instruction)
    );

    id_ex_register ID_EX (
        .clk(clk),
        .reset(reset),
        .flush(redirect),

        .pc_in(id_pc_in),
        .pc_plus_4_in(id_pc_plus_4_in),
        .read_data1_in(id_read1_in),
        .read_data2_in(id_read2_in),
        .immediate_in(id_immediate_in),

        .rs1_in(id_rs1_in),
        .rs2_in(id_rs2_in),
        .rd_in(id_rd_in),

        .funct3_in(id_funct3_in),

        .reg_write_in(id_reg_write_in),
        .mem_read_in(id_mem_read_in),
        .mem_write_in(id_mem_write_in),
        .alu_src_in(id_alu_src_in),
        .branch_in(id_branch_in),
        .jump_in(id_jump_in),
        .jalr_in(id_jalr_in),

        .alu_ctrl_in(id_alu_ctrl_in),
        .alu_a_select_in(id_alu_a_select_in),
        .result_select_in(id_result_select_in),

        .pc_out(id_pc_out),
        .rd_out(id_rd_out),
        .reg_write_out(id_reg_write_out),
        .mem_write_out(id_mem_write_out)
    );

    always #5 clk = ~clk;

    task check_redirect;
        input [31:0] expected_pc;
        begin
            @(posedge clk);
            #1;

            if (pc !== expected_pc)
                $fatal(1, "FAIL: Incorrect redirect PC");

            if (if_pc !== 32'b0 ||
                if_instruction !== 32'h00000013)
                $fatal(1, "FAIL: IF/ID was not flushed");

            if (id_pc_out !== 32'b0 ||
                id_rd_out !== 5'b0 ||
                id_reg_write_out !== 1'b0 ||
                id_mem_write_out !== 1'b0)
                $fatal(1, "FAIL: ID/EX bubble was not inserted");
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;

        branch_target = 32'h00000040;
        jal_target = 32'h00000080;
        jalr_target = 32'h000000A3;

        branch_taken = 0;
        jump = 0;
        jalr = 0;

        pc_in = 32'h00000004;
        instruction_in = 32'h00528333;

        id_pc_in = 32'h00000004;
        id_pc_plus_4_in = 32'h00000008;
        id_read1_in = 32'h11111111;
        id_read2_in = 32'h22222222;
        id_immediate_in = 32'h00000010;

        id_rs1_in = 5'd1;
        id_rs2_in = 5'd2;
        id_rd_in = 5'd3;
        id_funct3_in = 3'b000;

        id_reg_write_in = 1;
        id_mem_read_in = 1;
        id_mem_write_in = 1;
        id_alu_src_in = 1;
        id_branch_in = 1;
        id_jump_in = 1;
        id_jalr_in = 1;

        id_alu_ctrl_in = 4'b0001;
        id_alu_a_select_in = 2'b00;
        id_result_select_in = 2'b00;

        #2;
        reset = 0;

        // Load nonzero values into pipeline registers
        @(posedge clk);
        #1;

        // Test 1: Conditional branch
        branch_taken = 1;
        check_redirect(32'h00000040);
        $display("PASS: Branch redirect and flush");

        // Test 2: JAL
        branch_taken = 0;
        jump = 1;
        check_redirect(32'h00000080);
        $display("PASS: JAL redirect and flush");

        // Test 3: JALR clears target bit zero
        jump = 0;
        jalr = 1;
        check_redirect(32'h000000A2);
        $display("PASS: JALR redirect and flush");

        $display("PASS: All branch/jump flush tests passed!");

        $finish;
    end

endmodule
