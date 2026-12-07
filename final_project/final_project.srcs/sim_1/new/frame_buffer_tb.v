`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/06 21:19:00
// Design Name: 
// Module Name: frame_buffer_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module frame_buffer_tb;
    reg clk = 1'b0;
    reg a = 1'b0;         //port a write enable
    reg [14:0] addr_a = 15'd0;
    reg [7:0] in_a = 8'h00;
    wire [7:0] out_a;
    reg b = 1'b0;         //port b write enable
    reg [14:0] addr_b = 15'd0;
    reg [7:0] in_b = 8'h00;
    wire [7:0] out_b;
    wire [7:0] out_init;

    integer errors;
    reg [7:0] data;

    //instance 1: no preload - test write/read, cross-port, read latency
    frame_buffer #(.INIT_FILE("NONE")) fb_generic (
        .clk(clk), .a(a), .addr_a(addr_a), .in_a(in_a), .out_a(out_a),
        .b(b), .addr_b(addr_b), .in_b(in_b), .out_b(out_b)
    );

    //instance 2: preload from file - test $readmemh
    frame_buffer #(.INIT_FILE("D:/hwhwhwhw/4320_final_project/shared_file/test_image.mem")) fb_init (
        .clk(clk), .a(1'b0), .addr_a(addr_a), .in_a(8'h00), .out_a(out_init),
        .b(1'b0), .addr_b(addr_b), .in_b(8'h00), .out_b()
    );

    always #5 clk = ~clk;

    //verb: write one value via port a or b (stimulus uses '<=' to avoid races)
    task do_write(input use_a, input [14:0] addr, input [7:0] val);
        begin
            if (use_a) begin
                @(posedge clk); a <= 1'b1; addr_a <= addr; in_a <= val;
                @(posedge clk); a <= 1'b0;
            end else begin
                @(posedge clk); b <= 1'b1; addr_b <= addr; in_b <= val;
                @(posedge clk); b <= 1'b0;
            end
        end
    endtask

    //verb: read one address via port a or b, return data
    //two edges: 1st edge = BRAM registered read (out updates at end of this edge),
    //           2nd edge = value now stable, capture safely AFTER the NBA update
    task do_read(input use_a, input [14:0] addr, output [7:0] val);
        begin
            if (use_a) begin
                addr_a <= addr; @(posedge clk); @(posedge clk); val = out_a;
            end else begin
                addr_b <= addr; @(posedge clk); @(posedge clk); val = out_b;
            end
        end
    endtask

    initial begin
        errors = 0;

        //C1: write A1 to addr0 via port a, read back via port b (cross-port)
        do_write(1'b1, 15'd0, 8'hA1);
        do_read (1'b0, 15'd0, data);
        if (data !== 8'hA1) begin
            errors = errors + 1;
            $display("FAIL[C1 cross-port] mem[0] via b = %h (exp a1) @%0t", data, $time);
        end

        //C2: write 3C to addr5 via port b, read back via port a (reverse direction)
        do_write(1'b0, 15'd5, 8'h3C);
        do_read (1'b1, 15'd5, data);
        if (data !== 8'h3C) begin
            errors = errors + 1;
            $display("FAIL[C2 reverse] mem[5] via a = %h (exp 3c) @%0t", data, $time);
        end

        //C3: read latency - pre-edge holds old value, post-edge holds new value
        addr_a <= 15'd0;
        if (out_a !== 8'h3C) begin
            errors = errors + 1;
            $display("FAIL[C3a pre-edge] out_a = %h (exp 3c, old) @%0t", out_a, $time);
        end
        @(posedge clk);   // DUT commits out_a <= mem[0] = A1 at this edge (NBA)
        @(posedge clk);   // second edge: value stable, capture sees A1
        if (out_a !== 8'hA1) begin
            errors = errors + 1;
            $display("FAIL[C3b post-edge] out_a = %h (exp a1) @%0t", out_a, $time);
        end

        //C4: overwrite addr0 = 5A via port a, read back via port b
        do_write(1'b1, 15'd0, 8'h5A);
        do_read (1'b0, 15'd0, data);
        if (data !== 8'h5A) begin
            errors = errors + 1;
            $display("FAIL[C4 overwrite] mem[0] via b = %h (exp 5a) @%0t", data, $time);
        end

        //C5: shared addr0 - fb_generic expects 5A, fb_init expects FF (preload)
        do_read(1'b1, 15'd0, data);
        if (data !== 8'h5A) begin
            errors = errors + 1;
            $display("FAIL[C5 regression] fb_generic mem[0] = %h (exp 5a) @%0t", data, $time);
        end
        if (out_init !== 8'hFF) begin
            errors = errors + 1;
            $display("FAIL[C5 preload] fb_init mem[0] = %h (exp ff) @%0t", out_init, $time);
        end

        //C6: fb_init mem[3] = 3C (4th line of the file)
        do_read(1'b1, 15'd3, data);
        if (out_init !== 8'h3C) begin
            errors = errors + 1;
            $display("FAIL[C6 preload] fb_init mem[3] = %h (exp 3c) @%0t", out_init, $time);
        end

        //C7: un-preloaded location must read X (^sig === 1'bx detects unknown bits)
        do_read(1'b1, 15'd100, data);
        if (^out_init !== 1'bx) begin
            errors = errors + 1;
            $display("FAIL[C7 un-preloaded] fb_init mem[100] = %h (exp xx) @%0t", out_init, $time);
        end

        if (errors == 0) $display("=== ALL 8 CHECKS PASS ===");
        else             $display("=== %0d CHECK(S) FAILED ===", errors);
        $finish;
    end
endmodule
