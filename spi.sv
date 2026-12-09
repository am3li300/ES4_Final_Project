module spi (
    input logic clk,
    input logic reset,
    input logic start,
    input logic [7:0] data, //byte to send
    output logic scl,
    output logic sda,
    output logic cs,
    output logic busy,
    output logic done
);

    //FSM states
    typedef enum logic [1:0] {
        IDLE,
        CLK_LOW, //need to alternate between CLK_LOW and CLK_HIGH for each bit
        CLK_HIGH,
        FINISH
    } state_t;

    state_t curr_state = IDLE;
    state_t next_state;

    //internal registers, assuming 1MHz clock, (1us period)
    logic [4:0] counter = 0; //5 bits to count to 24 (0-23)
    logic [2:0] bit_index = 7; //3 bits, counts DOWN from 7 since the screen expects the MSB first
    logic [7:0] data_reg = 0; //8 bits to store the incoming byte

    //state transition logic
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            curr_state <= IDLE;
        else
            curr_state <= next_state;
    end

    //counter and data logic
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            counter <= 0;
            bit_index <= 7;
            data_reg <= 0;
        end
        else if (curr_state == IDLE) begin
            //reset counter and bit index when idle as well
            counter <= 0;
            bit_index <= 7;

            //store incoming byte
            if (start)
                data_reg <= data;
        end
        else begin
            //reset counter every 24 cycles
            if (counter == 23)
                counter <= 0;
            else
                counter <= counter + 1'b1;

            //move to next bit
            if (curr_state == CLK_HIGH &&
                counter == 23 && bit_index != 0)
                bit_index <= bit_index - 1'b1; //only decrement when we finish the high portion of the clock cycle and we haven't reached the last bit
        end
    end

    //done pulse
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            done <= 0;
        else
            done <= (curr_state == FINISH && counter == 23);
    end

    //next state and output logic
    always_comb begin
        //default outputs
        scl = 0;
        sda = 0;
        cs = 1;
        busy = 0;
        next_state = curr_state; //remain in current state unless a transition occurs

        //FSM transitions
        case (curr_state)
            IDLE: begin
                if (start)
                    next_state = CLK_LOW;
            end

            CLK_LOW: begin
                cs = 0;
                busy = 1;
                sda = data_reg[bit_index]; //assign the same bit to SDA during low clock

                //wait for 24 cycles giving SDA time to stabilize before the clock goes high
                if (counter == 23)
                    next_state = CLK_HIGH;
            end

            CLK_HIGH: begin
                cs = 0;
                busy = 1;
                scl = 1;
                sda = data_reg[bit_index]; //assign the same bit to SDA during high clock

                //wait for 24 cycles giving the screen time to read the data on the rising edge of the clock
                if (counter == 23) begin
                    if (bit_index == 0)
                        next_state = FINISH;
                    else
                        next_state = CLK_LOW;
                end
            end

            FINISH: begin
                cs = 0;
                busy = 1;
                sda = data_reg[0];

                //wait for 24 cycles before going back to idle for aditional hold time
                if (counter == 23)
                    next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

endmodule