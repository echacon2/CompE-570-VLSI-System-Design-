`timescale 1ns / 1ps

module quadratic #(parameter WLx = 4, WLparam = 4,
                   WL_mul1 = WLx + WLparam,
                   WL_add = WL_mul1 + 1,
                   WL_mul2 = WL_add + WLparam,
                   WLy = WL_mul2 + 1,
                   parameter signed [WLparam - 1: 0] a = -3,
                   parameter signed [WLparam - 1: 0] b = -8,
                   parameter signed [WLparam - 1: 0] c = 7)
                   (input CLK,
                    input signed [WLx - 1: 0] X, 
                    output reg signed [WLy - 1: 0] Y);
                    
       reg signed [WLx -1 : 0] Xq1, Xq2, Xq3;
       reg signed [WL_mul1 - 1: 0] mulR1;
       reg signed [WL_mul1 - 1: 0] mulR2;
       reg signed [WL_add - 1: 0] addR;
       reg signed [WL_mul2 - 1 : 0] mulR3;
       reg signed [WL_mul2 - 1 : 0] mulR4;
       
       always @(posedge CLK) begin
       Xq1 <= X; 
       mulR1 <= X * a;
       Xq2 <= Xq1; 
       mulR2 <= mulR1;
       addR <= mulR2 + b;
       Xq3 <= Xq2;
       mulR3 <= addR * Xq3;
       mulR4 <= mulR3;
       Y <= mulR4 + c;
       
       end
endmodule
