`default_nettype none

module MOVE_FSM #(
    parameter logic signed [8:0] DRIVE = 9'sd255 // max speed
) (
    input logic clk,
    input logic[7:0] buttons,
    input logic move_enable,
    output logic signed[8:0] left_speed,
    output logic signed[8:0] right_speed,
    output logic [2:0] state
);

    /* state variables and logic */

    typedef enum logic [2:0] { 
        IDLE    = 3'b000, 
        FORWARD  = 3'b001, 
        BACKWARD = 3'b010, 
        LEFT     = 3'b011, 
        RIGHT    = 3'b100
    } move_state;

    move_state curr_state = IDLE;
    move_state next_state;

    assign state = curr_state;

    always_ff @(posedge clk) begin
        curr_state <= next_state;
    end

    /* FSM and speed assignment */

    /* button mapping:
     * pattern:   ?   ?   ?   ?   0   ?   ?   ?
     * bit:       7   6   5   4   3   2   1   0
     * button:    A   B  Sel Strt Up Dwn Lft Rght
     */

    always_comb begin
        next_state = IDLE;

        if (move_enable && !(buttons[3] == 1'b0 && buttons[2] == 1'b0)) begin
            casez (buttons)
                8'b????0??? : next_state = FORWARD;
                8'b????10?? : next_state = BACKWARD;
                8'b????110? : next_state = LEFT;
                8'b????1110 : next_state = RIGHT;
                default : next_state = IDLE;
            endcase 
        end


        left_speed = '0;
        right_speed = '0;

        case (curr_state)
            FORWARD : begin left_speed = DRIVE; right_speed = DRIVE; end
            BACKWARD : begin left_speed = -DRIVE; right_speed = -DRIVE; end
            LEFT : begin left_speed = -DRIVE; right_speed = DRIVE; end
            RIGHT : begin left_speed = DRIVE; right_speed = -DRIVE; end
            default : ;
        endcase
    end

endmodule