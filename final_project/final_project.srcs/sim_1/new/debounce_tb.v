`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/06 00:31:24
// Design Name: 
// Module Name: debounce_tb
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


module debounce_tb;
    reg clk = 1'b0;
    reg btn_in = 1'b0;
    wire btn_clean;
    wire btn_pulse;

    debounce #(.DEBOUNCE_LIMIT(20)) dut (.clk(clk), .btn_in(btn_in), .btn_clean(btn_clean), .btn_pulse(btn_pulse));
    
    always #5 clk = ~clk;
    always @(btn_pulse)
        if (btn_pulse) $display("%0t ns : a press event", $time);
    always @(btn_clean)
        $display("%0t ns : btn_clean change to %b", $time, btn_clean);

    initial begin
        repeat (5)  @(posedge clk);//nothing change
        btn_in = 1'b1;
        repeat (5)  @(posedge clk);//press shortly
        btn_in = 1'b0;
        repeat (40) @(posedge clk);
        btn_in = 1'b1;
        repeat (40) @(posedge clk);//press correctly
        repeat (60) @(posedge clk);//keep press
        btn_in = 1'b0;
        repeat (30) @(posedge clk);//give it ip
        btn_in = 1'b1;
        repeat (40) @(posedge clk);//press one more time
        $finish;
    end 
endmodule
