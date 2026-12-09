`default_nettype none

module PWM #(parameter int N = 8) // figure this out based on signal levels later
( 
    input logic clk,
    input logic [N-1:0] period,
    input logic [N-1:0] duty,
    output logic pwm
);
    
    logic [N-1:0] pwm_counter;

    assign sum = next + 1'b1;
    assign next = reset ? '0 : Q;


    always_ff @(posedge clk) begin
        if (pwm_counter == period)
            pwm_counter <= 0;
        else
            pwm_counter <= pwm_counter + 1;
        
        pwm <= duty > pwm_counter;
    end

endmodule