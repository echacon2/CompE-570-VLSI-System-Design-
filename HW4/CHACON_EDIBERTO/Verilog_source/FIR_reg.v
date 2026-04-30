`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module FIR_reg #(parameter WI = 2, WF = 10, WL = WI+WF, WL_Out = WL, N = 6,
                 parameter WI_coeff = 1, WF_coeff = 15, WL_coeff = WI_coeff + WF_coeff,
                 parameter WI_prod = WI+WI_coeff, 
                 parameter WF_prod = WF+WF_coeff,
                 parameter WI_sum = WI_prod + ((N<=0) ? 0 : $clog2(N)),
                 parameter WF_sum = WF_prod,
                 parameter WL_Mult = WL + WL_coeff,
                 parameter WL_sum = WI_sum + WF_sum)
               (input CLK, RST,
                input signed [WL-1:0] x,
                output signed [WL_Out-1:0] y);
      wire signed [WL_Mult-1:0] xMult [1 : N];
      wire signed [WL_sum - 1 : 0] sum [1 : N];
      wire signed [WL - 1: 0] W [1 : N];
      reg signed [WL_coeff-1:0] a [1:N];
      initial begin
            a[1] = 16'hD7AC;
            a[2] = 16'hE464;
            a[3] = 16'hAE68;
            a[4] = 16'h5198;
            a[5] = 16'h1B9C;
            a[6] = 16'h2854;
      end
      
      
      Reg #(.WL(WL)) REG1 (.CLK(CLK), .RST(RST), .d(x), .q(W[1]));      
      fxpt_MULTIPLIER  #(.WI1(WI), .WF1(WF), .WI2(WI_coeff), .WF2(WF_coeff), .WIO(WI_prod), .WFO(WF_prod)) 
                   UU0 (.in1(W[1]), .in2(a[1]), .CLK(CLK), .out(xMult[1]));
                   
      assign sum[1] = {{(WI_sum-WI_prod){xMult[1][WL_Mult-1]}}, xMult[1]};
      
      genvar i;
      generate
            for (i = 2; i <= N; i = i + 1) begin: DELAY
                Reg #(.WL(WL)) REG (.CLK(CLK), .RST(RST), .d(W[i-1]), .q(W[i]));
            end
      endgenerate
      genvar j;
      generate
            for (j = 2; j <= N; j = j + 1) begin: MULTIPLICATION
                fxpt_MULTIPLIER  #(.WI1(WI), .WF1(WF), .WI2(WI_coeff), .WF2(WF_coeff), .WIO(WI_prod), .WFO(WF_prod)) 
                   MULTIPLIER (.in1(W[j]), .in2(a[j]), .CLK(CLK), .out(xMult[j]));
            end
      endgenerate
      genvar k;
      generate
            for(k = 2; k <= N; k = k + 1) begin: SUMMATION
                fxpt_ADDER #(.WI1(WI_sum), .WF1(WF_sum), .WI2(WI_sum), .WF2(WF_sum), .WIO(WI_sum), .WFO(WF_sum))
                    ADDER (.in1(sum[k-1]), .in2({{(WI_sum-WI_prod){xMult[k][WL_Mult-1]}}, xMult[k]}), .CLK(CLK), .out(sum[k]));
            end
      endgenerate
      
      localparam SHIFT = (WF_sum - WF);
      wire signed [WL_sum-1:0] acc = sum[N]; // your wide accumulator (Q(WIO_acc.WFO_acc))

// 1) Rounding offset (only if we're shifting right)
wire signed [WL_sum-1:0] acc_rounded = (SHIFT > 0)
  ? (acc + $signed(1) <<< (SHIFT-1))
  : acc;

// 2) Arithmetic shift to align fractional bits to 10
wire signed [WL_sum-1:0] acc_shifted = (SHIFT >= 0)
  ? (acc_rounded >>> SHIFT)                 // downscale
  : (acc_rounded <<< (-SHIFT));             // up-scale if ever needed

// 3) Saturate into Q(2.10): 12-bit signed limits
localparam signed [WL_Out-1:0] Y_MAX = ( (1 <<< (WI-1)) - 1 ) <<< WF; // +1.999...
localparam signed [WL_Out-1:0] Y_MIN = (-(1 <<< (WI-1)))       <<< WF; // -2.000

wire signed [WL_Out-1:0] y_sized;
assign y_sized =
  (acc_shifted > $signed(Y_MAX)) ? Y_MAX :
  (acc_shifted < $signed(Y_MIN)) ? Y_MIN :
                                   acc_shifted[WL_Out-1:0];

// 4) Drive the port (make sure your y port is [WL_out-1:0])
assign y = y_sized;

endmodule
