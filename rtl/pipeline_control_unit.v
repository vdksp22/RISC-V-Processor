module pipeline_control_unit (
    input wire stall_request,
    input wire redirect_request,

    output wire pc_write,
    output wire if_id_write,
    output wire if_id_flush,
    output wire id_ex_flush
);

    // A redirect always has priority over a stall.
    assign pc_write = !stall_request || redirect_request;

    assign if_id_write = !stall_request || redirect_request;

    // Flush instructions from the wrong execution path.
    assign if_id_flush = redirect_request;

    // Insert a bubble for either a stall or a redirect.
    assign id_ex_flush = stall_request || redirect_request;

endmodule