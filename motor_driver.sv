/*
Motor Driver Logic for one wheel
Driver pinout: https://rocelec.widen.net/view/pdf/wkqukq8bwz/slrs008d.pdf?t.download=true&u=5oefqw

One motor uses either:
en  --> 1, 2 EN
in1 --> 1A
in2 --> 2A
1Y  --> M1
2Y  --> M2

or:
en  --> 3, 4 EN
in1 --> 3A
in2 --> 4A
3Y --> M1
4Y --> M2

EN is a pwm signal controlling the speed, A inputs are static signals that 
control direction

EN IN1 IN2 Motor
 0  x   x  free spin
 1  1   0  forward
 1  0   1  reverse
 1  0   0  brake
*/

`default_nettype none

module motor_driver #(
    parameter int CLK_HZ = 48000000,
    parameter int PWM_HZ = 4000,
    parameter bit INVERT = 1'b0

) (
    input logic clk,
    input logic rst,
    input logic signed [8:0] speed, // -255 to +255, sign indicates direction
    output logic en,
    output logic in1,
    output logic in2 
);

    /* PWM counter */

    // pwm counter needs to count to 255 in one period
    // prescale is the # of clock cycles between each increment of pwm counter
    // 48 000 000 / (4000 * 256) = 46.875
    localparam int PRESCALE = (CLK_HZ / (PWM_HZ * 256)) < 1 ? 
                                1 : 
                                (CLK_HZ / (PWM_HZ * 256));

    logic [$clog2(PRESCALE+1)-1:0] pre_cnt;
    logic[7:0] pwm_cnt; // 8 bits for 256 steps

    always_ff @(posedge clk) begin
        if (rst) begin 
            pre_cnt <= '0;
            pwm_cnt <= '0;
        end else if (32'(pre_cnt) == PRESCALE - 1) begin
            pre_cnt <= '0;
            pwm_cnt <= pwm_cnt + 1'b1;
        end else begin
            pre_cnt <= pre_cnt + 1'b1;
        end
    end


    /* duty cycle and polarity */

    logic reverse;
    logic[7:0] duty;

    always_comb begin
        reverse = speed[8] ^ INVERT;

        if (speed[8]) 
            duty = ~speed[7:0]; // one's complement is close enough
        else          
            duty =  speed[7:0];
    end


    /* assign signals */

    always_ff @(posedge clk) begin
        if (rst) begin
            en <= 1'b0;
            in1 <= 1'b0;
            in2 <= 1'b0;
        end else begin
            en <= (duty >= 8'd254) ? 1'b1 : (pwm_cnt < duty);   // 254/255 = full power (so -255 is full too)
            in1 <= (duty != 0) & ~reverse;
            in2 <= (duty != 0) & reverse;
        end
    end

endmodule