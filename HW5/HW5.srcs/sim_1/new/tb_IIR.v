`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module tb_IIR;
  // ---------- Parameters / formats ----------
  localparam integer M   = 4;   // number of SOS
  localparam integer WI  = 2;   // Q2.14 stream format
  localparam integer WF  = 14;
  localparam integer WL  = WI + WF;

  // Max stimulus lines we'll load from stim_in.mem (can be larger than NS)
  localparam integer STIM_MAX = 1 << 15;  // 32768

  // ---------- Clk / Rst / En ----------
  reg CLK = 1'b0;
  reg RST = 1'b1;
  reg EN  = 1'b0;

  // 100 MHz clock
  always #5 CLK = ~CLK;

  // ---------- DUT I/O ----------
  reg  signed [WL-1:0] xn;
  wire signed [WL-1:0] yn;

  // ---------- Stimulus memory ----------
  reg signed [WL-1:0] stim [0:STIM_MAX-1];
  integer NS;                        // number of samples to play
  integer i;

  // ---------- File I/O ----------
  integer fd;

  // ---------- Device Under Test ----------
  IIR #(
            .M(M),
            .WI(WI), .WF(WF),
            .WIC(2), .WFC(14),                 
            .A1_MEM("a1.mem"),
            .A2_MEM("a2.mem"),
            .B1_MEM("b1.mem"),
            .B2_MEM("b2.mem"),
            .G_MEM ("g.mem")
          ) dut (
            .CLK(CLK),
            .RST(RST),
            .EN (EN),
            .xn (xn),
            .yn (yn)
          );

  // ---------- Test sequence ----------
  initial begin

    // Default sample count; can override with +NS=<N>
    NS = 4096;
    if ($value$plusargs("NS=%d", NS)) begin
      $display("Using NS from plusargs: %0d", NS);
    end

    // Load input stimulus (Q2.14 hex)
    $readmemh("stim_in.mem", stim);

    // Open output file
    fd = $fopen("verilog_out.txt", "w");
    if (fd == 0) begin
      $display("ERROR: could not open verilog_out.txt for writing.");
      $finish;
    end

    xn  = 1'b0;
    EN  = 1'b0;
    RST = 1'b1;
    repeat (8) @(posedge CLK);
    RST = 1'b0;
    EN  = 1'b1;
    repeat (2) @(posedge CLK);

    for (i = 0; i < NS; i = i + 1) begin
      xn <= stim[i];
      @(posedge CLK);
      // write input and output as signed integers (Q2.14)
      $fwrite(fd, "%0d %0d\n", $signed(xn), $signed(yn));
    end

    xn <= 1'b0;
    repeat (12) @(posedge CLK);
    $fclose(fd);

    $display("TB complete. Wrote %0d lines to verilog_out.txt", NS);
    $finish;
  end

endmodule
