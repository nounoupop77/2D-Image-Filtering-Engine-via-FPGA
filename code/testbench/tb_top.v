`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_top
// Simple system-level test for the top module.
// 
// IMPORTANT:
//   Temporarily set DEBOUNCE_LIMIT = 20 inside debounce.v before running this
//   simulation. Restore the original value (1000000) before generating bitstream.
//////////////////////////////////////////////////////////////////////////////////

module tb_top;

    reg         clk;
    reg         btnC;
    reg         btnU;
    reg  [4:0]  sw;

    wire [3:0]  vgaRed;
    wire [3:0]  vgaGreen;
    wire [3:0]  vgaBlue;
    wire        hsync;
    wire        vsync;
    wire [6:0]  seg;
    wire [3:0]  an;
    wire [4:0]  led;

    // DUT
    top dut (
        .clk      (clk),
        .btnC     (btnC),
        .btnU     (btnU),
        .sw       (sw),
        .vgaRed   (vgaRed),
        .vgaGreen (vgaGreen),
        .vgaBlue  (vgaBlue),
        .hsync    (hsync),
        .vsync    (vsync),
        .seg      (seg),
        .an       (an),
        .led      (led)
    );

    // Clock generation (100 MHz)
    initial begin
        clk = 1'b0;
    end
    always begin
        #5 clk = ~clk;
    end

    // Number of cycles to keep the button pressed
    // (must be larger than DEBOUNCE_LIMIT in debounce.v)
    localparam DEBOUNCE_CYCLES = 30;

    integer i;

    initial begin
        // Initialise
        btnC = 1'b0;
        btnU = 1'b0;
        sw   = 5'b00001;

        // Wait a few clocks
        for (i = 0; i < 20; i = i + 1) begin
            @(posedge clk);
        end

        // ---------- Reset ----------
        $display("Asserting RESET");
        btnU = 1'b1;
        for (i = 0; i < DEBOUNCE_CYCLES; i = i + 1) begin
            @(posedge clk);
        end
        btnU = 1'b0;

        for (i = 0; i < 50; i = i + 1) begin
            @(posedge clk);
        end

        // ---------- Start with Gaussian kernel ----------
        sw = 5'b00011;          // kernel index = 3
        $display("Pressing START");
        btnC = 1'b1;
        for (i = 0; i < DEBOUNCE_CYCLES; i = i + 1) begin
            @(posedge clk);
        end
        btnC = 1'b0;

        // Wait until busy is asserted (or give up after 1000 cycles)
        for (i = 0; i < 1000; i = i + 1) begin
            @(posedge clk);
            if (led[0] == 1'b1) begin
                $display("Processing started (busy = 1)");
                i = 1000;       // force exit
            end
        end

        // Wait until done is asserted (or timeout after 25000 cycles)
        for (i = 0; i < 25000; i = i + 1) begin
            @(posedge clk);
            if (led[1] == 1'b1) begin
                $display("Processing finished (done = 1)");
                i = 25000;      // force exit
            end
        end

        // Simple check of the 7-segment display
        if (seg == 7'b0110000)
            $display("PASS: 7-segment shows 3 (Gaussian)");
        else
            $display("INFO: 7-segment = %b", seg);

        $display("Final LED = %b", led);

        // Extra cycles so the waveform is easy to view
        for (i = 0; i < 100; i = i + 1) begin
            @(posedge clk);
        end

        $display("=== tb_top finished ===");
        $finish;
    end

endmodule
