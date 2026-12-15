`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 03:56:49
// Design Name: 
// Module Name: vga_controller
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


module vga_controller(
    input wire clk,                 // 100 MHz (will generate 25 MHz pixel clock inside)
    input wire rst,
    
    output reg [14:0] src_addr,     // Address sent to original frame buffer
    input wire [7:0]  src_data,     // Pixel data from original buffer
    output reg [14:0] filt_addr,    // Address sent to filtered frame buffer
    input wire [7:0]  filt_data,    // Pixel data from filtered buffer
    
    // Display control
    input wire [1:0] disp_mode,     // 00: original only, 01: filtered only, 10: side-by-side
    
    // VGA outputs
    output reg [3:0] vga_r,
    output reg [3:0] vga_g, 
    output reg [3:0] vga_b,
    output reg       hsync,
    output reg       vsync
    );
    
    // 1. Generate 25 MHz pixel clock
    reg [1:0] clk_div = 0;
    always @(posedge clk) begin
        if (rst)
            clk_div <= 0;
        else
            clk_div <= clk_div + 1;
    end
    wire pix_clk = &clk_div;            // 2'b11: one enable pulse every 4 clks = 25 MHz
    
    // 2. VGA timing (640x480 @ 60 Hz)
    localparam H_VISIBLE = 640;
    localparam H_FRONT = 16;
    localparam H_SYNC = 96;
    localparam H_BACK = 48;
    localparam H_TOTAL = 800;
    
    localparam V_VISIBLE = 480;
    localparam V_FRONT = 10;
    localparam V_SYNC = 2;
    localparam V_BACK = 33;
    localparam V_TOTAL = 525;
    
    reg [9:0] h_cnt = 0;                            // hirizontal counter (0-799)
    reg [9:0] v_cnt = 0;                            // vertical counter (0-524)
    
    always @(posedge clk) begin
        if (rst) begin
            h_cnt <= 0;                             
            v_cnt <= 0;
        end else if (pix_clk) begin
            if (h_cnt == H_TOTAL - 1) begin
                h_cnt <= 0;
                if (v_cnt == V_TOTAL - 1)
                    v_cnt <= 0;
                else
                    v_cnt <= v_cnt + 1;
            end else begin
                h_cnt <= h_cnt + 1;
            end
        end
    end
    
    // Active video region (inside the visible 640x480 area)
    wire h_active = (h_cnt < H_VISIBLE);
    wire v_active = (v_cnt < V_VISIBLE);
    wire active = h_active & v_active;
    
    // Sync signals (active low)
    always @(posedge clk) begin
        if (pix_clk) begin
            hsync <= ~((h_cnt >= H_VISIBLE + H_FRONT) && (h_cnt < H_VISIBLE + H_FRONT + H_SYNC));
            vsync <= ~((v_cnt >= V_VISIBLE + V_FRONT) && (v_cnt < V_VISIBLE + V_FRONT + V_SYNC));
        end
    end
    
    // 3. Image scaling & Address generation
    // Scale 160x120 -> 320x240 and place two images side-by-side
    wire [9:0] x = h_cnt;
    wire [9:0] y = v_cnt;
    
    // Which half of the screen?
    wire left_half = (x < 320);
    wire right_half = (x>= 320);
    
    // Scaled coordinates inside one 320x240 region
    wire [8:0] local_x = left_half ? x[8:0] : (x - 320);
    wire [8:0] local_y = y[8:0];                                    // Only use top 240 lines
    
    // Map to 160x120 original coordinates (scale / 2)
    wire [7:0] img_x = local_x[8:1];                                // 0-159
    wire [6:0] img_y = local_y[8:1];                                // 0-119
    
    wire in_image = (y < 240) && (img_x < 160) && (img_y < 120);
    
    // Linear address = y * 160 + x
    wire [14:0] pixel_addr = img_y * 15'd160 + img_x;
    
    // Send addresses to the two frame buffers
    always @(posedge clk) begin
        if (pix_clk) begin
            src_addr <= pixel_addr;
            filt_addr <= pixel_addr;
        end
    end
    
    // Pixel output
    reg [7:0] pixel;
    
    // 4. Select which pixel to display according to mode selection
    always @(posedge clk) begin
        if (pix_clk) begin
            if (!active || !in_image) begin
                pixel <= 8'd0;                      // Black border
            end else begin
                case (disp_mode)
                    2'b00: pixel <= left_half ? src_data  : filt_data;  // origianl pic and result
                    2'b01: pixel <= src_data;                           // whole original
                    2'b10: pixel <= filt_data;                          // whole result
                    default: pixel <= 8'd0;                             // all black
                endcase
            end
        end
    end
    
    // 5. Convert 8-bit grayscale to 4-bit RGB
    always @(posedge clk) begin
        if (pix_clk) begin
            if (active) begin
                vga_r <= pixel[7:4];
                vga_g <= pixel[7:4];
                vga_b <= pixel[7:4];
            end else begin
                vga_r <= 4'd0;
                vga_g <= 4'd0;
                vga_b <= 4'd0;
            end
        end
    end
    
endmodule
