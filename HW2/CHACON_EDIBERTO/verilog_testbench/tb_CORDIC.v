`timescale 1ns/1ps

module tb_CORDIC;

  // Match DUT parameters
  localparam WL   = 10;
  localparam FRAC = 8;          // Q1.8
  localparam N    = 10;
  localparam integer SCALE = 1 << FRAC;

  // Three test angles in Q1.8
  // 0 rad,  +pi/4 ≈ 0.785398 -> round(0.785398*256)=201
  // -pi/6 ≈ -0.523599 -> round(-0.523599*256)=-134
  localparam signed [WL-1:0] ANG0 = 10'sd0;
  localparam signed [WL-1:0] ANG1 = 10'sd201;   // ≈ +π/4
  localparam signed [WL-1:0] ANG2 = -10'sd134;  // ≈ -π/6

  reg                       clk;
  reg                       rst;
  reg                       start;
  reg  signed [WL-1:0]      angle;
  wire                      valid;
  wire signed [WL-1:0]      sine;
  wire signed [WL-1:0]      cosine;
    
  integer fd_txt, fd_q;   // file handles

  CORDIC
  #(.WL(WL), .FRAC(FRAC), .N(N))
  dut (
    .clk    (clk),
    .rst    (rst),
    .start  (start),
    .angle  (angle),
    .valid  (valid),
    .sine   (sine),
    .cosine (cosine)
  );

  // Clock: 100 MHz
  always #5 clk = ~clk;

// Q1.8 -> real helper (you already have this; keep it)
function real q_to_real;
  input signed [WL-1:0] q;
  begin q_to_real = $itor($signed(q)) / SCALE; end
endfunction

task log_to_files;
  input [127:0] label;
  input signed [WL-1:0] ang_q;
  real a_real, c_real, s_real;
  begin
    a_real = q_to_real(ang_q);
    c_real = q_to_real(cosine);
    s_real = q_to_real(sine);

    // Plain text (real values)
    $fdisplay(fd_txt, "%f  %f  %f", a_real, c_real, s_real);

    // Optional: raw Q1.8 as hex (3 hex digits = 10-bit)
    $fdisplay(fd_q,  "%03h      %03h       %03h",
                      ang_q[WL-1:0], cosine[WL-1:0], sine[WL-1:0]);

    // Console (optional)
    $display("%s -> angle=%f rad  cos=%f  sin=%f",
             label, a_real, c_real, s_real);
  end
endtask


  initial begin

  fd_txt = $fopen("cordic_out.txt", "w");
  if (fd_txt == 0) $display("ERROR: can't open cordic_out.txt");
  else $fdisplay(fd_txt, "angle_rad  cosine  sine");  // header

    // Init
    clk   = 1'b0;
    rst   = 1'b1;
    start = 1'b0;
    angle = 1'b0;

    #25 rst = 1'b0;

    // -------- Test 1: 0 rad --------
    @(negedge clk);
    angle <= ANG0;
    start <= 1'b1;
    @(posedge clk);
    start <= 1'b0;

    // Wait for result
    @(posedge valid); log_to_files("0 rad",   ANG0);

    // -------- Test 2: +pi/4 --------
    @(negedge clk);
    angle <= ANG1;
    start <= 1'b1;
    @(posedge clk);
    start <= 1'b0;

    @(posedge valid); log_to_files("+pi/4",   ANG1);

    // -------- Test 3: -pi/6 --------
    @(negedge clk);
    angle <= ANG2;
    start <= 1'b1;
    @(posedge clk);
    start <= 1'b0;

    @(posedge valid); log_to_files("-pi/6",   ANG2);

    #20;
      if (fd_txt) $fclose(fd_txt);
      if (fd_q)   $fclose(fd_q);
      $finish;
  end

endmodule
