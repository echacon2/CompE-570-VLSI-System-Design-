`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module biquad #(parameter WI = 5, WF = 11, WL = WI + WF,
                          WIC = 4, WFC = 4, WLC = WIC + WFC,
                          WIMAC = WI + WIC + 3, WFMAC = WF + WFC, 
                          WLMAC = WIMAC + WFMAC,
                          WIO = WI, WFO = WF, WLO = WIO + WFO)
                          
                (input CLK, RST, EN, 
                 input signed [WL - 1 : 0] xn, 
                 input signed [WLC - 1 : 0] a1, a2, b1, b2,
                 output reg signed [WLO - 1 : 0] yn);
               
               //Delay line
               reg signed [WLMAC - 1 : 0] reg1, reg2, reg3, reg4;
               
               //Computation outputs
               reg signed [WLMAC - 1 : 0] a1_mult, a2_mult, b1_mult, b2_mult;
               reg signed [WLMAC - 1 : 0] a_sum, b_sum, vn, out;
               
               //Adjusted input
               wire signed [WLMAC - 1 : 0] xnE; 
               
               //Sign extend and zero pad
               assign xnE = {{{(WIMAC - WI){xn[WL-1]}}, xn}, {(WFMAC - WF){1'b0}}};
               
               //Delay line
               always @(posedge CLK) begin
                    if (RST) begin
                        reg1 <= 0;
                        reg2 <= 0;
                        reg3 <= 0;
                        reg4 <= 0;
                    end
                    else begin
                        if (EN) begin
                            reg1 <= xn;
                            reg2 <= reg1;
                            reg3 <= yn;
                            reg4 <= reg3;
                        end
                    end
               end
               
               //Combinational logic always block
               always @* begin
                    a1_mult = reg3 * a1;
                    a2_mult = reg4 * a2;
                    
                    b1_mult = reg1 * b1; 
                    b2_mult = reg2 * b2;
                    
                    a_sum = a1_mult + a2_mult;
                    b_sum = b1_mult + b2_mult;
                    
                    vn = b_sum + xnE;
                    out = vn + a_sum;
                    
                    //Assign yn as sign bit, WIO-1 bis from left of radix point
                    //and WF_OUT bits from right of radix point
                    yn = {out[WLMAC - 1],out[WFMAC + (WIO -1) - 1 -: (WIO + WFO - 1)]};
               end
endmodule
