
module pipeline_registers_tb;

    reg clk, reset, flush;

    // ID/EX inputs
    reg [31:0] id_pc, id_pc_plus_4;
    reg [31:0] id_data1, id_data2, id_imm;
    reg [4:0] id_rs1, id_rs2, id_rd;
    reg [2:0] id_funct3;

    reg id_reg_write, id_mem_read, id_mem_write;
    reg id_alu_src, id_branch, id_jump, id_jalr;
    reg [3:0] id_alu_ctrl;
    reg [1:0] id_alu_a_select, id_result_select;

    // ID/EX outputs
    wire [31:0] ex_pc, ex_pc_plus_4;
    wire [31:0] ex_data1, ex_data2, ex_imm;
    wire [4:0] ex_rs1, ex_rs2, ex_rd;
    wire [2:0] ex_funct3;

    wire ex_reg_write, ex_mem_read, ex_mem_write;
    wire ex_alu_src, ex_branch, ex_jump, ex_jalr;
    wire [3:0] ex_alu_ctrl;
    wire [1:0] ex_alu_a_select, ex_result_select;

    // EX/MEM inputs
    reg [31:0] ex_alu_result, ex_write_data;
    reg [31:0] ex_mem_pc_plus_4, ex_mem_immediate;
    reg [4:0] ex_mem_rd;
    reg [2:0] ex_mem_funct3;

    reg ex_mem_reg_write, ex_mem_mem_read, ex_mem_mem_write;
    reg [1:0] ex_mem_result_select;

    // EX/MEM outputs
    wire [31:0] mem_alu_result, mem_write_data;
    wire [31:0] mem_pc_plus_4, mem_immediate;
    wire [4:0] mem_rd;
    wire [2:0] mem_funct3;

    wire mem_reg_write, mem_read, mem_write;
    wire [1:0] mem_result_select;

    // MEM/WB inputs
    reg [31:0] mem_data, mem_alu;
    reg [31:0] mem_wb_pc_plus_4_in, mem_immediate_in;
    reg [4:0] mem_wb_rd;
    reg mem_wb_reg_write;
    reg [1:0] mem_wb_result_select;

    // MEM/WB outputs
    wire [31:0] wb_memory_data, wb_alu_result;
    wire [31:0] wb_pc_plus_4, wb_immediate;
    wire [4:0] wb_rd;
    wire wb_reg_write;
    wire [1:0] wb_result_select;

    // ID/EX register
    id_ex_register id_ex (
        .clk(clk),
        .reset(reset),
        .flush(flush),

        .pc_in(id_pc),
        .pc_plus_4_in(id_pc_plus_4),
        .read_data1_in(id_data1),
        .read_data2_in(id_data2),
        .immediate_in(id_imm),

        .rs1_in(id_rs1),
        .rs2_in(id_rs2),
        .rd_in(id_rd),
        .funct3_in(id_funct3),

        .reg_write_in(id_reg_write),
        .mem_read_in(id_mem_read),
        .mem_write_in(id_mem_write),
        .alu_src_in(id_alu_src),
        .branch_in(id_branch),
        .jump_in(id_jump),
        .jalr_in(id_jalr),

        .alu_ctrl_in(id_alu_ctrl),
        .alu_a_select_in(id_alu_a_select),
        .result_select_in(id_result_select),

        .pc_out(ex_pc),
        .pc_plus_4_out(ex_pc_plus_4),
        .read_data1_out(ex_data1),
        .read_data2_out(ex_data2),
        .immediate_out(ex_imm),

        .rs1_out(ex_rs1),
        .rs2_out(ex_rs2),
        .rd_out(ex_rd),
        .funct3_out(ex_funct3),

        .reg_write_out(ex_reg_write),
        .mem_read_out(ex_mem_read),
        .mem_write_out(ex_mem_write),
        .alu_src_out(ex_alu_src),
        .branch_out(ex_branch),
        .jump_out(ex_jump),
        .jalr_out(ex_jalr),

        .alu_ctrl_out(ex_alu_ctrl),
        .alu_a_select_out(ex_alu_a_select),
        .result_select_out(ex_result_select)
    );

    // EX/MEM register
    ex_mem_register ex_mem (
        .clk(clk),
        .reset(reset),

        .alu_result_in(ex_alu_result),
        .write_data_in(ex_write_data),
        .pc_plus_4_in(ex_mem_pc_plus_4),
        .immediate_in(ex_mem_immediate),

        .rd_in(ex_mem_rd),
        .funct3_in(ex_mem_funct3),

        .reg_write_in(ex_mem_reg_write),
        .mem_read_in(ex_mem_mem_read),
        .mem_write_in(ex_mem_mem_write),

        .result_select_in(ex_mem_result_select),

        .alu_result_out(mem_alu_result),
        .write_data_out(mem_write_data),
        .pc_plus_4_out(mem_pc_plus_4),
        .immediate_out(mem_immediate),

        .rd_out(mem_rd),
        .funct3_out(mem_funct3),

        .reg_write_out(mem_reg_write),
        .mem_read_out(mem_read),
        .mem_write_out(mem_write),

        .result_select_out(mem_result_select)
    );

    // MEM/WB register
    mem_wb_register mem_wb (
        .clk(clk),
        .reset(reset),

        .memory_data_in(mem_data),
        .alu_result_in(mem_alu),
        .pc_plus_4_in(mem_wb_pc_plus_4_in),
        .immediate_in(mem_immediate_in),

        .rd_in(mem_wb_rd),
        .reg_write_in(mem_wb_reg_write),
        .result_select_in(mem_wb_result_select),

        .memory_data_out(wb_memory_data),
        .alu_result_out(wb_alu_result),
        .pc_plus_4_out(wb_pc_plus_4),
        .immediate_out(wb_immediate),

        .rd_out(wb_rd),
        .reg_write_out(wb_reg_write),
        .result_select_out(wb_result_select)
    );

    // Clock: 10 time-unit period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        flush = 0;

        // Initialize ID/EX inputs
        id_pc = 0;
        id_pc_plus_4 = 0;
        id_data1 = 0;
        id_data2 = 0;
        id_imm = 0;
        id_rs1 = 0;
        id_rs2 = 0;
        id_rd = 0;
        id_funct3 = 0;

        id_reg_write = 0;
        id_mem_read = 0;
        id_mem_write = 0;
        id_alu_src = 0;
        id_branch = 0;
        id_jump = 0;
        id_jalr = 0;

        id_alu_ctrl = 0;
        id_alu_a_select = 0;
        id_result_select = 0;

        // Initialize EX/MEM inputs
        ex_alu_result = 0;
        ex_write_data = 0;
        ex_mem_pc_plus_4 = 0;
        ex_mem_immediate = 0;
        ex_mem_rd = 0;
        ex_mem_funct3 = 0;

        ex_mem_reg_write = 0;
        ex_mem_mem_read = 0;
        ex_mem_mem_write = 0;
        ex_mem_result_select = 0;

        // Initialize MEM/WB inputs
        mem_data = 0;
        mem_alu = 0;
        mem_wb_pc_plus_4_in = 0;
        mem_immediate_in = 0;
        mem_wb_rd = 0;
        mem_wb_reg_write = 0;
        mem_wb_result_select = 0;

        // TEST 1: Reset all three registers
        #2;

        if (ex_pc !== 0 || ex_pc_plus_4 !== 0 ||
            ex_data1 !== 0 || ex_data2 !== 0 ||
            ex_rd !== 0 || ex_reg_write !== 0 ||
            mem_alu_result !== 0 || mem_reg_write !== 0 ||
            wb_memory_data !== 0 || wb_alu_result !== 0 ||
            wb_reg_write !== 0)
            $fatal(1, "FAIL: Pipeline reset");

        $display("PASS: Pipeline reset");

        // Deassert reset at the next falling edge
        @(negedge clk);
        reset = 0;

        // Prepare ID/EX inputs
        id_pc = 32'h00000100;
        id_pc_plus_4 = 32'h00000104;
        id_data1 = 32'h11111111;
        id_data2 = 32'h22222222;
        id_imm = 32'h00000010;

        id_rs1 = 1;
        id_rs2 = 2;
        id_rd = 5;
        id_funct3 = 3'b010;

        id_reg_write = 1;
        id_mem_read = 1;
        id_mem_write = 0;
        id_alu_src = 1;
        id_branch = 0;
        id_jump = 0;
        id_jalr = 0;

        id_alu_ctrl = 4'b0000;
        id_alu_a_select = 2'b00;
        id_result_select = 2'b01;

        // Prepare EX/MEM inputs
        ex_alu_result = 32'h33333333;
        ex_write_data = 32'h44444444;
        ex_mem_pc_plus_4 = 32'h00000204;
        ex_mem_immediate = 32'h00000020;
        ex_mem_rd = 6;
        ex_mem_funct3 = 3'b010;

        ex_mem_reg_write = 1;
        ex_mem_mem_read = 0;
        ex_mem_mem_write = 1;
        ex_mem_result_select = 2'b00;

        // Prepare MEM/WB inputs
        mem_data = 32'h55555555;
        mem_alu = 32'h66666666;
        mem_wb_pc_plus_4_in = 32'h00000304;
        mem_immediate_in = 32'h00000030;
        mem_wb_rd = 7;
        mem_wb_reg_write = 1;
        mem_wb_result_select = 2'b01;

        // TEST 2: Normal data transfer
        @(posedge clk);
        #1;

        if (ex_pc !== 32'h00000100 ||
            ex_pc_plus_4 !== 32'h00000104 ||
            ex_data1 !== 32'h11111111 ||
            ex_data2 !== 32'h22222222 ||
            ex_imm !== 32'h00000010 ||
            ex_rs1 !== 1 || ex_rs2 !== 2 || ex_rd !== 5 ||
            ex_funct3 !== 3'b010 ||
            ex_reg_write !== 1 ||
            ex_mem_read !== 1 ||
            ex_mem_write !== 0 ||
            ex_alu_src !== 1 ||
            ex_alu_ctrl !== 4'b0000 ||
            ex_result_select !== 2'b01)
            $fatal(1, "FAIL: ID/EX transfer");

        if (mem_alu_result !== 32'h33333333 ||
            mem_write_data !== 32'h44444444 ||
            mem_pc_plus_4 !== 32'h00000204 ||
            mem_immediate !== 32'h00000020 ||
            mem_rd !== 6 ||
            mem_funct3 !== 3'b010 ||
            mem_reg_write !== 1 ||
            mem_read !== 0 ||
            mem_write !== 1 ||
            mem_result_select !== 2'b00)
            $fatal(1, "FAIL: EX/MEM transfer");

        if (wb_memory_data !== 32'h55555555 ||
            wb_alu_result !== 32'h66666666 ||
            wb_pc_plus_4 !== 32'h00000304 ||
            wb_immediate !== 32'h00000030 ||
            wb_rd !== 7 ||
            wb_reg_write !== 1 ||
            wb_result_select !== 2'b01)
            $fatal(1, "FAIL: MEM/WB transfer");

        $display("PASS: ID/EX data and control transfer");
        $display("PASS: EX/MEM data and control transfer");
        $display("PASS: MEM/WB data and control transfer");

        // TEST 3: Flush ID/EX
        @(negedge clk);
        flush = 1;

        @(posedge clk);
        #1;

        if (ex_pc !== 0 ||
            ex_pc_plus_4 !== 0 ||
            ex_data1 !== 0 ||
            ex_data2 !== 0 ||
            ex_imm !== 0 ||
            ex_rs1 !== 0 ||
            ex_rs2 !== 0 ||
            ex_rd !== 0 ||
            ex_funct3 !== 0 ||
            ex_reg_write !== 0 ||
            ex_mem_read !== 0 ||
            ex_mem_write !== 0 ||
            ex_alu_src !== 0 ||
            ex_branch !== 0 ||
            ex_jump !== 0 ||
            ex_jalr !== 0 ||
            ex_alu_ctrl !== 0 ||
            ex_alu_a_select !== 0 ||
            ex_result_select !== 0)
            $fatal(1, "FAIL: ID/EX flush");

        $display("PASS: ID/EX flush");

        // TEST 4: Reset all three registers again
        @(negedge clk);
        flush = 0;
        reset = 1;

        #1;

        if (ex_pc !== 0 ||
            mem_alu_result !== 0 ||
            mem_write_data !== 0 ||
            wb_memory_data !== 0 ||
            wb_alu_result !== 0 ||
            wb_reg_write !== 0)
            $fatal(1, "FAIL: Pipeline reset after operation");

        $display("PASS: Pipeline reset after operation");

        $display("----------------------------------------");
        $display("PASS: All pipeline register tests passed!");

        $finish;
    end

endmodule
