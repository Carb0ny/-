`timescale 1ns / 1ps


module DDS(
    input clk_in,
    input sys_rst_n,
    input [31:0] fcw,
    output wire clk_da,
    output wire [7:0] sin_out
    );
    localparam pres = 4; // 分频系数(pres+1)/2
    wire clk_10;
    wire [31:0] phase_out;
    wire [7:0] addr;
    wire [7:0] sine_wave;
    prescaler pre(clk_in, sys_rst_n, pres, clk_10);
    phase phs(clk_10, sys_rst_n,fcw, phase_out);
    assign addr = phase_out[31:24];//只要高八位
    assign clk_da = clk_10;
    LUT lut(clk_10, addr, sine_wave);
    assign sin_out = sine_wave;
endmodule
