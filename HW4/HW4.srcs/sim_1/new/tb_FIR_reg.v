`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module tb_FIR_reg;
    parameter X_I = 2, X_F = 10;
    parameter TAPS = 6;
    parameter A_I = 1, A_F = 15;
    
    parameter WL = X_I + X_F;
    
    reg CLK, RST;
    reg signed [WL-1:0] x; 
    wire signed [WL-1:0] y;
    
    FIR_reg #(.WI(X_I), .WF(X_F), .N(TAPS), .WI_coeff(A_I), .WF_coeff(A_F))
            DUT (.CLK(CLK), .RST(RST), .x(x), .y(y));
    
    initial CLK = 0;
    always #5 CLK = ~CLK;
    integer i;
    initial begin
        // reset
        RST = 1'b1;
        x   = 1'b0;
        repeat(2) @(posedge CLK);
        RST = 1'b0;

        // 6 random samples
        for (i = 0; i < 6; i = i + 1) begin
            x <= $random;
            @(posedge CLK);
        end

        // allow pipeline to flush
        repeat (TAPS+2) @(posedge CLK);
        $finish;
    end    
endmodule
