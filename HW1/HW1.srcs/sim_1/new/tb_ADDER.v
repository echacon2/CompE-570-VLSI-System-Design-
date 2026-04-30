`timescale 1ns/1ps

module tb_fxpt_ADDER;

  // ===== Pick one parameter set to exercise different behaviors =====
  // Feel free to tweak these to stress truncation/overflow
  localparam WI1 = 4, WF1 = 4;   // in1 has 4 integer + 4 fraction bits  (8 total)
  localparam WI2 = 5, WF2 = 3;   // in2 has 5 integer + 3 fraction bits  (8 total)
  localparam WIO = 5, WFO = 4;   // output has 5 integer + 4 fraction bits (9 total)

  // ===== DUT I/O =====
  reg  signed [WI1+WF1-1:0] in1;
  reg  signed [WI2+WF2-1:0] in2;
  reg  clk;
  wire signed [WIO+WFO-1:0] out;
  // wire ovf; // <-- uncomment if your module has OVF as an output port

  // ===== Instantiate your adder =====
  fxpt_ADDER #(
    .WI1(WI1), .WF1(WF1),
    .WI2(WI2), .WF2(WF2),
    .WIO(WIO), .WFO(WFO)
  ) dut (
    .in1(in1),
    .in2(in2),
    .CLK(clk),
    .out(out)
    // ,.OVF(ovf) // <-- uncomment if your module has OVF output
  );

  // ===== Clock =====
  initial clk = 0;
  always #5 clk = ~clk; // 100 MHz

  // ===== Helpers: convert real <-> fixed =====
  // Convert real to fixed with WF fractional bits (round to nearest)
  function integer tofx;
    input real r; input integer WF;
    real scaled;
    begin
      scaled = r * (1 << WF);
      // $rtoi rounds toward zero; add 0.5 for positive, -0.5 for negative to emulate nearest
      if (scaled >= 0.0)
        tofx = $rtoi(scaled + 0.5);
      else
        tofx = $rtoi(scaled - 0.5);
    end
  endfunction

  // Print a signed fixed-point vector as real (no function return type needed)
  task show_real_from_vec;
    input integer total_bits;
    input integer WF;
    input reg signed [63:0] vec64; // use 64-bit bucket for printing
    real r;
    begin
      // Interpret low 'total_bits' from vec64 as signed
      // Scale by 2^-WF
      r = $itor($signed(vec64 <<< (64-total_bits)) >>> (64-total_bits)) / (1 << WF);
      $write("%0f", r);
    end
  endtask

  // Pretty print one test vector
  task run_case;
    input [127:0] label;
    input real a;
    input real b;
    integer a_fx, b_fx;
    begin
      // Build fixed-point operands with their own WF
      a_fx = tofx(a, WF1);
      b_fx = tofx(b, WF2);

      // Drive DUT inputs
      in1 = a_fx[WI1+WF1-1:0];
      in2 = b_fx[WI2+WF2-1:0];

      // Show stimulus
      $display("\n=== %0s ===", label);
      $write("in1 (WI1=%0d,WF1=%0d)  bin=%b  val=", WI1, WF1, in1);
      show_real_from_vec(WI1+WF1, WF1, {{(64-(WI1+WF1)){1'b0}}, in1});
      $display("");

      $write("in2 (WI2=%0d,WF2=%0d)  bin=%b  val=", WI2, WF2, in2);
      show_real_from_vec(WI2+WF2, WF2, {{(64-(WI2+WF2)){1'b0}}, in2});
      $display("");

      // Wait for registered output (posedge -> out updates)
      @(posedge clk); // capture after 1 cycle

      // Display output
      $write("out (WIO=%0d,WFO=%0d) bin=%b  val=", WIO, WFO, out);
      show_real_from_vec(WIO+WFO, WFO, {{(64-(WIO+WFO)){1'b0}}, out});
      // $display("  OVF=%0b", ovf); // <-- uncomment if you wired OVF
      $display("");
    end
  endtask

  // ===== Test sequence =====
  initial begin
    // Reset-ish initial values
    in1 = 0; in2 = 0;
    repeat(2) @(posedge clk);

    // 1) Simple: 1.5 + 2.25
    run_case("1.5 + 2.25", 1.5, 2.25);

    // 2) Mixed signs: -3.75 + 1.0
    run_case("-3.75 + 1.0", -3.75, 1.0);

    // 3) Fractional truncation stress: 0.9375 + 0.8125 (exact in 4 frac bits)
    run_case("0.9375 + 0.8125", 0.9375, 0.8125);

    // 4) Larger magnitudes to nudge overflow (depending on WIO)
    run_case("7.5 + 9.25", 7.5, 9.25);

    // 5) Negative overflow direction (again depends on WIO)
    run_case("-10.0 + -7.0", -10.0, -7.0);

    // Done
    repeat(2) @(posedge clk);
    $display("\nAll tests done.\n");
    $finish;
  end

endmodule
