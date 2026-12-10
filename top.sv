`default_nettype none

module top (
    // testing
    output logic empty_out,
    output logic clear_out,

    // servo
    output logic servo_out,

    // music
    output logic SD,
    output logic music_pwm,

    //Norman's motor stuff
    //NES controller 
    // input logic nes_data,
    // output logic nes_latch,
    // output logic nes_clk,
    //Left Motor
    output logic l_en, //driver pin 1 (1, 2 en)
    output logic l_in1, //driver pin 2 (1a)
    output logic l_in2, //driver pin 7 (2a)
    //Right Motor
    // output logic r_en,
    // output logic r_in1,
    // output logic r_in2

    //ultrasonic sensor
    input logic echo,
    output logic trig,

    //IR sensor
    input logic ir_in,

);

    //Norman internal signals
    logic [7:0] buttons;
    logic signed [8:0] left_speed, right_speed;
    logic [2:0] move_state;

    logic clk;

                         /* SCREEN INTERNAL SIGNALS */

    // SPI signals
    logic spi_start;
    logic spi_busy;
    logic spi_done;
    logic [7:0] spi_data;

    // ROM signals
    logic [9:0] rom_addr;
    logic [7:0] rom_data;
    logic rom_empty;

    // startup reset
    logic reset;
    logic [3:0] reset_pipe = 4'b1111;

    always_ff @(posedge clk) begin
        reset_pipe <= {reset_pipe[2:0], 1'b0};
    end

    assign reset = reset_pipe[3];

    // ultrasonic
    logic wave;

    // ir
    logic clear;
    logic empty;
    assign empty_out = empty;
    assign clear_out = clear;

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
        .enable(1'b1), 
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

    //Norman inserting modules

    // NES_input nes(
    //     .clk (clk),
    //     .data (nes_data),
    //     .latch (nes_latch),
    //     .clk_NES (nes_clk),
    //     .buttons (buttons)
    // );

    // MOVE_FSM move(
    //     .clk (clk),
    //     .buttons (buttons),
    //     .move_enable (1'b1),
    //     .left_speed (left_speed),
    //     .right_speed (right_speed),
    //     .state (move_state)
    // );

    // assign left_speed = 9'h1FF;

    // motor_driver #(.INVERT(1'b0)) left_motor (
    //     .clk   (clk),
    //     .rst   (1'b0),
    //     .speed (left_speed),
    //     .en    (l_en),
    //     .in1   (l_in1),
    //     .in2   (l_in2)
    // );

    // motor_driver #(.INVERT(1'b1)) right_motor (
    //     .clk   (clk),
    //     .rst   (1'b0),
    //     .speed (right_speed),
    //     .en    (r_en),
    //     .in1   (r_in1),
    //     .in2   (r_in2)
    // );
    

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

endmodule