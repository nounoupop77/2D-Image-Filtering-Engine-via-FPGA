`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/05 21:40:39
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
    
    integer errors;
    integer pulse_count;
    integer i;
    
    debounce #(.DEBOUNCE_LIMIT(20))dut(.clk(clk), .btn_in(btn_in), .btn_clean(btn_clean), .btn_pulse(btn_pulse));
    
    always #5 clk = ~clk;
    
    always @(posedge clk)
        if (btn_pulse === 1'b1) //all cases
            pulse_count = pulse_count + 1;
    initial begin
        errors = 0;
        pulse_count = 0;
        
        //nothing happen
        repeat (5) @(posedge clk);
        if (pulse_count !== 0) begin
            errors = errors + 1; end
        if (btn_clean !== 1'b0) begin
            errors = errors + 1; end
            
        //press shortly
        btn_in = 1'b1;
        repeat (5) @(posedge clk);  
        btn_in = 1'b0;
        repeat (40) @(posedge clk);  
        if (pulse_count !== 0) begin
            errors = errors + 1; end
        if (btn_clean !== 1'b0) begin
            errors = errors + 1; end
        
        //right press    
        btn_in = 1'b1;
        repeat (40) @(posedge clk);
        if (pulse_count !== 1) begin
            errors = errors + 1; end
        if (btn_clean !== 1'b1) begin
            errors = errors + 1; end
        
        //continuous press    
        repeat (60) @(posedge clk);  
        if (pulse_count !== 1) begin
            errors = errors + 1; end
        if (btn_clean !== 1'b1) begin
            errors = errors + 1; end               

        //give up then press
        btn_in = 1'b0;
        repeat (30) @(posedge clk);
        if (btn_clean !== 1'b0) begin
            errors = errors + 1; end

        btn_in = 1'b1;
        repeat (40) @(posedge clk);
        if (pulse_count !== 2) begin
            errors = errors + 1; end
            
        if (errors == 0) $display("=== ALL CASES PASS ===");
        else             $display("=== %0d CASE(S) FAILED ===", errors);
        $finish;
    end
endmodule
