`default_nettype none

module MOVE_FSM (
    input logic clk,
    input logic[7:0] buttons, //changed to 8 instead of 1, NES has 8 buttons
    input logic move_enable,
    output logic signed[8:0] left_speed, //changed for clarity and also missing positive/negative value
    output logic signed[8:0] right_speed,
    //removed polarity
    output logic [2:0] state
);

    typedef enum logic [2:0] { 
        //mapping buttons:
        //don't care about A, B, Sel, and Start
        //Could potentially add A or B as an input to dispense candy without waving a hand?
        //pattern:   ?   ?   ?   ?   0   ?   ?   ?
        //bit:       7   6   5   4   3   2   1   0
        //button:    A   B  Sel Strt Up Dwn Lft Rght
        IDLE    = 3'b000, 
        FORWARD  = 3'b001, 
        BACKWARD = 3'b010, 
        LEFT     = 3'b011, 
        RIGHT    = 3'b100
    } move_state;
    
    //big bro claude made this, no clue what this equals to lmao
    //Basically a signed decimel "Starting guess" value that we can adjust to determine our forward/back speed and turning speed.
    localparam logic signed [8:0] DRIVE = 9'sd255;   // straight-line speed, 0..255
    localparam logic signed [8:0] SPIN  = 9'sd255;   // turning speed

    move_state curr_state = IDLE;
    move_state next_state;

    //I think the algorithm was right. Not sure why it was copy pasted multiple times
    always_comb begin
        //linking buttons to states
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

        //outputs for states
        case(curr_state)
            FORWARD : begin left_speed = DRIVE; right_speed = DRIVE; end
            BACKWARD : begin left_speed = -DRIVE; right_speed = -DRIVE; end
            LEFT : begin left_speed = -SPIN; right_speed = SPIN; end
            RIGHT : begin left_speed = SPIN; right_speed = -SPIN; end
            default : ; //idle stays at 0
        endcase
    end
    //changed to posedge
    always_ff @(posedge clk) begin
        curr_state <= next_state;
    end

    assign state = curr_state;

endmodule