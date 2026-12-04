`timescale 1ns / 1ps

module ADC_Input_tb();

    logic CLK = 0; //inputs
    logic reset = 1;
    logic analog_p = 0;
    logic analog_n = 0;
    
    logic [11:0] adc_data; //outputs
    logic adc_valid;
    
    ADC_Input DUT (
        .CLK(CLK),
        .reset(reset),
        .analog_p(analog_p),
        .analog_n(analog_n),
        .adc_data(adc_data),
        .adc_valid(adc_valid)
    );

    always #5 CLK = ~CLK; // interesting way to create a 100MHz clock

    initial begin

        reset = 1; //reset the ADC
        #200;
        reset = 0; // pull reset low and allow conversion to begin
        #100000;

        $finish;

    end

    // Print each new ADC conversion
    always @(posedge CLK) begin
        if (adc_valid)
            $display("Time: %0t | ADC: %d",
                     $time, adc_data);
    end

endmodule