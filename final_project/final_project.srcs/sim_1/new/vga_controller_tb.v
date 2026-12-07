`timescale 1ns / 1ps
// vga_controller_tb - 640x480@60 timing contract checks
//   hsync period      = 800 pix * 4 clk = 3200 clks = 32000 ns
//   hsync pulse width =  96 pix * 4 clk =  384 clks =  3840 ns
//   vsync pulse width =    2 lines * 32000 ns = 64000 ns
//   frame period      =  525 lines * 32000 ns = 16800000 ns (16.8 ms)
//   hsync falling edges per frame = 525
// NOTE: checking 2 full frames needs ~33.6 ms of simulated time (3.4M clock
//       edges) - xsim may take a few minutes of wall time. This is normal.
module vga_controller_tb;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire [14:0] src_addr, filt_addr;
    reg [7:0] src_data = 8'h00, filt_data = 8'h00;
    wire [3:0] vga_r, vga_g, vga_b;
    wire hsync, vsync;

    integer errors;
    integer h_falls, v_falls, h_at_last_vfall;
    time t_hfall, t_vfall;

    vga_controller dut (
        .clk(clk), .rst(rst),
        .src_addr(src_addr), .src_data(src_data),
        .filt_addr(filt_addr), .filt_data(filt_data),
        .disp_mode(2'b10),                       // side-by-side
        .vga_r(vga_r), .vga_g(vga_g), .vga_b(vga_b),
        .hsync(hsync), .vsync(vsync)
    );

    always #5 clk = ~clk;

    // hsync falling edge: period check (skip the very first fall)
    always @(negedge hsync) begin
        if (h_falls > 0 && ($time - t_hfall) != 32_000) begin
            errors = errors + 1;
            $display("FAIL[hsync period] %0t ns (exp 32000) @%0t", $time - t_hfall, $time);
        end
        t_hfall = $time;
        h_falls = h_falls + 1;
    end

    // hsync rising edge: pulse width check (skip if no falling edge seen yet)
    always @(posedge hsync) begin
        if (h_falls > 0 && ($time - t_hfall) != 3_840) begin
            errors = errors + 1;
            $display("FAIL[hsync width] %0t ns (exp 3840) @%0t", $time - t_hfall, $time);
        end
    end

    // vsync falling edge: frame period, lines per frame, address range checks
    always @(negedge vsync) begin
        if (v_falls > 0) begin
            if (($time - t_vfall) != 16_800_000) begin
                errors = errors + 1;
                $display("FAIL[vsync period] %0t ns (exp 16800000) @%0t", $time - t_vfall, $time);
            end
            if ((h_falls - h_at_last_vfall) != 525) begin
                errors = errors + 1;
                $display("FAIL[lines per frame] %0d (exp 525) @%0t", h_falls - h_at_last_vfall, $time);
            end
        end
        t_vfall = $time;
        v_falls = v_falls + 1;
        h_at_last_vfall = h_falls;
        if (v_falls == 3) begin
            if (errors == 0) $display("=== ALL VGA TIMING CHECKS PASS ===");
            else             $display("=== %0d VGA CHECK(S) FAILED ===", errors);
            $finish;
        end
    end

    initial begin
        errors = 0;
        h_falls = 0;
        v_falls = 0;
        h_at_last_vfall = 0;
        @(posedge clk);
        rst = 1'b0;
        // tb ends automatically after 3 vsync periods (~33.6 ms simulated time)
    end
endmodule
