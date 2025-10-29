`timescale 1ns / 1ps


module freq(
    input wire clk_in,
    input wire [9:0] ad_in,
    input wire sys_rst_n,
    input wire cs,
    output wire clk_ad,
    output wire [7:0] seg_cs,
    output wire [7:0] data_0,
    output wire [7:0] data_1
    );
    localparam MCLK = 100000000;
    localparam AD_SAMPLE = 4'd0;//AD分频系数
    localparam SMG_FREQ = 16'd49999;
    localparam threshold_h = 16'd452;//滞回比较器上限
    localparam threshold_l = 16'd400;//下限
    wire clk_smg;
    prescaler pre1(clk_in, sys_rst_n, AD_SAMPLE, clk_ad);
    prescaler pre2(clk_in, sys_rst_n, SMG_FREQ, clk_smg);
    reg is_high;
    wire count_edge;
    reg [26:0] count_1s;
    reg [26:0] cnt;
    always @(posedge clk_ad or negedge sys_rst_n) begin//状态机
        if(!sys_rst_n)begin
            is_high <= 0;//初始化低电平
        end
        else begin
            case (is_high)
                1'd0: if(ad_in >= threshold_h) is_high <= 1;
                1'd1: if(ad_in < threshold_l) is_high <= 0;
            endcase
        end
    end
    assign count_edge = (~is_high)&(ad_in >= threshold_h);//只有在低于下限时达到上限才触发
    reg syc1, syc2;
    wire freq_impulse;
    always @(posedge clk_in or negedge sys_rst_n)begin//消除不稳定状态
        if(!sys_rst_n)begin
            syc1 <= 0;
            syc2 <= 0;
        end
        else begin
            syc1 <= count_edge;
            syc2 <= syc1;
        end
    end
    assign freq_impulse = (~syc2)&syc1;//确保一个周期只有一个冲击
    reg [26:0] result;
    always @(posedge clk_in or negedge sys_rst_n)begin
        if(!sys_rst_n)begin
            count_1s <= 0;
            cnt <= 0;
        end
        else begin//计量1s内有多少个脉冲
            if(count_1s < MCLK)begin
                if(freq_impulse) cnt <= cnt+1;
                count_1s <= count_1s+1;
            end
            else begin count_1s <= 0;result <= cnt;cnt <= 0;end
        end
    end
    wire [31:0] frequency;
    wire [7:0] seg_cs_i;
    wire [7:0] seg_data_0;
    wire [7:0] seg_data_1;
    BCD b(clk_smg, sys_rst_n, result,frequency);
    smg s1(clk_smg, sys_rst_n, frequency,seg_cs_i, seg_data_0, seg_data_1);
    assign seg_cs = {8{cs}} &seg_cs_i;
    assign data_0 = {8{cs}} &seg_data_0;
    assign data_1 = {8{cs}} &seg_data_1;
endmodule
