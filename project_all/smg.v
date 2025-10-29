
module smg(
    input  wire        clk_in, 
    input  wire        sys_rst_n,        
    input  wire [31:0]   num,
    output reg  [7:0]  seg_cs_pin,  
    output reg  [7:0]  seg_data_0_pin,  
    output reg [7:0]  seg_data_1_pin
);
wire [3:0] A,B,C,D,E,F,G,H;
assign A = num[31:28];
assign B = num[27:24];
assign C = num[23:20];
assign D = num[19:16];
assign E = num[15:12];
assign F = num[11:8];
assign G = num[7:4];
assign H = num[3:0];

function [7:0] bcd_to_seg(input [3:0] bcd_digit);
        case (bcd_digit)
            4'd0: bcd_to_seg = 8'h3F; // 0
            4'd1: bcd_to_seg = 8'h06; // 1
            4'd2: bcd_to_seg = 8'h5B; // 2
            4'd3: bcd_to_seg = 8'h4F; // 3
            4'd4: bcd_to_seg = 8'h66; // 4
            4'd5: bcd_to_seg = 8'h6D; // 5
            4'd6: bcd_to_seg = 8'h7D; // 6
            4'd7: bcd_to_seg = 8'h07; // 7
            4'd8: bcd_to_seg = 8'h7F; // 8
            4'd9: bcd_to_seg = 8'h6F; // 9
            default: bcd_to_seg = 8'h00; // 默认熄灭
        endcase
endfunction
localparam  NUM_0 = 8'b00111111; // 0
    localparam  NUM_1 = 8'b00000110; // 1
    localparam  NUM_2 = 8'b01011011; // 2
    localparam  NUM_3 = 8'b01001111; // 3
    localparam  NUM_4 = 8'b01100110; // 4
    localparam  NUM_5 = 8'b01101101; // 5
    localparam  NUM_6 = 8'b01111101; // 6
    localparam  NUM_7 = 8'b00000111; // 7
    localparam  NUM_8 = 8'b01111111; // 8
    localparam  NUM_9 = 8'b01101111; // 9

    always @ (posedge clk_in or negedge sys_rst_n) begin
    if(!sys_rst_n)begin
        seg_cs_pin <= 8'b10000000;

    end
     else begin
                seg_cs_pin <= {seg_cs_pin[6:0], seg_cs_pin[7]}; // 正常循环
           end
     end
    always @ (*) begin

        case (seg_cs_pin)
            8'b00000001:seg_data_0_pin = bcd_to_seg(A);
            8'b00000010:seg_data_0_pin =  bcd_to_seg(B);
            8'b00000100:seg_data_0_pin = bcd_to_seg(C);
            8'b00001000:seg_data_0_pin = bcd_to_seg(D);
            8'b00010000:seg_data_1_pin = bcd_to_seg(E);
            8'b00100000:seg_data_1_pin = bcd_to_seg(F);
            8'b01000000:seg_data_1_pin = bcd_to_seg(G);
            8'b10000000:seg_data_1_pin = bcd_to_seg(H);
            default:seg_data_1_pin= NUM_0;
        endcase
    end
endmodule