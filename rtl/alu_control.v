module alu_control (
    input  wire [1:0] alu_op,
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,

    output reg  [3:0] alu_ctrl
);

    always @(*) begin

        case (alu_op)

            // Load and Store
            2'b00:
                alu_ctrl = 4'b0000;

            // Branch
            2'b01: begin
                case (funct3)
                    3'b000: alu_ctrl = 4'b0001; // BEQ
                    3'b001: alu_ctrl = 4'b0001; // BNE
                    default: alu_ctrl = 4'b0001;
                endcase
            end

            // R-type and I-type
            default: begin

                case (funct3)

                    3'b000: begin
                        if (opcode == 7'b0110011 && funct7 == 7'b0100000)
    alu_ctrl = 4'b0001;
else
    alu_ctrl = 4'b0000;
                    end

                    3'b001:
                        alu_ctrl = 4'b0101; // SLL

                    3'b010:
                        alu_ctrl = 4'b1000; // SLT

                    3'b011:
                        alu_ctrl = 4'b1001; // SLTU

                    3'b100:
                        alu_ctrl = 4'b0100; // XOR

                    3'b101: begin
                        if (funct7 == 7'b0100000)
    alu_ctrl = 4'b0111;
else
    alu_ctrl = 4'b0110;
                    end

                    3'b110:
                        alu_ctrl = 4'b0011; // OR

                    3'b111:
                        alu_ctrl = 4'b0010; // AND

                    default:
                        alu_ctrl = 4'b0000;

                endcase
            end

        endcase
    end

endmodule
