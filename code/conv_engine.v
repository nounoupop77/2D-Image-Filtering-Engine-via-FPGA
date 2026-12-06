`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 15:52:26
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
    input wire enable,
    
    // 3x3 window
    input wire [7:0] p00, p01, p02,
    input wire [7:0] p10, p11, p12,
    input wire [7:0] p20, p21, p22,
    
    // Kernel cuefficients
    input wire signed [7:0] k00, k01, k02,
    input wire signed [7:0] k10, k11, k12,
    input wire signed [7:0] k20, k21, k22,
    
    // Kernel selection for normalization
    input wire [2:0] kernel_sel,
    
    output reg [7:0] pixel_out,                 // Final filtered 8-bit pixel (after multiply-add + saturation)
    output reg       out_valid
    );
    
    // Intermediate sum (wider bit width)
    reg signed [17:0] sum;
    
    // Pipeline stage 1: Calculate the sum of products
    always @(posedge clk) begin
        if (enable) begin
            sum <= $signed({1'b0, p00}) * k00 + $signed({1'b0, p01}) * k01 + $signed({1'b0, p02}) * k02 +
                   $signed({1'b0, p10}) * k10 + $signed({1'b0, p11}) * k11 + $signed({1'b0, p12}) * k12 +
                   $signed({1'b0, p20}) * k20 + $signed({1'b0, p21}) * k21 + $signed({1'b0, p22}) * k22;
        end
    end
    
    // Pipeline stage 2: Normalize + Saturate
    reg signed [17:0] sum_norm;
    reg               valid_d1;
    
    always @(posedge clk) begin
        valid_d1 <= enable;
        
        // Simple normalization for kernels that need it
        case (kernel_sel)
            3'd1: sum_norm <= sum >>> 4;                // Gaussian: ~divide by 16
            3'd7: sum_norm <= sum / 9;                  // Box blur: divide by 9
            default: sum_norm <= sum;                   // Others: no division
        endcase
    end
    
    // Final saturation to 0-255
    always @(posedge clk) begin
        out_valid <= valid_d1;
        
        if (sum_norm > 255)
            pixel_out <= 8'd255;
        else if (sum_norm < 0)
            pixel_out <= 8'd0;
        else
            pixel_out <= sum_norm[7:0];
    end
    
endmodule
