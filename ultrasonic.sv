`default_nettype none

module ULTRASONIC (
    input logic clk,
    input logic echo,
    output logic trig,
    output logic wave
);

    logic hand;
    logic [1:0] hand_s;
    logic [21:0] counter = 0;

    always_ff @(posedge clk) begin
        hand_s <= {hand_s[0], hand};
    end

    assign wave = hand_s == 2'b01;

    always_ff @(posedge clk) begin
        if (counter == 2879999) // 48Mhz x 60ms = 2880000 clock cycles
            counter <= 0;
        else
            counter <= counter + 1;
    end

    assign trig = (counter < 480);

    logic echo_meta = 0;
    logic echo_sync = 0;

    always_ff @(posedge clk) begin
        echo_meta <= echo;
        echo_sync <= echo_meta;
    end

    logic [14:0] echo_counter = 0;
    logic echo_received = 0;

    always_ff @(posedge clk) begin
        if (echo_sync) begin
            if (echo_counter < 27989) 
                echo_counter <= echo_counter + 1;
        end
        else if (echo_counter != 0) begin
            hand <= (echo_counter <= 27988); 
            echo_counter <= 0;
            echo_received <= 1;
        end

        //timeout
        if (counter == 2879999) begin
            if (!echo_received &&
                !(!echo_sync && echo_counter != 0))
                hand <= 0;
            echo_received <= 0;
        end
    end

endmodule