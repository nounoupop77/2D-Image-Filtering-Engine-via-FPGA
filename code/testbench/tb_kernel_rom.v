`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_kernel_rom
// Description: Verifies all supported convolution kernels and the default case
//////////////////////////////////////////////////////////////////////////////////

module tb_kernel_rom;

    reg  [2:0]             kernel_index;
    wire signed [7:0]      k0, k1, k2, k3, k4, k5, k6, k7, k8;

    kernel_rom dut (
        .kernel_index (kernel_index),
        .k0(k0), .k1(k1), .k2(k2),
        .k3(k3), .k4(k4), .k5(k5),
        .k6(k6), .k7(k7), .k8(k8)
    );

    // Helper task to print a kernel
    task print_kernel;
        input [2:0] idx;
        begin
            $display("Kernel index = %b (%0d)", idx, idx);
            $display("  [%4d %4d %4d]", k0, k1, k2);
            $display("  [%4d %4d %4d]", k3, k4, k5);
            $display("  [%4d %4d %4d]", k6, k7, k8);
            $display("");
        end
    endtask

    initial begin
        $display("=== tb_kernel_rom start ===");

        // Sobel-X (001)
        kernel_index = 3'b001;
        #1;
        print_kernel(kernel_index);
        if (k0==-1 && k1==0 && k2==1 && k3==-2 && k4==0 && k5==2 && k6==-1 && k7==0 && k8==1)
            $display("PASS: Sobel-X");
        else
            $display("FAIL: Sobel-X");

        // Sobel-Y (010)
        kernel_index = 3'b010;
        #1;
        print_kernel(kernel_index);
        if (k0==-1 && k1==-2 && k2==-1 && k3==0 && k4==0 && k5==0 && k6==1 && k7==2 && k8==1)
            $display("PASS: Sobel-Y");
        else
            $display("FAIL: Sobel-Y");

        // Gaussian (011)
        kernel_index = 3'b011;
        #1;
        print_kernel(kernel_index);
        if (k0==1 && k1==2 && k2==1 && k3==2 && k4==4 && k5==2 && k6==1 && k7==2 && k8==1)
            $display("PASS: Gaussian");
        else
            $display("FAIL: Gaussian");

        // Sharpen (100)
        kernel_index = 3'b100;
        #1;
        print_kernel(kernel_index);
        if (k0==0 && k1==-1 && k2==0 && k3==-1 && k4==5 && k5==-1 && k6==0 && k7==-1 && k8==0)
            $display("PASS: Sharpen");
        else
            $display("FAIL: Sharpen");

        // Emboss (101)
        kernel_index = 3'b101;
        #1;
        print_kernel(kernel_index);
        if (k0==-2 && k1==-1 && k2==0 && k3==-1 && k4==1 && k5==1 && k6==0 && k7==1 && k8==2)
            $display("PASS: Emboss");
        else
            $display("FAIL: Emboss");

        // Default / unused (000, 110, 111)
        kernel_index = 3'b000;
        #1;
        print_kernel(kernel_index);
        if (k0==0 && k1==0 && k2==0 && k3==0 && k4==0 && k5==0 && k6==0 && k7==0 && k8==0)
            $display("PASS: Default (all zero)");
        else
            $display("FAIL: Default");

        $display("=== tb_kernel_rom finished ===");
        $finish;
    end

    initial begin
        $dumpfile("tb_kernel_rom.vcd");
        $dumpvars(0, tb_kernel_rom);
    end

endmodule
