module riscv_cpu #(
    parameter INIT_FILE = ""
)(
    input wire clk,
    input wire reset,

    output wire [31:0] debug_pc,
    output wire [31:0] debug_instruction
);

    // =========================================
    // FORWARDING SIGNAL DECLARATIONS
    // =========================================

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    wire [31:0] forwarded_data_a;
    wire [31:0] forwarded_data_b;

    wire [31:0] mem_forward_data;
    wire [31:0] memory_read_data;

    // =========================================
    // IF STAGE - INSTRUCTION FETCH
    // =========================================

    wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] sequential_pc;
    wire [31:0] instruction;

    wire [31:0] if_id_pc;
    wire [31:0] if_id_instruction;

    wire redirect;

    // Hazard detection and pipeline control signals
    wire stall_request;
    wire pc_write;
    wire if_id_write;
    wire if_id_flush;
    wire id_ex_flush;

    program_counter PC (
        .clk(clk),
        .reset(reset),
        .next_pc(pc_write ? next_pc : pc),
        .pc(pc)
    );

    pc_adder PC_ADD (
        .pc(pc),
        .next_pc(sequential_pc)
    );

    instruction_memory #(
        .INIT_FILE(INIT_FILE)
    ) IMEM (
        .address(pc),
        .instruction(instruction)
    );

    if_id_register IF_ID (
        .clk(clk),
        .reset(reset),
        .flush(if_id_flush),
        .stall(!if_id_write),
        .pc_in(pc),
        .instruction_in(instruction),
        .pc_out(if_id_pc),
        .instruction_out(if_id_instruction)
    );

    // =========================================
    // ID STAGE - INSTRUCTION DECODE
    // =========================================

    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [4:0] rd;

    wire [2:0] funct3;
    wire [6:0] funct7;
    wire [6:0] opcode;

    assign opcode = if_id_instruction[6:0];
    assign rd     = if_id_instruction[11:7];
    assign funct3 = if_id_instruction[14:12];
    assign rs1    = if_id_instruction[19:15];
    assign rs2    = if_id_instruction[24:20];
    assign funct7 = if_id_instruction[31:25];

    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] immediate;

    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire mem_to_reg;
    wire alu_src;
    wire branch;
    wire jump;
    wire jalr;

    wire [1:0] alu_op;
    wire [1:0] alu_a_select;
    wire [1:0] result_select;

    wire uses_rs1;
    wire uses_rs2;

    wire [3:0] alu_ctrl;

    wire [31:0] id_pc_plus_4;

    assign id_pc_plus_4 = if_id_pc + 32'd4;

    // =========================================
    // WB SIGNALS - REGISTER FILE CONNECTION
    // =========================================

    wire [31:0] wb_memory_data;
    wire [31:0] wb_alu_result;
    wire [31:0] wb_pc_plus_4;
    wire [31:0] wb_immediate;

    wire [4:0] wb_rd;
    wire wb_reg_write;
    wire [1:0] wb_result_select;

    wire [31:0] writeback_data;

    register_file REG_FILE (
        .clk(clk),
        .reset(reset),
        .reg_write(wb_reg_write),
        .read_addr1(rs1),
        .read_addr2(rs2),
        .write_addr(wb_rd),
        .write_data(writeback_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // =========================================
    // IMMEDIATE GENERATOR
    // =========================================

    immediate_generator IMM_GEN (
        .instruction(if_id_instruction),
        .immediate(immediate)
    );

    // =========================================
    // MAIN CONTROL UNIT
    // =========================================

    control_unit CONTROL (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op),
        .alu_a_select(alu_a_select),
        .result_select(result_select),
        .jalr(jalr),
        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2)
    );

    // =========================================
    // ALU CONTROL
    // =========================================

    alu_control ALU_CONTROL (
        .alu_op(alu_op),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_ctrl(alu_ctrl)
    );

    // =========================================
    // ID/EX PIPELINE REGISTER
    // =========================================

    wire [31:0] ex_pc;
    wire [31:0] ex_pc_plus_4;
    wire [31:0] ex_read_data1;
    wire [31:0] ex_read_data2;
    wire [31:0] ex_immediate;

    wire [4:0] ex_rs1;
    wire [4:0] ex_rs2;
    wire [4:0] ex_rd;

    wire [2:0] ex_funct3;

    wire ex_reg_write;
    wire ex_mem_read;
    wire ex_mem_write;
    wire ex_alu_src;
    wire ex_branch;
    wire ex_jump;
    wire ex_jalr;

    wire [3:0] ex_alu_ctrl;
    wire [1:0] ex_alu_a_select;
    wire [1:0] ex_result_select;

    id_ex_register ID_EX (
        .clk(clk),
        .reset(reset),
        .flush(id_ex_flush),

        .pc_in(if_id_pc),
        .pc_plus_4_in(id_pc_plus_4),
        .read_data1_in(read_data1),
        .read_data2_in(read_data2),
        .immediate_in(immediate),

        .rs1_in(rs1),
        .rs2_in(rs2),
        .rd_in(rd),

        .funct3_in(funct3),

        .reg_write_in(reg_write),
        .mem_read_in(mem_read),
        .mem_write_in(mem_write),
        .alu_src_in(alu_src),
        .branch_in(branch),
        .jump_in(jump),
        .jalr_in(jalr),

        .alu_ctrl_in(alu_ctrl),
        .alu_a_select_in(alu_a_select),
        .result_select_in(result_select),

        .pc_out(ex_pc),
        .pc_plus_4_out(ex_pc_plus_4),
        .read_data1_out(ex_read_data1),
        .read_data2_out(ex_read_data2),
        .immediate_out(ex_immediate),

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

    // =========================================
    // HAZARD DETECTION UNIT
    // =========================================

    hazard_detection_unit HAZARD_DETECT (
        .mem_read_ex(ex_mem_read),
        .rd_ex(ex_rd),

        .rs1_id(rs1),
        .rs2_id(rs2),

        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2),

        .pc_write(),
        .if_id_write(),
        .stall(stall_request)
    );

    // =========================================
    // PIPELINE CONTROL UNIT
    // =========================================

    pipeline_control_unit PIPELINE_CONTROL (
        .stall_request(stall_request),
        .redirect_request(redirect),

        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .if_id_flush(if_id_flush),
        .id_ex_flush(id_ex_flush)
    );

    // =========================================
    // EX STAGE - FORWARDED OPERANDS
    // =========================================

    wire [31:0] alu_operand_a;
    wire [31:0] alu_operand_b;

    wire [31:0] alu_result;
    wire alu_zero;

    // Operand A selection: register, PC or zero
    alu_operand_a_mux ALU_A_MUX (
        .register_data(forwarded_data_a),
        .pc(ex_pc),
        .alu_a_select(ex_alu_a_select),
        .alu_operand_a(alu_operand_a)
    );

    // Operand B selection: forwarded register or immediate
    alu_operand_mux ALU_B_MUX (
        .register_data(forwarded_data_b),
        .immediate(ex_immediate),
        .alu_src(ex_alu_src),
        .alu_operand_b(alu_operand_b)
    );

    // ALU
    alu ALU (
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),
        .alu_control(ex_alu_ctrl),
        .alu_result(alu_result),
        .zero(alu_zero)
    );

    // =========================================
    // EX STAGE - BRANCH AND JUMP
    // =========================================

    wire branch_condition;
    wire branch_taken;

    wire [31:0] branch_target;
    wire [31:0] jalr_target;

    // Branch comparison uses forwarded operands
    branch_comparator BRANCH_COMPARE (
        .operand_a(forwarded_data_a),
        .operand_b(forwarded_data_b),
        .funct3(ex_funct3),
        .branch_taken(branch_condition)
    );

    assign branch_taken = ex_branch && branch_condition;

    // Branch target = PC + immediate
    pc_relative_adder BRANCH_TARGET_ADD (
        .pc(ex_pc),
        .immediate(ex_immediate),
        .target_address(branch_target)
    );

    // JALR target uses forwarded rs1
    pc_relative_adder JALR_TARGET_ADD (
        .pc(forwarded_data_a),
        .immediate(ex_immediate),
        .target_address(jalr_target)
    );

    assign redirect = branch_taken || ex_jump;

    next_pc_selector NEXT_PC (
        .pc_plus_4(sequential_pc),
        .branch_target(branch_target),
        .jal_target(branch_target),
        .jalr_target(jalr_target),
        .branch_taken(branch_taken),
        .jump(ex_jump),
        .jalr(ex_jalr),
        .next_pc(next_pc)
    );

    // =========================================
    // EX/MEM PIPELINE REGISTER
    // =========================================

    wire [31:0] mem_alu_result;
    wire [31:0] mem_write_data;
    wire [31:0] mem_pc_plus_4;
    wire [31:0] mem_immediate;

    wire [4:0] mem_rd;
    wire [2:0] mem_funct3;

    wire mem_reg_write;
    wire mem_mem_read;
    wire mem_mem_write;

    wire [1:0] mem_result_select;

    ex_mem_register EX_MEM (
        .clk(clk),
        .reset(reset),

        .alu_result_in(alu_result),
        .write_data_in(forwarded_data_b),
        .pc_plus_4_in(ex_pc_plus_4),
        .immediate_in(ex_immediate),

        .rd_in(ex_rd),
        .funct3_in(ex_funct3),

        .reg_write_in(ex_reg_write),
        .mem_read_in(ex_mem_read),
        .mem_write_in(ex_mem_write),

        .result_select_in(ex_result_select),

        .alu_result_out(mem_alu_result),
        .write_data_out(mem_write_data),
        .pc_plus_4_out(mem_pc_plus_4),
        .immediate_out(mem_immediate),

        .rd_out(mem_rd),
        .funct3_out(mem_funct3),

        .reg_write_out(mem_reg_write),
        .mem_read_out(mem_mem_read),
        .mem_write_out(mem_mem_write),

        .result_select_out(mem_result_select)
    );

    // =========================================
    // MEM STAGE - DATA MEMORY
    // =========================================

    data_memory DATA_MEM (
        .clk(clk),
        .mem_read(mem_mem_read),
        .mem_write(mem_mem_write),
        .address(mem_alu_result),
        .write_data(mem_write_data),
        .funct3(mem_funct3),
        .read_data(memory_read_data)
    );

    // =========================================
    // MEM STAGE - FORWARDING RESULT
    // =========================================

    // Select the actual result produced by the MEM-stage
    // instruction, including load data when applicable.
    writeback_mux MEM_FORWARD_MUX (
        .alu_result(mem_alu_result),
        .memory_data(memory_read_data),
        .pc_plus_4(mem_pc_plus_4),
        .immediate(mem_immediate),
        .result_select(mem_result_select),
        .writeback_data(mem_forward_data)
    );

    // =========================================
    // FORWARDING UNIT
    // =========================================

    forwarding_unit FORWARD_UNIT (
        .rs1_ex(ex_rs1),
        .rs2_ex(ex_rs2),

        .rd_mem(mem_rd),
        .reg_write_mem(mem_reg_write),

        .rd_wb(wb_rd),
        .reg_write_wb(wb_reg_write),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    // =========================================
    // FORWARDING MULTIPLEXERS
    // =========================================

    forwarding_mux FORWARD_MUX_A (
        .original_data(ex_read_data1),
        .mem_data(mem_forward_data),
        .wb_data(writeback_data),
        .forward_select(forward_a),
        .forwarded_data(forwarded_data_a)
    );

    forwarding_mux FORWARD_MUX_B (
        .original_data(ex_read_data2),
        .mem_data(mem_forward_data),
        .wb_data(writeback_data),
        .forward_select(forward_b),
        .forwarded_data(forwarded_data_b)
    );

    // =========================================
    // MEM/WB PIPELINE REGISTER
    // =========================================

    mem_wb_register MEM_WB (
        .clk(clk),
        .reset(reset),

        .memory_data_in(memory_read_data),
        .alu_result_in(mem_alu_result),
        .pc_plus_4_in(mem_pc_plus_4),
        .immediate_in(mem_immediate),

        .rd_in(mem_rd),

        .reg_write_in(mem_reg_write),
        .result_select_in(mem_result_select),

        .memory_data_out(wb_memory_data),
        .alu_result_out(wb_alu_result),
        .pc_plus_4_out(wb_pc_plus_4),
        .immediate_out(wb_immediate),

        .rd_out(wb_rd),

        .reg_write_out(wb_reg_write),
        .result_select_out(wb_result_select)
    );

    // =========================================
    // WB STAGE - WRITEBACK
    // =========================================

    writeback_mux WB_MUX (
        .alu_result(wb_alu_result),
        .memory_data(wb_memory_data),
        .pc_plus_4(wb_pc_plus_4),
        .immediate(wb_immediate),

        .result_select(wb_result_select),
        .writeback_data(writeback_data)
    );

    // =========================================
    // DEBUG OUTPUTS
    // =========================================

    assign debug_pc = pc;
    assign debug_instruction = if_id_instruction;

endmodule