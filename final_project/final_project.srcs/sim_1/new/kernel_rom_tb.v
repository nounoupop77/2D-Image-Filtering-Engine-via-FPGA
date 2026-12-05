`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/01 19:25:34
// Design Name: 
// Module Name: kernel_rom_tb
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
module kernel_rom_tb;
    reg  [2:0] kernel_index;
    wire signed [7:0] k0, k1, k2, k3, k4, k5, k6, k7, k8;

    kernel_rom dut (.kernel_index(kernel_index), .k0(k0), .k1(k1), .k2(k2), .k3(k3), .k4(k4), .k5(k5), .k6(k6), .k7(k7), .k8(k8));

    always @(kernel_index)
        $display("%0t ns : index=%0d  k = %4d %4d %4d / %4d %4d %4d / %4d %4d %4d", $time, kernel_index, k0, k1, k2, k3, k4, k5, k6, k7, k8);

    initial begin
        kernel_index = 3'b000; #100;   // Sobel-X
        kernel_index = 3'b001; #100;   // Sobel-Y
        kernel_index = 3'b010; #100;   // Gaussian
        kernel_index = 3'b011; #100;   // Sharpen
        kernel_index = 3'b100; #100;   // Emboss
        kernel_index = 3'b101; #100;   // nothing
        kernel_index = 3'b110; #100;
        kernel_index = 3'b111; #100;
        $finish;
    end
endmodule