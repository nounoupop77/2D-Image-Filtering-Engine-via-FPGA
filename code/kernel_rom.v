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
    input wire        [2:0] kernel_sel,                // 3-bit value from switches
    output reg signed [7:0] k00, k01, k02,             // 9 Coeddicients of the selected 3x3 kernel
    output reg signed [7:0] k10, k11, k12,
    output reg signed [7:0] k20, k21, k22
    // Note: using signed 8-bit is better (can change to signed later)
    );
    
    always @(*) begin
        case (kernel_sel)
            // 000: Identity (no filter)
            3'b000: begin
                k00 = 0; k01 = 0; k02 = 0;
                k10 = 0; k11 = 1; k12 = 0;
                k20 = 0; k21 = 0; k22 = 0;
            end
            
            // 001: Gaussian Blur (approximate)
            3'b001: begin
                k00 = 1; k01 = 2; k02 = 1;
                k10 = 2; k11 = 4; k12 = 2;
                k20 = 1; k21 = 2; k22 = 1;
            end
            
            // 010: Sharpen
            3'b010: begin
                k00 = 0; k01 = -1; k02 = 0;
                k10 = -1; k11 = 5; k12 = -1;
                k20 = 0; k21 = -1; k22 = 0;
            end
            
            // 011: Sobel-X (vertical edges)
            3'b011: begin
                k00 = -1; k01 = 0; k02 = 1;
                k10 = -2; k11 = 0; k12 = 2;
                k20 = -1; k21 = 0; k22 = 1;
            end
            
            // 101: Sobel-Y (horizontal edges)
            3'b100: begin
                k00 = -1; k01 = -2; k02 = -1;
                k10 = 0; k11 = 0; k12 = 0;
                k20 = 1; k21 = 2; k22 = 1;
            end
            
            // 101: Emboss
            3'b101: begin
                k00 = -2; k01 = -1; k02 = 0;
                k10 = -1; k11 = 1; k12 = 1;
                k20 = 0; k21 = 1; k22 = 2;
            end
            
            // 110: Edge detect (simple Laplacian)
            3'b110: begin
                k00 = 0; k01 = -1; k02 = 0;
                k10 = -1; k11 = 4; k12 = -1;
                k20 = 0; k21 = -1; k22 = 0;
            end
            
            // 111: Box blur
            default: begin
                k00 = 1; k01 = 1; k02 = 1;
                k10 = 1; k11 = 1; k12 = 1;
                k20 = 1; k21 = 1; k22 = 1;
            end
        endcase
    end
    
endmodule
