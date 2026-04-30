`timescale 1ns / 1ps
module fp_mult #(
    parameter INPUT_WIDTH = 16,
    parameter OUTPUT_WIDTH = 32
) (
    input signed [INPUT_WIDTH-1:0] a,
    input signed [INPUT_WIDTH-1:0] b,
    output signed [OUTPUT_WIDTH-1:0] product
);
    
    // Fixed-point multiplication with full precision
    wire signed [2*INPUT_WIDTH-1:0] full_product = a * b;
    
    // For Q1.15 format multiplication, result is Q2.30
    // We can extract the appropriate bits based on fixed-point format
    assign product = full_product[OUTPUT_WIDTH-1:0];
    
endmodule