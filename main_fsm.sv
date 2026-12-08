`default_nettype none

module MAIN_FSM 
#(
    parameter logic [2:0] IDLE = 3'b000, 
    parameter logic [2:0] WAIT_RELEASE = 3'b110 // update this if it changes
) (
    input logic clk,
    input logic wave,
    input logic [2:0] move_state, // MAKE SURE THESE ARE THE RIGHT SIZE
    input logic [2:0] disp_state,
    input logic empty,
    input logic done,
    output logic move_enable,
    output logic dispense_enable
);

    typedef enum logic { 
        MOVE,
        DISPENSE
    } state_t;

    state_t curr_state = MOVE;
    state_t next_state = MOVE;

    always_comb begin
        case (curr_state)
            MOVE : begin
                if (wave & (move_state == IDLE) & !empty) begin
                    next_state = DISPENSE;
                end
                else begin
                    next_state = MOVE;
                end
                dispense_enable = 1'b0;
                move_enable = 1'b1;
            end
            DISPENSE : begin
                if (disp_state == WAIT_RELEASE) begin
                    next_state = MOVE;
                end
                else begin
                    next_state = DISPENSE;
                end
                dispense_enable = 1'b1;
                move_enable = 1'b0;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        curr_state <= next_state;
    end

endmodule