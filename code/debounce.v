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


module debounce(
    input wire clk,
    input wire btn_in,              // Raw button
    output reg btn_pulse,           // Single-cycle pulse on rising edge
    output reg btn_clean            // Debounced level
    );
    
    // 2-FF synchronizer
    reg btn_sync1, btn_sync2;
    always @(posedge clk) begin
        btn_sync1 <= btn_in;
        btn_sync2 <= btn_sync1;
    end
    
    // Debounce counter (~10 ms at 100 MHz)
    reg [19:0] counter = 0;
    reg        btn_state = 0;
    
    localparam DEBOUNCE_MAX = 20'd1_000_000;        // 10 ms
    
    always @(posedge clk) begin
        if (btn_sync2 != btn_state) begin
            counter <= counter + 1;
            if (counter >= DEBOUNCE_MAX) begin
                btn_state <= btn_sync2;
                counter <= 0;
            end
        end else begin
            counter <= 0;
        end
    end
    
    // Outputs
    always @(posedge clk) begin
        btn_clean <= btn_state;
        btn_pulse <= (btn_state && !btn_clean);         // Rising edge pulse
    end
    
endmodule
