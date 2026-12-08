`default_nettype none

// 48 MHz clock. One wave = push out 600 ms(Why This Value its just random to give time for servo), pull back 600 ms, then ready again.
module servo (
    input  logic clk,             // 48 MHz clock
    input  logic hand_detected,   // 1 is detected, 0 not
    output logic servo_out        // to servo signal wire
);

  // 20 ms frame(standard for Servo): 48MHz x 20ms = 960000 clock cycles
    logic [19:0] pwm_counter = 0;

    always_ff @(posedge clk) begin
      //Wrap Around
        if (pwm_counter == 959999)
            pwm_counter <= 0;
        else
            pwm_counter <= pwm_counter + 1;
    end

    // remember last value of hand_detected -> detect the moment a hand appears
    logic hand_prev = 0;
    always_ff @(posedge clk)
        hand_prev <= hand_detected;

    // 48MHz x 600ms = 28800000 cycles to push out, then 600ms to pull back
    logic [24:0] push_timer = 0;
    logic pushing = 0;
    logic retracting = 0;
//FSM Pushing,Retracting 00 = IDLE,  10 = PUSH,  01 = RETRACT
    always_ff @(posedge clk) begin
        if (!pushing && !retracting) begin     // idle: wait for a new hand
            push_timer <= 0;
          if (hand_detected && !hand_prev)     // Hand first appears
                pushing <= 1;
        end
          else if (push_timer == 28799999) begin // 600 ms done reset timer
            push_timer <= 0; 
            if (pushing) begin                 // If Pushing, stop and retract
                pushing <= 0;
                retracting <= 1;               
            end
            else
              retracting <= 0;               // Not pushing so stop retracting(back idle)
        end
        else
            push_timer <= push_timer + 1;      // still moving
    end
  //500-2500 µs Pulse Width but ours is 0-150 degree so 0.5-2.167 ms * CLK f
  //If pushing: the wire is 1 for the first 2.17 ms of each frame, then 0 for the rest. The servo reads that 2.17 ms as 150°.
  //If not pushing: the wire is 1 for the first 0.5 ms of each frame, then 0 for the rest. The servo reads that 0.5 ms as 0°.
    assign servo_out = pushing ? (pwm_counter < 24000) : (pwm_counter < 104000);

endmodule