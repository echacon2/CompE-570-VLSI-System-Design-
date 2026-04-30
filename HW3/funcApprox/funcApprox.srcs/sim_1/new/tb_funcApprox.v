`timescale 1ns / 1ps
///////////////////////////////////////////////////////////////////////
// FUNCTION APPROXIMATION TESTBENCH
// PARAMETERS: WL
// INPUTS: in, CLK
// OUTPUTS: out
// DESCRIPTION:
//              THIS TESTBENCH TESTS THE FUNCTION APPROXIMATION TOP LEVEL MODULE
//              IT PROVIDES A DELAYED STIMULUS TO TEST THE OUTPUT OF THE FUNCTION
//
//////////////////////////////////////////////////////////////////////
module tb_funcApprox;
    localparam WL = 16;
    
    reg [WL - 1 : 0 ] in; 
    reg CLK;
    wire [WL - 1: 0 ] out;
     
    funcApprox_top DUT (.in(in), .CLK(CLK), .out(out));
    
    initial CLK = 0;
    localparam CLK_T = 10;
    always #(CLK_T/2) CLK = ~CLK;
    
    initial begin
      in = 16'd0;
      #20 in = 16'd64;   // ~0.25
      #20 in = 16'd128;  // ~0.5
      #20 in = 16'd192;  // ~0.75
      #100 $finish;
    end

endmodule
