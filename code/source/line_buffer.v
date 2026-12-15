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
    input wire enable,                      // Pixel valid¡G high when a new pixel is arriving
    input wire [7:0] pixel_in,              // incoming pixel (row-major order)

    // 3x3 windows outputs
    output reg [7:0] p00, p01, p02,
    output reg [7:0] p10, p11, p12,
    output reg [7:0] p20, p21, p22,
    output reg window_valid                 // high when the window oontains useful data
);
    localparam WIDTH = 160;                 // image width

    reg [7:0] line1 [0:WIDTH - 1];          // most recent previous row (y-1)
    reg [7:0] line2 [0:WIDTH - 1];          // row before that (y-2)

    reg [7:0] col_cnt = 0;                  // current column (0-159)
    reg [6:0] row_cnt = 0;                  // current row (0-119)

    reg [7:0] r0, r1, r2;                   // current row window columns
    reg [7:0] s0, s1, s2;                   // previous row (y-1)
    reg [7:0] t0, t1, t2;                   // row before that (y-2)

    // Column index used for reading/writing the line memories
    // Because col_cnt is updated in the same always block, we compute the "current" column that the arriving pixel belongs to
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
            // 1. Shift the 3-column window of the current row
            r0 <= r1;
            r1 <= r2;
            r2 <= pixel_in;                     // newest pixel enters from the right
            
            // 2. Bring in the corresponding pixels from the two previous rows (read-before-write so we get the old value)
            s0 <= s1;
            s1 <= s2;
            s2 <= line1[col_cur];               // read-before-write = row y-1 at this column
            t0 <= t1;
            t1 <= t2;
            t2 <= line2[col_cur];               // row y-2 at this column
            
            // 3. Update the line memories (shift the rows downward)
            line2[col_cur] <= line1[col_cur];   // old row y-1 becomes row y-2
            line1[col_cur] <= pixel_in;         // current pixel becomes row y-1 for next time
            
            // 4. Present the 3x3 window to the outputs
            p00 <= t0; p01 <= t1; p02 <= t2;
            p10 <= s0; p11 <= s1; p12 <= s2;
            p20 <= r0; p21 <= r1; p22 <= r2;

            // 5. Advance column / row counters
            if (col_cnt == WIDTH - 1) begin
                col_cnt <= 0;
                if (row_cnt == 7'd119)
                    row_cnt <= 0;
                else
                    row_cnt <= row_cnt + 1;
            end else begin
                col_cnt <= col_cnt + 1;
            end
                
                // 6. Window is valid after the first two rows have been filled
                // Border pixels still produce a window; they just use whatever data is currently in the shift registers
                window_valid <= (row_cnt >= 2);
        end

        else begin
            window_valid <= 0;
        end
    end
endmodule
