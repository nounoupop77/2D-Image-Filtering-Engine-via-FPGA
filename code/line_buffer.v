`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 15:49:07
// Design Name: 
// Module Name: line_buffer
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


module line_buffer(
    input wire       clk,
    input wire       rst,
    input wire       enable,                  // Pixel valid
    input wire [7:0] pixel_in,                // 8-bit pixel input from source image
    
    // 3x3 window output (valid after pipeline fill)
    output reg [7:0] p00, p01, p02,           // Current 3x3 window of pixels
    output reg [7:0] p10, p11, p12,
    output reg [7:0] p20, p21, p22,
    output reg       window_valid
    );
    
    // Image width
    localparam WIDTH = 160;
    
    // Two line buffers (previous two rows)
    reg [7:0] line1 [0:WIDTH - 1];          // Row y-1
    reg [7:0] line2 [0:WIDTH - 1];          // Row y-2
    
    // Column and row counters
    reg [7:0] col_cnt = 0;                   // 0-159
    reg [6:0] row_cnt = 0;                   // 0-119
    
    // Shift registers for the current 3 columns
    reg [7:0] r0, r1, r2;                    // Current row (y)
    reg [7:0] s0, s1, s2;                    // Previous row (y-1)
    reg [7:0] t0, t1, t2;                    // Row before that (y-2)
    
    always @(posedge clk) begin
        if (rst) begin
            col_cnt <= 0;
            row_cnt <= 0;
            window_valid <= 0;
            
            r0 <=0; r1 <= 0; r2 <= 0;
            s0 <=0; s1 <= 0; s2 <= 0;
            t0 <=0; t1 <= 0; t2 <= 0;
            
            p00 <= 0; p01 <= 0; p02 <= 0;
            p10 <= 0; p11 <= 0; p12 <= 0;
            p20 <= 0; p21 <= 0; p22 <= 0;
        end
        
        else if (enable) begin
            // Shift the 3-pixel window
            // Current row
            r0 <= r1;
            r1 <= r2;
            r2 <= pixel_in;
            
            // Row y-1
            s0 <= s1;
            s1 <= s2;
            s2 <= line1[col_cnt];
            
            // Row y-2
            t0 <= t1;
            t1 <= t2;
            t2 <= line2[col_cnt];
            
            // Update line buffers
            line2[col_cnt] <= line1[col_cnt];
            line1[col_cnt] <= pixel_in;
            
            //Output the 3x3 windoe
            p00 <= t0; p01 <= t1; p02 <= t2;
            p10 <= s0; p11 <= s1; p12 <= s2;
            p20 <= r0; p21 <= r1; p22 <= r2;
            
            // Control logic
            if (col_cnt == WIDTH - 1) begin
                col_cnt <= 0;
                if (row_cnt == 7'd119)
                    row_cnt <= 0;
                else
                    row_cnt <= row_cnt + 1;
            end else begin 
                col_cnt <= col_cnt + 1;
            end
            
            // Window becomes valid after we have at least 2 full rows + 2 pixels
            window_valid <= (row_cnt >= 2) && (col_cnt >= 2);
        end
        else begin
            window_valid <= 0;
        end
    end
    
endmodule
