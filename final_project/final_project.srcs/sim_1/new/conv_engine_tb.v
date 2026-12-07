`timescale 1ns / 1ps
// conv_engine_tb - directed tests for the 3-stage pipeline
// kernel SW table (must match kernel_rom):
//   001=Sobel-X  010=Sobel-Y  011=Gaussian  100=Sharpen  101=Emboss
//   000/110/111 = default all-zero kernel
// normalization (must match conv_engine): sel=3 -> sum >>> 4 (Gaussian sum = 16)
module conv_engine_tb;
    reg clk = 1'b0;
    reg enable = 1'b1;
    reg [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22;
    reg signed [7:0] k00,k01,k02,k10,k11,k12,k20,k21,k22;
    reg [2:0] kernel_sel;
    wire [7:0] pixel_out;
    wire out_valid;

    integer errors;

    conv_engine dut (
        .clk(clk), .enable(enable),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .k00(k00), .k01(k01), .k02(k02),
        .k10(k10), .k11(k11), .k12(k12),
        .k20(k20), .k21(k21), .k22(k22),
        .kernel_sel(kernel_sel),
        .pixel_out(pixel_out), .out_valid(out_valid)
    );

    always #5 clk = ~clk;

    // load the kernel coefficient set (mirrors kernel_rom table)
    task load_kernel(input [2:0] sel);
        begin
            case (sel)
                3'd1: begin k00=-1; k01=0;  k02=1;  k10=-2; k11=0; k12=2;  k20=-1; k21=0;  k22=1;  end // 001 Sobel-X
                3'd2: begin k00=-1; k01=-2; k02=-1; k10=0;  k11=0; k12=0;  k20=1;  k21=2;  k22=1;  end // 010 Sobel-Y
                3'd3: begin k00=1;  k01=2;  k02=1;  k10=2;  k11=4; k12=2;  k20=1;  k21=2;  k22=1;  end // 011 Gaussian (sum 16)
                3'd4: begin k00=0;  k01=-1; k02=0;  k10=-1; k11=5; k12=-1; k20=0;  k21=-1; k22=0;  end // 100 Sharpen
                3'd5: begin k00=-2; k01=-1; k02=0;  k10=-1; k11=1; k12=1;  k20=0;  k21=1;  k22=2;  end // 101 Emboss
                default: begin k00=0; k01=0; k02=0; k10=0;  k11=0; k12=0;  k20=0;  k21=0;  k22=0;  end // invalid
            endcase
        end
    endtask

    initial begin
        errors = 0;

        // T1|Gaussian on all-100 window: sum = 100*16 = 1600, >>>4 = 100 (no clamp)
        load_kernel(3'd3); kernel_sel = 3'd3;
        p00=100; p01=100; p02=100; p10=100; p11=100; p12=100; p20=100; p21=100; p22=100;
        repeat (4) @(posedge clk);
        if (pixel_out !== 8'd100 || out_valid !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL[T1 gaussian] pixel_out=%0d valid=%b (exp 100, 1) @%0t", pixel_out, out_valid, $time);
        end

        // T2|Sobel-X vertical edge (dark left, bright right): sum = +400 -> saturate 255
        load_kernel(3'd1); kernel_sel = 3'd1;
        p00=0;   p01=0;   p02=100;
        p10=0;   p11=0;   p12=100;
        p20=0;   p21=0;   p22=100;
        repeat (4) @(posedge clk);
        if (pixel_out !== 8'd255) begin
            errors = errors + 1;
            $display("FAIL[T2 sobel-pos] pixel_out=%0d (exp 255) @%0t", pixel_out, $time);
        end

        // T3|Sobel-X inverted edge: sum = -400 -> saturate 0
        p00=100; p01=0;   p02=0;
        p10=100; p11=0;   p12=0;
        p20=100; p21=0;   p22=0;
        repeat (4) @(posedge clk);
        if (pixel_out !== 8'd0) begin
            errors = errors + 1;
            $display("FAIL[T3 sobel-neg] pixel_out=%0d (exp 0) @%0t", pixel_out, $time);
        end

        // T4|Sharpen on flat 100 window: 5*100 - 4*100 = 100 (exact, no clamp)
        load_kernel(3'd4); kernel_sel = 3'd4;
        p00=100; p01=100; p02=100; p10=100; p11=100; p12=100; p20=100; p21=100; p22=100;
        repeat (4) @(posedge clk);
        if (pixel_out !== 8'd100) begin
            errors = errors + 1;
            $display("FAIL[T4 sharpen] pixel_out=%0d (exp 100) @%0t", pixel_out, $time);
        end

        // T5|Gaussian distinct window (middle column 16): sum = 128, >>>4 = 8
        load_kernel(3'd3); kernel_sel = 3'd3;
        p00=0;  p01=16; p02=0;
        p10=0;  p11=16; p12=0;
        p20=0;  p21=16; p22=0;
        repeat (4) @(posedge clk);
        if (pixel_out !== 8'd8) begin
            errors = errors + 1;
            $display("FAIL[T5 gaussian-distinct] pixel_out=%0d (exp 8) @%0t", pixel_out, $time);
        end

        if (errors == 0) $display("=== ALL 5 CONV CASES PASS ===");
        else             $display("=== %0d CONV CASE(S) FAILED ===", errors);
        $finish;
    end
endmodule
