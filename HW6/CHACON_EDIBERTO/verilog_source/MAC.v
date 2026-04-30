`timescale 1ns / 1ps
module MAC #(
    parameter DATA_WIDTH = 16,
    parameter COEFF_WIDTH = 16,
    parameter ACC_WIDTH = 40
) (
    input clk,
    input reset,
    input signed [DATA_WIDTH-1:0] data_in,
    input signed [COEFF_WIDTH-1:0] coeff_in,
    input mac_enable,
    input clear_acc,
    output reg signed [ACC_WIDTH-1:0] mac_out,
    output reg mac_valid
);
    
    // Internal signals
    wire signed [DATA_WIDTH+COEFF_WIDTH-1:0] product;
    reg signed [ACC_WIDTH-1:0] accumulator;
    
    // Instantiate multiplier
    fp_mult #(
        .INPUT_WIDTH(DATA_WIDTH),
        .OUTPUT_WIDTH(DATA_WIDTH+COEFF_WIDTH)
    ) multiplier (
        .a(data_in),
        .b(coeff_in),
        .product(product)
    );
    
    // Accumulation logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            accumulator <= 0;
            mac_out <= 0;
            mac_valid <= 0;
        end else begin
            mac_valid <= 0;
            
            if (clear_acc) begin
                accumulator <= 0;
            end else if (mac_enable) begin
                accumulator <= accumulator + product;
                mac_out <= accumulator + product;
                mac_valid <= 1'b1;
            end
        end
    end
    
endmodule