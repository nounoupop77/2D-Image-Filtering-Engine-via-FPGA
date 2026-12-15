`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_vga_controller
// Description: Generates a short burst of pixel clocks and observes
//              hsync/vsync timing plus address generation.
//              Full 640x480 frame is too long; we only run a few lines.
//////////////////////////////////////////////////////////////////////////////////

module tb_vga_controller;

    reg         clk;
    reg         rst;
    wire [14:0] src_addr, filt_addr;
    reg  [7:0]  src_data, filt_data;
    reg  [1:0]  disp_mode;
    wire [3:0]  vga_r, vga_g, vga_b;
    wire        hsync, vsync;

    vga_controller dut (
        .clk       (clk),
        .rst       (rst),
        .src_addr  (src_addr),
        .src_data  (src_data),
        .filt_addr (filt_addr),
        .filt_data (filt_data),
        .disp_mode (disp_mode),
        .vga_r     (vga_r),
        .vga_g     (vga_g),
        .vga_b     (vga_b),
        .hsync     (hsync),
        .vsync     (vsync)
    );

    // 100 MHz system clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Simple constant pixel data
    initial begin
        src_data  = 8'hAA;
        filt_data = 8'h55;
        disp_mode = 2'b00;          // side-by-side
    end

    integer line_cnt;
    integer pix_cnt;

    initial begin
        $display("=== tb_vga_controller start ===");
        rst = 1;
        repeat (10) @(posedge clk);
        rst = 0;

        // Run long enough to see a few horizontal lines and one vertical sync
        // 800 pixels * 4 system clocks = 3200 ns per line
        // We run ~30 lines (~96 us) which is enough for waveform capture
        repeat (30 * 800 * 4) @(posedge clk);

        $display("src_addr  = %0d", src_addr);
        $display("filt_addr = %0d", filt_addr);
        $display("hsync     = %b", hsync);
        $display("vsync     = %b", vsync);
        $display("=== tb_vga_controller finished (check VCD for timing) ===");
        $finish;
    end

    // Monitor a few interesting events
    always @(negedge hsync) begin
        $display("[%0t] HSYNC falling edge", $time);
    end

    always @(negedge vsync) begin
        $display("[%0t] VSYNC falling edge", $time);
    end

    initial begin
        $dumpfile("tb_vga_controller.vcd");
        $dumpvars(0, tb_vga_controller);
    end

endmodule
