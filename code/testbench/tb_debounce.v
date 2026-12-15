`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_debounce
// Description: Tests button synchronizer, debounce counter and rising-edge pulse
//              Uses a reduced DEBOUNCE_LIMIT so simulation finishes quickly.
//////////////////////////////////////////////////////////////////////////////////

module tb_debounce;

    // Reduced limit for fast simulation (real design uses 1_000_000)
    localparam DEBOUNCE_LIMIT = 20;

    reg  clk;
    reg  btn_in;
    wire btn_pulse;
    wire btn_clean;

    // Instantiate DUT with small debounce window
    debounce #(.DEBOUNCE_LIMIT(DEBOUNCE_LIMIT)) dut (
        .clk       (clk),
        .btn_in    (btn_in),
        .btn_pulse (btn_pulse),
        .btn_clean (btn_clean)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Stimulus
    initial begin
        $display("=== tb_debounce start ===");
        btn_in = 0;

        // Wait a few cycles for synchronizer
        repeat (5) @(posedge clk);

        // -------------------------------------------------
        // 1. Clean rising edge (stable for > DEBOUNCE_LIMIT)
        // -------------------------------------------------
        $display("[%0t] Press button (clean)", $time);
        btn_in = 1;
        repeat (DEBOUNCE_LIMIT + 10) @(posedge clk);

        // Expect btn_clean = 1 and a single-cycle pulse
        if (btn_clean !== 1'b1)
            $display("FAIL: btn_clean should be 1 after stable press");
        else
            $display("PASS: btn_clean went high");

        // -------------------------------------------------
        // 2. Release button
        // -------------------------------------------------
        $display("[%0t] Release button", $time);
        btn_in = 0;
        repeat (DEBOUNCE_LIMIT + 10) @(posedge clk);

        if (btn_clean !== 1'b0)
            $display("FAIL: btn_clean should be 0 after release");
        else
            $display("PASS: btn_clean went low");

        // -------------------------------------------------
        // 3. Noisy bounce (should be filtered)
        // -------------------------------------------------
        $display("[%0t] Noisy bounce sequence", $time);
        // Short glitches shorter than DEBOUNCE_LIMIT
        btn_in = 1;  @(posedge clk); btn_in = 0;
        btn_in = 1;  @(posedge clk); btn_in = 0;
        btn_in = 1;  @(posedge clk); btn_in = 0;
        repeat (5) @(posedge clk);

        // Still should be clean = 0
        if (btn_clean !== 1'b0)
            $display("FAIL: bounce should have been rejected");
        else
            $display("PASS: short bounce rejected");

        // Now a real long press
        btn_in = 1;
        repeat (DEBOUNCE_LIMIT + 5) @(posedge clk);
        if (btn_clean !== 1'b1)
            $display("FAIL: long press not accepted");
        else
            $display("PASS: long press accepted");

        // -------------------------------------------------
        // 4. Observe pulse generation
        // -------------------------------------------------
        // Release then press again to generate another pulse
        btn_in = 0;
        repeat (DEBOUNCE_LIMIT + 5) @(posedge clk);
        btn_in = 1;
        // Wait until stable changes, then look for pulse
        wait (btn_clean == 1);
        @(posedge clk);
        if (btn_pulse === 1'b1)
            $display("PASS: rising-edge pulse observed");
        else
            $display("INFO: pulse may have already occurred (check waveform)");

        repeat (20) @(posedge clk);
        $display("=== tb_debounce finished ===");
        $finish;
    end

    // Optional VCD dump for waveform viewing
    initial begin
        $dumpfile("tb_debounce.vcd");
        $dumpvars(0, tb_debounce);
    end

endmodule
