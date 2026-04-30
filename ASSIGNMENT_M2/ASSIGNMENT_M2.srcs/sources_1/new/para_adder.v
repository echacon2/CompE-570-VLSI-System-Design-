`timescale 1ns / 1ps
`define WIDTH (WLx > WLy ? (WLx + 1) : (WLy + 1))
module para_adder #(parameter WLx = 4,WLy = 4)
                   (input signed [WLx - 1: 0] X,
                    input signed [WLy - 1: 0] Y,
                    input CLK,
                    output reg signed [`WIDTH - 1: 0] Dout);
       reg [`WIDTH -1 : 0] stage1;
                    
       always @(posedge CLK) begin
            stage1 <= {{ (WLy > WLx ? (WLy-WLx)+1 : 1) {X[WLx-1]}},
                      X} + {{ (WLx>WLy ? (WLx-WLy)+1 : 1) {Y[WLy-1]}},Y};
            Dout = stage1;
       end
endmodule
                   