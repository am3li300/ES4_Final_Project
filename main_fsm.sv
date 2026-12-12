`default_nettype none

module MAIN_FSM 
#(
    parameter logic [2:0] IDLE = 3'b000, 
    parameter logic [1:0] WAIT_RELEASE = 2'b11
) (
    input logic clk,
    input logic wave,
    input logic [2:0] move_state, // MAKE SURE THESE ARE THE RIGHT SIZE
    input logic [1:0] disp_state,
    input logic empty,
    output logic move_enable,
    output logic disp_enable
);

    typedef enum logic { 
        MOVE,
        DISPENSE
    } state_t;

    state_t curr_state = MOVE;
    state_t next_state;

    always_comb begin
        next_state = curr_state;
        disp_enable = 1'b0;
        move_enable = 1'b0;

        case (curr_state)
            MOVE : begin
                if (wave & (move_state == IDLE) & !empty) begin
                    next_state = DISPENSE;
                end
                else begin
                    next_state = MOVE;
                end
                disp_enable = 1'b0;
                move_enable = 1'b1;
            end
            DISPENSE : begin
                if (disp_state == WAIT_RELEASE) begin
                    next_state = MOVE;
                end
                else begin
                    next_state = DISPENSE;
                end
                disp_enable = 1'b1;
                move_enable = 1'b0;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        curr_state <= next_state;
    end

endmodule