`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: vga_controller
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


module vga_controller(
    input clk,
    input we_a,
    input [14:0] addr_a,
    input [7:0] din_a,
    output [7:0] dout_a,
    input we_b,
    input [14:0] addr_b,
    input [7:0] din_b,
    output [7:0] dout_b
    );
endmodule
