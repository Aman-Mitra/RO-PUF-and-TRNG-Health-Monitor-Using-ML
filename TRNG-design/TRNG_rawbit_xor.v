`timescale 1ns / 1ps

module TRNG_rawbit_xor(clk,rst,sample_start,xor_output,raw_bit,raw_valid);
    input clk,rst;
    input sample_start;
    input xor_output;
    output reg raw_bit;
    output reg raw_valid;

    reg sample_start_d;//commpensates for the 1 cycle delay due to jitter sampler

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sample_start_d <= 0;
            raw_bit        <= 0;
            raw_valid      <= 0;
        end
        else begin
            sample_start_d <= sample_start;

            raw_valid <= sample_start_d;

            if (sample_start_d) begin
                raw_bit <= xor_output;
            end
        end
    end

endmodule
