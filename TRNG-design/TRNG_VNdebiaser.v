
`timescale 1ns / 1ps

module TRNG_VNdebiaser(clk,rst,clear,raw_bit,raw_valid,vn_bit,vn_valid);
    input clk,rst;
    input clear;
    input raw_bit;
    input raw_valid;
    output reg vn_bit;
    output reg vn_valid;

    reg first_bit;
    reg first_valid;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            first_bit   <= 0;
            first_valid <= 0;
            vn_bit      <= 0;
            vn_valid    <= 0;
        end
        else if (clear) begin
            first_bit   <= 0;
            first_valid <= 0;
            vn_bit      <= 0;
            vn_valid    <= 0;
        end
        else begin
            vn_valid <= 0;

            if (raw_valid) begin

                if (!first_valid) begin
                    first_bit   <= raw_bit;
                    first_valid <= 1;
                end

                else begin
                    case ({first_bit,raw_bit})

                        2'b01: begin
                            vn_bit   <= 0;
                            vn_valid <= 1;
                        end

                        2'b10: begin
                            vn_bit   <= 1;
                            vn_valid <= 1;
                        end

                        2'b00, 2'b11: begin
                            vn_valid <= 0;
                        end

                    endcase

                    first_valid <= 0;
                end
            end
        end
    end

endmodule
