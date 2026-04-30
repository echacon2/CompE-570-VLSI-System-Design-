`timescale 1ns / 1ps

module para_multi #(parameter WLx = 4,WLy = 4, WLmul = WLx + WLy)
                   (input signed [WLx - 1: 0] X,
                    input signed [WLy - 1: 0] Y,
                    input CLK,
                    output reg signed [WLmul - 1: 0] Dout);
       
       reg signed [WLx + WLy -1 : 0] stage1;
       reg signed [WLx + WLy -1 : 0] stage2;
                    
       always @(posedge CLK) begin
            stage1 <= X * Y;
            stage2 <= stage1;
            Dout <= stage2;
       end
endmodule
                   