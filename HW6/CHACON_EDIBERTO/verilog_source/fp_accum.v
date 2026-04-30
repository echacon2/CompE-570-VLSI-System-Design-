`timescale 1ns / 1ps
module fp_accum #(
    parameter DATA_WIDTH = 32,
    parameter ACC_WIDTH = 40
) (
    input clk,
    input reset,
    input signed [DATA_WIDTH-1:0] data_in,
    input data_valid,
    output reg signed [ACC_WIDTH-1:0] accum_out,
    output reg accum_valid
);
    
    reg signed [ACC_WIDTH-1:0] accumulator;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            accumulator <= 0;
            accum_out <= 0;
            accum_valid <= 0;
        end else begin
            accum_valid <= 0;
            
            if (data_valid) begin
                accumulator <= accumulator + data_in;
                accum_out <= accumulator + data_in;
                accum_valid <= 1'b1;
            end
        end
    end
    
endmodule