`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/07 18:03:26
// Design Name: 
// Module Name: conv_engine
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


module conv_engine(
    input wire clk,
    input wire enable,                              // window_valid from line_buffer
   
    // 3x3 window pixel (unsigned 8-bit)
    input wire [7:0] p00, p01, p02,
    input wire [7:0] p10, p11, p12,
    input wire [7:0] p20, p21, p22,
    
    // 3x3 kernel coefficients (signed 8-bit)
    input wire signed [7:0] k00, k01, k02,
    input wire signed [7:0] k10, k11, k12,
    input wire signed [7:0] k20, k21, k22,
    
    // Kernel selection for normalization
    input wire [2:0] kernel_sel,
    
    output reg [7:0] pixel_out,                     // final filtered 8-bit pixel (after multiply-add + saturation)
    output reg       out_valid                            // high when oixel_out is valid)
    );
    
    // Intermediate sum (wider bit width)
    reg signed [17:0] sum;
    
    // Pipeline stage 1: Multiply-Accumulate (MAC), calculating the sum of products
    always @(posedge clk) begin
        if (enable) begin
            // Each pixel is zer-extended then cast to signed before multiply
            sum <= $signed({1'b0, p00}) * k00 + $signed({1'b0, p01}) * k01 + $signed({1'b0, p02}) * k02 +
                   $signed({1'b0, p10}) * k10 + $signed({1'b0, p11}) * k11 + $signed({1'b0, p12}) * k12 +
                   $signed({1'b0, p20}) * k20 + $signed({1'b0, p21}) * k21 + $signed({1'b0, p22}) * k22;
        end
    end
    
    // Pipeline stage 2: Normalization + Valid Delay
    reg signed [17:0] sum_norm;
    reg               valid_d1, valid_d2;
    
    always @(posedge clk) begin
        // Delay the valid signal by two clock so t stays aligned with the data
        valid_d1 <= enable;
        valid_d2 <= valid_d1;
        // Normalization: must match the kernel ROM SW table
        // (001=Sobel-X, 010=Sobel-Y, 011=Gaussian, 100=Sharpen, 101=Emboss, 101~111: default all-zero kernel)
        case (kernel_sel)
            3'd3: sum_norm <= sum >>> 4;                // Gaussian: coefficient sum = 16 -> shift right 4
            default: sum_norm <= sum;                   // Others: no division
        endcase
    end
    
    // Pipieline stage 3: Saturate to 0 ... 255
    always @(posedge clk) begin
        out_valid <= valid_d2;
        
        if (sum_norm > 255)
            pixel_out <= 8'd255;                        // clip high
        else if (sum_norm < 0)
            pixel_out <= 8'd0;                          // clip low
        else
            pixel_out <= sum_norm[7:0];                 // normal case
    end
    
endmodule
