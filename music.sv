`default_nettype none

module MUSIC #(
    parameter logic [5:0] terminal_music_addr = 6'b110001
) (
    input logic  clk,
    input logic  music_enable,
    input logic  empty,
    output logic speaker_enable,
    output logic music_pwm
);

    /* pwm */

    logic [19:0] period, duty;
    assign duty = period >> 9;

    PWM20 pwm (.clk(clk), .period(period), .duty(duty), .pwm(music_pwm));


    /* rom */

    logic [4:0] note;
    logic [5:0] music_addr = '0;

    NOTES_MEM notes (.clk(clk), .addr(note[3:0]), .data(period));
    MUSIC_MEM music (.clk(clk), .addr(music_addr), .data(note));


    /* clocks */

    logic        note_clk, note_clk_rise, pause_clk, pause_clk_rise;
    logic [1:0]  note_clk_s, pause_clk_s;
    logic [22:0] counter = '0;

    assign note_clk      = counter[22];
    assign note_clk_rise = (note_clk_s == 2'b01);

    assign pause_clk      = counter[17];
    assign pause_clk_rise = (pause_clk_s == 2'b01);

    always_ff @(posedge clk) begin
        counter     <= counter + 1;
        note_clk_s  <= {note_clk_s[0], note_clk};
        pause_clk_s <= {pause_clk_s[0], pause_clk};
    end


    /* play music */

    logic note_held  = '0;
    logic pause      = '0;
    logic pause_held = '0;
    logic music_playing;

    wire  quarter_note = note[4];

    always_ff @(posedge clk) begin
        // loop through music, control when and how long each note plays
        if (note_clk_rise) begin
            if (!quarter_note || note_held) begin
                music_addr <= (music_addr == terminal_music_addr) ? 
                              '0 : music_addr + 1;
                note_held  <= 1'b0;
                pause      <= 1'b1;

                if (music_addr == terminal_music_addr) begin
                    pause_held <= 1'b1;
                end
            end else begin
                note_held <= 1'b1;
            end
        end

        // control speaker enable
        if (pause_clk_rise) begin
            if (pause_held) begin
                speaker_enable <= 1'b0;
                pause          <= 1'b1;
                pause_held     <= 1'b0;
            end else if (pause) begin
                speaker_enable <= 1'b0;
                pause          <= 1'b0;
            end else begin
                speaker_enable <= music_playing & music_enable; // thanks connor
            end
        end

        // thank you so much connor bremner
        if (music_addr == '0) begin
            music_playing <= ~empty;
        end
    end

endmodule