`timescale 1ns / 1ps

module tb_sliding_Window_largeData;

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
    
    initial begin
        RST = 1;
        @(posedge CLK);
        @(posedge CLK);
        RST = 0;
        DATA = 2;
        @(posedge CLK);
        DATA = 3;
        @(posedge CLK);
        DATA = 4;
        @(posedge CLK);
        DATA = 5;
        @(posedge CLK);
        DATA = 6; 
        @(posedge CLK);
        DATA = 8;
        repeat (3) @(posedge CLK);
        
        $finish;
   end
