`timescale 1ns / 1ps


module phase(
    input clk,
    input rst,
    input [31:0]FCW,
    output reg [31:0] phase_out
    );
//    wire [31:0]FCW = 32'd429496730;
    always @(posedge clk or negedge rst)begin
        if(!rst)phase_out<=0;
        else
        phase_out <= phase_out + FCW;
    end
endmodule
