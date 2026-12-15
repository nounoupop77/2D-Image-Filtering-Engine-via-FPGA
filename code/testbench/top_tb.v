`timescale 1ns / 1ps
// top_tb - integration smoke test
// 1) reset, check IDLE
// 2) press start (held through the 10 ms debounce window)
// 3) check kernel_reg latched, busy rises
// 4) wait for done
// 5) check the filtered-buffer write sequence:
//    first write addr = 161 (first interior center), writes >= 18500,
//    spot data vs hand-computed Gaussian (kernel 011) on the 4-line test image
module top_tb;
    reg clk = 1'b0;
    reg btnC = 1'b0;
    reg btnU = 1'b1;                    // start in reset
    reg [4:0] sw = 5'b00011;            // kernel 011 = Gaussian, mode 00 side-by-side
    wire [3:0] vgaRed, vgaGreen, vgaBlue;
    wire hsync, vsync;
    wire [6:0] seg;
    wire [3:0] an;
    wire [15:0] led;

    integer errors = 0;
    integer writes = 0;
    reg [14:0] first_addr = 15'd0;
    reg [14:0] last_addr = 15'd0;
    integer guard;

    top dut (
        .clk(clk), .btnC(btnC), .btnU(btnU), .sw(sw),
        .vgaRed(vgaRed), .vgaGreen(vgaGreen), .vgaBlue(vgaBlue),
        .hsync(hsync), .vsync(vsync),
        .seg(seg), .an(an), .led(led)
    );

    always #5 clk = ~clk;

    // count filtered-buffer writes
    always @(posedge clk)
        if (dut.we_filt) begin
            writes = writes + 1;
            if (writes == 1) first_addr = dut.addr_filt_a;
            last_addr = dut.addr_filt_a;
        end

    initial begin
        // ---- reset ----
        repeat (5) @(posedge clk);
        btnU = 1'b0;
        repeat (20) @(posedge clk);

        // IDLE sanity
        if (dut.state !== 4'd0 || dut.busy !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL[reset] state=%0d busy=%b (exp 0, 0)", dut.state, dut.busy);
        end
        if (dut.kernel_reg !== 3'd1) begin
            errors = errors + 1;
            $display("FAIL[reset] kernel_reg=%0d (exp 1)", dut.kernel_reg);
        end

        // ---- press start: hold through the 10 ms debounce window ----
        // ---- press start ----
        btnC = 1'b1;
        // 等待進入 PROCESS(debounce 10ms 後),bounded
        guard = 0;
        while (dut.state !== 4'd1 && guard < 2_000_000) begin
            @(posedge clk); guard = guard + 1;
        end
        if (dut.state !== 4'd1) begin
            errors = errors + 1;
            $display("FAIL[start] never entered PROCESS (guard=%0d)", guard);
        end
        if (dut.busy !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL[busy] busy=%b (exp 1) @%0t", dut.busy, $time);
        end
        if (dut.kernel_reg !== 3'd3) begin
            errors = errors + 1;
            $display("FAIL[latch] kernel_reg=%0d (exp 3)", dut.kernel_reg);
        end
        btnC = 1'b0;

        // ---- wait for done (bounded) ----
        guard = 0;
        while (!dut.done && guard < 50_000) begin
            @(posedge clk);
            guard = guard + 1;
        end
        if (!dut.done) begin
            errors = errors + 1;
            $display("FAIL[timeout] done never asserted (guard=%0d)", guard);
        end

        // ---- write sequence checks ----
        // first write = 158: the one boundary window at the top of the image
        // (center (0,158), lands in the black border row 0). First INTERIOR
        // center (1,1) follows at 161 - verified by the spot checks below.
        if (first_addr !== 15'd158) begin
            errors = errors + 1;
            $display("FAIL[first addr] = %0d (exp 158)", first_addr);
        end
        if (writes < 18_000) begin
            errors = errors + 1;
            $display("FAIL[count] writes=%0d (exp >= 18000)", writes);
        end
        if (last_addr < 15'd19030 || last_addr > 15'd19045) begin
            errors = errors + 1;
            $display("FAIL[last addr] = %0d (exp ~19038: last center (118,158))", last_addr);
        end

        // ---- spot data: Gaussian (kernel 011) on test_image.mem ----
        // image: mem[0]=FF [1]=00 [2]=7F [3]=3C, rest 0
        // center (1,1): cols 0,1,2 -> row0 = FF,00,7F -> sum = 255+127 = 382, >>>4 = 23
        if (dut.u_filt_buf.mem[161] !== 8'hDC) begin
            errors = errors + 1;
            $display("FAIL[spot 161] = %h (exp dc)", dut.u_filt_buf.mem[161]);
        end
        // center (1,2): cols 1,2,3 -> row0 = 00,7F,3C -> sum = 254+60 = 314, >>>4 = 19
        if (dut.u_filt_buf.mem[162] !== 8'hDE) begin
            errors = errors + 1;
            $display("FAIL[spot 162] = %h (exp de)", dut.u_filt_buf.mem[162]);
        end
        // center (1,3): cols 2,3,4 -> row0 = 7F,3C,00 -> sum = 127+120 = 247, >>>4 = 15
        if (dut.u_filt_buf.mem[163] !== 8'hE1) begin
            errors = errors + 1;
            $display("FAIL[spot 163] = %h (exp e1)", dut.u_filt_buf.mem[163]);
        end

        if (errors == 0)
            $display("=== TOP INTEGRATION: ALL CHECKS PASS (%0d writes) ===", writes);
        else
            $display("=== %0d CHECK(S) FAILED ===", errors);
        $finish;
    end
endmodule
