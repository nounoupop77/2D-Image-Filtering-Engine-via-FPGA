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
    // Port A
    input  wire a,                      // write enable for port A (open port a or not)
    input  wire [14:0] addr_a,          // address (0 - 19199)
    input  wire [7:0] in_a,             // data to write
    output reg [7:0] out_a,             // data read (1-cycle latency)
    // Port B
    input  wire b,                      // write enable for port B (open port b or not)
    input  wire [14:0] addr_b,      
    input  wire [7:0] in_b,
    output reg [7:0] out_b
);

    // 19200 locations * 8 bits (160x120)
    (* ram_style = "block" *)
    reg [7:0] mem [0:19199];            // a picture with size of 160*120 includes 19200 bits
    
    // Port A: wirte-first behaviour
    always @(posedge clk) begin
        if (a) mem[addr_a] <= in_a;
        out_a <= mem[addr_a]; end       // read always happens

    // Port B: identical behaviour
    always @(posedge clk) begin
        if (b) mem[addr_b] <= in_b;
        out_b <= mem[addr_b]; end

    initial begin
        if (INIT_FILE != "NONE")
            $readmemh(INIT_FILE, mem); //read memory in hex
    end
endmodule
