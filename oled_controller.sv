module OLED_Controller (
    input logic clk,
    input logic reset,
    input logic empty,

    //for spi communication
    input logic spi_busy,
    input logic spi_done,
    output logic spi_start,
    output logic [7:0] spi_data,

    //for OLED pins
    output logic dc, //selects screen mode
    output logic rst, //physically resets the screen
    //dc = 0 means the byte is a command
    //dc = 1 means the byte is data

    //for rom communication
    input logic [7:0] rom_data,
    output logic [9:0] rom_addr,
    output logic rom_empty
);

    //FSM states
    typedef enum logic [2:0] {
        RESET, //reset the screen
        RESET_WAIT, //allow time for the screen to reset
        INIT, //send initialization commands to screen 
        SET_ADDRESS, //configure the screen to accept data
        DRAW, //generate the data to be sent to the screen
        IDLE //waiting for an expression change
    } state_t;

    //start in reset
    state_t curr_state = RESET;
    state_t next_state;

    //internal registers
    //for simplicity, use 1ms to reset the OLED and 10ms to wait for it to reset
    //need 19 bits for 480,000 counts at 48MHz
    logic [18:0] counter = 0; 
    //flag for waiting for the spi to finish sending a command
    logic waiting = 0; 
    //tracks current command
    logic [3:0] cmd_index = 0;
    //tracks current image byte
    logic [9:0] pixel_index = 0;
    //stores expression during drawing
    logic face_latched = 0;
    //display after changing rom address
    logic rom_ready = 0;

    //state transition logic
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            curr_state <= RESET;
        else
            curr_state <= next_state;
    end

    //reset timer
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            counter <= 0;

        else if (curr_state == RESET) begin
            if (counter == 19'd47999)
                counter <= 0;
            else
                counter <= counter + 1'b1;
        end

        else if (curr_state == RESET_WAIT) begin
            if (counter == 19'd479999)
                counter <= 0;
            else
                counter <= counter + 1'b1;
        end

        else
            counter <= 0;
    end

    //select command
    logic [7:0] command; //holds the command to send to the screen

    always_comb begin
        case (cmd_index)
            0: command = 8'hAE; //off
            1: command = 8'hA4; //display whatever is in memory
            2: command = 8'hA6; //normal colors
            3: command = 8'h20; //memory addressing mode
            4: command = 8'h00; //horizontal addressing
            5: command = 8'hAF; //on

            //addressing commands for drawing
            6: command = 8'h21; //set column range
            7: command = 8'h00; //first column
            8: command = 8'h7F; //last column
            9: command = 8'h22; //set page range
            10: command = 8'h00; //first page
            11: command = 8'h07; //last page

            default: command = 8'hAE; //default off
        endcase
    end

    //track spi sending
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            waiting <= 0;
            cmd_index <= 0;
            pixel_index <= 0;
            face_latched <= 0;
        end

        else if (curr_state == RESET) begin
            waiting <= 0;
            cmd_index <= 0;
            pixel_index <= 0;
        end

        else if (curr_state == INIT ||
                curr_state == SET_ADDRESS ||
                curr_state == DRAW) begin

            //wait after starting spi
            if (spi_start)
                waiting <= 1;

            //move to next byte when spi is done
            if (spi_done) begin
                waiting <= 0;

                if (curr_state == DRAW) begin
                    if (pixel_index != 10'd1023)
                        pixel_index <= pixel_index + 1'b1;
                end
                else begin
                    cmd_index <= cmd_index + 1'b1;
                end
            end

            //prepare image after initialization
            if (curr_state == INIT &&
                spi_done && cmd_index == 4'd5) begin
                cmd_index <= 4'd6;
                pixel_index <= 0;
                face_latched <= empty;
            end
        end

        //prepare to redraw when empty changes
        else if (curr_state == IDLE) begin
            if (empty != face_latched) begin
                cmd_index <= 6;
                pixel_index <= 0;
                face_latched <= empty;
                waiting <= 0;
            end
        end
    end

    //wait for rom data to update
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            rom_ready <= 0;
        else if (curr_state != DRAW || spi_done)
            rom_ready <= 0;
        else
            rom_ready <= 1;
    end

    //next state and output logic
    always_comb begin
        //default outputs
        rst = 1;
        dc = 0;
        spi_start = 0;
        spi_data = 0;
        rom_addr = pixel_index;
        rom_empty = face_latched;
        next_state = curr_state;

        case (curr_state)
            RESET: begin
                rst = 0;

                if (counter == 19'd47999) //1ms at 48MHz
                    next_state = RESET_WAIT;
            end

            RESET_WAIT: begin
                if (counter == 19'd479999) //10ms at 48MHz
                    next_state = INIT;
            end

            INIT: begin
                spi_data = command;

                //start sending when ready
                if (!waiting && !spi_busy)
                    spi_start = 1;

                //move to addressing after initialization
                if (spi_done && cmd_index == 5)
                    next_state = SET_ADDRESS;
            end

            IDLE: begin

                //redraw if expression changes
                if (empty != face_latched)
                    next_state = SET_ADDRESS;
            end

            SET_ADDRESS: begin
                spi_data = command;

                //send addressing commands
                if (!waiting && !spi_busy)
                    spi_start = 1;

                //start drawing after final command
                if (spi_done && cmd_index == 11)
                    next_state = DRAW;
            end

            DRAW: begin

                //switch to pixel data mode
                dc = 1;

                //send pixel data from rom
                spi_data = rom_data;

                //start sending when ready
                if (rom_ready && !waiting && !spi_busy)
                    spi_start = 1;

                //finish after sending the last pixel byte
                if (spi_done && pixel_index == 1023)
                    next_state = IDLE;
            end

            default: begin
                //return to reset if we are in an invalid state
                next_state = RESET;
            end
        endcase
    end

endmodule