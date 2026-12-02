module dispensing_fsm (
    input logic clk,
    input logic reset,
    input logic candy_present,
    input logic hand_detected,
    input logic motion_done,
    output logic extend,
    output logic retract,
    output logic [1:0] face,
    output logic busy
);

    typedef enum logic [2:0] {
        IDLE = 3'b000,
        CHECK_CANDY = 3'b001,
        EXTEND = 3'b010,
        RETRACT = 3'b011,
        SETTLE = 3'b100,
        EMPTY = 3'b101,
        WAIT_RELEASE = 3'b110
    } disp_state;

    disp_state current_state = IDLE;
    disp_state next_state = IDLE;

    //state transition logic
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= IDLE;
        end 
        else begin
            current_state <= next_state;
        end
    end

    //counter for clock
    logic [26:0] counter;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            counter <= 0;
        end 
        else if (current_state == SETTLE) begin
            counter <= counter + 1;
        end 
        else begin
            counter <= 0;
        end
    end

    //next state and output logic
    always_comb begin
        //default outputs
        extend = 0;
        retract = 0;
        face = 2'b00;
        busy = 0;

        case (current_state)
            IDLE: begin
                if (!candy_present) begin
                    next_state = EMPTY;
                end
                else if (hand_detected) begin
                    next_state = CHECK_CANDY;
                end
                else begin
                    next_state = IDLE;
                end
            end

            CHECK_CANDY: begin
                if (candy_present) begin
                    next_state = EXTEND;
                end 
                else if (hand_detected) begin
                    next_state = EMPTY;
                end 
                else begin
                    next_state = IDLE;
                end
            end

            EXTEND: begin
                extend = 1;
                busy = 1;
                if (motion_done) begin
                    next_state = RETRACT;
                end 
                else begin
                    next_state = EXTEND;
                end
            end

            RETRACT: begin
                retract = 1;
                busy = 1;
                if (motion_done) begin // need to figure out if motion_done is a single pulse or longer signal
                    next_state = SETTLE;
                end 
                else begin
                    next_state = RETRACT;
                end
            end

            SETTLE: begin
                busy = 1;
                face = 2'b01;

                if (counter < 96_000_000 - 1) begin
                    next_state = SETTLE;
                end 
                else if (!candy_present) begin
                    next_state = EMPTY;
                end 
                else begin
                    next_state = WAIT_RELEASE;
                end
            end

            EMPTY: begin
                face = 2'b10;

                if (candy_present) begin
                    next_state = WAIT_RELEASE;
                end 
                else begin
                    next_state = EMPTY;
                end
            end

            WAIT_RELEASE: begin
                if (!candy_present) begin
                    next_state = EMPTY;
                end 
                else if (!hand_detected) begin
                    next_state = IDLE;
                end 
                else begin
                    next_state = WAIT_RELEASE;
                end
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end
endmodule