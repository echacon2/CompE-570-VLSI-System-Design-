`timescale 1ns / 1ps

module tb_topLevel;

parameter WLcte = 4, WL = 4;
reg [WL-1:0] x;
reg CLK;
wire [(WL+WLcte+1+WL+1)-1:0] y1;
wire [(WL+WLcte+1+WL+1)-1:0] y2; 

parameter halfT = 5;
integer clkT = halfT*2;

topLevel dut0 (.x(x), .y(y1), .CLK(CLK));
quadratic dut1 (.CLK(CLK), .X(x), .Y(y2));

initial begin : clockGenerator
    CLK = 1'b0;
    forever #halfT CLK = ~CLK;
end

initial begin
    @(posedge CLK) x = -7;
    @(posedge CLK) x = 7;
    @(posedge CLK) x = 6;
    @(posedge CLK) x = -8;
    @(posedge CLK) x = 3;
    @(posedge CLK) x = -4;
    #(clkT * 8) $finish;
end
endmodule
