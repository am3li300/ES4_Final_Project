`default_nettype none

module PWM20 #(parameter int N = 20)
( 
    input logic         clk,
    input logic [N-1:0] period,
    input logic [N-1:0] duty,
    output logic        pwm
);
    
    logic [N-1:0] pwm_counter = '0;
    logic wrap = '0;

    always_ff @(posedge clk) begin
        if (wrap)
            pwm_counter <= 0;
        else
            pwm_counter <= pwm_counter + 1;
        
        pwm  <= (duty > pwm_counter);
        wrap <= (pwm_counter == period);
    end

endmodule