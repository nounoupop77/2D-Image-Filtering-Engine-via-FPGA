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
    input wire  clk,
    input wire  [2:0] kernel_index,
    input wire  busy,
    input wire  done,
    output reg  [6:0] seg,                          // segment pattern (active low)
    output wire [3:0] an,                           // digit enable (active low)
    output wire [1:0] led
    );
   
    // Only the least-significant sigit is turned on assign an = 4'b1110;
    assign an = 4'b1110;
    
    always @(*) begin
        case (kernel_index)
            3'b001: seg = 7'b1111001;               // "1" Sobel-X
            3'b010: seg = 7'b0100100;               // "2"Sobel-Y
            3'b011: seg = 7'b0110000;               // "3" Gaussian
            3'b100: seg = 7'b0011001;               // "4" Sharpen
            3'b101: seg = 7'b0010010;               // "5" Emboss
            default: seg = 7'b0111111;              
        endcase
    end
    
    // Status LEDs
    assign led = {3'b000, done, busy};
        
endmodule
