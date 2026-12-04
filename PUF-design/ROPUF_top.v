
`timescale 1ns / 1ps

module ROPUF_top#(input_RO=32,PUF_length=8,NUM_CHALLENGES=8,
                  VOTE_SAMPLES=5,COUNTER_WIDTH=20,MEAS_CYCLES=1000)
    (clk,rst,RO_input,puf_start,majority_response,raw_samples,done,busy);

    input clk,rst;
    input [input_RO-1:0] RO_input;
    input puf_start;

    output [PUF_length-1:0] majority_response;
    output [PUF_length*VOTE_SAMPLES-1:0] raw_samples;
    output done;
    output busy;

    localparam ADDR_WIDTH=(NUM_CHALLENGES<=1)?1:$clog2(NUM_CHALLENGES);

    wire start;
    wire vote_start,sample_valid;

    wire [ADDR_WIDTH-1:0] challenge_addr;
    wire [7:0] current_challenge;

    wire RO_select1,RO_select2;

    wire [COUNTER_WIDTH-1:0] RO1_count,RO2_count;
    wire count_ready;

    wire counter_done,PUF_done;
    wire [PUF_length-1:0] PUF_bits;

    wire vote_done;


    ROPUF_challengeROM#(NUM_CHALLENGES) challenge_ROM(challenge_addr,current_challenge);

    ROPUF_challengemux#(input_RO) challenge_mux(RO_input,current_challenge,RO_select1,RO_select2);

    ROPUF_counter#(COUNTER_WIDTH,MEAS_CYCLES) counter(clk,rst,start,RO_select1,RO_select2,
                        RO1_count,RO2_count,count_ready);

    ROPUF_freqcomparator#(PUF_length,COUNTER_WIDTH) frequency_comparator(clk,rst,count_ready,
                        RO1_count,RO2_count,counter_done,PUF_done,PUF_bits);

    ROPUF_majorityVoting#(PUF_length,VOTE_SAMPLES) majority_voter(clk,rst,vote_start,
                        sample_valid,PUF_bits,raw_samples,majority_response,vote_done);

    ROPUF_ControlUnit#(NUM_CHALLENGES,VOTE_SAMPLES,ADDR_WIDTH) control_unit(
                        clk,rst,puf_start,count_ready,counter_done,PUF_done,
                        vote_done,start,challenge_addr,vote_start,sample_valid,busy,done);

endmodule
