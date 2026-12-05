module ADC_Input(
    input logic CLK,
    input logic reset,
    input logic analog_p,
    input logic analog_n,

    output logic [11:0] adc_data, // the 12 bit data
    output logic adc_valid // asserted with each newly registered ADC result
);

    logic [15:0] adc_raw;
    logic eoc;
    logic drdy;

    xadc_wiz ADC (
        .dclk_in(CLK), //CLK
        .reset_in(reset), // reset pin
        .vp_in(analog_p), // analog +
        .vn_in(analog_n), // analog -
        .daddr_in(7'h03), // reference constant
        .den_in(eoc), // tied to eoc_out
        .di_in(16'b0), // we aren't writing dat so give it 0's
        .dwe_in(1'b0), // reference constant
        .do_out(adc_raw), // this is the actual digital output we care about
        .drdy_out(drdy), // is data ready?
        .eoc_out(eoc), //tied to den_in
        .busy_out(), //unused
        .channel_out(), //unused
        .eos_out(), //unused
        .alarm_out() //unused
    );

    // Register data and valid together; Camera_Input consumes both on the next CLK edge.
    always_ff @(posedge CLK) begin
        if (reset) begin
            adc_data  <= 12'b0;
            adc_valid <= 1'b0;
        end
        else begin
            adc_valid <= drdy;

            if (drdy)
                adc_data <= adc_raw[15:4]; // the adc spits out 16 bits but we only want the upper 12 bits (the lower 4 are unused)
        end
    end

endmodule