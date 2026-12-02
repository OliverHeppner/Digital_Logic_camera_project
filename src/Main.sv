
// Main block will link all other blcoks togather

module Main(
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

    //access memory 

    logic [11:0] read_addres;
    logic [11:0] write_addres;
    logic [11:0] read_data;
    logic [11:0] write_data;
    logic write_selector;
    logic module_selector;

    memory_wraper memory_interface(
        .write_addr(write_addres),
        .read_addr(write_addres),
        .write_data(write_data),
        .read_data(read_data),
        .write_enable(write_selector),
        .selector(selector),
        .clk(clk)
    );

    // to read a pixel from memory, set the address, set selector. after one clock cycle, the data at the location will be written to read_data.
    // to write a pixel, set the address, set the selelctor. after one clock cycle, the data will be stored at the adress.

endmodule