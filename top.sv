`default_nettype none

// Driving only: NES controller -> MOVE_FSM -> 4 motor drivers (2 L293D chips)

module top (
    // test
    output logic empty_out,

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

    // IR sensor
    input logic ir_in,

    // servo
    output logic servo_out,

    // music
    output logic SD,
    output logic music_pwm,

    // ultrasonic
    input logic echo,
    output logic trig
);

    // startup reset
    logic reset;
    logic [3:0] reset_pipe = 4'b1111;
    always_ff @(posedge clk) reset_pipe <= {reset_pipe[2:0], 1'b0};
    assign reset = reset_pipe[3];

    //Norman internal signals
    logic [7:0] buttons;
    logic signed [8:0] left_speed, right_speed;
    logic [2:0] move_state;

    logic clk;

    // ultrasonic
    logic wave;

    // ir
    logic clear;
    logic empty;
    assign empty_out = empty;

    // 48MHz clock
    SB_HFOSC #(
        .CLKHF_DIV("0b00")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk) // Clock output
    );

    logic move_enable, disp_enable;
    logic [1:0] disp_state;

    MAIN_FSM main (
        .clk(clk),
        .wave(wave),
        .move_state(3'b000),
        .disp_state(disp_state),
        .empty(empty),
        .move_enable(move_enable),
        .disp_enable(disp_enable)
    );

    DISPENSE_FSM dispense (
        .clk(clk), 
        .enable(disp_enable), 
        .servo_pwm(servo_out), 
        .state(disp_state));

    MUSIC music (
        .clk(clk), 
        .enable(!empty), 
        .SD(SD), 
        .music_pwm(music_pwm));

    IR_sensor ir (
        .clk(clk), 
        .sensor(ir_in), 
        .clear(clear));

    ULTRASONIC us (
        .clk(clk),
        .echo(echo),
        .trig(trig),
        .wave(wave)
    );

    always_ff @(posedge clk) begin
        if (disp_state == 2'b11)
            empty <= clear;
        else if (disp_state == 2'b00)
            empty <= clear;
    end

                             /* SCREEN INTERNAL SIGNALS */

    // // SPI signals
    // logic spi_start;
    // logic spi_busy;
    // logic spi_done;
    // logic [7:0] spi_data;

    // // ROM signals
    // logic [9:0] rom_addr;
    // logic [7:0] rom_data;
    // logic rom_empty;

    // //SPI module
    // spi spi_inst (
    //     .clk(clk),
    //     .reset(reset),
    //     .start(spi_start),
    //     .data(spi_data),
    //     .scl(scl),
    //     .sda(sda),
    //     .cs(cs),
    //     .busy(spi_busy),
    //     .done(spi_done)
    // );

    // //face ROM
    // face_rom rom_inst (
    //     .clk(clk),
    //     .empty(rom_empty),
    //     .addr(rom_addr),
    //     .data(rom_data)
    // );

    // //OLED controller
    // OLED_Controller oled_inst (
    //     .clk(clk),
    //     .reset(reset),
    //     .empty(empty),
    //     .spi_busy(spi_busy),
    //     .spi_done(spi_done),
    //     .spi_start(spi_start),
    //     .spi_data(spi_data),
    //     .dc(dc),
    //     .rst(rst),
    //     .rom_data(rom_data),
    //     .rom_addr(rom_addr),
    //     .rom_empty(rom_empty)
    // );

    //Norman inserting modules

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

    motor_driver #(.INVERT(1'b0)) front_left_motor (
        .clk(clk), .rst(reset), .speed(left_speed),
        .en(front_l_en), .in1(front_l_in1), .in2(front_l_in2)
    );

    motor_driver #(.INVERT(1'b1)) back_right_motor (
        .clk(clk), .rst(reset), .speed(right_speed),
        .en(back_r_en), .in1(back_r_in1), .in2(back_r_in2)
    );

    motor_driver #(.INVERT(1'b1)) front_right_motor (
        .clk(clk), .rst(reset), .speed(right_speed),
        .en(front_r_en), .in1(front_r_in1), .in2(front_r_in2)
    );

endmodule
