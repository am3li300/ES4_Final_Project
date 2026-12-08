`default_nettype none

module top (
    output logic SD,
    output logic music_pwm,

    //Norman's motor stuff
    //NES controller 
    input logic nes_data,
    output logic nes_latch,
    output logic nes_clk,
    //Left Motor
    output logic l_en, //driver pin 1 (1, 2 en)
    output logic l_in1, //driver pin 2 (1a)
    output logic l_in2, //driver pin 7 (2a)
    //Right Motor
    output logic r_en,
    output logic r_in1,
    output logic r_in2


);

    //Norman internal signals
    logic [7:0] buttons;
    logic signed [8:0] left_speed, right_speed;
    logic [2:0] move_state;

    logic clk;

    // 48MHz clock
    SB_HFOSC #(
        .CLKHF_DIV("0b00")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk) // Clock output
    );


    MUSIC music (.clk(clk), .enable(1'b1), .SD(SD), .music_pwm(music_pwm));

    //Norman inserting modules

    NES_input nes(
        .clk (clk),
        .data (nes_data),
        .latch (nes_latch),
        .clk_NES (nes_clk),
        .buttons (buttons)
    );

    MOVE_FSM move(
        .clk (clk),
        .buttons (buttons),
        .move_enable (1'b1),
        .left_speed (left_speed),
        .right_speed (right_speed),
        .state (move_state)
    );

    motor_driver #(.INVERT(1'b0)) left_motor (
        .clk   (clk),
        .rst   (1'b0),
        .speed (left_speed),
        .en    (l_en),
        .in1   (l_in1),
        .in2   (l_in2)
    );

    motor_driver #(.INVERT(1'b1)) right_motor (
        .clk   (clk),
        .rst   (1'b0),
        .speed (right_speed),
        .en    (r_en),
        .in1   (r_in1),
        .in2   (r_in2)
    );


    
endmodule