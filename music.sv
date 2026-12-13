`default_nettype none

module MUSIC #(parameter logic [5:0] terminal_addr = 6'b110001) (
    input logic  clk,
    input logic  enable,
    input logic  en_changed,
    input logic  empty,
    output logic SD,
    output logic music_pwm
);

    /* pwm */

    logic [19:0] period, duty;
    assign duty = period >> 9;

    PWM20 pwm (.clk(clk), .period(period), .duty(duty), .pwm(music_pwm));


    /* rom */

    logic [4:0] note;
    logic [5:0] addr = '0;

    NOTES_MEM notes (.clk(clk), .addr(note[3:0]), .data(period));
    MUSIC_MEM music (.clk(clk), .addr(addr), .data(note));


    /* clocks */

    logic        note_clk, note_clk_rise, pause_clk, pause_clk_rise;
    logic [1:0]  note_clk_s, pause_clk_s;
    logic [22:0] counter = '0;

    assign note_clk = counter[22];
    assign note_clk_rise = note_clk_s == 2'b01;

    assign pause_clk = counter[17];
    assign pause_clk_rise = pause_clk_s == 2'b01;

    always_ff @(posedge clk) begin
        counter <= counter + 1;
        note_clk_s <= {note_clk_s[0], note_clk};
        pause_clk_s <= {pause_clk_s[0], pause_clk};
    end


    /* play music */

    logic held = '0;
    logic pause = '0;
    logic pause_held = '0;
    logic play;
    logic [1:0] enable_s;

    always_ff @(posedge clk) begin
        if (note_clk_rise) begin
            if (!note[4] | held) begin
                addr <= addr == terminal_addr ? '0 : addr + 1;
                held <= 1'b0;
                pause <= 1'b1;
                if (addr == terminal_addr) begin
                    pause_held <= 1'b1;
                end
            end else begin
                held <= 1'b1;
            end
        end

        if (pause_clk_rise) begin
            if (pause_held) begin
                SD <= 1'b0;
                pause <= 1'b1;
                pause_held <= 1'b0;
            end else if (pause) begin
                SD <= 1'b0;
                pause <= 1'b0;
            end else begin
                SD <= play;
            end
        end

        enable_s <= {enable_s[0], enable};
        if ((addr == '0) || en_changed) begin
            play <= enable && !empty;
        end

    end

endmodule