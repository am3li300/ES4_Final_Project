`default_nettype none

module IR_sensor (
    input logic  clk,
    input logic  ir_sensor, // low when beam is broken
    output logic clear
);

    logic ir_meta = 1'b1;
    logic ir_sync = 1'b1;

    always_ff @(posedge clk) begin
        ir_meta <= ir_sensor;
        ir_sync <= ir_meta;
    end

    assign clear = ir_sync;

endmodule