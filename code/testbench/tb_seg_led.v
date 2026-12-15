`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_seg_led
// Description: Checks 7-segment patterns for each kernel and LED status bits
//////////////////////////////////////////////////////////////////////////////////

module tb_seg_led;

    reg         clk;
    reg  [2:0]  kernel_index;
    reg         busy, done;
    wire [6:0]  seg;
    wire [3:0]  an;
    wire [4:0]  led;

    seg_led dut (
        .clk          (clk),
        .kernel_index (kernel_index),
        .busy         (busy),
        .done         (done),
        .seg          (seg),
        .an           (an),
        .led          (led)
    );

    // Clock (not really used by combinatorial logic, but present)
    initial clk = 0;
    always #5 clk = ~clk;

    // Expected active-low 7-segment patterns (common cathode style used in design)
    // 1 -> 7'b1111001, 2 -> 7'b0100100, 3 -> 7'b0110000,
    // 4 -> 7'b0011001, 5 -> 7'b0010010, default -> 7'b0111111
    task check_seg;
        input [2:0] idx;
        input [6:0] expected;
        begin
            kernel_index = idx;
            #1;
            if (seg === expected)
                $display("PASS: kernel %b  seg = %b", idx, seg);
            else
                $display("FAIL: kernel %b  seg = %b (exp %b)", idx, seg, expected);
        end
    endtask

    initial begin
        $display("=== tb_seg_led start ===");
        busy = 0;
        done = 0;
        kernel_index = 0;

        // Anode should always select only the rightmost digit
        #1;
        if (an === 4'b1110)
            $display("PASS: anode = 1110 (digit 0 only)");
        else
            $display("FAIL: anode = %b", an);

        // Segment patterns
        check_seg(3'b001, 7'b1111001);  // "1"
        check_seg(3'b010, 7'b0100100);  // "2"
        check_seg(3'b011, 7'b0110000);  // "3"
        check_seg(3'b100, 7'b0011001);  // "4"
        check_seg(3'b101, 7'b0010010);  // "5"
        check_seg(3'b000, 7'b0111111);  // default

        // LED status: {3'b000, done, busy}
        busy = 1; done = 0; #1;
        if (led === 5'b00001)
            $display("PASS: LED shows busy");
        else
            $display("FAIL: LED busy, got %b", led);

        busy = 0; done = 1; #1;
        if (led === 5'b00010)
            $display("PASS: LED shows done");
        else
            $display("FAIL: LED done, got %b", led);

        busy = 1; done = 1; #1;
        if (led === 5'b00011)
            $display("PASS: LED shows busy+done");
        else
            $display("FAIL: LED both, got %b", led);

        $display("=== tb_seg_led finished ===");
        $finish;
    end

    initial begin
        $dumpfile("tb_seg_led.vcd");
        $dumpvars(0, tb_seg_led);
    end

endmodule
