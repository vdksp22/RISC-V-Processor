
module control_unit (
    input wire [6:0] opcode,

    // Existing control outputs
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg alu_src,
    output reg branch,
    output reg jump,
    output reg [1:0] alu_op,

    // New datapath control outputs
    output reg [1:0] alu_a_select,
    output reg [1:0] result_select,
    output reg jalr,

    // Source register usage
    output reg uses_rs1,
    output reg uses_rs2
);

    always @(*) begin

        // Default values
        reg_write = 0;
        mem_read = 0;
        mem_write = 0;
        mem_to_reg = 0;
        alu_src = 0;
        branch = 0;
        jump = 0;
        alu_op = 2'b00;

        alu_a_select = 2'b00;
        result_select = 2'b00;
        jalr = 0;

        uses_rs1 = 0;
        uses_rs2 = 0;

        case (opcode)

            // R-type instructions
            7'b0110011: begin
                reg_write = 1;
                alu_op = 2'b10;
                uses_rs1 = 1;
                uses_rs2 = 1;
            end

            // I-type arithmetic instructions
            7'b0010011: begin
                reg_write = 1;
                alu_src = 1;
                alu_op = 2'b11;
                uses_rs1 = 1;
            end

            // Load instructions
            7'b0000011: begin
                reg_write = 1;
                mem_read = 1;
                mem_to_reg = 1;
                alu_src = 1;
                result_select = 2'b01;
                uses_rs1 = 1;
            end

            // Store instructions
            7'b0100011: begin
                mem_write = 1;
                alu_src = 1;
                uses_rs1 = 1;
                uses_rs2 = 1;
            end

            // Conditional branches
            7'b1100011: begin
                branch = 1;
                alu_op = 2'b01;
                uses_rs1 = 1;
                uses_rs2 = 1;
            end

            // JAL
            7'b1101111: begin
                reg_write = 1;
                jump = 1;
                result_select = 2'b10;
            end

            // JALR
            7'b1100111: begin
                reg_write = 1;
                jump = 1;
                jalr = 1;
                alu_src = 1;
                result_select = 2'b10;
                uses_rs1 = 1;
            end

            // LUI
            7'b0110111: begin
                reg_write = 1;
                alu_src = 1;
                alu_a_select = 2'b10;
                result_select = 2'b11;
            end

            // AUIPC
            7'b0010111: begin
                reg_write = 1;
                alu_src = 1;
                alu_a_select = 2'b01;
            end

            default: begin
                // All controls remain inactive
            end

        endcase
    end

endmodule
