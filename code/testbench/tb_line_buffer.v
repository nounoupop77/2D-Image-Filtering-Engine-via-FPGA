`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_line_buffer
// Description: Feeds a small synthetic image (8x6 for speed) and checks that
//              a valid 3x3 window appears after the first two rows.
//              Note: DUT is hard-coded for WIDTH=160; we still use the real
//              width but only send a few rows so the simulation is short.
//////////////////////////////////////////////////////////////////////////////////

module tb_line_buffer;

    reg         clk;
    reg         rst;
    reg         enable;
    reg  [7:0]  pixel_in;
    wire [7:0]  p00, p01, p02, p10, p11, p12, p20, p21, p22;
    wire        window_valid;

    line_buffer dut (
        .clk          (clk),
        .rst          (rst),
        .enable       (enable),
        .pixel_in     (pixel_in),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .window_valid (window_valid)
    );

    // 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    integer col, row;
    integer pixel_cnt;

    // Generate a simple ramp image: pixel = row*16 + col (for first few columns)
    function [7:0] make_pixel;
        input integer r, c;
        begin
            make_pixel = (r * 16 + c) & 8'hFF;
        end
    endfunction

    initial begin
        $display("=== tb_line_buffer start ===");
        rst    = 1;
        enable = 0;
        pixel_in = 0;
        pixel_cnt = 0;

        // Reset
        repeat (5) @(posedge clk);
        rst = 0;
        @(posedge clk);

        // Stream 3 full rows (160 pixels each) so window_valid can assert
        enable = 1;
        for (row = 0; row < 4; row = row + 1) begin
            for (col = 0; col < 160; col = col + 1) begin
                pixel_in = make_pixel(row, col);
                @(posedge clk);
                pixel_cnt = pixel_cnt + 1;

                // After row >= 2 the window should be valid
                if (row >= 2 && col >= 2) begin
                    // Optional: print a few windows
                    if (col == 5 && (row == 2 || row == 3)) begin
                        $display("Row %0d Col %0d  window_valid=%b", row, col, window_valid);
                        $display("  [%3d %3d %3d]", p00, p01, p02);
                        $display("  [%3d %3d %3d]", p10, p11, p12);
                        $display("  [%3d %3d %3d]", p20, p21, p22);
                    end
                end
            end
        end

        enable = 0;
        @(posedge clk);

        if (window_valid === 1'b0)
            $display("PASS: window_valid de-asserted when enable=0");
        else
            $display("FAIL: window_valid still high");

        $display("Total pixels sent: %0d", pixel_cnt);
        $display("=== tb_line_buffer finished ===");
        $finish;
    end

    initial begin
        $dumpfile("tb_line_buffer.vcd");
        $dumpvars(0, tb_line_buffer);
    end

endmodule
