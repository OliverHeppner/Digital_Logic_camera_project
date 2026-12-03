`timescale 1ns / 1ps

module Brightest_Dimest(
    input logic CLK
);

logic [5:0] currentPixelX;
logic [5:0] currentPixelY;

/* assume we're applying the sharpness kernel

0   -1  0
-1  5   -1
0   -1  0

https://setosa.io/ev/image-kernels/

*/

logic [2:0] state = 0;

always_ff @(posedge CLK) begin

    case (state)
    
        default: ;
    
        3'b000: ; //wait
        
        3'b001: ; // grab pixel values from memory
        
        3'b010: ; // do calculations
        
        3'b011: ; //wait
        
        3'b100: ; //write next frame pixel values to memory
    
    endcase
end


endmodule