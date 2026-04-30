`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// TOP-LEVEL STRUCTURAL DATAPATH
// FUNCTION: y = x^2 + x
// SUBMODULES: fxpt_MULTIPLIER, fxpt_ADDER
// DESCRIPTION:
//   Instantiates one fixed-point multiplier and one fixed-point adder to compute
//   y = x^2 + x. All modules share the same fixed-point parameters and clock.
//////////////////////////////////////////////////////////////////////////////////
module fxpt_topLevel #(
    parameter WI  = 8,    // input integer bits
              WF  = 8,    // input fractional bits
              WIO = 8,    // output integer bits (enough to hold x^2 + x)
              WFO = 8     // output fractional bits
)(
    input  signed [WI+WF-1:0] x,
    input  CLK,
    output reg signed [WIO+WFO-1:0] y
);
    wire signed [WIO+WFO-1:0] x_squared;
    wire signed [WIO+WFO-1:0] y_sum;
    wire ovf_mult, ovf_add;

    // Y = X * X
    fxpt_MULTIPLIER #(
                        .WI1(WI), .WF1(WF),
                        .WI2(WI), .WF2(WF),
                        .WIO(WIO), .WFO(WFO)) 
                        mult_x2 (
                                .in1(x_reg),
                                .in2(x_reg),
                                .CLK(CLK),
                                .out(x_squared),
                                .OVF(ovf_mult));

   // Y = x^2 + X
    fxpt_ADDER #(
                    .WI1(WIO), .WF1(WFO),     // x_squared output format
                    .WI2(WI),  .WF2(WF),      // x input format
                    .WIO(WIO), .WFO(WFO)) 
                    add_x2_plus_x (
                    .in1(x_squared),
                    .in2(x_reg),
                    .CLK(CLK),
                    .out(y_sum));

    // OUTPUT REGISTER
    always @(posedge CLK)
        y <= y_sum;

endmodule
