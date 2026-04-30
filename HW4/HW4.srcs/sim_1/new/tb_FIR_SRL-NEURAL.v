`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Vivado-safe FIR_SRL testbench (.v compatible)
//////////////////////////////////////////////////////////////////////////////////
module tb_FIR_SRL_NEURAL;

    // ---- Parameters ----
    parameter X_I = 2, X_F = 10;
    parameter TAPS = 6;
    parameter A_I = 1, A_F = 15;
    parameter WL = X_I + X_F;

    // ---- Signals ----
    reg CLK, RST, CE;
    reg  signed [WL-1:0] x;
    wire signed [WL-1:0] y;

    // ---- Instantiate DUT ----
    FIR_SRL #(
        .WI(X_I), .WF(X_F), .N(TAPS),
        .WI_coeff(A_I), .WF_coeff(A_F)
    ) DUT (
        .CLK(CLK),
        .RST(RST),
        .CE(CE),
        .x(x),
        .y(y)
    );

    // ---- Clock Generation ----
    initial CLK = 1'b0;
    always #5 CLK = ~CLK;   // 100 MHz clock

    // ---- File I/O ----
    integer fin, fout;
    integer rv;
    integer sample;
    integer fed_cnt, out_cnt;
    integer warmup;

    initial begin
        warmup = TAPS + 8;
        fed_cnt = 0;
        out_cnt = 0;

        // Open files
        fin = $fopen("Neural_Signal_Sample.txt", "r");
        if (fin == 0) begin
            $display("ERROR: Cannot open Neural_Signal_Sample.txt");
            $finish;
        end

        fout = $fopen("FIR_SRL_out.txt", "w");
        if (fout == 0) begin
            $display("ERROR: Cannot open FIR_SRL_out.txt");
            $finish;
        end

        // Initialize
        CE  = 1'b1;
        RST = 1'b1;
        x   = {WL{1'b0}};
        repeat (3) @(posedge CLK);
        RST = 1'b0;

        // Preload zeros to clear SRLs
        repeat (2) @(posedge CLK);

        // Stream input samples
        while (!$feof(fin)) begin
            rv = $fscanf(fin, "%d\n", sample);
            if (rv == 1)
                x = sample;
            else
                x = {WL{1'b0}};

            @(posedge CLK);
            $fwrite(fout, "%0d\n", $signed(y));
            fed_cnt = fed_cnt + 1;
            out_cnt = out_cnt + 1;
        end

        // Flush pipeline tail
        repeat (warmup) begin
            x = {WL{1'b0}};
            @(posedge CLK);
            $fwrite(fout, "%0d\n", $signed(y));
            out_cnt = out_cnt + 1;
        end

        $display("Simulation complete. Fed %0d samples, wrote %0d lines to FIR_SRL_out.txt",
                  fed_cnt, out_cnt);

        $fclose(fin);
        $fclose(fout);
        $finish;
    end

endmodule
