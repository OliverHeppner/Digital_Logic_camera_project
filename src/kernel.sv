`timescale 1ns / 1ps

module kernel(
    input logic CLK,
    input logic [11:0] currentPixelvalue,
    input logic [11:0] Pos1,
    input logic [11:0] Pos2,
    input logic [11:0] Pos3,
    input logic [11:0] Pos4,
    input logic [11:0] Pos5,
    input logic [11:0] Pos6,
    input logic [11:0] Pos7,
    input logic [11:0] Pos8,
    
    output logic [11:0] changedPixelvalue,
    output logic [5:0] changedPixelX,
    output logic [5:0] changedPixelY,
    output logic valid,
    
    input logic startFrame // state machine waits to start writing the next frame until this goes high
);

logic [5:0] currentPixelX = 0; // represents column of the currently selected pixel
logic [5:0] currentPixelY = 0; // represents row of the currently selected pixel


/* we're applying the sharpness kernel

0 (position 1)   -1 (position 2)  0 (position 3)
-1 (position 4)  5 (current pixel)   -1 (position 5)
0 (position 6)  -1 (position 7)  0 (position 8)

https://setosa.io/ev/image-kernels/

*/

logic [2:0] state = 0;
logic [7:0] counter = 0;
logic latch = 0;

always_ff @(posedge CLK) begin

    case (state)
    
        default: state = 000;
    
        3'b000: begin //move cursor and wait
        
            // move between rows/cols
            currentPixelX <= currentPixelX + 1;
            
            if (startFrame == 1) begin // if startFrame goes high, unlatch the system and allow the cursor to start writing again
                latch <= 0;
            end
              
            if (currentPixelX == 49) begin // if we're at the end of a row, move to the next one
                currentPixelX <= 0;
                currentPixelY <= currentPixelY + 1;
            end
            
            if (currentPixelY == 49) begin // if we've written to all of the next state pixels, go back to (0,0) and wait for startWrite to go high before continuing
                currentPixelX <= 0;
                currentPixelY <= 0;
                latch <= 1;
            end
        
            counter <= counter + 1;
            
            if (counter >= 100 && !latch) begin
                counter <= 0;
                state <= state + 1;
            end
        end
        
        3'b001: ; // grab pixel values from memory
        
        3'b010: ; // do calculations
        
        3'b011: begin //wait
        
            counter <= counter + 1;
            
            if (counter >= 100) begin
                counter <= 0;
                state <= state + 1;
            end
        end
        
        3'b100: begin //write next frame pixel values to memory
            
            //do the actual writing
        
        end
    endcase
end


endmodule