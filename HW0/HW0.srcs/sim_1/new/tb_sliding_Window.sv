`timescale 1ns / 1ps

module tb_sliding_Window;

    parameter WL = 8, LENGTH = 4, DEPTH = 8;
    reg [WL-1:0] DATA;
    reg CLK, RST;
    wire [WL-1:0] DOUT;
    
    sliding_Window #(.WL(WL),.LENGTH(LENGTH), .DEPTH(DEPTH)) DUT (.DATA(DATA), .CLK(CLK), .RST(RST), .DOUT(DOUT));
    
    parameter halfCLK_T = 5;
    initial begin: ClockGenerator
        CLK = 1'b0;
        forever #halfCLK_T CLK = ~CLK;
    end
    
    integer file;
    
    initial begin
    
        file = $fopen("movingAverageOutput.txt", "w");  // OPEN FILE
        if (file == 0) begin
            $display("ERROR: Could not open file.");    // ERROR HANDLE IF FILE CAN'T OPEN
            $finish;
        end
        
        $fdisplay(file, " input     | output");         // HEADER
    end
    always @(posedge CLK) begin
        if (file !=0) begin
            $fdisplay(file," %0*b      | %0*b ",DATA, DOUT);
        end
    end
    
    initial begin    
        RST = 1;
        repeat(2) @(posedge CLK);
        RST = 0;
        
        DATA = 8'd2;
        @(posedge CLK);
        DATA = 8'd3;
        @(posedge CLK);
        DATA = 8'd4;
        @(posedge CLK);
        DATA = 8'd5;
        @(posedge CLK);
        DATA = 8'd6; 
        @(posedge CLK);
        DATA = 8'd8;
        repeat (3) @(posedge CLK);
        
        $fclose(file);
        $display("Simulation finished, results written to movingAverageOutput.txt");
        $finish;
   end
    
endmodule
