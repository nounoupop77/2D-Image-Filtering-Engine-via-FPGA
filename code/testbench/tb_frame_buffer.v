`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_frame_buffer
// Description: Tests dual-port write/read behaviour and latency of frame_buffer
//////////////////////////////////////////////////////////////////////////////////

module tb_frame_buffer;

    reg         clk;
    reg         we_a, we_b;
    reg  [14:0] addr_a, addr_b;
    reg  [7:0]  din_a, din_b;
    wire [7:0]  dout_a, dout_b;

    // No init file for this test
    frame_buffer #(.INIT_FILE("NONE")) dut (
        .clk    (clk),
        .a      (we_a),
        .addr_a (addr_a),
        .in_a   (din_a),
        .out_a  (dout_a),
        .b      (we_b),
        .addr_b (addr_b),
        .in_b   (din_b),
        .out_b  (dout_b)
    );

    // 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    integer i;
    reg [7:0] expected;

    initial begin
        $display("=== tb_frame_buffer start ===");
        we_a = 0; we_b = 0;
        addr_a = 0; addr_b = 0;
        din_a = 0; din_b = 0;

        // -------------------------------------------------
        // 1. Write a few locations on port A, read back
        // -------------------------------------------------
        @(posedge clk);
        we_a = 1;
        for (i = 0; i < 8; i = i + 1) begin
            addr_a = i;
            din_a  = 8'hA0 + i;          // A0, A1, ...
            @(posedge clk);
        end
        we_a = 0;

        // Read back – change address AFTER a clock edge so the
        // 1-cycle registered-read latency is clearly visible in the waveform
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk);               // wait for an edge first
            addr_a = i;                   // address changes just after the edge
            // At this moment dout_a still holds the PREVIOUS data.
            // One clock later the new data will appear.
            @(posedge clk);               // data for address i now appears
            expected = 8'hA0 + i;
            if (dout_a !== expected)
                $display("FAIL: addr %0d got %02h expected %02h", i, dout_a, expected);
            else
                $display("PASS: port-A read addr %0d = %02h", i, dout_a);
        end

        // -------------------------------------------------
        // 2. Simultaneous write on A, read on B
        // -------------------------------------------------
        @(posedge clk);
        we_a   = 1;
        addr_a = 15'd100;
        din_a  = 8'h55;
        addr_b = 15'd100;                 // read same address on B
        @(posedge clk);
        we_a = 0;
        @(posedge clk);                   // data available on B
        if (dout_b === 8'h55)
            $display("PASS: simultaneous write-A / read-B");
        else
            $display("FAIL: simultaneous access, dout_b=%02h", dout_b);

        // -------------------------------------------------
        // 3. Boundary addresses
        // -------------------------------------------------
        @(posedge clk);
        we_a = 1;
        addr_a = 15'd19199;               // last location
        din_a  = 8'hFF;
        @(posedge clk);
        we_a = 0;
        addr_a = 15'd19199;
        @(posedge clk);
        @(posedge clk);
        if (dout_a === 8'hFF)
            $display("PASS: last address write/read");
        else
            $display("FAIL: last address, got %02h", dout_a);

        $display("=== tb_frame_buffer finished ===");
        $finish;
    end

    initial begin
        $dumpfile("tb_frame_buffer.vcd");
        $dumpvars(0, tb_frame_buffer);
    end

endmodule
