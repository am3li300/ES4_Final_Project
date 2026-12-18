/* 
button mapping
bit:       7   6   5   4   3   2   1   0
button:    A   B  Sel Strt Up Dwn Lft Rght
*/

`default_nettype none

module NES_input (
    input logic        clk,
    input logic        data,
    output logic       latch,
    output logic       clk_NES,
    output logic [7:0] buttons // active low
);

    /* generate clock and latch */

    logic        NESclk;
    logic [10:0] NEScount;
    logic [19:0] count = '0;

    always_ff @(posedge clk) begin
        count <= count + 1;
    end

    assign NESclk   = count[8];
    assign NEScount = count[19:9];
    assign latch    = &NEScount;
    assign clk_NES  = NESclk & (NEScount < 11'h8);


    /* read data */

    logic [2:0] latch_s, clk_NES_s, data_s;
    logic [7:0] shift_r = '0;

    always_ff @(posedge clk) begin
        latch_s   <= {latch_s[1:0], latch};
        clk_NES_s <= {clk_NES_s[1:0], clk_NES};
        data_s    <= {data_s[1:0], data};
    end

    logic posedge_clk_NES = '0;
    logic posedge_latch   = '0;

    always_ff @(posedge clk) begin
        if (posedge_clk_NES) begin
            // reads the data right before the rising edge
            shift_r <= {shift_r[6:0], data_s[2]};
        end

        if (posedge_latch) begin
            buttons <= shift_r;
        end

        posedge_clk_NES <= (clk_NES_s[2:1] == 2'b01);
        posedge_latch   <= (latch_s[2:1] == 2'b01);
    end

endmodule