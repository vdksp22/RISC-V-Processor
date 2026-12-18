
module verilator_wrapper (
    input wire clk,
    input wire reset,

    output wire [31:0] debug_pc,
    output wire [31:0] debug_instruction,

    output wire [1023:0] debug_registers,
    output wire [8191:0] debug_memory
);

    riscv_cpu #(
        .INIT_FILE("programs/label_test.hex")
    ) DUT (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    genvar i;

    generate
        for (i = 0; i < 32; i = i + 1) begin
            assign debug_registers[i*32 +: 32] =
                DUT.REG_FILE.registers[i];
        end

        for (i = 0; i < 256; i = i + 1) begin
            assign debug_memory[i*32 +: 32] =
                DUT.DATA_MEM.memory[i];
        end
    endgenerate

endmodule
