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
    input wire clk, // 100 MHz
    input wire btnC, // Start button for processing
    input wire btnU, // Reset button (optional)
    
    // Switches
    input wire [4:0] sw, // Kernel selection (SW[2:0]) + display mode selection (SW[4:3])
    
    // VGA
    output wire [3:0] vgaRed, // 4-bit color signals to VGA connector
    output wire [3:0] vgaGreen,
    output wire [3:0] vgaBlue,
    output wire hsync, // Horizaontal sync
    output wire vsync, // Vertical sunc
    
    // 7-segment
    output wire [6:0] seg, // Display segments
    output wire [3:0] an, // Digit select (anode)
    
    // LEDs
    output wire [4:0] led //FSM state, status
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
        .btn_in (btnU),
        .btn_clean (reset_clean),
        .btn_pulse (reset_pulse)
    );
    
    reg [2:0] kernel_reg = 3'd1;    // reset value: 001 = Sobel-X, instead of sw
    
    // Kernel ROM
    wire signed [7:0] k0,k1,k2,k3,k4,k5,k6,k7,k8;

    kernel_rom u_kernel (
        .kernel_index (kernel_reg),
        .k0(k0), .k1(k1), .k2(k2),
        .k3(k3), .k4(k4), .k5(k5),
        .k6(k6), .k7(k7), .k8(k8)
    );
    
    wire we_filt;
    wire [14:0] addr_src_a, addr_filt_a;
    wire [7:0] din_filt;
    wire [7:0] dout_src_a, dout_filt_a;
    wire [14:0] addr_src_b, addr_filt_b;
    wire [7:0] dout_src_b, dout_filt_b;

    frame_buffer #(.INIT_FILE("image.mem")) u_src_buf (
        .clk (clk),
        .a (1'b0),   .addr_a (addr_src_a), .in_a (8'h00), .out_a (dout_src_a),
        .b (1'b0),   .addr_b (addr_src_b), .in_b (8'h00), .out_b (dout_src_b)
    );
    
    frame_buffer #(.INIT_FILE("NONE")) u_filt_buf (
        .clk (clk),
        .a (we_filt), .addr_a (addr_filt_a), .in_a (din_filt), .out_a (dout_filt_a),
        .b (1'b0),    .addr_b (addr_filt_b), .in_b (8'h00), .out_b (dout_filt_b)
    );
    
    // Line Buffer + Convolution Engine
    wire lb_enable;
    wire [7:0] lb_pixel_in;
    wire [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22;
    wire window_valid;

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

    wire [7:0] conv_out;
    wire conv_valid;

    conv_engine u_conv (
        .clk (clk),
        .enable (window_valid),
        .p00 (p00), .p01 (p01), .p02 (p02),
        .p10 (p10), .p11 (p11), .p12 (p12),
        .p20 (p20), .p21 (p21), .p22 (p22),
        .k00(k0),  .k01(k1),  .k02(k2),
        .k10(k3),  .k11(k4),  .k12(k5),
        .k20(k6),  .k21(k7),  .k22(k8),
        .kernel_sel(kernel_reg),
        .pixel_out (conv_out),
        .out_valid (conv_valid)
    );
    
    // Main Control FSM
    localparam IDLE = 4'd0;
    localparam PROCESS = 4'd1;
    localparam DONE = 4'd2;
    
    reg [3:0] state = IDLE;
    reg [14:0] pixel_cnt = 0;                           // 0-19199
    reg busy = 0;
    reg done = 0;
    wire in_frame = (state == PROCESS);
    //reg [14:0] waddr = 15'd161;
    
//    // Address generation for processing
//    assign lb_enable = (state == PROCESS) && (pixel_cnt != 15'd0);
//    assign lb_pixel_in = dout_src_a;
    
//    assign addr_src_a = pixel_cnt;
    
//    assign we_filt = conv_valid;
//    //assign addr_filt_a = (pixel_cnt >= 15'd322) ? (pixel_cnt - 15'd322) : 15'd0;         // Delay compensation (#322 have to be measured and changed)??
//    //assign addr_filt_a = waddr;
//    assign din_filt = conv_out;
    
//    reg [14:0] a1, a2, a3, a4, a5, a6;
//    always @(posedge clk) begin
//        a1 <= addr_src_a;
//        a2 <= a1;
//        a3 <= a2;
//        a4 <= a3;
//        a5 <= a4;
//        a6 <= a5;
//    end
//    assign addr_filt_a = a6 - 15'd161;  

    // Address generation & Write control (updated part)
    reg [14:0] write_addr  = 0;
    reg        writing     = 0;
    
    assign lb_enable   = (state == PROCESS);
    assign lb_pixel_in = dout_src_a;
    assign addr_src_a  = pixel_cnt;
    
    assign we_filt     = conv_valid && writing;
    assign addr_filt_a = write_addr;
    assign din_filt    = conv_out;
    
    // Write address control
    always @(posedge clk) begin
        if (reset_pulse || start_pulse) begin
            write_addr <= 0;
            writing    <= 0;
        end
        else if (conv_valid) begin
            if (!writing) begin
                // First valid pixel: enable writing and stay at address 0
                writing    <= 1;
                write_addr <= 0;
            end
            else if (write_addr < 15'd19199) begin
                write_addr <= write_addr + 1;
            end
        end
    end
    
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
                        kernel_reg <= sw[2:0];
                    end
                end
                
                PROCESS: begin
                    if (pixel_cnt == 15'd19199) begin //run 19200 pix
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
        .disp_mode (sw[4:3]),                 // side-by-side
        .vga_r (vgaRed),
        .vga_g (vgaGreen),
        .vga_b (vgaBlue),
        .hsync (hsync),
        .vsync (vsync)
    );
    
    // 7-segment + LEDs
    seg_led u_segled (
        .clk (clk),
        .kernel_index(kernel_reg),
        .busy (busy),
        .done (done),
        //.fsm_state (state),
        .seg (seg),
        .an (an),
        .led (led[4:0])
    );
    
endmodule

