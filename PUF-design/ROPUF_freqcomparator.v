
`timescale 1ns / 1ps

module ROPUF_freqcomparator #(parameter PUF_length=8,parameter COUNTER_WIDTH=20)
    (clk,rst,count_ready,RO1_count,RO2_count,counter_done,PUF_done,PUF_bits);

    input clk,rst;
    input count_ready;
    input [COUNTER_WIDTH-1:0] RO1_count,RO2_count;
    output reg counter_done;
    output reg PUF_done;
    output reg [PUF_length-1:0] PUF_bits;

    localparam INDEX_WIDTH = (PUF_length<=1)?1:$clog2(PUF_length);

    reg [INDEX_WIDTH-1:0] index;
    reg count_ready_d;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            PUF_bits <= 0;
            index <= 0;
            count_ready_d <= 0;
            counter_done <= 0;
            PUF_done <= 0;
        end
        else begin
            count_ready_d <= count_ready;

            counter_done <= 0;
            PUF_done <= 0;

            if (count_ready && !count_ready_d) begin

                if (RO1_count > RO2_count)
                    PUF_bits[index] <= 1'b0;
                else
                    PUF_bits[index] <= 1'b1;

                counter_done <= 1'b1;

                if (index == PUF_length-1) begin
                    index <= 0;
                    PUF_done <= 1'b1;
                end
                else begin
                    index <= index + 1'b1;
                end

            end
        end
    end

endmodule
