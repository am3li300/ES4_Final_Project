module MOVE_FSM (
    input logic clk,
    input logic buttons,
    input logic move_enable,
    output logic pwm_L,
    output logic pwm_R,
    output logic polarity, // ??
    output logic [2:0] state
);

    typedef enum logic [2:0] { 
        IDLE    = 3'b000, 
        FORWARD  = 3'b001, 
        BACKWARD = 3'b010, 
        LEFT     = 3'b011, 
        RIGHT    = 3'b100
    } move_state;

    /* 
    TO DO
    change these to their actual widths
    */
    logic period_L, period_R;
    logic duty_L, duty_R;

    PWM left (.clk(clk), .period(period_L), .duty(duty_L), .pwm(pwm_L));
    PWM right (.clk(clk), .period(period_R), .duty(duty_R), .pwm(pwm_R));

    move_state curr_state = IDLE;
    move_state next_state = IDLE;

    /* 
    TO DO
    actually fill in what period and duty cycle should be for each direction
    also polarity - is this even the right way to represent polarity?
    */
    always_comb begin
        case(curr_state)
            IDLE : begin 
                if (move_enable) begin
                    casez (buttons)
                        8'b????0??? : next_state = FORWARD;
                        8'b????10?? : next_state = BACKWARD;
                        8'b????110? : next_state = LEFT;
                        8'b????1110 : next_state = RIGHT;
                        8'b????1111 : next_state = IDLE;
                    endcase
                end
                else begin
                    next_state = IDLE;
                end

                period_L = '0;
                duty_L = '0;
                period_R = '0;
                duty_R = '0;
                polarity = 1'b0;
            end
            FORWARD : begin
                if (move_enable) begin
                    casez (buttons)
                        8'b????0??? : next_state = FORWARD;
                        8'b????10?? : next_state = BACKWARD;
                        8'b????110? : next_state = LEFT;
                        8'b????1110 : next_state = RIGHT;
                        8'b????1111 : next_state = IDLE;
                    endcase
                end
                else begin
                    next_state = IDLE;
                end

                period_L = '0;
                duty_L = '0;
                period_R = '0;
                duty_R = '0;
                polarity = 1'b0;
            end
            BACKWARD : begin
                if (move_enable) begin
                    casez (buttons)
                        8'b????0??? : next_state = FORWARD;
                        8'b????10?? : next_state = BACKWARD;
                        8'b????110? : next_state = LEFT;
                        8'b????1110 : next_state = RIGHT;
                        8'b????1111 : next_state = IDLE;
                    endcase
                end
                else begin
                    next_state = IDLE;
                end

                period_L = '0;
                duty_L = '0;
                period_R = '0;
                duty_R = '0;
                polarity = 1'b0;
            end
            LEFT : begin
                if (move_enable) begin
                    casez (buttons)
                        8'b????0??? : next_state = FORWARD;
                        8'b????10?? : next_state = BACKWARD;
                        8'b????110? : next_state = LEFT;
                        8'b????1110 : next_state = RIGHT;
                        8'b????1111 : next_state = IDLE;
                    endcase
                end
                else begin
                    next_state = IDLE;
                end

                period_L = '0;
                duty_L = '0;
                period_R = '0;
                duty_R = '0;
                polarity = 1'b0;
            end
            RIGHT : begin
                if (move_enable) begin
                    casez (buttons)
                        8'b????0??? : next_state = FORWARD;
                        8'b????10?? : next_state = BACKWARD;
                        8'b????110? : next_state = LEFT;
                        8'b????1110 : next_state = RIGHT;
                        8'b????1111 : next_state = IDLE;
                    endcase
                end
                else begin
                    next_state = IDLE;
                end

                period_L = '0;
                duty_L = '0;
                period_R = '0;
                duty_R = '0;
                polarity = 1'b0;
            end
        endcase
    end

    always_ff @(clk) begin
        curr_state <= next_state;
    end

    assign state = curr_state;

endmodule