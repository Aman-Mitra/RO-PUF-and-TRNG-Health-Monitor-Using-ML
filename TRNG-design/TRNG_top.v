//`timescale 1ns / 1ps

//module TRNG_top#(TRNG_word=8,RO_length=32)(clk,rst,RO_input,sample_start,TRNG_output);
//    input clk,rst;
//    input [RO_length-1:0] RO_input;
//    input sample_start;
//    output [TRNG_word-1:0] TRNG_output;
    
//    wire sample_start;
//    wire [RO_length-1:0] jitter_sampled;
//    wire xor_output,raw_bit;
//    wire vn_valid,raw_valid;
    
//    TRNG_jittersampler#(RO_length,TRNG_word) jitter_sampler(clk,rst,sample_start,vn_valid,
//                        RO_input,jitter_sampled);
    
//    TRNG_xortree#(.RO_length(32)) xor_tree(jitter_sampled,xor_output);
    
//    TRNG_rawbit_xor raw_bits(clk,rst,sample_start,xor_output,raw_bit,raw_valid);
    
//    TRNG_VNdebiaser debiaser(clk,rst,raw_bit,raw_valid,vn_bit,vn_valid);
    
//    TRNG_WordCreator#(TRNG_word) word_creator(clk,rst,vn_valid,vn_bit,TRNG_output,word_ready);
    
//    TRNG_controlunit control_unit(clk,rst);
    
//endmodule

`timescale 1ns / 1ps

module TRNG_top#(TRNG_word=8,RO_length=32)(clk,rst,RO_input,start,TRNG_output,word_ready,busy);
    input clk,rst;
    input [RO_length-1:0] RO_input;
    input start;

    output [TRNG_word-1:0] TRNG_output;
    output word_ready;
    output busy;

    wire sample_start;
    wire datapath_clear;

    wire [RO_length-1:0] jitter_sampled;
    wire xor_output,raw_bit;
    wire raw_valid;

    wire vn_bit,vn_valid;

    TRNG_jittersampler#(RO_length) jitter_sampler(clk,rst,sample_start,
                        RO_input,jitter_sampled);

    TRNG_xortree#(RO_length) xor_tree(jitter_sampled,xor_output);

    TRNG_rawbit_xor raw_bits(clk,rst,sample_start,xor_output,
                        raw_bit,raw_valid);

    TRNG_VNdebiaser debiaser(clk,rst,datapath_clear,raw_bit,
                        raw_valid,vn_bit,vn_valid);

    TRNG_WordCreator#(TRNG_word) word_creator(clk,rst,datapath_clear,
                        vn_valid,vn_bit,TRNG_output,word_ready);

    TRNG_controlunit control_unit(clk,rst,start,word_ready,
                        sample_start,datapath_clear,busy);

endmodule