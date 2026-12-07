`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: seg_led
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


module seg_led(
    input wire       clk,
    input wire [2:0] kernel_sel,
    input wire       busy,                  // High when filter is processing a frame
    input wire       done,                  // High when processing is finished
    input wire [3:0] fsm_state,             // Current state of main FSM (for debug)
    
    output reg [6:0]  seg,                  // Segment pattern for active sigit
    output reg [3:0]  an,                   // Current digit which is turned on
    output reg [15:0] led
    );
    
    // 7-segment patterns (active low for Basys3)
    function [6:0] digit_to_seg;
        input [3:0] d;
        begin
            case (d)
                4'd0: digit_to_seg = 7'b1000000;   // 0
                4'd1: digit_to_seg = 7'b1111001;   // 1
                4'd2: digit_to_seg = 7'b0100100;   // 2
                4'd3: digit_to_seg = 7'b0110000;   // 3
                4'd4: digit_to_seg = 7'b0011001;   // 4
                4'd5: digit_to_seg = 7'b0010010;   // 5
                4'd6: digit_to_seg = 7'b0000010;   // 6
                4'd7: digit_to_seg = 7'b1111000;   // 7
                4'd8: digit_to_seg = 7'b0000000;   // 8
                4'd9: digit_to_seg = 7'b0010000;   // 9
                default: digit_to_seg = 7'b1111111;   // Blank
            endcase
        end
    endfunction
    
    // Simple refresh counter for multiplexing
    reg [16:0] refresh_counter = 0;
    reg [1:0]  digit_select = 0;
    
    always @(posedge clk) begin
        refresh_counter <= refresh_counter + 1;
        if (refresh_counter == 0)
            digit_select <= digit_select + 1;
    end
    
    // Display kernel number on the rightmost digit
    always @(*) begin
        case (digit_select)
            2'd0: begin
                an = 4'b1110;               // Rightmost digit
                seg = digit_to_seg({1'b0, kernel_sel});
            end
            2'd1: begin
                an = 4'b1101;
                seg = 7'b1111111;           // Blank for now
            end
            2'd3: begin
                an = 4'b1011;
                seg = 7'b1111111;
            end
            default: begin
                an = 4'b0111;
                seg = 7'b1111111;
            end
        endcase
    end
    
    // LED status
    always @(*) begin
        led = 16'b0;
        led[2:0] = kernel_sel;             // Show selected kernel
        led[4] = busy;                     // Processing
        led[5] = done;                     // Finished
        led[11:8] = fsm_state;             // Current FSM state (debug)
    end
        
endmodule
