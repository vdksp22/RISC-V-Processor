
module instruction_memory #(
    parameter INIT_FILE = ""
)(
    input  wire [31:0] address,
    output reg  [31:0] instruction
);

    reg [31:0] memory [0:255];

    integer i;

    // Initialize memory with RISC-V NOP instructions
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'h00000013;

        // Load machine code when a file is specified
        if (INIT_FILE != "")
            $readmemh(INIT_FILE, memory);
    end

    // Read instruction using the byte address
    always @(*) begin
        if (address[31:10] != 0 || address[1:0] != 0)
            instruction = 32'h00000013;
        else
            instruction = memory[address[9:2]];
    end

endmodule
