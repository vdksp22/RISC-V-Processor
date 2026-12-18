
`timescale 1ns/1ps

module performance_tb;

    reg clk;
    reg reset;

    reg [9:0] committed_pc_seen;
    integer instruction_index;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

    integer cycles;
    integer committed_instructions;

    real cpi;
    real throughput_mips;

    riscv_cpu #(
        .INIT_FILE("programs/performance_test.hex")
    ) DUT (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!reset) begin

            cycles = cycles + 1;

            #1;

            if (DUT.wb_pc_plus_4 >= 32'd4 &&
                DUT.wb_pc_plus_4 <= 32'd40 &&
                DUT.wb_pc_plus_4[1:0] == 2'b00) begin

                instruction_index =
                    (DUT.wb_pc_plus_4 >> 2) - 1;

                if (!committed_pc_seen[instruction_index]) begin

                    committed_pc_seen[instruction_index] = 1'b1;

                    committed_instructions =
                        committed_instructions + 1;

                    $display(
                        "Committed instruction %0d | PC = %0d",
                        committed_instructions,
                        DUT.wb_pc_plus_4 - 32'd4
                    );

                    if (committed_instructions == 10) begin
                            @(posedge clk);
                            #1;
                            cycles = cycles + 1;
                        cpi = cycles * 1.0 /
                              committed_instructions;

                        throughput_mips = 100.0 / cpi;

                        $display("");
                        $display("========================================");
                        $display("       PERFORMANCE ANALYSIS");
                        $display("========================================");

                        $display("Total execution cycles : %0d", cycles);
                        $display("Committed instructions: %0d",
                                 committed_instructions);
                        $display("CPI                    : %0.3f", cpi);
                        $display("Simulated throughput   : %0.3f MIPS",
                                 throughput_mips);

                        $display("----------------------------------------");
                        $display("       ARCHITECTURAL RESULTS");
                        $display("----------------------------------------");

                        $display("x1 = %0d", DUT.REG_FILE.registers[1]);
                        $display("x2 = %0d", DUT.REG_FILE.registers[2]);
                        $display("x3 = %0d", DUT.REG_FILE.registers[3]);
                        $display("x4 = %0d", DUT.REG_FILE.registers[4]);
                        $display("x5 = %0d", DUT.REG_FILE.registers[5]);
                        $display("x6 = %0d", DUT.REG_FILE.registers[6]);
                        $display("x7 = %0d", DUT.REG_FILE.registers[7]);
                        $display("x8 = %0d", DUT.REG_FILE.registers[8]);
                        $display("x9 = %0d", DUT.REG_FILE.registers[9]);

                        $display("Memory[0] = %0d",
                                 DUT.DATA_MEM.memory[0]);

                        $display("========================================");

                        if (
                            DUT.REG_FILE.registers[1]  == 0  &&
                            DUT.REG_FILE.registers[2]  == 10 &&
                            DUT.REG_FILE.registers[3]  == 15 &&
                            DUT.REG_FILE.registers[4]  == 25 &&
                            DUT.REG_FILE.registers[5]  == 25 &&
                            DUT.REG_FILE.registers[6]  == 26 &&
                            DUT.REG_FILE.registers[7]  == 51 &&
                            DUT.REG_FILE.registers[8]  == 8  &&
                            DUT.REG_FILE.registers[9]  == 59 &&
                            DUT.DATA_MEM.memory[0] == 25
                        ) begin
                            $display("ARCHITECTURAL VERIFICATION: PASSED");
                        end
                        else begin
                            $display("ARCHITECTURAL VERIFICATION: FAILED");
                            $fatal(1, "Incorrect CPU execution results");
                        end

                        $finish;
                    end
                end
            end
        end
    end

    initial begin
        clk = 0;
        reset = 1;

        cycles = 0;
        committed_instructions = 0;
        committed_pc_seen = 10'b0;
        instruction_index = 0;

        #20;
        @(negedge clk);
        reset = 0;
    end

    initial begin
        #5000;
        $fatal(1, "Simulation timeout: benchmark did not complete");
    end
    // GTKWave waveform generation
    initial begin
        $dumpfile("simulation/performance_waveform.vcd");
        $dumpvars(0, performance_tb);
    end
endmodule
