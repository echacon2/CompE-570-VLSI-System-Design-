`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module coeff_ROM #(parameter N = 16, WL = 32) 
                  ( 
                    input [$clog2(N)-1:0] index, 
                    output reg [WL-1:0] coeff
                  );
       
       reg [WL-1:0] coeffLUT [0:N-1];
       
       initial begin
            $readmemh ("coeffs.mem", coeffLUT);
            #1;
            $display("coeff0=%h coeff1=%h coeff2=%h ...", coeffLUT[0], coeffLUT[1], coeffLUT[2]);
       end
       
       always @* begin : COEFFICIENT
            coeff = coeffLUT[index];
       end
endmodule