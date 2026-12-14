`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: frame_buffer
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


module frame_buffer #(parameter INIT_FILE = "NONE")(
    input wire clk,
    input  wire a, //open port a to write or not
    input  wire [14:0] addr_a,
    input  wire [7:0] in_a,
    output reg [7:0] out_a,
    input  wire b, //open port b to write or not
    input  wire [14:0] addr_b,
    input  wire [7:0] in_b,
    output reg [7:0] out_b
);

    (* ram_style = "block" *)
    reg [7:0] mem [0:19199]; //a picture with size of 160*120 includes 19200 bits
    
    always @(posedge clk) begin
        if (a) mem[addr_a] <= in_a;
        out_a <= mem[addr_a]; end

    always @(posedge clk) begin
        if (b) mem[addr_b] <= in_b;
        out_b <= mem[addr_b]; end

    initial begin
        if (INIT_FILE != "NONE")
            $readmemh(INIT_FILE, mem); //read memory in hex
    end
endmodule
