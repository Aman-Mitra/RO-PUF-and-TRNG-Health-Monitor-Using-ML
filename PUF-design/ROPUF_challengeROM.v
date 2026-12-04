
`timescale 1ns / 1ps

module ROPUF_challengeROM #(parameter NUM_CHALLENGES=8)
    (address,challenge);

    input [$clog2(NUM_CHALLENGES)-1:0] address;
    output reg [7:0] challenge;

    reg [7:0] challenge_mem [0:NUM_CHALLENGES-1];

    initial begin
        $readmemh("ROPUF_challengefile.mem",challenge_mem);
    end

    always @(*) begin
        challenge = challenge_mem[address];
    end

endmodule
