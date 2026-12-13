module TOGGLE (
    input logic clk,
    input logic button, 
    output logic out = '0,
    output logic toggled
);

    logic [1:0] state;

    always_ff @(posedge clk) begin
        state <= {state[0], button};
        toggled <= (state == 2'b01);

        if (toggled)
            out <= !out;
    end

endmodule