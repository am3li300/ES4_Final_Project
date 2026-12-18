`default_nettype none

module ULTRASONIC #(
    localparam logic [21:0] CYCLES_60MS = 22'd2879999,
    localparam logic [21:0] CYCLES_10US = 22'd480,
    parameter logic  [14:0] THRESHOLD   = 15'd27989
) (
    input logic  clk,
    input logic  echo,
    output logic trig,
    output logic wave
);

    /* wave detection */

    logic        hand;
    logic [1:0]  hand_s;
    logic [21:0] counter = '0;

    always_ff @(posedge clk) begin
        hand_s <= {hand_s[0], hand};
    end

    assign wave = (hand_s == 2'b01);


    /* counter for 60 ms period */

    always_ff @(posedge clk) begin
        if (counter == CYCLES_60MS)
            counter <= '0;
        else
            counter <= counter + 1;
    end


    /* trigger and echo */

    assign trig = (counter < CYCLES_10US);

    logic echo_meta = '0;
    logic echo_sync = '0;

    always_ff @(posedge clk) begin
        echo_meta <= echo;
        echo_sync <= echo_meta;
    end

    logic [14:0] echo_counter  = '0;
    logic        echo_received = '0;

    always_ff @(posedge clk) begin
        if (echo_sync) begin
            if (echo_counter < THRESHOLD) 
                echo_counter <= echo_counter + 1;
        end
        else if (echo_counter != 0) begin
            hand          <= (echo_counter < THRESHOLD); 
            echo_counter  <= '0;
            echo_received <= 1'b1;
        end

        //timeout
        if (counter == CYCLES_60MS) begin
            if (!echo_received &&
                !(!echo_sync && (echo_counter != 0))) begin
                hand <= '0;
            end
            echo_received <= '0;
        end
    end

endmodule