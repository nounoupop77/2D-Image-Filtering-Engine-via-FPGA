`timescale 1ns / 1ps
// line_buffer_tb_diag - DIAGNOSTIC ONLY (not the deliverable tb)
// prints the raw state of the DUT around the row-2 window_valid transitions
// so we can see ground truth instead of guessing phases.
module line_buffer_tb_diag;
    reg clk = 1'b0;
    reg rst = 1'b1;
    reg enable = 1'b0;
    reg [7:0] pixel_in = 8'd0;
    wire [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22;
    wire window_valid;

    line_buffer dut (
        .clk(clk), .rst(rst), .enable(enable), .pixel_in(pixel_in),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .window_valid(window_valid)
    );

    always #5 clk = ~clk;

    integer k = 0;

    initial begin
        @(posedge clk);
        rst = 1'b0;
        enable = 1'b1;
        forever begin
            pixel_in = k % 160;          // ramp image: pixel value = its column
            @(posedge clk);
            if (k >= 318 && k <= 332)
                $display("k=%0d col=%0d row=%0d | cc=%0d rc=%0d | pin=%0d | v=%b | top: %0d %0d %0d | mid: %0d %0d %0d | bot: %0d %0d %0d",
                         k, k%160, k/160,
                         dut.col_cnt, dut.row_cnt, pixel_in, window_valid,
                         p00, p01, p02, p10, p11, p12, p20, p21, p22);
            k = k + 1;
            if (k == 336) $finish;
        end
    end
endmodule
