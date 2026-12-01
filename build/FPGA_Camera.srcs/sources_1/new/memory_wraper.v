`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2026 06:50:04 PM
// Design Name: 
// Module Name: memory_wraper
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module memory_wraper(
    // connections from memory
    input  wire [11:0] doutb_0,
    input  wire [11:0] doutb_1,

    // connections from other blocks
    input  wire [11:0] write_addr,
    input  wire [11:0] read_addr,
    input  wire [11:0] write_data,
    input  wire        write_enable,
    input  wire        selector,      // 1: write buf 0, read buf 1; 0: write buf 1, read buf 0
    input  wire        clk,

    // connections to memory
    output wire        clk_out,
    output wire [11:0] addra_0,
    output wire [11:0] dina_0,
    output wire [0:0]  wea_0,
    output wire [11:0] addrb_0,

    output wire [11:0] addra_1,
    output wire [11:0] dina_1,
    output wire [0:0]  wea_1,
    output wire [11:0] addrb_1,

    // connections to other blocks
    output wire [11:0] read_data
);

    assign clk_out = clk;

    assign addra_0 = write_addr;
    assign addra_1 = write_addr;
    assign dina_0  = write_data;
    assign dina_1  = write_data;
    assign addrb_0 = read_addr;
    assign addrb_1 = read_addr;

    assign wea_0[0] = write_enable &  selector;
    assign wea_1[0] = write_enable & ~selector;

    reg selector_d;
    always @(posedge clk)
        selector_d <= selector;

    // read from the buffer that is NOT being written
    assign read_data = selector_d ? doutb_1 : doutb_0;

endmodule