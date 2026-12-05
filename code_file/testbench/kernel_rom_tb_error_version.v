`timescale 1ns / 1ps
module kernel_rom_tb;
    // signel: reg, output: wire
    reg [2:0] kernel_index;
    wire signed [7:0] k0, k1, k2, k3, k4, k5, k6, k7, k8;
    integer errors;
    integer i;

    // dut: .port(port)
    kernel_rom dut(.kernel_index(kernel_index), .k0(k0), .k1(k1), .k2(k2), .k3(k3), .k4(k4), .k5(k5), .k6(k6), .k7(k7), .k8(k8));

    // expect value
    reg signed [7:0] e_k0, e_k1, e_k2, e_k3, e_k4, e_k5, e_k6, e_k7, e_k8;

    initial begin
        errors = 0;
        for (i = 0; i < 8; i = i + 1) begin
            kernel_index = i[2:0];
            #1;   // for stable

            
            case (i)
                0: begin
                    e_k0 = -1;
                    e_k1 = 0;
                    e_k2 = 1;
                    e_k3 = -2;
                    e_k4 = 0;
                    e_k5 = 2;
                    e_k6 = -1;
                    e_k7 = 0;
                    e_k8 = 1;  end
                1: begin
                    e_k0 = -1;
                    e_k1 = -2;
                    e_k2 = -1;
                    e_k3 = 0;
                    e_k4 = 0;
                    e_k5 = 0;
                    e_k6 = 1;
                    e_k7 = 2;
                    e_k8 = 1; end
                2: begin                 
                    e_k0 = 1;
                    e_k1 = 2;
                    e_k2 = 1;
                    e_k3 = 2;
                    e_k4 = 4;
                    e_k5 = 2;
                    e_k6 = 1;
                    e_k7 = 2;
                    e_k8 = 1; end
                3: begin
                    e_k0 = 0;
                    e_k1 = -1;
                    e_k2 = 0;
                    e_k3 = -1;
                    e_k4 = 5;
                    e_k5 = -1;
                    e_k6 = 0;
                    e_k7 = -1;
                    e_k8 = 0; end
                4: begin
                    e_k0 = -2;
                    e_k1 = -1;
                    e_k2 = 0;
                    e_k3 = -1;
                    e_k4 = 1;
                    e_k5 = 1;
                    e_k6 = 0;
                    e_k7 = 1;
                    e_k8 = 2; end
                default: begin
                    e_k0 = 0;
                    e_k1 = 0;
                    e_k2 = 0;
                    e_k3 = 0;
                    e_k4 = 0;
                    e_k5 = 0;
                    e_k6 = 0;
                    e_k7 = 0;
                    e_k8 = 0; end
            endcase

            
            if (k0 !== e_k0 || k1 !== e_k1 || k2 !== e_k2|| k3 !== e_k3|| k4 !== e_k4|| k5 !== e_k5|| k6 !== e_k6|| k7 !== e_k7|| k8 !== e_k8) begin
                errors = errors + 1;
                $display("FAIL: kernel_index=%0d  k0=%0d (exp %0d)  k1=%0d (exp %0d)  k2=%0d (exp %0d)  k3=%0d (exp %0d)  k4=%0d (exp %0d)  k5=%0d (exp %0d)  k6=%0d (exp %0d)  k7=%0d (exp %0d)  k8=%0d (exp %0d)",
                         i, k0, e_k0, k1, e_k1, k2, e_k2, k3, e_k3, k4, e_k4, k5, e_k5, k6, e_k6, k7, e_k7, k8, e_k8);
            end
        end

        
        if (errors == 0) $display("=== ALL %0d CASES PASS ===", 8);
        else             $display("=== %0d CASE(S) FAILED ===", errors);
        $finish;
    end
endmodule