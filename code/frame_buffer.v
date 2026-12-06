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


module frame_buffer(
    input wire clk,
    
    // Port A - used by filter (read original pixels + write filtered pixels)
    input wire        we_a,                 // Write enable
    input wire [14:0] addr_a,               // 160x120 = 15 bits address for Poart A
    input wire [7:0]  din_a,                // 8-bit data write into Port A
    output reg [7:0]  dout_a,               // 8-bit data read from Port A
    
    // Port B - used by VGA (read only for continuous display)
    input wire [14:0] addr_b,               // Address for Port B
    output reg [7:0]  dout_b                // Data read from Port B
    );
    
    // 160x120 = 19200 bytes
    (* ram_style = "block" *) reg [7:0] mem [0:19199];
    
    // Port A
    always @(posedge clk) begin
        if (we_a) begin
            mem[addr_a] <= din_a;
        end
        dout_a <= mem[addr_a];
    end
    
    // Port B (read only)
    always @(posedge clk) begin
        dout_b <= mem[addr_b];
    end
    
endmodule
