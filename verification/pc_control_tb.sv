
`timescale 1ns/1ps

module pc_control_tb;

    reg clk, reset;
    reg [31:0] next_pc;
    wire [31:0] pc;
    wire [31:0] pc_plus_4;

    reg [31:0] branch_target, jal_target, jalr_target;
    reg branch_taken, jump, jalr;
    wire [31:0] selected_pc;

    reg [31:0] relative_pc, immediate;
    wire [31:0] relative_target;

    program_counter PC (
        .clk(clk), .reset(reset),
        .next_pc(next_pc), .pc(pc)
    );

    pc_adder PC_ADD (
        .pc(pc), .next_pc(pc_plus_4)
    );

    pc_relative_adder REL_ADD (
        .pc(relative_pc),
        .immediate(immediate),
        .target_address(relative_target)
    );

    next_pc_selector PC_SELECT (
        .pc_plus_4(pc_plus_4),
        .branch_target(branch_target),
        .jal_target(jal_target),
        .jalr_target(jalr_target),
        .branch_taken(branch_taken),
        .jump(jump),
        .jalr(jalr),
        .next_pc(selected_pc)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 0;
        next_pc = 0;
        branch_target = 0;
        jal_target = 0;
        jalr_target = 0;
        branch_taken = 0;
        jump = 0;
        jalr = 0;
        relative_pc = 0;
        immediate = 0;

        // Test 1: Asynchronous reset
        #2 reset = 1;
        #2;
        if (pc !== 32'd0)
            $fatal(1, "FAIL: PC reset");
        $display("PASS: PC reset");

        // Test 2: Sequential PC increment
        #2 reset = 0;
        next_pc = 32'd4;
        @(posedge clk); #1;
        if (pc !== 32'd4)
            $fatal(1, "FAIL: PC update");
        if (pc_plus_4 !== 32'd8)
            $fatal(1, "FAIL: PC + 4");
        $display("PASS: Sequential PC update and PC + 4");

        // Test 3: Branch target selection
        branch_target = 32'd100;
        branch_taken = 1;
        #1;
        if (selected_pc !== 32'd100)
            $fatal(1, "FAIL: Branch selection");
        $display("PASS: Branch target selection");

        // Test 4: JAL target selection
        jump = 1;
        jal_target = 32'd200;
        #1;
        if (selected_pc !== 32'd200)
            $fatal(1, "FAIL: JAL selection");
        $display("PASS: JAL target selection");

        // Test 5: JALR target selection and bit-zero clearing
        jalr = 1;
        jalr_target = 32'd301;
        #1;
        if (selected_pc !== 32'd300)
            $fatal(1, "FAIL: JALR selection");
        $display("PASS: JALR target selection");

        // Test 6: PC-relative target calculation
        relative_pc = 32'd100;
        immediate = 32'd24;
        #1;
        if (relative_target !== 32'd124)
            $fatal(1, "FAIL: PC-relative addition");
        $display("PASS: PC-relative target calculation");

        $display("PASS: All PC control tests passed!");
        $finish;
    end

endmodule
