`timescale 1ns / 1ps


module LUT(
    input clk,
    input [7:0] addr,
    output reg [7:0] sine
    );
    reg [7:0] memory [0:255];
    initial begin
        $readmemh("sine_rom.mem",memory);
    end
    always @ (posedge clk)begin
        sine <= memory[addr];
    end
endmodule
