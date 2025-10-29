
`timescale 1ns / 1ps
module PWM(
    input clk_in,
    input rst,
    input [9:0] ad_in,
    output wire [7:0] seg_cs,  
    output wire [7:0] data_0, 
    output wire [7:0] data_1 
);
    localparam SMG_FREQ = 16'd49999;

    localparam period_bit = 20; // 测量周期 (2^20)
    localparam ratio_bit = 8; // 输出结果 (8-bit)
    localparam CNT_MAX = (1'b1 << period_bit) - 1;   // 2^20 - 1

    // 内部寄存器
    reg [period_bit-1:0] cnt;      // 测量周期总计数器
    reg [period_bit-1:0] cnt_high; // 高电平计数器
    reg [ratio_bit-1:0] ratio;    // 测量结果 (0-255)

    wire clk_smg;
    wire [31:0] result_bcd;
    wire [7:0] seg_cs_i;
    wire [7:0] seg_data_0_i;
    wire [7:0] seg_data_1_i;
    always@(posedge clk_in or negedge rst) begin
        if(!rst) begin
            cnt <= 0;
            cnt_high <= 0;
            ratio <= 0;
        end
        else begin
            if(cnt == CNT_MAX) begin
                // ratio = (cnt_high * 256) / (2^20)
                //       = cnt_high >> 12
                ratio <= cnt_high >> 12;
                cnt <= 0;
                cnt_high <= 0;
            end
            else begin
                if(ad_in > 10'h200) begin
                    cnt_high <= cnt_high + 1;
                end
                cnt <= cnt + 1;
            end
        end
    end
    wire [8:0] duty;
    assign duty = ratio*100/255;//转到100以内
    prescaler pre(clk_in, rst, SMG_FREQ, clk_smg);
    BCD b(clk_smg, rst, duty, result_bcd);
    smg s1(clk_smg, rst, result_bcd, seg_cs_i, seg_data_0_i, seg_data_1_i);
    wire cs = 1;//永久使能
    assign seg_cs = {8{cs}} & seg_cs_i;
    assign data_0 = {8{cs}} & seg_data_0_i;
    assign data_1 = {8{cs}} & seg_data_1_i;

endmodule