module pipeline_control_unit_tb;

    reg stall_request;
    reg redirect_request;

    wire pc_write;
    wire if_id_write;
    wire if_id_flush;
    wire id_ex_flush;

    pipeline_control_unit DUT (
        .stall_request(stall_request),
        .redirect_request(redirect_request),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .if_id_flush(if_id_flush),
        .id_ex_flush(id_ex_flush)
    );

    initial begin

        // Test 1: Normal operation
        stall_request = 0;
        redirect_request = 0;
        #10;

        if (pc_write && if_id_write &&
            !if_id_flush && !id_ex_flush)
            $display("PASS: Normal operation");
        else
            $fatal(1, "FAIL: Normal operation");

        // Test 2: Load-use stall
        stall_request = 1;
        redirect_request = 0;
        #10;

        if (!pc_write && !if_id_write &&
            !if_id_flush && id_ex_flush)
            $display("PASS: Load-use stall");

        else
            $fatal(1, "FAIL: Load-use stall");

        // Test 3: Branch/jump redirect
        stall_request = 0;
        redirect_request = 1;
        #10;

        if (pc_write && if_id_write &&
            if_id_flush && id_ex_flush)
            $display("PASS: Redirect");

        else
            $fatal(1, "FAIL: Redirect");

        // Test 4: Both stall and redirect active
        stall_request = 1;
        redirect_request = 1;
        #10;

        if (pc_write && if_id_write &&
            if_id_flush && id_ex_flush)
            $display("PASS: Redirect takes priority over stall");

        else
            $fatal(1, "FAIL: Priority handling");

        $display("All pipeline control tests passed!");
        $finish;

    end

endmodule
