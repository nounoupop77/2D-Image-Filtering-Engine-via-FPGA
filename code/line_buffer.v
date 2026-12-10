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
    input wire clk,
    input wire rst,
    input wire enable,                  // Pixel valid
    input wire [7:0] pixel_in,

    //output wire [7:0] p00, p01, p02,          // 3x3 window (combinational)
    //output wire [7:0] p10, p11, p12,
    //output wire [7:0] p20, p21, p22,
    output reg [7:0] p00, p01, p02,
    output reg [7:0] p10, p11, p12,
    output reg [7:0] p20, p21, p22,
    output reg window_valid
);
    localparam WIDTH = 160;

    reg [7:0] line1 [0:WIDTH - 1];            // previous row (y-1)
    reg [7:0] line2 [0:WIDTH - 1];            // row before that (y-2)

    reg [7:0] col_cnt = 0;
    reg [6:0] row_cnt = 0;

    reg [7:0] r0, r1, r2;                     // current row window columns
    reg [7:0] s0, s1, s2;                     // row y-1
    reg [7:0] t0, t1, t2;                     // row y-2

    // column of the pixel being processed at the CURRENT edge.
    // (col_cnt updates at the same edge, so inside the always block it is
    //  still one behind: col_cnt holds the PREVIOUS pixel's column)
    wire [7:0] col_cur = (col_cnt == WIDTH - 1) ? 8'd0 : col_cnt + 8'd1;

    always @(posedge clk) begin
        if (rst) begin
            col_cnt <= 0;
            row_cnt <= 0;
            window_valid <= 0;
            r0 <= 0; r1 <= 0; r2 <= 0;
            s0 <= 0; s1 <= 0; s2 <= 0;
            t0 <= 0; t1 <= 0; t2 <= 0;
        end

        else if (enable) begin
            // shift the 3-column window of the current row
            r0 <= r1;
            r1 <= r2;
            r2 <= pixel_in;
            // previous two rows: read at the CURRENT column, then push down
            s0 <= s1;
            s1 <= s2;
            s2 <= line1[col_cur];      // read-before-write = row y-1 at this column
            t0 <= t1;
            t1 <= t2;
            t2 <= line2[col_cur];      // row y-2 at this column
            line2[col_cur] <= line1[col_cur];  // row y-1 moves down (unshifted!)
            line1[col_cur] <= pixel_in;        // current row stored at its own column
            
            p00 <= t0; p01 <= t1; p02 <= t2;
            p10 <= s0; p11 <= s1; p12 <= s2;
            p20 <= r0; p21 <= r1; p22 <= r2;

            // counters advance to the pixel this edge just registered
            if (col_cnt == WIDTH - 1) begin
                col_cnt <= 0;
                if (row_cnt == 7'd119)
                    row_cnt <= 0;
                else
                    row_cnt <= row_cnt + 1;
            end else begin
                col_cnt <= col_cnt + 1;
            end
                window_valid <= (row_cnt >= 2);
                //window_valid <= (row_cnt >= 2) && ((col_cnt >= 3) || (col_cnt == 0));
                // next center col = col_cnt+1; window fully interior when >= 2
        end

        else begin
            window_valid <= 0;
        end
    end

    // window outputs are COMBINATIONAL from the shift registers:
    // after each edge they show the window of the pixel just registered
//    assign p00 = t0; assign p01 = t1; assign p02 = t2;
//    assign p10 = s0; assign p11 = s1; assign p12 = s2;
//    assign p20 = r0; assign p21 = r1; assign p22 = r2;

endmodule
