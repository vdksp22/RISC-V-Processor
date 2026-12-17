
`timescale 1ns/1ps

module data_memory_tb;

    reg clk;
    reg mem_read, mem_write;
    reg [31:0] address, write_data;
    reg [2:0] funct3;
    wire [31:0] read_data;

    data_memory DUT (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .funct3(funct3),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task store;
        input [31:0] addr;
        input [31:0] data;
        input [2:0] size;
        begin
            @(negedge clk);
            address = addr;
            write_data = data;
            funct3 = size;
            mem_write = 1;
            @(posedge clk);
            #1 mem_write = 0;
        end
    endtask

    task load_check;
        input [31:0] addr;
        input [2:0] size;
        input [31:0] expected;
        begin
            address = addr;
            funct3 = size;
            mem_read = 1;
            #1;
            if (read_data !== expected)
                $fatal(1, "FAIL: Load address=%h funct3=%b expected=%h actual=%h",
                       addr, size, expected, read_data);
            $display("PASS: Load address=%h funct3=%b result=%h",
                     addr, size, read_data);
            mem_read = 0;
        end
    endtask

    initial begin
        clk = 0;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;
        funct3 = 0;

        // Initialize word: 80 FF 7F 01
        store(32'd0, 32'h80FF7F01, 3'b010);

        // LW
        load_check(32'd0, 3'b010, 32'h80FF7F01);

        // LB: signed byte loads
        load_check(32'd0, 3'b000, 32'h00000001);
        load_check(32'd1, 3'b000, 32'h0000007F);
        load_check(32'd2, 3'b000, 32'hFFFFFFFF);
        load_check(32'd3, 3'b000, 32'hFFFFFF80);

        // LBU: unsigned byte load
        load_check(32'd2, 3'b100, 32'h000000FF);

        // LH: signed halfword loads
        load_check(32'd0, 3'b001, 32'h00007F01);
        load_check(32'd2, 3'b001, 32'hFFFF80FF);

        // LHU: unsigned halfword load
        load_check(32'd2, 3'b101, 32'h000080FF);

        // SB: Replace byte at address 1
        store(32'd1, 32'h000000AA, 3'b000);
        load_check(32'd0, 3'b010, 32'h80FFAA01);

        // SH: Replace upper halfword
        store(32'd2, 32'h00001234, 3'b001);
        load_check(32'd0, 3'b010, 32'h1234AA01);

        // Misaligned halfword store must not modify memory
        store(32'd1, 32'h0000FFFF, 3'b001);
        load_check(32'd0, 3'b010, 32'h1234AA01);

        // Misaligned word store must not modify memory
        store(32'd2, 32'hFFFFFFFF, 3'b010);
        load_check(32'd0, 3'b010, 32'h1234AA01);

        $display("PASS: All data memory tests passed!");
        $finish;
    end

endmodule
