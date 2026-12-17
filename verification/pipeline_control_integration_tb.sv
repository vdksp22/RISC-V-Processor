
`timescale 1ns/1ps

module pipeline_control_integration_tb;

    reg stall_request;
    reg redirect_request;

    wire pc_write;
    wire if_id_write;
    wire if_id_flush;
    wire id_ex_flush;

    integer passed = 0;
    integer failed = 0;

    pipeline_control_unit DUT (
        .stall_request(stall_request),
        .redirect_request(redirect_request),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .if_id_flush(if_id_flush),
        .id_ex_flush(id_ex_flush)
    );

    initial begin

        stall_request = 0;
        redirect_request = 0;

        #10;

        // TEST 1: Normal execution
        if (pc_write && if_id_write &&
            !if_id_flush && !id_ex_flush) begin
            $display("PASS: Normal pipeline execution");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Normal pipeline execution");
            failed = failed + 1;
        end

        // TEST 2: Stall request
        stall_request = 1;
        redirect_request = 0;

        #10;

        if (!pc_write && !if_id_write &&
            !if_id_flush && id_ex_flush) begin
            $display("PASS: Stall holds PC and IF/ID and flushes ID/EX");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Stall control");
            failed = failed + 1;
        end

        // TEST 3: Redirect request
        stall_request = 0;
        redirect_request = 1;

        #10;

        if (pc_write && if_id_write &&
            if_id_flush && id_ex_flush) begin
            $display("PASS: Redirect updates PC and flushes pipeline");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Redirect control");
            failed = failed + 1;
        end

        // TEST 4: Redirect and stall simultaneously
        stall_request = 1;
        redirect_request = 1;

        #10;

        if (pc_write && if_id_write &&
            if_id_flush && id_ex_flush) begin
            $display("PASS: Redirect takes priority over stall");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Redirect and stall priority");
            failed = failed + 1;
        end

        // TEST 5: Release after stall
        stall_request = 0;
        redirect_request = 0;

        #10;

        if (pc_write && if_id_write &&
            !if_id_flush && !id_ex_flush) begin
            $display("PASS: Pipeline resumes after stall");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Pipeline resume");
            failed = failed + 1;
        end

        // SUMMARY
        $display("--------------------------------");
        $display("PIPELINE CONTROL TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL PIPELINE CONTROL TESTS PASSED!");
        else
            $display("PIPELINE CONTROL TESTS FAILED!");

        $finish;
    end

endmodule
