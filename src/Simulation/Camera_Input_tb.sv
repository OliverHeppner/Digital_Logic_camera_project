`timescale 1ns / 1ps

module Camera_Input_tb;

logic vSync = 1;
logic compSync = 1;
logic isOdd = 0;
logic [11:0] data = 0;
logic [11:0] writtenData;
logic [6:0] dataRow;
logic [6:0] dataCol;
logic valid;
logic CLK;

Camera_Input dut (.CLK(CLK), .vSync(vSync), .compSync(compSync), .isOdd(isOdd), .data(data), .writtenData(writtenData), .dataRow(dataRow), .dataCol(dataCol), .valid(valid) );

always #5 CLK = ~CLK; // simulates the boolean board 100MHz clock

always_ff @ (negedge CLK) begin
    data <= data + 1; // this simulates data from the ADC constantly changing
end

`timescale 1ns / 1ps

module Camera_Input_tb;

logic vSync = 1;
logic compSync = 1;
logic isOdd = 0;
logic [11:0] data = 0;
logic [11:0] writtenData;
logic [6:0] dataRow;
logic [6:0] dataCol;
logic valid;
logic CLK;

Camera_Input dut (.CLK(CLK), .vSync(vSync), .compSync(compSync), .isOdd(isOdd), .data(data), .writtenData(writtenData), .dataRow(dataRow), .dataCol(dataCol), .valid(valid) );

always #5 CLK = ~CLK; // simulates the boolean board 100MHz clock

always_ff @ (negedge CLK) begin
    data <= data + 1; // this simulates data from the ADC constantly changing
end

/*
Items that need to be tested:

- hSync before first vSync should not store a value
- falling edge of first hSync after first vSync should begin the initial sampling delay
- while sampling, there should be a valid pulse every 100 clock cycles
- at the end of a row, exactly 48 pixels should be captured (48 valid pulses)
- the sampled data should match the provided ADC data
*/

// one hSync pulse
compSync = 0;
#4700;
compSync = 1;
#58860;

// wait a bit
#1000;

// one vSync pulse
isOdd = 1;
vSync = 0;
#190000;
vSync = 1;

// wait some more
#11700;


endmodule
