`timescale 1ns / 1ps


module data_show(
    input clk,
    input rst,
    input wire [26:0] date,
    input cs,
    output [7:0] seg_cs,
    output [7:0] data0,
    output [7:0] data1
    );
    wire [31:0] bcd_o;
    wire [7:0] seg_cs_i;
    wire [7:0] seg_data_0;
    wire [7:0] seg_data_1;
    wire clk_smg;
    localparam SMG_FREQ = 16'd49999;
    prescaler pre(clk, rst, SMG_FREQ, clk_smg);
    BCD bcd(clk_smg, rst, date, bcd_o);
    smg smg1(clk_smg, rst, bcd_o, seg_cs_i,seg_data_0,seg_data_1);
    assign seg_cs = {8{cs}} & seg_cs_i;
    assign data0  = {8{cs}} & seg_data_0;
    assign data1  = {8{cs}} & seg_data_1;

endmodule
