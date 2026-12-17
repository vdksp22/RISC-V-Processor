
module immediate_generator_tb;

    reg [31:0] instruction;
    wire [31:0] immediate;

    immediate_generator dut (
        .instruction(instruction),
        .immediate(immediate)
    );

    initial begin

        // Test 1: I-type immediate = 10
        instruction = 32'h00A00093;
        #1;

        if (immediate !== 32'd10)
            $fatal(1, "FAIL: I-type immediate");

        $display("PASS: I-type immediate");

        // Test 2: S-type immediate = 10
        instruction = 32'h00A00523;
        #1;

        if (immediate !== 32'd10)
            $fatal(1, "FAIL: S-type immediate");

        $display("PASS: S-type immediate");

        // Test 3: B-type immediate = 8
        instruction = 32'h00000463;
        #1;

        if (immediate !== 32'd8)
            $fatal(1, "FAIL: B-type immediate");

        $display("PASS: B-type immediate");

        // Test 4: U-type immediate = 0x12345000
        instruction = 32'h12345037;
        #1;

        if (immediate !== 32'h12345000)
            $fatal(1, "FAIL: U-type immediate");

        $display("PASS: U-type immediate");

        // Test 5: J-type immediate = 8
        instruction = 32'h0080006F;
        #1;

        if (immediate !== 32'd8)
            $fatal(1, "FAIL: J-type immediate");

        $display("PASS: J-type immediate");

        // Test 6: Negative I-type immediate = -1
        instruction = 32'hFFF00093;
        #1;

        if (immediate !== 32'hFFFFFFFF)
            $fatal(1, "FAIL: Negative I-type sign extension");

        $display("PASS: Negative I-type sign extension");

        $display("--------------------------------");
        $display("PASS: All immediate generator tests passed!");

        $finish;

    end

endmodule
