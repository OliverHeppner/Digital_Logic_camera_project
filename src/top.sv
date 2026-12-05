
// Main block will link all other blcoks togather

module Top #(
    parameter logic [5:0] FRAME_WIDTH = 48,
    parameter logic [5:0] FRAME_HEIGHT = 48
)(
    input logic clk,
    input logic rst,

    // camera in:
    input logic camera,
    
    //hdmi out
    output logic hdmi_clk_n,
    output logic hdmi_clk_p,
    output logic [2:0] hdmi_tx_n,
    output logic [2:0] hdmi_tx_p
);

    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////                                                                                                    ////
    ////                                          MEMEORY                                                   ////
    ////                                                                                                    ////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    // Input frame
    
    logic FRAME_enable_A;
    logic FRAME_write_enable;
    
    logic [11:0] FRAME_write_address;
    logic [11:0] FRAME_read_address;
    
    logic [23:0] FRAME_write_data;
    logic [23:0] FRAME_read_data;
    
    HDMI_data_sv FRAME_data (
      .clka(clk), // input wire clka
      .ena(FRAME_enable_A), // input wire ena
      .wea(FRAME_write_enable), // input wire [0:0] wea
      .addra(FRAME_write_address), // input wire [11:0] addra
      .dina(FRAME_write_data), // input wire [23:0] dina
      .clkb(clk), // input wire clkb
      .addrb(FRAME_read_address), // input wire [11:0] addrb
      .doutb(FRAME_read_data) // output wire [23:0] doutb
    );
    
    // HDMI memeory
    
    logic HDMI_enable_A;
    logic HDMI_write_enable;
    
    logic [11:0] HDMI_write_address;
    logic [11:0] HDMI_read_address;
    
    logic [23:0] HDMI_write_data;
    logic [23:0] HDMI_read_data;
    
    HDMI_data_sv HDMI_data (
      .clka(clk), // input wire clka
      .ena(HDMI_enable_A), // input wire ena
      .wea(HDMI_write_enable), // input wire [0:0] wea
      .addra(HDMI_write_address), // input wire [11:0] addra
      .dina(HDMI_write_data), // input wire [23:0] dina
      .clkb(clk), // input wire clkb
      .addrb(HDMI_read_address), // input wire [11:0] addrb
      .doutb(HDMI_read_data) // output wire [23:0] doutb
    );

    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////                                                                                                    ////
    ////                                             KERNEL                                                 ////
    ////                                                                                                    ////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////

    logic [5:0] currentPixelX; // represents column of the currently selected pixel
    logic [5:0] currentPixelY; // represents row of the currently selected pixel

    // pixels:
    logic [11:0] currentPixelvalue;
    logic [11:0] Pos1;
    logic [11:0] Pos2;
    logic [11:0] Pos3;
    logic [11:0] Pos4;
    logic [11:0] Pos5;
    logic [11:0] Pos6;
    logic [11:0] Pos7;
    logic [11:0] Pos8;
    logic [11:0] changedPixelvalue;

    typedef enum logic [3:0] {
    
        Pixel_1 = 4'b0001,
        Pixel_2 = 4'b0010,
        Pixel_3 = 4'b0011,
        Pixel_4 = 4'b0100,
        Pixel_5 = 4'b0101,
        Pixel_6 = 4'b0110,
        Pixel_7 = 4'b0111,
        Pixel_8 = 4'b1001,
        Pixel_9 = 4'b1010,
        Write_Pixel = 4'b1011
        
    } kernel_memory_state;
    kernel_memory_state current_memory_state;
    logic [1:0] memory_clk_counter;

    typedef enum logic [1:0] {
        move_cursor,
        call_memory,
        calculate,
        delay
    } kernel_state_enum;
    kernel_state_enum kernel_state;

    logic counter;
    logic bounderyPixel;
    
    logic startFrame;
    logic latch;
    logic [6:0] counter;

    always_ff @(posedge clk or rst) begin
        
            if (rst) begin
                currentPixelX = 6'b000000;
                currentPixelY = 6'b000000;
            end

        case (kernel_state)
    
        default: kernel_state = move_cursor;
    
        move_cursor: begin //move cursor and wait
        
            // move between rows/cols
            currentPixelX <= currentPixelX + 1;
            
            if (startFrame == 1) begin // if startFrame goes high, unlatch the system and allow the cursor to start writing again
                latch <= 0;
            end
              
            if (currentPixelX == FRAME_WIDTH + 1) begin // if we're at the end of a row, move to the next one
                currentPixelX <= 0;
                currentPixelY <= currentPixelY + 1;
            end
            
            if (currentPixelY == FRAME_HEIGHT + 1) begin // if we've written to all of the next state pixels, go back to (0,0) and wait for startWrite to go high before continuing
                currentPixelX <= 0;
                currentPixelY <= 0;
                latch <= 1;
            end


            // check that the pixel is in bounds
            if ((currentPixelX == 0) ||
                (currentPixelX == FRAME_WIDTH ) ||
                (currentPixelY == 0) ||
                (currentPixelY == FRAME_HEIGHT)) begin
                    bounderyPixel = 1'b1;
                end else begin
                    bounderyPixel = 1'b0;
                end

            // next state
            kernel_state <= call_memory;

        end
        
        call_memory: begin // grab pixel values from memory

            case (current_memory_state) 

                Pixel_1: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY - 1 ) * FRAME_WIDTH + ( currentPixelX - 1 );
                        Pos1 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_2;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_2: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY) * FRAME_WIDTH + ( currentPixelX - 1 );
                        Pos2 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_3;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_3: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY + 1 ) * FRAME_WIDTH + ( currentPixelX - 1 );
                        Pos3 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_4;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_4: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY - 1 ) * FRAME_WIDTH + ( currentPixelX);
                        Pos4 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_5;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_5: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY) * FRAME_WIDTH + ( currentPixelX);
                        currentPixelvalue <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_6;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_6: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY) * FRAME_WIDTH + ( currentPixelX + 1 );
                        Pos5 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_7;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_7: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY + 1 ) * FRAME_WIDTH + ( currentPixelX - 1 );
                        Pos6 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_8;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_8: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY + 1 ) * FRAME_WIDTH + ( currentPixelX);
                        Pos7 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_9;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end
                Pixel_9: begin

                    if (memory_clk_counter == 2'b00) begin // read from memory
                        FRAME_read_address <= (currentPixelY + 1 ) * FRAME_WIDTH + ( currentPixelX + 1 );
                        Pos8 <= FRAME_read_data;
                    end else if (memory_clk_counter == 2'b00) begin // load next pixel
                        memory_clk_counter <= 2'b00;
                        current_memory_state <= Pixel_1;
                        kernel_state = calculate;
                    end else begin // delay
                        memory_clk_counter <= memory_clk_counter + 2'b00;
                    end

                end

            endcase 

        end

        calculate: begin // do calculations

            if (memory_clk_counter == 2'b00) begin
                // claculations
                if (!bounderyPixel) begin
                    changedPixelvalue <= (Pos2 * -1) + (Pos4 * -1) + (currentPixelvalue * 5) + (Pos5 * -1) + (Pos7 * -1);
                end else begin
                    changedPixelvalue = 12'b000000000000;
                end
                //write to memory
                HDMI_write_address <= (currentPixelY) * FRAME_WIDTH + ( currentPixelX);
                HDMI_write_data <= changedPixelvalue;
                HDMI_write_enable <= 1'b1;
            end else if (memory_clk_counter == 2'b11) begin
                memory_clk_counter <= 2'b00;
                HDMI_write_enable <= 1'b0;
            end else begin
                //delay
                memory_clk_counter = 2'b00;
                kernel_state <= delay;
            end
        end
        
        delay: begin //wait
            
            counter <= counter + 1;
            
            if (counter >= 100) begin
                counter <= 0;
                kernel_state <= move_cursor;
            end
        end    
    endcase
    end
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////                                                                                                    ////
    ////                                             Video in                                               ////
    ////                                                                                                    ////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////                                                                                                    ////
    ////                                             HDMI out                                               ////
    ////                                                                                                    ////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    import HDMI_info::*;
    logic pixel_clk;				// Read clock
    logic [11:0] read_addr;	// Read address
    logic [11:0] read_data;	// Read data

    HDMI_data (
        // You use this to write to memory – Data to be displayed
            .clka  (clkx),		// Can be different clock than 100MHz clock
            .ena   (1'b1),
            .wea   (write_enable),
            .addra (write_addr),
            .dina  (write_data),

    // Connects to my code – To output to computer display
            .clkb  (pixel_clk),	// Must use pixel_clock from to_display
            .addrb (read_addr),
            .doutb (read_data)
    );

    HDMout to_display (		// My block – You are instantiating it here
        .clk       (clk),		// Must be 100MHz clock
        .pixel_clk (pixel_clk),  	// OUTPUT from HDMout. Input to hdmi_data.
        .read_addr (read_addr),
        .read_data (read_data)
    );  

    
endmodule


    // kernel 
    /*
    typedef enum logic [3:0] {
    
        Pixel_1 = 4'b0001,
        Pixel_2 = 4'b0010,
        Pixel_3 = 4'b0011,
        Pixel_4 = 4'b0100,
        Pixel_5 = 4'b0101,
        Pixel_6 = 4'b0110,
        Pixel_7 = 4'b0111,
        Pixel_8 = 4'b1001,
        Pixel_9 = 4'b1010,
        Write_Pixel = 4'b1011
        
    } kernel_memory_state;
    kernel_memory_state current_kernel_state;
    
    logic [11:0] pixel_1_data;
    logic [11:0] pixel_2_data;
    logic [11:0] pixel_3_data;
    logic [11:0] pixel_4_data;
    logic [11:0] pixel_5_data;
    logic [11:0] pixel_6_data;
    logic [11:0] pixel_7_data;
    logic [11:0] pixel_8_data;
    logic [11:0] pixel_9_data;
    
    logic [11:0] pixel_1_addr;
    logic [11:0] pixel_2_addr;
    logic [11:0] pixel_3_addr;
    logic [11:0] pixel_4_addr;
    logic [11:0] pixel_5_addr;
    logic [11:0] pixel_6_addr;
    logic [11:0] pixel_7_addr;
    logic [11:0] pixel_8_addr;
    logic [11:0] pixel_9_addr;
    
    logic [11:0] write_pixel_data;
    logic [11:0] write_pixel_addr;
    
    logic [11:0] write_pixel_X_coordenate;
    logic [11:0] write_pixel_Y_coordenate;
    
    logic kernel_output_valid;
    logic kernel_clk;
    
    always_ff @(posedge clk or posedge rst) begin
        
        // generate slow clock for kernel
        // acces frames needed by the kernel
        // this is needed because the kernel needs 9 pixels as inputs and I only can access 1 per global clock cycle
        logic clk_counter;
        case (current_kernel_state)
        
            Pixel_1: begin
                read_addres <= pixel_1_addr;
                pixel_1_data <= read_data;
                current_kernel_state <= Pixel_2;
                end
            Pixel_2: begin
                read_addres <= pixel_2_addr;
                pixel_2_data <= read_data;
                current_kernel_state <= Pixel_3;
                end
            Pixel_3: begin 
                read_addres <= pixel_3_addr;
                pixel_3_data <= read_data;
                current_kernel_state <= Pixel_4;
                end
            Pixel_4: begin
                read_addres <= pixel_4_addr;
                pixel_4_data <= read_data;
                current_kernel_state <= Pixel_5;
                end
            Pixel_5: begin
                read_addres <= pixel_5_addr;
                pixel_5_data <= read_data;
                current_kernel_state <= Pixel_6;
                end
            Pixel_6: begin
                read_addres <= pixel_6_addr;
                pixel_6_data <= read_data;
                current_kernel_state <= Pixel_7;
                end
            Pixel_7: begin
                read_addres <= pixel_7_addr;
                pixel_7_data <= read_data;
                current_kernel_state <= Pixel_8;
                end
            Pixel_8: begin
                read_addres <= pixel_8_addr;
                pixel_8_data <= read_data;
                current_kernel_state <= Pixel_9;
                end
            Pixel_9: begin
                read_addres <= pixel_9_addr;
                pixel_9_data <= read_data;
                current_kernel_state <= Write_Pixel;
                clk_counter = 1'b0;
                end
            Write_Pixel: begin

// check if any access pixels are out of bounds
    // if they are, set that pixel to black


                // run clock on kernel unitl it is done
                // kernel comunication is defigned below this module
                if (! kernel_output_valid) begin 
                    kernel_clk <= clk;
                end else begin
                
                // translate pixel coordinates to memory addresses
                // (x - 1, y - 1)   (x, Y - 1)          (X + 1, Y - 1)
                // (x - 1, Y    )   (x, Y    )          (X + 1, Y    )
                // (x - 1, y + 1)   (x, Y + 1)          (X + 1, Y + 1)

                // if the pixels are out of bounds, the pixel stays is writen as all zeros. 

                 
                
                pixel_1_addr = (write_pixel_Y_coordenate - 1 ) * FRAME_WIDTH + ( write_pixel_X_coordenate - 1 );
                pixel_2_addr = (write_pixel_Y_coordenate - 1 ) * FRAME_WIDTH + ( write_pixel_X_coordenate     );
                pixel_3_addr = (write_pixel_Y_coordenate - 1 ) * FRAME_WIDTH + ( write_pixel_X_coordenate + 1 );
                pixel_4_addr = (write_pixel_Y_coordenate     ) * FRAME_WIDTH + ( write_pixel_X_coordenate - 1 );
                pixel_5_addr = (write_pixel_Y_coordenate     ) * FRAME_WIDTH + ( write_pixel_X_coordenate     );
                pixel_6_addr = (write_pixel_Y_coordenate     ) * FRAME_WIDTH + ( write_pixel_X_coordenate + 1 );
                pixel_7_addr = (write_pixel_Y_coordenate - 1 ) * FRAME_WIDTH + ( write_pixel_X_coordenate - 1 );
                pixel_8_addr = (write_pixel_Y_coordenate - 1 ) * FRAME_WIDTH + ( write_pixel_X_coordenate     );
                pixel_9_addr = (write_pixel_Y_coordenate - 1 ) * FRAME_WIDTH + ( write_pixel_X_coordenate + 1 );
                write_pixel_addr = write_pixel_Y_coordenate * FRAME_WIDTH + write_pixel_X_coordenate;
                
                end 
            end
            default:
        endcase
        
    end

    // to read a pixel from memory, set the address, set selector. after one clock cycle, the data at the location will be written to read_data.
    // to write a pixel, set the address, set the selelctor. after one clock cycle, the data will be stored at the adress.
*/