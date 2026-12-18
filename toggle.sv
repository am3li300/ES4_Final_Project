module TOGGLE (
    input logic  button, 
    output logic toggle_value = '0
);

    always_ff @(posedge button) begin
        toggle_value <= ~toggle_value;
    end

endmodule