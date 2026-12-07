`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:28:00
// Design Name: 
// Module Name: top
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


module top(
    // Clock & Reset
    input wire clk,                 // 100 MHz
    input wire btnC,                // Start button for processing
    input wire btnR,                // Reset button (optional)
    
    // Switches
    input wire [2:0] sw,            // Kernel selection (SW[2:0])
    
    // VGA
    output wire [3:0] vgaRed,       // 4-bit color signals to VGA connector
    output wire [3:0] vgaGreen,
    output wire [3:0] vgaBlue,
    output wire       hsync,        // Horizaontal sync
    output wire       vsync,        // Vertical sunc
    
    // 7-segment
    output wire [6:0] seg,          // Display segments
    output wire [3:0] an,           // Digit select (anode)
    
    // LEDs
    output wire [15:0] led
    );
    
    // Debounce
    wire start_pulse, reset_pulse;
    wire start_clean, reset_clean;
    
    debounce u_db_start (
        .clk (clk),
        .btn_in (btnC),
        .btn_pulse (start_pulse),
        .btn_clean (start_clean)
    );
    
    debounce u_db_reset (
        .clk (clk),
        .btn_in (btnR),
        .btn_clean (reset_clean),
        .btn_pulse (reset_pulse)
    );
    
    // Kernel ROM
    wire signed [7:0] k00, k01, k02, k10, k11, k12, k20, k21, k22;

    kernel_rom u_kernel (
        .kernel_sel (sw),
        .k00 (k00), .k01 (k01), .k02 (k02),
        .k10 (k10), .k11 (k11), .k12 (k12),
        .k20 (k20), .k21 (k21), .k22 (k22)
    );
    
    // Frame Buffers (Source + Filtered)
    wire        we_src, we_filt;
    wire [14:0] addr_src_a, addr_filt_a;
    wire [7:0]  din_src, din_filt;
    wire [7:0]  dout_src_a, dout_filt_a;

    wire [14:0] addr_src_b, addr_filt_b;
    wire [7:0]  dout_src_b, dout_filt_b;

    frame_buffer u_src_buf (
        .clk (clk),
        .we_a (we_src),
        .addr_a (addr_src_a),
        .din_a (din_src),
        .dout_a (dout_src_a),
        .addr_b (addr_src_b),
        .dout_b (dout_src_b)
    );

    frame_buffer u_filt_buf (
        .clk (clk),
        .we_a (we_filt),
        .addr_a (addr_filt_a),
        .din_a (din_filt),
        .dout_a (dout_filt_a),
        .addr_b (addr_filt_b),
        .dout_b (dout_filt_b)
    );
    
    // Line Buffer + Convolution Engine
    wire        lb_enable;
    wire [7:0]  lb_pixel_in;
    wire [7:0]  p00,p01,p02,p10,p11,p12,p20,p21,p22;
    wire        window_valid;

    line_buffer u_linebuf (
        .clk (clk),
        .rst (reset_pulse),
        .enable (lb_enable),
        .pixel_in (lb_pixel_in),
        .p00 (p00), .p01 (p01), .p02 (p02),
        .p10 (p10), .p11 (p11), .p12 (p12),
        .p20 (p20), .p21 (p21), .p22 (p22),
        .window_valid (window_valid)
    );

    wire [7:0]  conv_out;
    wire        conv_valid;

    conv_engine u_conv (
        .clk (clk),
        .enable (window_valid),
        .p00 (p00), .p01 (p01), .p02 (p02),
        .p10 (p10), .p11 (p11), .p12 (p12),
        .p20 (p20), .p21 (p21), .p22 (p22),
        .k00 (k00), .k01 (k01), .k02 (k02),
        .k10 (k10), .k11 (k11), .k12 (k12),
        .k20 (k20), .k21 (k21), .k22 (k22),
        .kernel_sel (sw),
        .pixel_out (conv_out),
        .out_valid (conv_valid)
    );
    
    // Main Control FSM
    localparam IDLE = 4'd0;
    localparam PROCESS = 4'd1;
    localparam DONE = 4'd2;
    
    reg [3:0] state = IDLE;
    reg [14:0] pixel_cnt = 0;                           // 0-19199
    reg        busy = 0;
    reg        done = 0;
    
    // Address generation for processing
    assign lb_enable = (state == PROCESS);
    assign lb_pixel_in = dout_src_a;
    
    assign we_src = 1'b0;                               // Source is read-only during processing
    assign addr_src_a = pixel_cnt;
    assign din_src = 8'd0;
    
    assign we_filt = conv_valid;
    assign addr_filt_a = (pixel_cnt >= 15'd322) ? (pixel_cnt - 15'd322) : 15'd0;         // Delay compensation (#322 have to be measured and changed)
    assign din_filt = conv_out;
    
    always @(posedge clk) begin
        if (reset_pulse) begin
            state <= IDLE;
            pixel_cnt <= 0;
            busy <= 0;
            done <= 0;
        end else begin
            case (state)
                IDLE: begin
                    busy <= 0;
                    if (start_pulse) begin
                        state <= PROCESS;
                        pixel_cnt <= 0;
                        busy <= 1;
                        done <= 0;
                    end
                end
                
                PROCESS: begin
                    if (pixel_cnt == 15'd19199) begin
                        state <= DONE;
                        busy <= 0;
                        done <= 1;
                    end else begin
                        pixel_cnt <= pixel_cnt + 1;
                    end
                end
                
                DONE: begin
                    if (start_pulse || reset_pulse) begin
                        state <= IDLE;
                        done <= 0;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end
    
    // VGA Controller
    vga_controller u_vga (
        .clk (clk),
        .rst (reset_pulse),
        .src_addr (addr_src_b),
        .src_data (dout_src_b),
        .filt_addr (addr_filt_b),
        .filt_data (dout_filt_b),
        .disp_mode (2'b00),                 // side-by-side
        .vga_r (vgaRed),
        .vga_g (vgaGreen),
        .vga_b (vgaBlue),
        .hsync (hsync),
        .vsync (vsync)
    );
    
    // 7-segment + LEDs
    seg_led u_segled (
        .clk (clk),
        .kernel_sel (sw),
        .busy (busy),
        .done (done),
        .fsm_state (state),
        .seg (seg),
        .an (an),
        .led (led)
    );
    
endmodule
