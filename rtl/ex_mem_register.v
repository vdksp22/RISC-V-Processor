
module ex_mem_register (
    input wire clk,
    input wire reset,

    // Data inputs
    input wire [31:0] alu_result_in,
    input wire [31:0] write_data_in,
    input wire [31:0] pc_plus_4_in,
    input wire [31:0] immediate_in,

    // Destination register
    input wire [4:0] rd_in,

    // Memory operation information
    input wire [2:0] funct3_in,

    // Control signals
    input wire reg_write_in,
    input wire mem_read_in,
    input wire mem_write_in,

    // Writeback selection
    input wire [1:0] result_select_in,

    // Data outputs
    output reg [31:0] alu_result_out,
    output reg [31:0] write_data_out,
    output reg [31:0] pc_plus_4_out,
    output reg [31:0] immediate_out,

    // Destination register
    output reg [4:0] rd_out,

    // Memory operation information
    output reg [2:0] funct3_out,

    // Control outputs
    output reg reg_write_out,
    output reg mem_read_out,
    output reg mem_write_out,

    // Writeback selection
    output reg [1:0] result_select_out
);

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            alu_result_out <= 32'b0;
            write_data_out <= 32'b0;
            pc_plus_4_out <= 32'b0;
            immediate_out <= 32'b0;

            rd_out <= 5'b0;
            funct3_out <= 3'b0;

            reg_write_out <= 1'b0;
            mem_read_out <= 1'b0;
            mem_write_out <= 1'b0;

            result_select_out <= 2'b0;

        end
        else begin

            alu_result_out <= alu_result_in;
            write_data_out <= write_data_in;
            pc_plus_4_out <= pc_plus_4_in;
            immediate_out <= immediate_in;

            rd_out <= rd_in;
            funct3_out <= funct3_in;

            reg_write_out <= reg_write_in;
            mem_read_out <= mem_read_in;
            mem_write_out <= mem_write_in;

            result_select_out <= result_select_in;

        end
    end

endmodule
