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
    input wire enable,                      // Pixel valid?G high when a new pixel is arriving
    input wire [7:0] pixel_in,              // incoming pixel (row-major order)

    // 3x3 windows outputs
    output reg [7:0] p00, p01, p02,
    output reg [7:0] p10, p11, p12,
    output reg [7:0] p20, p21, p22,
    output reg window_valid                 // high when the window oontains useful data
);
    localparam WIDTH = 160;                 // image width

//    reg [7:0] line1 [0:WIDTH - 1];          // most recent previous row (y-1)
//    reg [7:0] line2 [0:WIDTH - 1];          // row before that (y-2)
    reg [7:0] line1 [0:WIDTH - 1];          // previous row (y-1)
    reg [7:0] line2 [0:WIDTH - 1];          // row y-2
    reg [7:0] line3 [0:WIDTH - 1];          // row y-3
    integer i;

    reg [7:0] col_cnt = 0;                  // current column (0-159)
    reg [6:0] row_cnt = 0;                  // current row (0-119)

    // Flush counter: 0 = normal; 1..320 = 2 extra rows (2*160 cycles)
    reg [8:0] flush_cnt = 0;
    wire flushing = (flush_cnt != 0);

    reg [7:0] r0, r1, r2;                   // current row window columns
    reg [7:0] s0, s1, s2;                   // previous row (y-1)
    reg [7:0] t0, t1, t2;                   // row before that (y-2)

    // Column index used for reading/writing the line memories
    // Because col_cnt is updated in the same always block, we compute the "current" column that the arriving pixel belongs to
    wire [7:0] col_cur = (col_cnt == WIDTH - 1) ? 8'd0 : col_cnt + 8'd1;
    
    // During flush, replicate the last stored row to avoid a black bottom border
    // (Use 8'd0 instead of line1[col_cur] for zero-padding)
    wire [7:0] pix_in_eff = flushing ? line1[col_cur] : pixel_in;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < WIDTH; i = i + 1) begin
                line1[i] <= 8'd0;
                line2[i] <= 8'd0;
                line3[i] <= 8'd0;
            end
            col_cnt <= 0;
            row_cnt <= 0;
            flush_cnt <= 0;
            window_valid <= 0;
            r0 <= 0; r1 <= 0; r2 <= 0;
            s0 <= 0; s1 <= 0; s2 <= 0;
            t0 <= 0; t1 <= 0; t2 <= 0;
        end
        
        // Automatic 2-row flush after row 119 finishes
        else if (flushing) begin
            // Shift the 3-column windows
            r0 <= r1;
            r1 <= r2;
            r2 <= line1[col_cur];

            s0 <= s1;
            s1 <= s2;
            s2 <= line2[col_cur];

            t0 <= t1;
            t1 <= t2;
            t2 <= line3[col_cur];
            
            // Push line memories down
            line3[col_cur] <= line2[col_cur];
            line2[col_cur] <= line1[col_cur];
            line1[col_cur] <= pix_in_eff;       // replicates last row

            // Present 3x3 window
            p00 <= t0; p01 <= t1; p02 <= t2;
            p10 <= s0; p11 <= s1; p12 <= s2;
            p20 <= r0; p21 <= r1; p22 <= r2;

            // Valid during both flush rows
            window_valid <= 1'b1;

            if (col_cnt == WIDTH - 1) begin
                col_cnt <= 0;
            end else begin
                col_cnt <= col_cnt + 1;
            end
            
            if (flush_cnt == 9'd320) begin
                flush_cnt <= 0;
                row_cnt   <= 0;
                col_cnt   <= 0;
            end else begin
                flush_cnt <= flush_cnt + 1;
            end
        end

        else if (enable) begin

            // 1. Shift the 3-column window of the three previous rows (R-1, R-2, R-3)
            r0 <= r1;
            r1 <= r2;
            r2 <= line1[col_cur];               // bottom row = R-1
            
            s0 <= s1;
            s1 <= s2;
            s2 <= line2[col_cur];               // middle row = R-2 (window center)
            
            t0 <= t1;
            t1 <= t2;
            t2 <= line3[col_cur];               // top row    = R-3
            
            // 2. Update the line memories (shift all rows down by one row)
            line3[col_cur] <= line2[col_cur];
            line2[col_cur] <= line1[col_cur];
            line1[col_cur] <= pixel_in;
            
            // 3. Present the 3x3 window to the outputs
            p00 <= t0; p01 <= t1; p02 <= t2;
            p10 <= s0; p11 <= s1; p12 <= s2;
            p20 <= r0; p21 <= r1; p22 <= r2;

            // 4. Advance column / row counters
            if (col_cnt == WIDTH - 1) begin
                col_cnt <= 0;
                if (row_cnt == 7'd119) begin
                    row_cnt <= 0;
                    flush_cnt <= 9'd1;
                end else begin
                    row_cnt <= row_cnt + 1;
                end
            end else begin
                col_cnt <= col_cnt + 1;
            end
                
                // 5. Window is valid after the first two rows have been filled
                // Border pixels still produce a window; they just use whatever data is currently in the shift registers
                window_valid <= (row_cnt >= 2);
        end

        else begin
            window_valid <= 0;
        end
    end
endmodule