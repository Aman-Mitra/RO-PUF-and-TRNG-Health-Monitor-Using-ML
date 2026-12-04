
`timescale 1ns / 1ps

module ROPUF_ControlUnit #(parameter NUM_CHALLENGES=8,parameter VOTE_SAMPLES=5,
    parameter ADDR_WIDTH=(NUM_CHALLENGES<=1)?1:$clog2(NUM_CHALLENGES))
    (clk,rst,puf_start,count_ready,counter_done,PUF_done,vote_done,
    start,challenge_addr,vote_start,sample_valid,busy,done);

    input clk,rst;
    input puf_start;
    input count_ready;
    input counter_done;
    input PUF_done;
    input vote_done;

    output reg start;
    output reg [ADDR_WIDTH-1:0] challenge_addr;
    output reg vote_start;
    output reg sample_valid;
    output reg busy;
    output reg done;

    localparam INDEX_WIDTH = (VOTE_SAMPLES<=1)?1:$clog2(VOTE_SAMPLES);

    // FSM states
    localparam IDLE             = 3'b000;
    localparam START_BATCH      = 3'b001;
    localparam START_MEAS       = 3'b010;
    localparam WAIT_COUNTER_DONE= 3'b011;
    localparam WAIT_COUNT_CLEAR = 3'b100;
    localparam SEND_SAMPLE      = 3'b101;
    localparam WAIT_VOTE_DONE   = 3'b110;
    localparam COMPLETE         = 3'b111;

    reg [2:0] state,next_state;

    reg [INDEX_WIDTH-1:0] sample_index;
    reg word_complete;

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
                if (puf_start)
                    next_state = START_BATCH;
            end

            START_BATCH: begin
                next_state = START_MEAS;
            end

            START_MEAS: begin
                next_state = WAIT_COUNTER_DONE;
            end

            WAIT_COUNTER_DONE: begin
                if (counter_done)
                    next_state = WAIT_COUNT_CLEAR;
            end

            WAIT_COUNT_CLEAR: begin
                if (!count_ready) begin
                    if (word_complete)
                        next_state = SEND_SAMPLE;
                    else
                        next_state = START_MEAS;
                end
            end

            SEND_SAMPLE: begin
                if (sample_index == VOTE_SAMPLES-1)
                    next_state = WAIT_VOTE_DONE;
                else
                    next_state = START_MEAS;
            end

            WAIT_VOTE_DONE: begin
                if (vote_done)
                    next_state = COMPLETE;
            end

            COMPLETE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // Output logic
    always @(*) begin

        start = 0;
        vote_start = 0;
        sample_valid = 0;
        busy = 1;
        done = 0;

        case (state)

            IDLE: begin
                busy = 0;
            end

            START_BATCH: begin
                vote_start = 1;
            end

            START_MEAS: begin
                start = 1;
            end

            WAIT_COUNTER_DONE: begin
                start = 1;
            end

            WAIT_COUNT_CLEAR: begin
                start = 0;
            end

            SEND_SAMPLE: begin
                sample_valid = 1;
            end

            WAIT_VOTE_DONE: begin
                // Wait for majority voter
            end

            COMPLETE: begin
                done = 1;
                busy = 0;
            end

            default: begin
                busy = 0;
            end

        endcase
    end

    // Challenge and sample sequencing
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            challenge_addr <= 0;
            sample_index <= 0;
            word_complete <= 0;
        end
        else begin
            // Start a fresh PUF operation
            if (state == IDLE && puf_start) begin
                challenge_addr <= 0;
                sample_index <= 0;
                word_complete <= 0;
            end

            // Record completion of the current 8-bit PUF word
            if (state == WAIT_COUNTER_DONE && counter_done) begin
                word_complete <= PUF_done;
            end

            // Advance challenge after counter has been rearmed
            if (state == WAIT_COUNT_CLEAR && !count_ready && !word_complete) begin
                challenge_addr <= challenge_addr + 1'b1;
            end

            // A complete raw word has been sent to the voter
            if (state == SEND_SAMPLE) begin

                word_complete <= 0;
                challenge_addr <= 0;

                if (sample_index == VOTE_SAMPLES-1)
                    sample_index <= 0;
                else
                    sample_index <= sample_index + 1'b1;

            end
            // Clear batch counters after the complete operation
            if (state == COMPLETE) begin
                challenge_addr <= 0;
                sample_index <= 0;
                word_complete <= 0;
            end
        end
    end

endmodule
