`default_nettype none

module NOTES_MEM (
    input logic         clk,
    input logic  [3:0]  addr,
    output logic [18:0] data
);

    typedef enum logic [3:0] { 
        HIGH_F  = 4'b0000, 
        HIGH_Eb = 4'b0001, 
        HIGH_C  = 4'b0010, 
        Bb      = 4'b0011, 
        Ab      = 4'b0100, 
        F       = 4'b0101, 
        Eb      = 4'b0110, 
        Db      = 4'b0111, 
        C       = 4'b1000
    } note;

    logic [18:0] comb_data;

    always_ff @(posedge clk) begin
        data <= comb_data;
    end

    always_comb begin
        case (addr)
            HIGH_F  : comb_data = 19'd68723;
            HIGH_Eb : comb_data = 19'd77139;
            HIGH_C  : comb_data = 19'd91734;
            Bb      : comb_data = 19'd102969;
            Ab      : comb_data = 19'd115579;
            F       : comb_data = 19'd137445;
            Eb      : comb_data = 19'd154276;
            Db      : comb_data = 19'd173173;
            C       : comb_data = 19'd183465;
            default : comb_data = '0;
        endcase
    end

endmodule