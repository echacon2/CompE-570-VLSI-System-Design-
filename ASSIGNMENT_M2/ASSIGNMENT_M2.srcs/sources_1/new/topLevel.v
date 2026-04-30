`timescale 1ns / 1ps

module topLevel #(parameter WLcte = 4, WL = 4)
                 (input CLK,
                  input signed [WL-1 : 0] x, // input varible
                  output signed [(WL + WLcte + 1 + WL + 1) - 1 : 0] y); //output
       
       parameter [WLcte -1 : 0] a = -3;
       parameter [WLcte -1 : 0] b = -8;
       parameter [WLcte -1 : 0] c = 7;
       
       wire [WL+WLcte -1 : 0] ax; // ax
       wire [WL+WLcte    : 0] axpb; // ax + b
       wire [WL+WLcte+WL : 0] axpbx;    // x(ax + b)
       wire [WL-1        : 0] xq;   // delayed x
       
            para_multi  #(WL, WLcte) mul00 (.X(x), .Y(a), .CLK(CLK), .Dout(ax));
            para_adder #(WL+WLcte,WLcte) add00 (.X(ax), .Y(b), .CLK(CLK), .Dout(axpb));
            delayLine #(.WL(WL), .DEPTH(4)) delay00 (.in(x), .CLK(CLK), .out(xq));
            para_multi  #(WL+WLcte+1,WLcte) mul01 (.X(axpb), .Y(xq), .CLK(CLK), .Dout(axpbx));
            para_adder  #(WL+WLcte +1+WL, WLcte) add01 (.X(axpbx), .Y(c), .CLK(CLK), .Dout(y));
endmodule
