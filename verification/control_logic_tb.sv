
`timescale 1ns/1ps

module control_logic_tb;

    reg [6:0] opcode;
    wire reg_write, mem_read, mem_write;
    wire mem_to_reg, alu_src, branch, jump;
    wire [1:0] alu_op;

    reg [1:0] alu_op_in;
    reg [6:0] alu_opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;
    wire [3:0] alu_ctrl;

    control_unit CU (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op)
    );

    alu_control AC (
        .alu_op(alu_op_in),
        .opcode(alu_opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_ctrl(alu_ctrl)
    );

    task check_control;
        input [6:0] op;
        input expected_reg_write;
        input expected_mem_read;
        input expected_mem_write;
        input expected_mem_to_reg;
        input expected_alu_src;
        input expected_branch;
        input expected_jump;
        input [1:0] expected_alu_op;
        begin
            opcode = op;
            #1;

            if ({reg_write, mem_read, mem_write, mem_to_reg,
                 alu_src, branch, jump, alu_op} !==
                {expected_reg_write, expected_mem_read,
                 expected_mem_write, expected_mem_to_reg,
                 expected_alu_src, expected_branch,
                 expected_jump, expected_alu_op})
                $fatal(1, "FAIL: Control unit opcode %b", op);

            $display("PASS: Control unit opcode %b", op);
        end
    endtask

    task check_alu;
        input [1:0] operation;
        input [6:0] op;
        input [2:0] f3;
        input [6:0] f7;
        input [3:0] expected;
        begin
            alu_op_in = operation;
            alu_opcode = op;
            funct3 = f3;
            funct7 = f7;
            #1;

            if (alu_ctrl !== expected)
                $fatal(1, "FAIL: ALU control funct3=%b funct7=%b", f3, f7);

            $display("PASS: ALU control funct3=%b funct7=%b", f3, f7);
        end
    endtask

    initial begin
        opcode = 0;
        alu_op_in = 0;
        alu_opcode = 0;
        funct3 = 0;
        funct7 = 0;

        // Control unit tests
        check_control(7'b0110011, 1,0,0,0,0,0,0,2'b10); // R-type
        check_control(7'b0010011, 1,0,0,0,1,0,0,2'b11); // I-type
        check_control(7'b0000011, 1,1,0,1,1,0,0,2'b00); // Load
        check_control(7'b0100011, 0,0,1,0,1,0,0,2'b00); // Store
        check_control(7'b1100011, 0,0,0,0,0,1,0,2'b01); // Branch
        check_control(7'b1101111, 1,0,0,0,0,0,1,2'b00); // JAL
        check_control(7'b1100111, 1,0,0,0,1,0,1,2'b00); // JALR
        check_control(7'b0110111, 1,0,0,0,1,0,0,2'b00); // LUI
        check_control(7'b0010111, 1,0,0,0,1,0,0,2'b00); // AUIPC
        check_control(7'b0000000, 0,0,0,0,0,0,0,2'b00); // Invalid

        // ALU control tests
        check_alu(2'b00, 7'b0000011, 3'b000, 7'b0000000, 4'b0000); // ADD
        check_alu(2'b01, 7'b1100011, 3'b000, 7'b0000000, 4'b0001); // Branch SUB
        check_alu(2'b10, 7'b0110011, 3'b000, 7'b0000000, 4'b0000); // ADD
        check_alu(2'b10, 7'b0110011, 3'b000, 7'b0100000, 4'b0001); // SUB
        check_alu(2'b10, 7'b0110011, 3'b111, 7'b0000000, 4'b0010); // AND
        check_alu(2'b10, 7'b0110011, 3'b110, 7'b0000000, 4'b0011); // OR
        check_alu(2'b10, 7'b0110011, 3'b100, 7'b0000000, 4'b0100); // XOR
        check_alu(2'b10, 7'b0110011, 3'b001, 7'b0000000, 4'b0101); // SLL
        check_alu(2'b10, 7'b0110011, 3'b101, 7'b0000000, 4'b0110); // SRL
        check_alu(2'b10, 7'b0110011, 3'b101, 7'b0100000, 4'b0111); // SRA
        check_alu(2'b10, 7'b0110011, 3'b010, 7'b0000000, 4'b1000); // SLT
        check_alu(2'b10, 7'b0110011, 3'b011, 7'b0000000, 4'b1001); // SLTU
        check_alu(2'b11, 7'b0010011, 3'b000, 7'b0000000, 4'b0000); // ADDI
        check_alu(2'b11, 7'b0010011, 3'b111, 7'b0000000, 4'b0010); // ANDI
        check_alu(2'b11, 7'b0010011, 3'b101, 7'b0100000, 4'b0111); // SRAI

        $display("PASS: All control logic tests passed!");
        $finish;
    end

endmodule
