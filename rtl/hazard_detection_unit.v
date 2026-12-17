
module hazard_detection_unit (
    input wire mem_read_ex,
    input wire [4:0] rd_ex,

    input wire [4:0] rs1_id,
    input wire [4:0] rs2_id,

    // Indicates which source registers the ID instruction uses
    input wire uses_rs1,
    input wire uses_rs2,

    output reg pc_write,
    output reg if_id_write,
    output reg stall
);

    always @(*) begin

        // Default: normal pipeline operation
        pc_write = 1'b1;
        if_id_write = 1'b1;
        stall = 1'b0;

        // Detect a load-use dependency
        if (mem_read_ex && rd_ex != 5'd0 &&
            ((uses_rs1 && rd_ex == rs1_id) ||
             (uses_rs2 && rd_ex == rs2_id))) begin

            pc_write = 1'b0;
            if_id_write = 1'b0;
            stall = 1'b1;

        end
    end

endmodule
