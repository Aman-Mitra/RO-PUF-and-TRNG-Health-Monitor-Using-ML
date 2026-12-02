`timescale 1ns / 1ps

module TRNG_controlunit(clk,rst,start,word_ready,sample_start,datapath_clear,busy);

    input clk,rst;
    input start;
    input word_ready;

    output reg sample_start;
    output reg datapath_clear;
    output reg busy;

    localparam IDLE   = 2'b00;
    localparam INIT   = 2'b01;
    localparam SAMPLE = 2'b10;
    localparam DONE   = 2'b11;

    reg [1:0] state,next_state;

    // State register
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start)
                    next_state = INIT;
            end
            INIT: begin
                next_state = SAMPLE;
            end
            SAMPLE: begin
                if (word_ready)
                    next_state = DONE;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

    // Output logic
    always @(*) begin
        sample_start   = 0;
        datapath_clear = 0;
        busy           = 0;
        case (state)
            IDLE: begin
                busy = 0;
            end
            INIT: begin
                datapath_clear = 1;
                busy = 1;
            end
            SAMPLE: begin
                sample_start = 1;
                busy = 1;
            end
            DONE: begin
                busy = 0;
            end
            default: begin
                busy = 0;
            end
        endcase
    end

endmodule
