`timescale 1ns / 1ps

module delayLine #(parameter WL = 8, DEPTH = 5)
                  (input [WL-1: 0] in,
                   input CLK,
                   output [WL-1:0] out);
       reg [WL-1:0] delay [1: DEPTH];
       integer i; 
            always @(posedge CLK) begin
                delay[1] <= in;
                for (i=2; i<=DEPTH; i=i+1)
                    delay[i] <= delay[i-1];
            end
            
            assign out = delay[DEPTH];
endmodule
