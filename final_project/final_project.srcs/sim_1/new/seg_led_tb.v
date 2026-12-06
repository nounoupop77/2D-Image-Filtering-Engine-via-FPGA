`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/06 19:34:55
// Design Name: 
// Module Name: seg_led_tb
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


module seg_led_tb;
    reg [2:0] kernel_index;
    wire [6:0] seg;
    wire [3:0] an;
    wire [4:0] led;

    seg_led dut (.clk(1'b0), .kernel_index(kernel_index), .busy(1'b0), .done(1'b0), .seg(seg), .an(an), .led(led));

    always @(kernel_index)
        $display("%0t ns: index=%0d, seg=%b, an=%b", $time, kernel_index, seg, an);

    initial begin
        kernel_index = 3'b000; #100;
        kernel_index = 3'b001; #100;
        kernel_index = 3'b010; #100;
        kernel_index = 3'b011; #100;
        kernel_index = 3'b100; #100;
        kernel_index = 3'b101; #100;
        kernel_index = 3'b111; #100;
        $finish;
    end

endmodule
