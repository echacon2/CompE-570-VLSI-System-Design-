`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module Reg #(parameter WL = 4)
            (input CLK, RST,
             input [WL-1:0] d,
             output reg [WL-1:0] q);
       always @ (posedge CLK)
            if(RST) 
                    q <= 0;
            else
                    q <= d;
endmodule
