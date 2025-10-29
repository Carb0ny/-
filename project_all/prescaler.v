`timescale 1ns / 1ps


module prescaler(input wire clk,
input wire rst,
input wire [26:0] pre,
output reg clk_slow

    );
    reg [15:0] cnt;
    always @ (posedge clk or negedge rst)begin
        if(!rst)begin
            cnt <=0;clk_slow<=0;end
        else begin
            if(cnt == pre)begin
                cnt <= 0;
                clk_slow <= ~clk_slow;
            end
            else cnt <= cnt+1;
        end
    end
endmodule
