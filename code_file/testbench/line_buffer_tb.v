`timescale 1ns / 1ps
// line_buffer_tb - golden-model full-frame check
// Feed a ramp image (pixel value = its column 0..159). Every row is identical,
// so for interior windows the expected 3x3 window is always:
//   p00/p10/p20 = col-2,  p01/p11/p21 = col-1,  p02/p12/p22 = col
// window_valid must be 1 exactly when row >= 2 and col >= 2 (full interior window)
module line_buffer_tb;
    reg clk = 1'b0;
    reg rst = 1'b1;
    reg enable = 1'b0;
    reg [7:0] pixel_in = 8'd0;
    wire [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22;
    wire window_valid;

    integer errors;
    integer k, col_k, row_k;
    reg exp_valid;

    line_buffer dut (
        .clk(clk), .rst(rst), .enable(enable), .pixel_in(pixel_in),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .window_valid(window_valid)
    );

    always #5 clk = ~clk;

    initial begin
        errors = 0;
        @(posedge clk);
        rst = 1'b0;
        enable = 1'b1;      // from the next edge on, pixel k = 0,1,2,... is processed

        // full frame: 160 x 120 = 19200 pixels
        for (k = 0; k < 19200; k = k + 1) begin
            col_k = k % 160;
            row_k = k / 160;
            pixel_in = col_k;           // ramp image
            @(posedge clk);             // this edge processes pixel k
            // after the edge, the registered window belongs to pixel k
            exp_valid = (row_k >= 2) && (col_k >= 2);
            if (window_valid !== exp_valid) begin
                errors = errors + 1;
                $display("FAIL[k=%0d row=%0d col=%0d] window_valid=%b (exp %b) @%0t",
                         k, row_k, col_k, window_valid, exp_valid, $time);
            end
            if (exp_valid) begin
                // ramp image: all three window rows show the same column values
                if (p00 !== (col_k-2) || p10 !== (col_k-2) || p20 !== (col_k-2) ||
                    p01 !== (col_k-1) || p11 !== (col_k-1) || p21 !== (col_k-1) ||
                    p02 !==  col_k     || p12 !==  col_k     || p22 !==  col_k) begin
                    errors = errors + 1;
                    $display("FAIL[k=%0d col=%0d] window = %0d %0d %0d / %0d %0d %0d / %0d %0d %0d (exp cols %0d %0d %0d) @%0t",
                             k, col_k, p00,p01,p02,p10,p11,p12,p20,p21,p22,
                             col_k-2, col_k-1, col_k, $time);
                end
            end
            if (errors > 20) begin
                $display("TOO MANY FAILURES - ABORT EARLY");
                $finish;
            end
        end

        if (errors == 0) $display("=== ALL 19200 PIXELS PASS ===");
        else             $display("=== %0d CHECK(S) FAILED ===", errors);
        $finish;
    end
endmodule
