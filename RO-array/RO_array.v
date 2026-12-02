`timescale 1ns / 1ps

module RO_Array #(NUM_RO = 32)(rst, en, y);
    input rst, en;
    output wire [NUM_RO-1:0] y;

    //NUM_RO should in order of 2 to keep up with the IP's architecture

    genvar i;

    generate
        for(i = 0; i < NUM_RO; i = i + 1) begin : RO_GEN
            RO_1 ro_inst(.rst(rst),.en(en),.y(y[i]));
        end
    endgenerate

endmodule