`timescale 1ns / 1ps

module top(
    input clk_in,//输入主频
    input sys_rst_n,//复位
    input [3:0] sw_in,//按键
    input [9:0] ad_in,//AD输入
    input [4:0] btn_pin,
    output clk_ad,//AD时钟信号
    output clk_da,//DA时钟信号
    output [7:0] sin_out,//DA输出
    output [7:0] seg_cs_pin,//数码管片选
    output [7:0] seg_data_0_pin,//数码管段选0
    output [7:0] seg_data_1_pin//数码管段选1
    );
    wire is_frequency;//频率显示控制
    wire [26:0]date;//日期
    wire [7:0] seg_cs_date;//日期数码管数据
    wire [7:0] seg_data_0_date;
    wire [7:0] seg_data_1_date;
    wire [7:0] seg_cs_f;//数码管频率显示数据
    wire [7:0] seg_data_0_f;
    wire [7:0] seg_data_1_f;
    wire [7:0] seg_cs_p;//数码管占空比显示数据
    wire [7:0] seg_data_0_p;
    wire [7:0] seg_data_1_p;
    wire [31:0] fcw;//频率控制字
    wire [7:0] sin_out_raw;//原始输出信号
    assign is_frequency = sw_in[1];
    assign date = 27'd20251028;//显示日期
    reg [31:0] var;
    reg flag;
    always@(posedge clk_in or negedge sys_rst_n)begin
        if(!sys_rst_n)begin var<=0;flag <=1;end
        else begin
            if((btn_pin[0])&&flag)begin 
                var <= var + 15'd10000;
                flag <= 0;
            end
            if(!btn_pin[0])flag <=1;
        end
    end
    
    
    assign fcw = (sw_in[0]? 32'd429496730:32'd429497) + var;//调整频率
    data_show(clk_in, sys_rst_n, date, ~is_frequency, seg_cs_date, seg_data_0_date, seg_data_1_date);
    DDS dds(clk_in, sys_rst_n,fcw, clk_da, sin_out_raw);
    freq fre(clk_in, ad_in, sys_rst_n, is_frequency, clk_ad, seg_cs_f, seg_data_0_f, seg_data_1_f);
    PWM pwm(clk_in, sys_rst_n, ad_in, seg_cs_p,seg_data_0_p, seg_data_1_p );
    //数码管显示控制  SW0为DDS频率变换，SW1为频率测量显示，SW2为占空比测量显示，SW3为DDS幅度调整
    assign seg_cs_pin     = is_frequency ? seg_cs_f     : (sw_in[2]? seg_cs_p: seg_cs_date);
    assign seg_data_0_pin = is_frequency ? seg_data_0_f : (sw_in[2]? seg_data_0_p: seg_data_0_date);
    assign seg_data_1_pin = is_frequency ? seg_data_1_f : (sw_in[2]? seg_data_1_p:seg_data_1_date);
    assign sin_out = sw_in[3]? (sin_out_raw>>1):sin_out_raw;
    ila_0 your_instance_name (
	.clk(clk_in), // input wire clk


	.probe0(ad_in) // input wire [9:0] probe0
);
endmodule
