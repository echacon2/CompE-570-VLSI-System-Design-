`timescale 1ns / 1ps
///////////////////////////////////////////////////////////////////////
// ROUNDING TESTBENCH
// PARAMETERS: WL, WR, WI, WF, DROP, CLK_T
// INPUTS: in, CLK
// OUTPUTS: out
// WIRES: zero, upper, even, zero1, upper1, even1
// DESCRIPTION:
//              THIS TESTBENCH TESTS THE ROUNDING MODULE WHICH RECEIVES ITS INPUT FROM 
//              THE FUNCTION APPROXIMATION TOP LEVEL MODULE. VARIOUS VALUES ARE ENTERED AS 
//              STIMULUS AND OUTPUTS ARE SAVED TO FILES FOR LOADING INTO MATLAB FOR PLOTTING
//
//
//////////////////////////////////////////////////////////////////////
module tb_rounding;

    localparam WL = 16, WR = 3, WI = 8, WF = 8;
    localparam integer DROP = WF - WR;

    reg  [WL - 1 : 0] in; 
    reg               CLK;
    wire [WL - 1: 0 ] out;

    // SIGNED=1 outputs
    wire [(WI+WR)-1 : 0] zero,  upper,  even;
    // SIGNED=0 outputs
    wire [(WI+WR)-1 : 0] zero1, upper1, even1; 

    // DUTs
    funcApprox_top                                             DUT0 (.in(in), .CLK(CLK), .out(out));
    rounding #(.WL(WL), .WR(WR), .WI(WI), .WF(WF), .SIGNED(1)) DUT1 (.y(out), .y_z(zero),  .y_u(upper),  .y_e(even));
    rounding #(.WL(WL), .WR(WR), .WI(WI), .WF(WF), .SIGNED(0)) DUT2 (.y(out), .y_z(zero1), .y_u(upper1), .y_e(even1));
    
    // Clock
    initial CLK = 0;
    localparam CLK_T = 10;
    always #(CLK_T/2) CLK = ~CLK;

    // ---------------- FILE I/O ----------------
    integer fh_z_signed, fh_u_signed, fh_e_signed; // signed
    integer fh_z_unsigned, fh_u_unsigned, fh_e_unsigned; // unsigned

    initial begin
        fh_z_signed = $fopen("round_zero_signed.txt",      "w");
        fh_u_signed = $fopen("round_half_up_signed.txt",       "w");
        fh_e_signed = $fopen("round_nearest_even_signed.txt",  "w");

        fh_z_unsigned = $fopen("round_zero_unsigned.txt",    "w");
        fh_u_unsigned = $fopen("round_half_up_unsigned.txt",     "w");
        fh_e_unsigned = $fopen("round_nearest_even_unsigned.txt","w");

        if (!fh_z_signed || !fh_u_signed || !fh_e_signed || !fh_z_unsigned || !fh_u_unsigned || !fh_e_unsigned) begin
            $display("ERROR: Failed to open one or more output files.");
            $finish;
        end

        // CSV headers
        $fdisplay(fh_z_signed, "time_ns,input_int_s,input_real,output_int_s,output_real");
        $fdisplay(fh_u_signed, "time_ns,input_int_s,input_real,output_int_s,output_real");
        $fdisplay(fh_e_signed, "time_ns,input_int_s,input_real,output_int_s,output_real");

        $fdisplay(fh_z_unsigned, "time_ns,input_int_u,input_real,output_int_u,output_real");
        $fdisplay(fh_u_unsigned, "time_ns,input_int_u,input_real,output_int_u,output_real");
        $fdisplay(fh_e_unsigned, "time_ns,input_int_u,input_real,output_int_u,output_real");
    end

    // ---------- Fixed-point helpers ----------
    // input (QWI.WF) as SIGNED real
    function real in_fixed_to_real_s;
        input [WL-1:0] v;
        begin
            in_fixed_to_real_s = $itor($signed(v)) / (1<<WF);
        end
    endfunction

    // input (QWI.WF) as UNSIGNED real
    function real in_fixed_to_real_u;
        input [WL-1:0] v;
        begin
            in_fixed_to_real_u = $itor(v) / (1<<WF);
        end
    endfunction

    // output (QWI.WR) as SIGNED real
    function real out_fixed_to_real_s;
        input [(WI+WR)-1:0] v;
        reg   signed [31:0] ext;
        begin
            // sign-extend to 32 bits for $signed -> real
            ext = {{(32-(WI+WR)){v[(WI+WR)-1]}}, v};
            out_fixed_to_real_s = $itor(ext) / (1<<WR);
        end
    endfunction

    // output (QWI.WR) as UNSIGNED real
    function real out_fixed_to_real_u;
        input [(WI+WR)-1:0] v;
        begin
            out_fixed_to_real_u = $itor(v) / (1<<WR);
        end
    endfunction

    // ---------- Logging ----------
    task log_signed;
        real rin_s, rz_s, ru_s, re_s;
        integer zout_i_s, uout_i_s, eout_i_s;
        begin
            rin_s   = in_fixed_to_real_s(in);
            rz_s    = out_fixed_to_real_s(zero);
            ru_s    = out_fixed_to_real_s(upper);
            re_s    = out_fixed_to_real_s(even);

            // Sign-extend to 32-bit ints for printing
            zout_i_s = $signed({{(32-(WI+WR)){zero [(WI+WR)-1]}},  zero });
            uout_i_s = $signed({{(32-(WI+WR)){upper[(WI+WR)-1]}},  upper});
            eout_i_s = $signed({{(32-(WI+WR)){even [(WI+WR)-1]}},  even });

            $fdisplay(fh_z_signed, "%0t,%0d,%.8f,%0d,%.8f", $time, $signed(in), rin_s, zout_i_s, rz_s);
            $fdisplay(fh_u_signed, "%0t,%0d,%.8f,%0d,%.8f", $time, $signed(in), rin_s, uout_i_s, ru_s);
            $fdisplay(fh_e_signed, "%0t,%0d,%.8f,%0d,%.8f", $time, $signed(in), rin_s, eout_i_s, re_s);
        end
    endtask

    task log_unsigned;
        real rin_u, rz_u, ru_u, re_u;
        integer zout_i_u, uout_i_u, eout_i_u;
        begin
            rin_u = in_fixed_to_real_u(in);
            rz_u  = out_fixed_to_real_u(zero1);
            ru_u  = out_fixed_to_real_u(upper1);
            re_u  = out_fixed_to_real_u(even1);

            // Print as unsigned ints
            zout_i_u = zero1;
            uout_i_u = upper1;
            eout_i_u = even1;

            $fdisplay(fh_z_unsigned, "%0t,%0d,%.8f,%0d,%.8f", $time, in, rin_u, zout_i_u, rz_u);
            $fdisplay(fh_u_unsigned, "%0t,%0d,%.8f,%0d,%.8f", $time, in, rin_u, uout_i_u, ru_u);
            $fdisplay(fh_e_unsigned, "%0t,%0d,%.8f,%0d,%.8f", $time, in, rin_u, eout_i_u, re_u);
        end
    endtask

    task log_all;
        begin
            log_signed();
            log_unsigned();
        end
    endtask

    // -------------- Stimulus --------------
    initial begin
        in = 1'b0;

        // Settle / pipeline warmup
        repeat (2) @(posedge CLK);

        // Basic positives
        drive_and_log(16'd64);    //  0.25
        drive_and_log(16'd128);   //  0.50
        drive_and_log(16'd192);   //  0.75

        // Guard/sticky exercises (WF=8, WR=3 => DROP=5)
        drive_and_log(16'd16);    // + exact tie (lower 5 bits = 10000b)
        drive_and_log(16'd18);    // + > half
        drive_and_log(16'd15);    // + < half

        // Negatives (for SIGNED=1 path)
        drive_and_log(-16'sd64);   // -0.25
        drive_and_log(-16'sd128);  // -0.50
        drive_and_log(-16'sd48);   // - exact tie

        repeat (4) @(posedge CLK);

        // Close files
        $fclose(fh_z_signed); $fclose(fh_u_signed); $fclose(fh_e_signed);
        $fclose(fh_z_unsigned); $fclose(fh_u_unsigned); $fclose(fh_e_unsigned);

        $finish;
    end

    task drive_and_log(input [WL-1:0] val);
        begin
            in = val;
            repeat(3) @(posedge CLK);       // increase cycles here if funcApprox_top is deeper
            log_all();
        end
    endtask

endmodule
