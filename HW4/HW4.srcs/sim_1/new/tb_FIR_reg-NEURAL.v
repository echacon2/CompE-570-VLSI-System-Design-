`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module tb_FIR_reg_NEURAL;
    parameter X_I = 2, X_F = 10;
    parameter TAPS = 6;
    parameter A_I = 1, A_F = 15;
    
    parameter WL = X_I + X_F;
    
    reg CLK, RST;
    reg signed [WL-1:0] x; 
    wire signed [WL-1:0] y;
    
    FIR_reg #(.WI(X_I), .WF(X_F), .N(TAPS), .WI_coeff(A_I), .WF_coeff(A_F))
            DUT (.CLK(CLK), .RST(RST), .x(x), .y(y));
    
    initial CLK = 0;
    always #5 CLK = ~CLK;
    
    integer fin, fout; 
    integer rv;
    integer sample; 

    integer i;
    initial begin
        // open files
        fin  = $fopen("Neural_Signal_Sample.txt","r");
        if (fin == 0) begin
            $fatal(1, "Could not open input file Neural_Signal_Sample.txt");
        end
        fout = $fopen("FIR_reg_out.txt","w");
        if (fout == 0) begin
            $fatal(1, "Could not open output file FIR_reg_out.txt");
        end

        // reset
        RST = 1'b1;
        x   = 1'b0;
        repeat (3) @(posedge CLK);
        RST = 1'b0;

        // stream inputs, one per clock
        while (!$feof(fin)) begin
            rv = $fscanf(fin, "%d\n", sample);
            if (rv == 1) begin
                x <= sample;               // sign-truncate into WL
            end else begin
                // skip malformed/blank line
                x <= 1'b0;
            end
            @(posedge CLK);
            // write output for this cycle
            $fwrite(fout, "%0d\n", $signed(y));
        end

        // flush pipeline (extra outputs after last input)
        repeat (TAPS+4) begin
            x <= 1'b0;
            @(posedge CLK);
            $fwrite(fout, "%0d\n", $signed(y));
        end

        $fclose(fin);
        $fclose(fout);
        $finish;

    end    
endmodule
