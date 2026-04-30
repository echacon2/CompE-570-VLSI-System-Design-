module srl16e_bus #(parameter WL = 12) (
  input CLK, CE,
  input [WL-1:0] D,
  input [3:0] A,             // 0-15 clock delay
  output [WL-1:0] Q
);
  genvar i;
  generate
    for (i = 0; i < WL; i = i + 1) begin : SRL
      SRL16E #(.INIT(16'h0000)) srl (
        .Q(Q[i]),
        .A0(A[0]), .A1(A[1]), .A2(A[2]), .A3(A[3]),
        .CE(CE),
        .CLK(CLK),
        .D(D[i])
      );
    end
  endgenerate
endmodule
