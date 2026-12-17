
module register_file_tb;

    reg clk;
    reg reset;
    reg reg_write;

    reg [4:0] read_addr1;
    reg [4:0] read_addr2;
    reg [4:0] write_addr;

    reg [31:0] write_data;

    wire [31:0] read_data1;
    wire [31:0] read_data2;

    register_file dut (
        .clk(clk),
        .reset(reset),
        .reg_write(reg_write),
        .read_addr1(read_addr1),
        .read_addr2(read_addr2),
        .write_addr(write_addr),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        reg_write = 0;
        read_addr1 = 0;
        read_addr2 = 0;
        write_addr = 0;
        write_data = 0;

        #2;
        reset = 0;

        // Test 1: Write to register x5
        @(negedge clk);
        reg_write = 1;
        write_addr = 5;
        write_data = 32'h12345678;

        @(posedge clk);
        #1;

        read_addr1 = 5;
        #1;

        if (read_data1 !== 32'h12345678)
            $fatal(1, "FAIL: Register write/read");

        $display("PASS: Register write/read");

        // Test 2: Write to register x6
        @(negedge clk);
        write_addr = 6;
        write_data = 32'hABCDEF01;

        @(posedge clk);
        #1;

        read_addr2 = 6;
        #1;

        if (read_data2 !== 32'hABCDEF01)
            $fatal(1, "FAIL: Second read port");

        $display("PASS: Dual read ports");

        // Test 3: x0 must always remain zero
        @(negedge clk);
        write_addr = 0;
        write_data = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        read_addr1 = 0;
        #1;

        if (read_data1 !== 32'b0)
            $fatal(1, "FAIL: x0 is not zero");

        $display("PASS: x0 protection");

        // Test 4: Reset registers
        @(negedge clk);
        reset = 1;
        #1;

        read_addr1 = 5;
        #1;

        if (read_data1 !== 32'b0)
            $fatal(1, "FAIL: Register reset");

        $display("PASS: Register reset");

        $display("--------------------------------");
        $display("PASS: All register file tests passed!");

        $finish;

    end

endmodule
