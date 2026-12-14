`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: kernel_rom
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


module kernel_rom(
    input wire clk,                    // registered output: splits the kernel_reg -> conv MAC path
    input [2:0] kernel_index,
    output reg signed [7:0] k0,
    output reg signed [7:0] k1,
    output reg signed [7:0] k2,
    output reg signed [7:0] k3,
    output reg signed [7:0] k4,
    output reg signed [7:0] k5,
    output reg signed [7:0] k6,
    output reg signed [7:0] k7,
    output reg signed [7:0] k8
    );
    
    always @(posedge clk)
    begin
        case(kernel_index)
            //sobel-x, the value of k(s) are: -1, 0, +1 / -2, 0, +2 / -1, 0, +1
            3'b001: 
            begin
                k0 <= -1;
                k1 <= 0;
                k2 <= 1;
                k3 <= -2;
                k4 <= 0;
                k5 <= 2;
                k6 <= -1;
                k7 <= 0;
                k8 <= 1;
            end
            //sobel-y, the value of k(s) are: -1, -2, -1 / 0, 0, 0 / +1, +2, +1, sobel-x rotates 90 degree 
            3'b010:
            begin
                k0 <= -1;
                k1 <= -2;
                k2 <= -1;
                k3 <= 0;
                k4 <= 0;
                k5 <= 0;
                k6 <= 1;
                k7 <= 2;
                k8 <= 1;
            end
            //gaussian, the value of k(s) are: 1, 2, 1 / 2, 4, 2 / 1, 2, 1
            3'b011:
            begin
                k0 <= 1;
                k1 <= 2;
                k2 <= 1;
                k3 <= 2;
                k4 <= 4;
                k5 <= 2;
                k6 <= 1;
                k7 <= 2;
                k8 <= 1;
            end
            //sharpen, the value of k(s) are: 0, -1, 0 / -1, 5, -1 / 0, -1, 0
            3'b100:
            begin
                k0 <= 0;
                k1 <= -1;
                k2 <= 0;
                k3 <= -1;
                k4 <= 5;
                k5 <= -1;
                k6 <= 0;
                k7 <= -1;
                k8 <= 0;
            end
            //emboss, the value of k(s) are: -2, -1, 0 / -1, +1, +1 / 0, +1, +2
            3'b101:
            begin
                k0 <= -2;
                k1 <= -1;
                k2 <= 0;
                k3 <= -1;
                k4 <= 1;
                k5 <= 1;
                k6 <= 0;
                k7 <= 1;
                k8 <= 2;
            end
            //nothing change, the value of k(s) are all zero
            default:
            begin
                k0 <= 0;
                k1 <= 0;
                k2 <= 0;
                k3 <= 0;
                k4 <= 0;
                k5 <= 0;
                k6 <= 0;
                k7 <= 0;
                k8 <= 0;
            end
        endcase
    end
endmodule
