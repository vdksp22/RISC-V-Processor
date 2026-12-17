
module load_use_stall_tb;

    reg clk, reset;

    reg mem_read_ex;
    reg [4:0] rd_ex, rs1_id, rs2_id;
    reg uses_rs1, uses_rs2;

    reg [31:0] instruction_in;
    reg [31:0] pc_in;
    reg reg_write_in;

    wire pc_write, if_id_write, stall;
    wire [31:0] pc, next_pc;
    wire [31:0] if_pc, if_instruction;
    wire id_reg_write;

    // Hazard detection
    hazard_detection_unit HDU (
        .mem_read_ex(mem_read_ex),
        .rd_ex(rd_ex),
        .rs1_id(rs1_id),
        .rs2_id(rs2_id),
        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .stall(stall)
    );

    // Program counter holds when pc_write is zero
    assign next_pc = pc_write ? pc + 32'd4 : pc;

    program_counter PC (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    // IF/ID holds when if_id_write is zero
    if_id_register IF_ID (
        .clk(clk),
        .reset(reset),
        .flush(1'b0),
        .stall(!if_id_write),
        .pc_in(pc_in),
        .instruction_in(instruction_in),
        .pc_out(if_pc),
        .instruction_out(if_instruction)
    );

    // ID/EX inserts a bubble when stall is asserted
    id_ex_register ID_EX (
        .clk(clk),
        .reset(reset),
        .flush(stall),
        .reg_write_in(reg_write_in),
        .reg_write_out(id_reg_write)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        mem_read_ex = 0;
        rd_ex = 0;
        rs1_id = 0;
        rs2_id = 0;
        uses_rs1 = 0;
        uses_rs2 = 0;

        pc_in = 32'h00000100;
        instruction_in = 32'h00528333;
        reg_write_in = 1;

        #2;
        reset = 0;

        // Normal pipeline cycle
        @(posedge clk);
        #1;

        if (pc !== 32'd4 ||
            if_pc !== 32'h00000100 ||
            if_instruction !== 32'h00528333 ||
            id_reg_write !== 1'b1)
            $fatal(1, "FAIL: Normal pipeline operation");

        $display("PASS: Normal pipeline operation");

        // Create a load-use dependency
        mem_read_ex = 1;
        rd_ex = 5'd5;
        rs1_id = 5'd5;
        rs2_id = 5'd6;
        uses_rs1 = 1;
        uses_rs2 = 1;

        pc_in = 32'h00000104;
        instruction_in = 32'h006283B3;

        #1;

        if (pc_write !== 0 ||
            if_id_write !== 0 ||
            stall !== 1)
            $fatal(1, "FAIL: Hazard detection response");

        $display("PASS: Hazard detection response");

        @(posedge clk);
        #1;

        if (pc !== 32'd4)
            $fatal(1, "FAIL: PC did not hold");

        $display("PASS: PC held");

        if (if_pc !== 32'h00000100 ||
            if_instruction !== 32'h00528333)
            $fatal(1, "FAIL: IF/ID did not hold");

        $display("PASS: IF/ID held");

        if (id_reg_write !== 1'b0)
            $fatal(1, "FAIL: ID/EX bubble not inserted");

        $display("PASS: ID/EX bubble inserted");

        $display("PASS: All load-use stall integration tests passed!");

        $finish;
    end

endmodule
