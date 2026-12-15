`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_conv_engine
// Description: Applies known 3x3 windows + kernels and checks the pipeline
//              result after the 3-cycle latency (MAC -> norm -> saturate).
//////////////////////////////////////////////////////////////////////////////////

module tb_conv_engine;

    reg         clk;
    reg         enable;
    reg  [7:0]  p00, p01, p02, p10, p11, p12, p20, p21, p22;
    reg  signed [7:0] k00, k01, k02, k10, k11, k12, k20, k21, k22;
    reg  [2:0]  kernel_sel;
    wire [7:0]  pixel_out;
    wire        out_valid;

    conv_engine dut (
        .clk        (clk),
        .enable     (enable),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .k00(k00), .k01(k01), .k02(k02),
        .k10(k10), .k11(k11), .k12(k12),
        .k20(k20), .k21(k21), .k22(k22),
        .kernel_sel (kernel_sel),
        .pixel_out  (pixel_out),
        .out_valid  (out_valid)
    );

    // 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Helper: load a constant window
    task load_window;
        input [7:0] v;
        begin
            p00=v; p01=v; p02=v;
            p10=v; p11=v; p12=v;
            p20=v; p21=v; p22=v;
        end
    endtask

    // Helper: load Sobel-X kernel
    task load_sobel_x;
        begin
            k00=-1; k01=0; k02=1;
            k10=-2; k11=0; k12=2;
            k20=-1; k21=0; k22=1;
            kernel_sel = 3'd1;
        end
    endtask

    // Helper: load Gaussian kernel
    task load_gaussian;
        begin
            k00=1; k01=2; k02=1;
            k10=2; k11=4; k12=2;
            k20=1; k21=2; k22=1;
            kernel_sel = 3'd3;
        end
    endtask

    integer expected;

    initial begin
        $display("=== tb_conv_engine start ===");
        enable = 0;
        load_window(0);
        load_sobel_x();

        // Wait a few clocks
        repeat (3) @(posedge clk);

        // -------------------------------------------------
        // Test 1: Identity-like window with Gaussian
        // All pixels = 16, Gaussian sum-of-coeff = 16
        // -> result should be 16 after >>>4
        // -------------------------------------------------
        load_gaussian();
        load_window(8'd16);
        enable = 1;
        @(posedge clk);                 // stage1 MAC
        enable = 0;
        @(posedge clk);                 // stage2 norm
        @(posedge clk);                 // stage3 saturate + out_valid
        if (out_valid && pixel_out == 8'd16)
            $display("PASS: Gaussian constant-16 -> 16 (got %0d)", pixel_out);
        else
            $display("FAIL: Gaussian constant-16, valid=%b out=%0d", out_valid, pixel_out);

        // -------------------------------------------------
        // Test 2: Sobel-X on a vertical edge
        // Left column 0, right column 255
        // Expected raw sum = (0*-1+0*0+255*1) + (0*-2+0*0+255*2) + (0*-1+0*0+255*1)
        //                  = 255 + 510 + 255 = 1020
        // No normalisation -> saturate to 255
        // -------------------------------------------------
        load_sobel_x();
        p00=0;   p01=0;   p02=255;
        p10=0;   p11=0;   p12=255;
        p20=0;   p21=0;   p22=255;
        enable = 1;
        @(posedge clk);
        enable = 0;
        @(posedge clk);
        @(posedge clk);
        if (out_valid && pixel_out == 8'd255)
            $display("PASS: Sobel-X vertical edge saturates to 255");
        else
            $display("FAIL: Sobel-X edge, valid=%b out=%0d", out_valid, pixel_out);

        // -------------------------------------------------
        // Test 3: Negative result (should clip to 0)
        // Invert the edge
        // -------------------------------------------------
        p00=255; p01=0; p02=0;
        p10=255; p11=0; p12=0;
        p20=255; p21=0; p22=0;
        enable = 1;
        @(posedge clk);
        enable = 0;
        @(posedge clk);
        @(posedge clk);
        if (out_valid && pixel_out == 8'd0)
            $display("PASS: negative sum clips to 0");
        else
            $display("FAIL: negative sum, valid=%b out=%0d", out_valid, pixel_out);

        // -------------------------------------------------
        // Test 4: Pipeline latency – out_valid should be
        // delayed by 2 clocks after enable
        // -------------------------------------------------
        load_window(8'd10);
        load_gaussian();
        enable = 1;
        @(posedge clk);                 // enable high
        if (out_valid) $display("FAIL: out_valid too early (cycle 0)");
        @(posedge clk);                 // cycle 1
        if (out_valid) $display("FAIL: out_valid too early (cycle 1)");
        @(posedge clk);                 // cycle 2 – should be valid
        if (out_valid)
            $display("PASS: out_valid appears after 2-cycle pipeline delay");
        else
            $display("FAIL: out_valid missing after 2 cycles");
        enable = 0;

        repeat (5) @(posedge clk);
        $display("=== tb_conv_engine finished ===");
        $finish;
    end

    initial begin
        $dumpfile("tb_conv_engine.vcd");
        $dumpvars(0, tb_conv_engine);
    end

endmodule
