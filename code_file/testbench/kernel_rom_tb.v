`timescale 1ns / 1ps
module kernel_rom_tb;
    // 1) 刺激訊號用 reg(由 tb 主動驅動),被測輸出用 wire(等電路餵給你)
    reg [2:0] kernel_index;
    wire signed [7:0] k0, k1, k2, k3, k4, k5, k6, k7, k8;
    integer errors;      // 錯誤計數器
    integer i;           // 迴圈變數

    // 2) 例化被測模組(DUT):port 名對 port 名接上
    kernel_rom dut(.kernel_index(kernel_index), .k0(k0), .k1(k1), .k2(k2), .k3(k3), .k4(k4), .k5(k5), .k6(k6), .k7(k7), .k8(k8));

    // 3) 期望值(tb 自己的心裡有數)
    reg signed [7:0] e_k0, e_k1, e_k2, e_k3, e_k4, e_k5, e_k6, e_k7, e_k8;

    initial begin
        errors = 0;
        // 4) 遍歷所有輸入組合(組合邏輯,窮舉是可能的)
        for (i = 0; i < 8; i = i + 1) begin
            kernel_index = i[2:0];
            #1;   // 等 1 ns 讓組合邏輯穩定(無時鐘設計用小延遲代替「等一拍」)

            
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