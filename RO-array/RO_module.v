`timescale 1ns / 1ps

module RO_1(en,y);
    input en;
    output reg y;
    
    reg w1,w2,w3,w4,w5,w6,w7;

    always @(*) begin
        w1 = (en & y);
        w2 = ~w1;   
        w3 = ~w2;
        w4 = ~w3;
        w5 = ~w4;
        w6 = ~w5;
        w7 = ~w6;
        y  = ~w7;
    end
endmodule
