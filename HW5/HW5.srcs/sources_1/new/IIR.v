`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module IIR #(parameter M    = 4,   // number of cascaded SOS
             parameter WI   = 2,   // stream format (Q2.14 default)
             parameter WF   = 14,
             parameter WL   = WI+WF,
             parameter WIC  = 2,   // coeffs & scalers (Q2.14)
             parameter WFC  = 14,
             parameter WLC  = WIC+WFC,
            
              // memory file names (hex, two's complement, Q2.14)
             parameter A1_MEM = "a1.mem",
             parameter A2_MEM = "a2.mem",
             parameter B1_MEM = "b1.mem",
             parameter B2_MEM = "b2.mem",
             parameter G_MEM  = "g.mem"   // length M+1: g[0] (global in), g[1]..g[M] (per-section outs)
             )(
              input  wire CLK,
              input  wire RST,
              input  wire EN,
              input  wire signed [WL-1:0]  xn,
              output wire signed [WL-1:0]  yn
              );
          // Coeff/scale ROMs
          reg signed [WLC-1:0] a1_rom [0:M-1];
          reg signed [WLC-1:0] a2_rom [0:M-1];
          reg signed [WLC-1:0] b1_rom [0:M-1];
          reg signed [WLC-1:0] b2_rom [0:M-1];
          reg signed [WLC-1:0] g_rom  [0:M];   // g[0] + one per section

          initial begin
            $readmemh(A1_MEM, a1_rom);
            $readmemh(A2_MEM, a2_rom);
            $readmemh(B1_MEM, b1_rom);
            $readmemh(B2_MEM, b2_rom);
            $readmemh(G_MEM , g_rom );
          end

          // Cascade wiring
          wire signed [WL-1:0] xs [0:M];  // inputs to sections (xs[0] is global scaled input)
          wire signed [WL-1:0] ys [0:M-1];

          // Global input scale g[0]
          scaler #(.WI1(WI),.WF1(WF),.WI2(WIC),.WF2(WFC),.WIO(WI),.WFO(WF))
          global_in_scale (.x(xn), .g(g_rom[0]), .y(xs[0]));
        
          genvar k;
          generate
            for (k=0; k<M; k=k+1) begin : CASCADE
              SOS_ #(.WI(WI),.WF(WF),.WIC(WIC),.WFC(WFC)) u_sos (
                .CLK(CLK), .RST(RST), .EN(EN),
                .x_in ( xs[k] ),
                .g_in ( {WLC{1'b0}} + {{(WLC-1){1'b0}},1'b1} ), // 1.0 → no extra pre-scale inside block
                .a1   ( a1_rom[k] ), .a2 ( a2_rom[k] ),
                .b1   ( b1_rom[k] ), .b2 ( b2_rom[k] ),
                .g_out( g_rom[k+1] ),        // includes b0_k
                .y_out( ys[k] )
              );
              if (k < M-1) begin
                assign xs[k+1] = ys[k];      // feed next section
              end
            end
          endgenerate
        
          assign yn = ys[M-1];
endmodule
