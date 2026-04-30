`timescale 1ns / 1ps
module register #(parameter WL = 8)
                 (input signed [WL -1: 0] D,
                  input CLK,
                  output reg signed [WL -1: 0] Q);
       always @(posedge CLK)
            Q <= D;
endmodule
