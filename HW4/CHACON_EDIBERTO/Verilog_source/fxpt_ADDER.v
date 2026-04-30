`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// FIXED POINT ADDER
// PARAMETERS: WI1,WF2, WI2,WF2, WIO, WFO
// INPUTS: in1, in2
// OUTPUTS: out
// WIRES: OVF
// DESCRIPTION: 
//              THIS MODULE FUNCTIONS AS AN ADDER WITH PARAMETRIC INPUTS FOR
//              CONTROLLING THE NUMBER OF INTEGER AND FRACTIONAL BITS.
//////////////////////////////////////////////////////////////////////////////////

module fxpt_ADDER #(parameter WI1 = 4, WI2 = 4, 
                              WF1 = 4, WF2 = 4,
                              WIO = 5, WFO = 5)
                   (input signed [WI1+WF1-1:0] in1,
                    input signed [WI2+WF2-1:0] in2,
                    input CLK,
                    output reg signed [WIO+WFO-1:0] out);
       localparam intMAX = (WI1 > WI2) ? (WI1 + 1) : (WI2 + 1);
       localparam fMAX   = (WF1 > WF2)  ?  WF1      :  WF2;
       
       wire OVF;
       reg [intMAX + fMAX-1:0] result;
       wire [WIO+WFO-1:0] tempOut;
       
       generate if (WFO > fMAX)
            assign tempOut[WFO-1:0] = {result[fMAX-1:0], {(WFO-fMAX){1'b0}}}; // ZERO EXTEND OUTPUT
        else if (WFO <= fMAX)
            assign tempOut[WFO-1:0] = result[fMAX-1 -: WFO]; // TRUNCATE OUTPUT
       endgenerate
       generate if (WIO >=  intMAX) begin
            assign tempOut[WIO + WFO -1:WFO] = {{(WIO - intMAX){result[intMAX+fMAX-1]}},result[intMAX+fMAX-1:fMAX]};
            assign OVF = 1'b0;
        end
        else if (WIO <  intMAX) begin
             assign tempOut[WIO + WFO -1:WFO] = { result[intMAX+fMAX-1],
                                          result[fMAX+intMAX-2 -: (WIO-1)] };
            // overflow if any discarded integer bits differ from sign
            wire [intMAX-WIO-1:0] chopped = result[fMAX+intMAX-1 : fMAX+WIO];
            assign OVF = |(chopped ^ { (intMAX-WIO){result[intMAX+fMAX-1]} });
        end
        endgenerate  
       always @* begin     
           // SIGN EXTEND BOTH INPUT'S INTEGER BITS AND ZERO EXTEND BOTH INPUT'S FRACTIONAL BITS THEN ADD
           result = { {((WI2>WI1) ? (WI2-WI1)+1 : 1){in1[WI1+WF1-1]}}, in1, {((WF2>WF1) ? (WF2-WF1) : 0){1'b0}}} +
                           { {((WI1>WI2) ? (WI1-WI2)+1 : 1){in2[WI2+WF2-1]}}, in2, {((WF1>WF2) ? (WF1-WF2) : 0){1'b0}}};
       end           
        
       always @(posedge CLK) begin
            out <= tempOut;
       end         
endmodule
