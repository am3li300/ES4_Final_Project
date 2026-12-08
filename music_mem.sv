`default_nettype none

module MUSIC_MEM (
    input logic         clk,
    input logic  [5:0]  addr,
    output logic [4:0]  data // { 1 bit note value, 4 bits note }
);

    typedef enum logic { 
        EIGHTH   = 1'b0,
        QUARTER  = 1'b1 
    } note_value;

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

    logic [4:0] comb_data;

    always_ff @(posedge clk) begin
        data <= comb_data;
    end

    always_comb begin
        case (addr)

            /* Phrase 1 */
            6'b000000  : comb_data = {EIGHTH, HIGH_C};
            6'b000001  : comb_data = {EIGHTH, Bb};
            6'b000010  : comb_data = {QUARTER, Ab};
            6'b000011  : comb_data = {EIGHTH, Ab};
            6'b000100  : comb_data = {EIGHTH, Bb};
            6'b000101  : comb_data = {EIGHTH, Ab};
            6'b000110  : comb_data = {EIGHTH, Eb};
            6'b000111  : comb_data = {EIGHTH, C};
            6'b001000  : comb_data = {EIGHTH, Db};
            6'b001001  : comb_data = {EIGHTH, Eb};
            6'b001010  : comb_data = {EIGHTH, F};
            6'b001011  : comb_data = {EIGHTH, Eb};
            6'b001100  : comb_data = {EIGHTH, C};
            6'b001101  : comb_data = {QUARTER, Eb};
            6'b001110  : comb_data = {EIGHTH, Ab};
            6'b001111  : comb_data = {EIGHTH, Bb};

            /* Phrase 2 */
            6'b010000  : comb_data = {QUARTER, HIGH_C};
            6'b010001  : comb_data = {QUARTER, HIGH_C};
            6'b010010  : comb_data = {EIGHTH, HIGH_C};
            6'b010011  : comb_data = {EIGHTH, Bb};
            6'b010100  : comb_data = {EIGHTH, Ab};
            6'b010101  : comb_data = {EIGHTH, Bb};
            6'b010110  : comb_data = {QUARTER, HIGH_C};
            6'b010111  : comb_data = {QUARTER, Bb};

            /* Phrase 1 repeat */
            6'b011000  : comb_data = {EIGHTH, HIGH_C};
            6'b011001  : comb_data = {EIGHTH, Bb};
            6'b011010  : comb_data = {QUARTER, Ab};
            6'b011011  : comb_data = {EIGHTH, Ab};
            6'b011100  : comb_data = {EIGHTH, Bb};
            6'b011101  : comb_data = {EIGHTH, Ab};
            6'b011110  : comb_data = {EIGHTH, Eb};
            6'b011111  : comb_data = {EIGHTH, C};
            6'b100000  : comb_data = {EIGHTH, Db};
            6'b100001  : comb_data = {EIGHTH, Eb};
            6'b100010  : comb_data = {EIGHTH, F};
            6'b100011  : comb_data = {EIGHTH, Eb};
            6'b100100  : comb_data = {EIGHTH, C};
            6'b100101  : comb_data = {QUARTER, Eb};
            6'b100110  : comb_data = {EIGHTH, Ab};
            6'b100111  : comb_data = {EIGHTH, Bb};

            /* Phrase 3 */
            6'b101000  : comb_data = {EIGHTH, HIGH_C};
            6'b101001  : comb_data = {QUARTER, HIGH_Eb};
            6'b101010  : comb_data = {EIGHTH, HIGH_F};
            6'b101011  : comb_data = {EIGHTH, HIGH_Eb};
            6'b101100  : comb_data = {EIGHTH, HIGH_C};
            6'b101101  : comb_data = {EIGHTH, Ab};
            6'b101110  : comb_data = {EIGHTH, Bb};
            6'b101111  : comb_data = {QUARTER, HIGH_C};
            6'b110000  : comb_data = {QUARTER, Bb};
            6'b110001  : comb_data = {QUARTER, Ab};

            default    : comb_data = {QUARTER, 4'b1111};

        endcase
    end

endmodule