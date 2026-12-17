
module alu_operand_a_mux (
    input wire [31:0] register_data,
    input wire [31:0] pc,
    input wire [1:0] alu_a_select,
    output reg [31:0] alu_operand_a
);

    always @(*) begin
        case (alu_a_select)

            2'b00: alu_operand_a = register_data;

            2'b01: alu_operand_a = pc;

            2'b10: alu_operand_a = 32'b0;

            default: alu_operand_a = register_data;

        endcase
    end

endmodule
