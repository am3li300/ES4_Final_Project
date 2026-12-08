`default_nettype none

module IR_sensor (
    input logic clk,
    input logic sensor,
    output logic empty
);

    logic s_meta = 1'b1;
    logic s_sync = 1'b1;

    always_ff @(posedge clk) begin
        s_meta <= sensor;
        s_sync <= s_meta;
    end

    assign empty = s_sync;

endmodule