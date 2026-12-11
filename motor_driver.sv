`default_nettype none

//Motor Driver Logic for one wheel
//Driver pinout: https://rocelec.widen.net/view/pdf/wkqukq8bwz/slrs008d.pdf?t.download=true&u=5oefqw

//Essentially each motor will require 2 channels on the Driver
//This means that to be able to control direction and speed,
//a single motor will take 1,2 EN, and the other 3,4 EN
//and each motor will take 2 outputs and 2 inputs.
//For clarity, one motor will take the left side, and the other will take the right side.
//For example, the left motor will take pins 3 and 6 (outputs), speed will come from pin 1, direction from pin 2 and 7


//Logic:

// EN IN1 IN2 Motor
//  0  x   x  free spin
//  1  1   0  forward
//  1  0   1  reverse
//  1  0   0  brake

module motor_driver #(
    //parameter variable just sets the variable as a blueprint so that it can't be changed later on
    //assuming 48MHz based on top.sv
    parameter int CLK_HZ = 48000000,

    //Bipolar drivers usually accept around ~4k hz based on a quick google search
    parameter int PWM_HZ = 4000,
    parameter bit INVERT = 1'b0

) (
    input logic clk,
    input logic rst,
    input logic signed [8:0] speed, //-255 to +255 standard to include both forward and reverse movement
    output logic en, // Enable pins
    output logic in1, // 1A 
    output logic in2 // 2A 
);
    //not really sure how the logic here works, but claude says that it successfully splits the pwm period into 256 steps, which is what we need
    //apparently it does the < 1 ? 1 : thing just as safety in case the division would accidentally come out to be 0, which would break the code
    localparam int PRESCALE = (CLK_HZ / (PWM_HZ * 256)) < 1 ? 1 : (CLK_HZ / (PWM_HZ * 256));

    //48 000 000 / (4000 * 256) = 46.875 // number of clock cycles that fit in one step
    // 48 000 000 / (46 * 256) = 4076 Hz in reality because of rounding, fine for us

    //length of prescale + 1 
    logic [$clog2(PRESCALE+1)-1:0] pre_cnt;
    logic[7:0] pwm_cnt; //8 bits for 256 steps

    //basically two counters, one to slow down the actual pwm_cnt so it's not counting as fast as it possibly can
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

    //This part is a little confusing for me with the duty cycle

    logic reverse;
    logic[7:0] duty;
    always_comb begin
        //wire telling the robot to go reverse or not
        reverse = speed[8] ^ INVERT;
        //logic to always ensure that the pwm duty cycle is absolutely positive
        // Size of the speed WITHOUT any addition: for a negative number, just invert
        // the bits (one's complement). That gives |speed| - 1 (e.g. -160 -> 159),
        // which is 0.4% slower -- you can't tell. Avoiding the "+1" adder stops the
        // Windows Yosys crash (it choked on a tiny 1-bit adder left after optimizing).
        if (speed[8]) duty = ~speed[7:0];
        else          duty =  speed[7:0];
    end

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