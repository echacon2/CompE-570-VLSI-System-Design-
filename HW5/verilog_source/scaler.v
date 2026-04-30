`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module scaler #(
  parameter WI1=2, WF1=14, WL1=WI1+WF1,
  parameter WI2=2, WF2=14, WL2=WI2+WF2,
  parameter WIO=2, WFO=14, WLO=WIO+WFO
)(
  input  signed [WL1-1:0] x,
  input  signed [WL2-1:0] g,
  output signed [WLO-1:0] y
);
  localparam WIP = WI1+WI2+1;
  localparam WFP = WF1+WF2;
  localparam WLP = WIP + WFP;

  wire signed [WLP-1:0] prod = x * g;
  
  assign y = { prod[WLP-1], prod[WIP + (WIO-1) - 1 -: (WIO+WFO-1)] };
endmodule
