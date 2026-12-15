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
    parameter DEBOUNCE_LIMIT = 100000000)(                 // frequency = 100M Hz, clock cycle = 10 ns, 10 ms is an empirical value for a button, there are 0.01*100M = 1000000 beat 
    input wire  clk,
    input wire  btn_in,                             // initial asynchronous signal
    output reg  btn_pulse,                          // clean 1-cycle pulse on rising edge
    output wire btn_clean                           // clean stable level
    );
    
    // Register
    reg sync1 = 1'b0;                               // the initial value for the last beat 
    reg sync2 = 1'b0;                               // the sync1 value for the last beat 
    reg stable = 1'b0;                              // current state
    reg pre_stable = 1'b0;                          // current state for the last beat 
    reg [19:0] count = 20'd0;
    initial btn_pulse = 1'b0; 
    
    // Stage 1: 2-FF synchronizer (protects against metastability)
    always @(posedge clk) begin
        sync1 <= btn_in;
        sync2 <= sync1;
    end
    
    // Stage 2: Debounce counter
    // Only accept a new level after it has been stable for DEBOUNCE_LIMIT clock cycles (~10 ms)
    always @(posedge clk) begin
        if (sync2 != stable) begin                  // btn_in change: always or continous
            // Signal is different from the currently accepted stable value
            count <= count + 20'd1; 
            if (count == DEBOUNCE_LIMIT) begin      // out the range of 10 ms --> continous
                stable <=sync2;                     // accept the new level
                count <= 20'd0; end                 
        end
        else begin 
            count <= 20'd0; end                     // still the same -> keep counter cleared
    end

    assign btn_clean = stable;
    
    // Stage 3: Rising-edge detector -> one-cycle pulse
    always @(posedge clk) begin
        pre_stable <= stable;
        // Pulse is generated only on the 0->1 transition of the stable signal
        btn_pulse <= (stable == 1'b1)&&(pre_stable == 1'b0);
    end
    
endmodule
