`default_nettype none

// Driving only: NES controller -> MOVE_FSM -> 4 motor drivers (2 L293D chips)

module top (
    // NES controller
    input  logic nes_data,
    output logic nes_latch,
    output logic nes_clk,

    // back left motor
    output logic back_l_en,
    output logic back_l_in1,
    output logic back_l_in2,
    // back right motor
    output logic back_r_en,
    output logic back_r_in1,
    output logic back_r_in2,
    // front left motor
    output logic front_l_en,
    output logic front_l_in1,
    output logic front_l_in2,
    // front right motor
    output logic front_r_en,
    output logic front_r_in1,
    output logic front_r_in2,

    // speaker amp shutdown (low = amp off, stops hum/beep when music isn't loaded)
    output logic SD
);

    logic clk;
    logic [7:0] buttons;
    logic signed [8:0] left_speed, right_speed;
    logic [2:0] move_state;

    assign SD = 1'b0;

    // startup reset
    logic reset;
    logic [3:0] reset_pipe = 4'b1111;
    always_ff @(posedge clk) reset_pipe <= {reset_pipe[2:0], 1'b0};
    assign reset = reset_pipe[3];

    // 48 MHz clock
    /* verilator lint_off PINMISSING */
    SB_HFOSC #(.CLKHF_DIV("0b00")) osc (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clk)
    );
    /* verilator lint_on PINMISSING */

    NES_input nes (
        .clk     (clk),
        .data    (nes_data),
        .latch   (nes_latch),
        .clk_NES (nes_clk),
        .buttons (buttons)
    );

    MOVE_FSM move (
        .clk         (clk),
        .buttons     (buttons),
        .move_enable (1'b1),
        .left_speed  (left_speed),
        .right_speed (right_speed),
        .state       (move_state)
    );

    // Both left wheels get left_speed, both right wheels get right_speed.
    // If one wheel spins the wrong way, flip that motor's INVERT.
    motor_driver #(.INVERT(1'b0)) back_left_motor (
        .clk(clk), .rst(reset), .speed(left_speed),
        .en(back_l_en), .in1(back_l_in1), .in2(back_l_in2)
    );

    motor_driver #(.INVERT(1'b1)) back_right_motor (
        .clk(clk), .rst(reset), .speed(right_speed),
        .en(back_r_en), .in1(back_r_in1), .in2(back_r_in2)
    );

    motor_driver #(.INVERT(1'b0)) front_left_motor (
        .clk(clk), .rst(reset), .speed(left_speed),
        .en(front_l_en), .in1(front_l_in1), .in2(front_l_in2)
    );

    motor_driver #(.INVERT(1'b1)) front_right_motor (
        .clk(clk), .rst(reset), .speed(right_speed),
        .en(front_r_en), .in1(front_r_in1), .in2(front_r_in2)
    );

endmodule
