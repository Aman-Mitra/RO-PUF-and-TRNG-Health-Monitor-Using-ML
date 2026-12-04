`timescale 1ns / 1ps

module ROPUF_counter #(parameter COUNTER_WIDTH=10,parameter MEAS_CYCLES=1000)
    (input clk,input rst,input start,input RO_select1,input RO_select2,
    output reg [COUNTER_WIDTH-1:0] RO1_count,
    output reg [COUNTER_WIDTH-1:0] RO2_count,
    output reg count_ready);

    localparam CLK_COUNT_WIDTH = (MEAS_CYCLES <= 1) ? 1 : $clog2(MEAS_CYCLES);

    /*
     * SYSTEM CLOCK DOMAIN
     */

    reg [CLK_COUNT_WIDTH-1:0] clk_count;
    reg measurement_active;

    reg capture_req;
    reg clear_req;

    reg capture_ack1_sync1,capture_ack1_sync2;
    reg capture_ack2_sync1,capture_ack2_sync2;

    reg clear_ack1_sync1,clear_ack1_sync2;
    reg clear_ack2_sync1,clear_ack2_sync2;

    /*
     * RO DOMAIN 1
     */

    reg [COUNTER_WIDTH-1:0] RO1_counter;
    reg [COUNTER_WIDTH-1:0] RO1_snapshot;

    reg measurement_active1_sync1,measurement_active1_sync2;
    reg capture_req1_sync1,capture_req1_sync2;
    reg clear_req1_sync1,clear_req1_sync2;

    reg capture_ack1;
    reg clear_ack1;


    always @(posedge RO_select1 or posedge rst) begin
        if (rst) begin
            measurement_active1_sync1 <= 0;
            measurement_active1_sync2 <= 0;
            capture_req1_sync1 <= 0;
            capture_req1_sync2 <= 0;
            clear_req1_sync1 <= 0;
            clear_req1_sync2 <= 0;
        end
        else begin
            measurement_active1_sync1 <= measurement_active;
            measurement_active1_sync2 <= measurement_active1_sync1;

            capture_req1_sync1 <= capture_req;
            capture_req1_sync2 <= capture_req1_sync1;

            clear_req1_sync1 <= clear_req;
            clear_req1_sync2 <= clear_req1_sync1;
        end
    end


    always @(posedge RO_select1 or posedge rst) begin
        if (rst) begin
            RO1_counter <= 0;
            RO1_snapshot <= 0;
            capture_ack1 <= 0;
            clear_ack1 <= 0;
        end
        else begin
            if (measurement_active1_sync2)
                RO1_counter <= RO1_counter + 1'b1;

            if (capture_req1_sync2 && !capture_ack1) begin
                RO1_snapshot <= RO1_counter;
                capture_ack1 <= 1'b1;
            end

            if (!capture_req1_sync2)
                capture_ack1 <= 0;

            if (clear_req1_sync2 && !clear_ack1) begin
                RO1_counter <= 0;
                clear_ack1 <= 1'b1;
            end

            if (!clear_req1_sync2)
                clear_ack1 <= 0;
        end
    end

    /*
     * RO DOMAIN 2
     */

    reg [COUNTER_WIDTH-1:0] RO2_counter;
    reg [COUNTER_WIDTH-1:0] RO2_snapshot;

    reg measurement_active2_sync1,measurement_active2_sync2;
    reg capture_req2_sync1,capture_req2_sync2;
    reg clear_req2_sync1,clear_req2_sync2;

    reg capture_ack2;
    reg clear_ack2;


    always @(posedge RO_select2 or posedge rst) begin
        if (rst) begin
            measurement_active2_sync1 <= 0;
            measurement_active2_sync2 <= 0;
            capture_req2_sync1 <= 0;
            capture_req2_sync2 <= 0;
            clear_req2_sync1 <= 0;
            clear_req2_sync2 <= 0;
        end
        else begin
            measurement_active2_sync1 <= measurement_active;
            measurement_active2_sync2 <= measurement_active2_sync1;

            capture_req2_sync1 <= capture_req;
            capture_req2_sync2 <= capture_req2_sync1;

            clear_req2_sync1 <= clear_req;
            clear_req2_sync2 <= clear_req2_sync1;
        end
    end


    always @(posedge RO_select2 or posedge rst) begin
        if (rst) begin
            RO2_counter <= 0;
            RO2_snapshot <= 0;
            capture_ack2 <= 0;
            clear_ack2 <= 0;
        end
        else begin
            if (measurement_active2_sync2)
                RO2_counter <= RO2_counter + 1'b1;

            if (capture_req2_sync2 && !capture_ack2) begin
                RO2_snapshot <= RO2_counter;
                capture_ack2 <= 1'b1;
            end

            if (!capture_req2_sync2)
                capture_ack2 <= 0;

            if (clear_req2_sync2 && !clear_ack2) begin
                RO2_counter <= 0;
                clear_ack2 <= 1'b1;
            end

            if (!clear_req2_sync2)
                clear_ack2 <= 0;
        end
    end

    /*
     * SYSTEM CLOCK DOMAIN
     * ACKNOWLEDGEMENT SYNCHRONIZATION
     */

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            capture_ack1_sync1 <= 0;
            capture_ack1_sync2 <= 0;
            capture_ack2_sync1 <= 0;
            capture_ack2_sync2 <= 0;

            clear_ack1_sync1 <= 0;
            clear_ack1_sync2 <= 0;
            clear_ack2_sync1 <= 0;
            clear_ack2_sync2 <= 0;
        end
        else begin
            capture_ack1_sync1 <= capture_ack1;
            capture_ack1_sync2 <= capture_ack1_sync1;

            capture_ack2_sync1 <= capture_ack2;
            capture_ack2_sync2 <= capture_ack2_sync1;

            clear_ack1_sync1 <= clear_ack1;
            clear_ack1_sync2 <= clear_ack1_sync1;

            clear_ack2_sync1 <= clear_ack2;
            clear_ack2_sync2 <= clear_ack2_sync1;
        end
    end

    /*
     * MEASUREMENT CONTROLLER
     */

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            clk_count <= 0;
            measurement_active <= 0;

            capture_req <= 0;
            clear_req <= 0;

            RO1_count <= 0;
            RO2_count <= 0;

            count_ready <= 0;
        end
        else begin
            if (start && !measurement_active && !count_ready &&
                !capture_req && !clear_req) begin

                clk_count <= 0;
                measurement_active <= 1'b1;
            end

            else if (measurement_active) begin
                if (clk_count == MEAS_CYCLES-1) begin
                    measurement_active <= 0;
                    capture_req <= 1'b1;
                end
                else begin
                    clk_count <= clk_count + 1'b1;
                end
            end

            if (capture_req &&
                capture_ack1_sync2 && capture_ack2_sync2) begin

                RO1_count <= RO1_snapshot;
                RO2_count <= RO2_snapshot;

                capture_req <= 0;
                clear_req <= 1'b1;
            end

            if (clear_req &&
                clear_ack1_sync2 && clear_ack2_sync2) begin

                clear_req <= 0;
                count_ready <= 1'b1;
            end

            if (!start && count_ready)
                count_ready <= 0;

        end
    end

endmodule
