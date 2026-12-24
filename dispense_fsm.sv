`default_nettype none

module DISPENSE_FSM (
    input logic        clk,
    input logic        enable,
    output logic       servo_pwm,
    output logic [1:0] state
);

    /* state variables and logic */

    typedef enum logic [1:0] {
        IDLE         = 2'b00,
        PUSH         = 2'b01,
        SETTLE       = 2'b10,
        WAIT_RELEASE = 2'b11
    } disp_state;

    disp_state curr_state = IDLE;
    disp_state next_state;

    assign state = curr_state;

    always_ff @(posedge clk) begin
        curr_state <= next_state;
    end


    /* servo variables and module */

    localparam logic [19:0] servo_period = 20'd959999; // 50 Hz
    logic [19:0] servo_duty;

    PWM20 pwm (.clk(clk), .period(servo_period), .duty(servo_duty), 
               .pwm(servo_pwm));


    /* timers */

    logic [24:0] push_timer   = '0;
    logic [25:0] settle_timer = '0;

    always_ff @(posedge clk) begin
        if (curr_state == PUSH) begin
            push_timer <= push_timer + 1;
        end
        else begin
            push_timer <= '0;
        end

        if (curr_state == SETTLE) begin
            settle_timer <= settle_timer + 1;
        end
        else begin
            settle_timer <= '0;
        end
    end


    /* FSM */

    localparam logic [19:0] ANGLE_0DEG   = 20'd24000;
    localparam logic [19:0] ANGLE_150DEG = 20'd104000;
    localparam logic [24:0] CYCLES_600MS = 25'd28799999;
    localparam logic [25:0] CYCLES_1S    = 26'h3FF_FFFF; // approx 1 s

    always_comb begin
        next_state = curr_state;
        servo_duty = ANGLE_150DEG;

        case (curr_state)
            IDLE : begin
                if (enable) 
                    next_state = PUSH;
                else        
                    next_state = IDLE;

                servo_duty = ANGLE_150DEG;
            end
            PUSH : begin
                if (push_timer == CYCLES_600MS) 
                    next_state = SETTLE;
                else
                    next_state = PUSH;

                servo_duty = ANGLE_0DEG;
            end
            SETTLE : begin
                if (settle_timer == CYCLES_1S) 
                    next_state = WAIT_RELEASE;
                else
                    next_state = SETTLE;

                servo_duty = ANGLE_150DEG;
            end
            WAIT_RELEASE : begin
                if (!enable) 
                    next_state = IDLE;
                else
                    next_state = WAIT_RELEASE;

                servo_duty = ANGLE_150DEG;
            end
            default : ;
        endcase
    end

endmodule