`timescale 1ns/1ps

module tb_fxpt_topLevel_q8_8;

  // ---------------- Params to match Q8.8 ----------------
  localparam WI  = 8;
  localparam WF  = 8;
  localparam WIO = 8;   // keep output also Q8.8 as requested
  localparam WFO = 8;

  localparam XW  = WI  + WF;   // 16
  localparam YW  = WIO + WFO;  // 16

  // Pipeline latency (mult 1 + add 1 + top reg 1)
  localparam integer LATENCY = 3;

  // ---------------- DUT I/O ----------------
  reg  signed [XW-1:0] x;
  reg                  clk;
  wire signed [YW-1:0] y;

  fxpt_topLevel #(
    .WI(WI), .WF(WF), .WIO(WIO), .WFO(WFO)
  ) dut (
    .x(x),
    .CLK(clk),
    .y(y)
  );

  // ---------------- Clock ----------------
  initial clk = 1'b0;
  always #5 clk = ~clk; // 100 MHz

  // ---------------- The 10 Q8.8 stimulus values ----------------
  // Copied exactly from the image (each is 16-bit signed, Q8.8)
  localparam integer N = 10;
  reg signed [XW-1:0] V [0:N-1];

  initial begin
    V[0] = 16'b0000000010000101; // 0.51953125
    V[1] = 16'b0000011111010100; // 7.828125
    V[2] = 16'b0000000010111101; // 0.73828125
    V[3] = 16'b0000001010110101; // 2.70703125
    V[4] = 16'b0000001001111111; // 2.49609375
    V[5] = 16'b1111110001010000; // -3.6875
    V[6] = 16'b1111100101001000; // -6.71875
    V[7] = 16'b0000000111011101; // 1.86328125
    V[8] = 16'b1111110101110000; // -2.5625
    V[9] = 16'b0000001001100001; // 2.37890625
  end

  // ---------------- Helpers ----------------
  task show_q_as_real;
    input integer total_bits;
    input integer frac_bits;
    input reg signed [63:0] vec; // we widen for printing
    real rr;
    begin
      rr = $itor( $signed( vec <<< (64-total_bits) ) >>> (64-total_bits) )
           / (1<<frac_bits);
      $write("%0.8f", rr);
    end
  endtask

  function real q_to_real;
    input reg signed [XW-1:0] q;
    begin
      q_to_real = $itor($signed(q)) / (1.0 * (1<<WF));
    end
  endfunction

  // Drive one value, wait pipeline latency, and print results
  task drive_and_report;
    input integer idx;
    integer i;
    real xr, yr_math;
    begin
      x  = V[idx];
      xr = q_to_real(V[idx]);
      $write("\n[TB] Apply x[%0d] = %b  (", idx, x);
      show_q_as_real(XW, WF, {{(64-XW){x[XW-1]}}, x});
      $display(")");

      // Wait for full pipeline latency
      for (i = 0; i < LATENCY; i = i + 1) @(posedge clk);

      $write("[TB] -> y        = %b  (", y);
      show_q_as_real(YW, WFO, {{(64-YW){y[YW-1]}}, y});
      $write(")");

      yr_math = xr*xr + xr;
      $display("   expected (real) ~= %0.8f", yr_math);
    end
  endtask

  // ---------------- Test sequence ----------------
  integer k;
  initial begin
    x = '0;
    repeat (2) @(posedge clk);

    for (k = 0; k < N; k = k + 1)
      drive_and_report(k);

    repeat (3) @(posedge clk);
    $display("\n[TB] Done.");
    $finish;
  end

endmodule
