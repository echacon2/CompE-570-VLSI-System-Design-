`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module segment_decoder #(parameter N = 16, WL = 16) (input x,
                       output index
                       );
    
    reg [WL-1:0] segments [0: N-1]; 
    initial $readmemh("segments.mem", segments);
    reg out;
    integer i;
    always @* begin
        for (i = 0; i <= N-1; i = i + 1) begin
            if ( x <= segments[i])
                out = i;
        end
    end
    assign index = out;
endmodule
