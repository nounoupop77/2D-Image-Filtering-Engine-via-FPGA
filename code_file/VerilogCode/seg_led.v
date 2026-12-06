`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: seg_led
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module seg_led(
    input wire clk,
    input wire [2:0] kernel_index,
    input wire busy,
    input wire done,
    output reg [6:0] seg,
    output wire [3:0] an,
    output wire [4:0] led
    );
    
    //kernel index: show 0-4
    //seg[6:0]: gfedcba, 0 means light on,1 means light off
    //an[3:0]: 0 means light on, 1 means light off
    //0: fedcba, 7'b1000000; 1: bc, 7'b1111001; 2: gedba, 7'b0100100; 3:gdcba, 7'b0110000; 4: gfcb, 7'b0011001
    //empty: -, g, 7'b0111111
    
    assign an = 4'b1110;
    
    always @(*) begin
        case (kernel_index)
            3'b000: seg = 7'b1000000;
            3'b001: seg = 7'b1111001;
            3'b010: seg = 7'b0100100;
            3'b011: seg = 7'b0110000;
            3'b100: seg = 7'b0011001;
            default: seg = 7'b0111111;
        endcase
    end
    
    assign led = {3'b000, done, busy};
        
endmodule
