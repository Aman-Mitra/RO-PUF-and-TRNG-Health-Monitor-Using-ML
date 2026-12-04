
`timescale 1ns / 1ps

module ROPUF_majorityVoting #(parameter PUF_length=8,parameter VOTE_SAMPLES=5)
    (clk,rst,vote_start,sample_valid,PUF_bits,raw_samples,majority_response,vote_done);

    input clk,rst;
    input vote_start;
    input sample_valid;
    input [PUF_length-1:0] PUF_bits;

    output reg [PUF_length*VOTE_SAMPLES-1:0] raw_samples;
    output reg [PUF_length-1:0] majority_response;
    output reg vote_done;

    localparam INDEX_WIDTH = (VOTE_SAMPLES<=1)?1:$clog2(VOTE_SAMPLES);
    localparam COUNT_WIDTH = $clog2(VOTE_SAMPLES+1);

    reg [INDEX_WIDTH-1:0] sample_index;
    reg [COUNT_WIDTH-1:0] ones_count [0:PUF_length-1];

    reg collecting;

    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            raw_samples <= 0;
            majority_response <= 0;
            sample_index <= 0;
            vote_done <= 0;
            collecting <= 0;

            for (i=0;i<PUF_length;i=i+1)
                ones_count[i] <= 0;
        end

        else begin
            vote_done <= 0;

            if (vote_start) begin
                raw_samples <= 0;
                majority_response <= 0;
                sample_index <= 0;
                collecting <= 1;

                for (i=0;i<PUF_length;i=i+1)
                    ones_count[i] <= 0;
            end

            else if (sample_valid && collecting) begin

                // Store the incoming raw PUF word
                raw_samples[sample_index*PUF_length +: PUF_length] <= PUF_bits;

                // Count the number of ones at each bit position
                for (i=0;i<PUF_length;i=i+1) begin
                    ones_count[i] <= ones_count[i] + PUF_bits[i];
                end

                // Process the final sample and calculate majority
                if (sample_index == VOTE_SAMPLES-1) begin

                    for (i=0;i<PUF_length;i=i+1) begin
                        if ((ones_count[i] + PUF_bits[i]) > (VOTE_SAMPLES/2))
                            majority_response[i] <= 1'b1;
                        else
                            majority_response[i] <= 1'b0;
                    end

                    sample_index <= 0;
                    collecting <= 0;
                    vote_done <= 1;
                end

                else begin
                    sample_index <= sample_index + 1'b1;
                end
            end
        end
    end

endmodule
