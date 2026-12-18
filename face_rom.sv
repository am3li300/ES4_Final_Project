module face_rom (
    input logic        clk,
    input logic        empty,
    input logic  [9:0] addr,
    output logic [7:0] data
);

    //image memory
    logic [7:0] happy [0:1023];
    logic [7:0] sad   [0:1023];

    //rom outputs
    logic [7:0] happy_data;
    logic [7:0] sad_data;
    logic       empty_reg;

    //load images
    initial begin
        $readmemh("happy.hex", happy);
        $readmemh("sad.hex", sad);
    end

    //read both images
    always_ff @(posedge clk) begin
        happy_data <= happy[addr];
        sad_data   <= sad[addr];
        empty_reg  <= empty;
    end

    //select expression
    assign data = empty_reg ? happy_data : sad_data;

endmodule