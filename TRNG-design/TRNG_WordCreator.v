//`timescale 1ns / 1ps

//module TRNG_WordCreator#(TRNG_size=8)(clk,rst,vn_valid,vn_bit,TRNG_word,word_ready);
//    input clk,rst;
//    input vn_valid;
//    input vn_bit;
//    output reg [TRNG_size-1:0] TRNG_word;
//    output word_ready;
    
//    reg [$clog2(TRNG_size)-1:0] index;
    
//    always @(posedge clk or posedge rst)    begin
//        if (rst)    begin
//            TRNG_word<=0;
//            //word_ready<=0;
//            index<=0;
            
//        end
//        else if (vn_valid)  begin
//            TRNG_word[index]<= vn_bit;
//            index<=index+1;
//            if (index == TRNG_size-1) index <= TRNG_size-1;
            
//        end
//    end
    
//    assign word_ready = (index == TRNG_size-1);
    
//endmodule

`timescale 1ns / 1ps

module TRNG_WordCreator#(TRNG_size=8)(clk,rst,clear,vn_valid,vn_bit,TRNG_word,word_ready);
    input clk,rst;
    input clear;
    input vn_valid;
    input vn_bit;

    output reg [TRNG_size-1:0] TRNG_word;
    output reg word_ready;

    localparam COUNT_WIDTH = (TRNG_size < 2) ? 1 : $clog2(TRNG_size+1);

    reg [COUNT_WIDTH-1:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            TRNG_word <= 0;
            count <= 0;
            word_ready <= 0;
        end

        else if (clear) begin
            TRNG_word <= 0;
            count <= 0;
            word_ready <= 0;
        end

        else begin
            word_ready <= 0;

            if (vn_valid && count < TRNG_size) begin
                TRNG_word <= (TRNG_word << 1) | vn_bit;
                count <= count + 1'b1;

                if (count == TRNG_size-1) begin
                    word_ready <= 1;
                end
            end
        end
    end

endmodule
