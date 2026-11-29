module hex_memory (clk,address,color);
    input clk; 
    input [13:0] address; 
    output [2:0] color;

    // Combined hexadecimal sprite ROM
    reg [2:0] memory [0:16383] /* synthesis ram_init_file = hex_combined.mif */; 

    always @ (posedge clk) begin
        color <= memory[{current, pixel_address}];
    end 
endmodule  