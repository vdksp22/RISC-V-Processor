module pc_relative_adder (
    input  wire [31:0] pc,
    input  wire [31:0] immediate,
    output wire [31:0] target_address
);

    assign target_address = pc + immediate;

endmodule
