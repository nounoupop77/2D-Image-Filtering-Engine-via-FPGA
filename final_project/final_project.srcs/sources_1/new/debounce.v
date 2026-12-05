`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: debounce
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


module debounce #(
    parameter DEBOUNCE_LIMIT = 1000000)( //frequency=100M Hz, clock cycle = 10 ns, 10 ms is an empirical value for a button, there are 0.01*100M = 1000000 beat 
    input wire clk,
    input wire btn_in,
    output wire btn_pulse,
    output reg btn_clean
    );
endmodule
