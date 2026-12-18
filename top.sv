`default_nettype none

module top (
    // IR sensor
    input logic ir_in,

    // servo
    output logic servo_out,

    // ultrasonic
    input logic echo,
    output logic trig,

    // screen 
    output logic cs, 
    output logic dc,
    output logic rst,
    output logic sda,
    output logic scl,

    // speaker
    output logic SD,
    output logic music_pwm, // A+ pin on audio amp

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
    output logic front_r_in2

    // // on-board RGB LED (NES controller status)
    //output logic led_red,
    // output logic led_green,
    // output logic led_blue
);

    logic clk;

    // 48MHz clock
    SB_HFOSC #(
        .CLKHF_DIV("0b00")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk)     // Clock output
    );

    // startup reset
    logic reset;
    logic [3:0] reset_pipe = 4'b1111;
    always_ff @(posedge clk) reset_pipe <= {reset_pipe[2:0], 1'b0};
    assign reset = reset_pipe[3];


    /*****************  DISPENSE/MUSIC/MAIN LGOGIC  *****************/

    logic [7:0] buttons;
    logic [2:0] move_state;
    logic [1:0] disp_state;
    logic move_en, disp_en, music_en;
    logic clear, empty;
    logic wave;


    MAIN_FSM main (
        .clk         (clk),
        .wave        (wave),
        .move_state  (move_state),
        .disp_state  (disp_state),
        .empty       (empty),
        .move_enable (move_en),
        .disp_enable (disp_en)
    );

    DISPENSE_FSM dispense (
        .clk       (clk), 
        .enable    (disp_en), 
        .servo_pwm (servo_out), 
        .state     (disp_state));

    NES_input nes (
        .clk     (clk),
        .data    (nes_data),
        .latch   (nes_latch),
        .clk_NES (nes_clk),
        .buttons (buttons)
    );

    TOGGLE music_toggle (
        .button       (buttons[7]), // A button
        .toggle_value (music_en)
    );

    MUSIC music (
        .clk            (clk), 
        .music_enable   (music_en),
        .empty          (empty),
        .speaker_enable (SD),
        .music_pwm      (music_pwm)
    );

    IR_sensor ir (
        .clk       (clk), 
        .ir_sensor (ir_in), 
        .clear     (clear)
    );

    ULTRASONIC us (
        .clk  (clk),
        .echo (echo),
        .trig (trig),
        .wave (wave)
    );

    localparam logic [1:0] IDLE         = 2'b00;
    localparam logic [1:0] WAIT_RELEASE = 2'b11;

    always_ff @(posedge clk) begin
        if ((disp_state == WAIT_RELEASE) || (disp_state == IDLE) || reset)
            empty <= clear;
    end

        /**********************  Screen  *********************/

    // SPI signals
    logic spi_start;
    logic spi_busy;
    logic spi_done;
    logic [7:0] spi_data;

    // ROM signals
    logic [9:0] rom_addr;
    logic [7:0] rom_data;
    logic rom_empty;

    //SPI module
    spi spi_inst (
        .clk   (clk),
        .reset (reset),
        .start (spi_start),
        .data  (spi_data),
        .scl   (scl),
        .sda   (sda),
        .cs    (cs),
        .busy  (spi_busy),
        .done  (spi_done)
    );

    //face ROM
    face_rom rom_inst (
        .clk   (clk),
        .empty (rom_empty),
        .addr  (rom_addr),
        .data  (rom_data)
    );

    //OLED controller
    OLED_Controller oled_inst (
        .clk       (clk),
        .reset     (reset),
        .empty     (empty),
        .spi_busy  (spi_busy),
        .spi_done  (spi_done),
        .spi_start (spi_start),
        .spi_data  (spi_data),
        .dc        (dc),
        .rst       (rst),
        .rom_data  (rom_data),
        .rom_addr  (rom_addr),
        .rom_empty (rom_empty)
    );


    /**********************  Movement  *********************/

    logic signed [8:0] left_speed, right_speed;

    MOVE_FSM move (
        .clk         (clk),
        .buttons     (buttons),
        .move_enable (move_en),
        .left_speed  (left_speed),
        .right_speed (right_speed),
        .state       (move_state)
    );

    /*
    Both left wheels get left_speed, both right wheels get right_speed.
    If one wheel spins the wrong way, flip that motor's INVERT.
    */
    motor_driver #(.INVERT(1'b0)) back_left_motor (
        .clk   (clk), 
        .rst   (reset), 
        .speed (left_speed),
        .en    (back_l_en), 
        .in1   (back_l_in1), 
        .in2   (back_l_in2)
    );

    motor_driver #(.INVERT(1'b1)) back_right_motor (
        .clk   (clk), 
        .rst   (reset), 
        .speed (right_speed),
        .en    (back_r_en), 
        .in1   (back_r_in1), 
        .in2   (back_r_in2)
    );

    motor_driver #(.INVERT(1'b1)) front_right_motor (
        .clk   (clk), 
        .rst   (reset), 
        .speed (right_speed),
        .en    (front_r_en), 
        .in1   (front_r_in1), 
        .in2   (front_r_in2)
    );

    motor_driver #(.INVERT(1'b0)) front_left_motor (
        .clk   (clk), 
        .rst   (reset), 
        .speed (left_speed),
        .en    (front_l_en), 
        .in1   (front_l_in1), 
        .in2   (front_l_in2)
    );


    /********************  NES signal LED  *********************
     * The UPduino's RGB LED shows what NES_input is receiving:
     *
     *   solid RED          buttons = 00000000 -> DATA stuck low:
     *                      controller unpowered or DATA/GND wiring wrong
     *   slow BLUE blink    buttons = 11111111 -> nothing pressed. If it
     *                      stays like this when you press buttons, no
     *                      signal is arriving (check 3.3V, DATA, LATCH, CLK)
     *   GREEN              Up
     *   YELLOW (red+green) Down
     *   CYAN (green+blue)  Left
     *   PURPLE (red+blue)  Right
     *   WHITE              A, B, Select or Start
     *   (LED completely off = design not loaded)
     ************************************************************/
    // logic [24:0] blink_cnt = '0;
    // always_ff @(posedge clk) blink_cnt <= blink_cnt + 1'b1;

    // logic led_r, led_g, led_b;
    // always_comb begin
    //     led_r = 1'b0; led_g = 1'b0; led_b = 1'b0;
    //     if (buttons == 8'h00)       begin led_r = 1'b1;                          end
    //     else if (buttons == 8'hFF)  begin led_b = blink_cnt[24];                 end
    //     else if (!buttons[3])       begin led_g = 1'b1;                          end
    //     else if (!buttons[2])       begin led_r = 1'b1; led_g = 1'b1;            end
    //     else if (!buttons[1])       begin led_g = 1'b1; led_b = 1'b1;            end
    //     else if (!buttons[0])       begin led_r = 1'b1; led_b = 1'b1;            end
    //     else                        begin led_r = 1'b1; led_g = 1'b1; led_b = 1'b1; end
    // end

    // // UPduino LED driver: RGB0 = green, RGB1 = blue, RGB2 = red
    // SB_RGBA_DRV #(
    //     .CURRENT_MODE("0b1"),          // half current (LED is bright)
    //     .RGB0_CURRENT("0b000001"),
    //     .RGB1_CURRENT("0b000001"),
    //     .RGB2_CURRENT("0b000001")
    // ) rgb (
    //     .CURREN   (1'b1),
    //     .RGBLEDEN (1'b1),
    //     .RGB0PWM  (led_g),
    //     .RGB1PWM  (led_b),
    //     .RGB2PWM  (led_r),
    //     .RGB0     (led_green),
    //     .RGB1     (led_blue),
    //     .RGB2     (led_red)
    // );

endmodule