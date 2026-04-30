`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module SOS_ #(parameter WI   = 2,   
              parameter WF   = 14, 
              parameter WL   = WI+WF,
            
              parameter WIC  = 2,
              parameter WFC  = 14,
              parameter WLC  = WIC+WFC)
              (input  wire CLK,
              input  wire RST,
              input  wire EN,
            
              input signed [WL-1:0]      x_in,      
              input signed [WLC-1:0]     g_in,      
              input signed [WLC-1:0]     a1, a2, b1, b2, 
              input signed [WLC-1:0]     g_out,     
              output signed [WL-1:0]      y_out);
              
  // Scale input to the section
  wire signed [WL-1:0] x_scaled;
  
  scaler #(.WI1(WI),.WF1(WF),.WI2(WIC),.WF2(WFC),.WIO(WI),.WFO(WF))
  scale_in (.x(x_in), .g(g_in), .y(x_scaled));

  localparam SOS_WI  = 2;
  localparam SOS_WF  = 10;
  localparam SOS_WL  = SOS_WI + SOS_WF;

  wire signed [SOS_WL-1:0] y_sos;
  biquad #(.WI(WI), .WF(WF),
           .WIC(WIC), .WFC(WFC),
           .WIO(SOS_WI), .WFO(SOS_WF)) 
           u_biquad (.CLK(CLK), .RST(RST), .EN(EN),
                     .xn(x_scaled),
                     .a1(a1), .a2(a2), .b1(b1), .b2(b2),
                     .yn(y_sos));

  // Scale output of SOS back to stream format
  scaler #(.WI1(SOS_WI),.WF1(SOS_WF),.WI2(WIC),.WF2(WFC),.WIO(WI),.WFO(WF))
  scale_out (.x(y_sos), .g(g_out), .y(y_out));
endmodule
