`timescale 1ns / 1ps


module BCD(
    input wire clk,
    input wire rst,
    input wire [26:0] bin,
    output reg [31:0] bcd
    );
    reg [4:0] cnt;
    reg [58:0] shift_reg;
    wire [3:0] bcd_d8, bcd_d1, bcd_d2, bcd_d3, bcd_d4, bcd_d5, bcd_d6, bcd_d7;
    assign bcd_d1 = (shift_reg[30:27] > 4) ? shift_reg[30:27] + 3 : shift_reg[30:27];
    assign bcd_d2 = (shift_reg[34:31] > 4) ? shift_reg[34:31] + 3 : shift_reg[34:31];
    assign bcd_d3 = (shift_reg[38:35] > 4) ? shift_reg[38:35] + 3 : shift_reg[38:35];
    assign bcd_d4 = (shift_reg[42:39] > 4) ? shift_reg[42:39] + 3 : shift_reg[42:39];
    assign bcd_d5 = (shift_reg[46:43] > 4) ? shift_reg[46:43] + 3 : shift_reg[46:43];
    assign bcd_d6 = (shift_reg[50:47] > 4) ? shift_reg[50:47] + 3 : shift_reg[50:47];
    assign bcd_d7 = (shift_reg[54:51] > 4) ? shift_reg[54:51] + 3 : shift_reg[54:51];
    assign bcd_d8 = (shift_reg[58:55] > 4) ? shift_reg[58:55] + 3 : shift_reg[58:55];
    always @(posedge clk or negedge rst) begin
        if(!rst)begin
            cnt <= 0;
            shift_reg <= {32'b0, bin};//数码拼接
        end
        else begin
            if(cnt != 27)begin
                cnt <= cnt +1;
                shift_reg <= {bcd_d8,bcd_d7,bcd_d6,bcd_d5,bcd_d4,bcd_d3,bcd_d2,bcd_d1,shift_reg[26:0]}<<1;
            end
            else begin
                cnt <= 0;
                bcd <= shift_reg[58:27];
                shift_reg <= {32'b0, bin};//继续下一轮转换
            end
            
        end
    end
endmodule
