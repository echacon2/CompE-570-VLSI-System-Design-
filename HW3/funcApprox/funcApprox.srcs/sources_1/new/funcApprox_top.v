`timescale 1ns / 1ps
///////////////////////////////////////////////////////////////////////
// FUNCTION APPROXIMATION TOP LEVEL
// PARAMETERS: WL, N
// INPUTS: in, CLK
// OUTPUTS: out
// WIRES: X, W1, COEFF, A, B, overflow, multOUT
// DESCRIPTION:
//              THIS MODULE IMPLEMENTS THE DATAPATH DESCRIBED AS 
//                              " Y = A * X + B "
//              VALUES ARE PARAMETERIZED AND COEFFICIENTS ARE SEPARATED INTO TWO OUTPUTS
//              FOR ADDER AND MULTIPLIER MODULES
//
//
//////////////////////////////////////////////////////////////////////
module funcApprox_top #(parameter WL = 16, N = 16)
                       ( input signed [WL-1: 0] in,
                         input CLK,
                         output signed [WL-1: 0] out
                       );
       localparam WIO = 8, WFO = 8, WI1 = 8, WI2 = 8, WF1 = 8, WF2 = 8;
       localparam two_PI = 16'sh0648;
       
       wire signed [ WL - 1 : 0 ] X = (in >= two_PI) ? (in - two_PI) : 
                                     (in < 0)  ? (in + two_PI)  : in;
       wire [$clog2(N)-1           : 0] W1;
       wire signed [ 2 * WL - 1    : 0] COEFF;
       wire signed [ WL - 1        : 0] A = COEFF[(2 * WL) - 1 : WL];
       wire signed [ WL - 1        : 0] B = COEFF[ WL - 1      : 0];
       wire overflow;
       wire signed [ WIO + WFO - 1 : 0] multOUT;
       
       // Y = A * X + B
       segment_decoder #(.WL(WL), .N(N))                                                        UU0 (.x(X), .index(W1));
       coeff_ROM  #(.WL(2 * WL), .N(N))                                                         UU1 (.index(W1), .coeff(COEFF));
       fxpt_MULTIPLIER  #(.WI1(WI1), .WI2(WI2), .WF1(WF1), .WF2(WF2), .WIO(WIO), .WFO(WFO))     UU2 (.in1(A), .in2(X), .CLK(CLK), .out(multOUT), .OVF(overflow));
       fxpt_ADDER #(.WI1(WI1), .WI2(WI2), .WF1(WF1), .WF2(WF2), .WIO(WIO), .WFO(WFO))           UU3 (.in1(multOUT), .in2(B), .CLK(CLK), .out(out));
       

                       
endmodule