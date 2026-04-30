`timescale 1ns / 1ps

module tb_FIFO;

parameter WL = 4;
parameter N = 4;

reg CLK, PUSH, POP;
reg [WL-1 : 0] Din;

wire FULL, EMPTY;
wire [WL-1 : 0] Dout;

parameter halfCLK = 5;
integer clk_T = halfCLK*2;
integer k;

behavioral_FIFO #(.WL(WL), .N(N)) uut  (.CLK(CLK), .PUSH(PUSH), .POP(POP),
                                        .Din(Din), .Dout(Dout), .FULL(FULL), .EMPTY(EMPTY));
                                        
initial begin : ClockGenerator
    CLK = 1'b0;
    forever #halfCLK CLK = ~CLK;
end

initial begin
    @(posedge CLK) PUSH = 1; Din = 3; 
    @(posedge CLK) Din = 4;
    @(posedge CLK) PUSH = 0; POP = 1; 
    @(posedge CLK) POP = 0; PUSH = 1; Din = 7;
    @(posedge CLK) Din = 6;
    @(posedge CLK) Din = 2;
    @(posedge CLK) Din = 1;
    for (k = 0; k <= 5; k = k + 1) begin
        @(posedge CLK) PUSH = 0; POP = 1;
    end
$finish;
end
endmodule
