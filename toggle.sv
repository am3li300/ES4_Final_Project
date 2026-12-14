module TOGGLE (
    input logic clk,
    input logic button, 
    output logic toggle_value = '0,
    output logic toggled_this_edge
);

    logic [1:0] state;
    // always_ff @(posedge button) begin
    //     out <= ~out;
    // end

    always_ff @(posedge clk) begin
        state <= {state[0], button};
        toggled_this_edge <= (state == 2'b01);

        if (toggled_this_edge)
            toggle_value <= ~toggle_value;
    end

endmodule