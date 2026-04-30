`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module segment_decoder #(parameter N = 16, WL = 16) 
                       (
                           input [WL-1:0] x,
                           output reg [$clog2(N)-1:0] index
                       );
    
    reg [WL-1:0] segments [0: N-1]; 
    initial begin
        $readmemh("segments.mem", segments);
        #1;
        $display("seg0=%h seg1=%h seg2=%h ...", segments[0], segments[1], segments[2]);
    end
    
    integer i;
    always @* begin : DECODER
        index = 0;
        for (i = 0; i < N-1; i = i + 1) begin
            if ( x <= segments[i] ) begin
                index = i;
                disable DECODER;
            end
        end
    end
endmodule
