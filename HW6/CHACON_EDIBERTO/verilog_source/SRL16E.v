`timescale 1ns / 1ps
module SRL16E #(
    parameter WIDTH = 16,
    parameter INIT = 16'h0000
) (
    input CLK,
    input CE,
    input [WIDTH-1:0] D,
    output [WIDTH-1:0] Q,
    input A0,
    input A1,
    input A2,
    input A3
);
    
    // Implementation of SRL16 primitive
    // Note: This is a behavioral model. In actual FPGA implementation,
    // Xilinx SRL16E primitive would be instantiated.
    
    reg [WIDTH-1:0] shift_reg [0:15];
    wire [3:0] address = {A3, A2, A1, A0};
    
    integer i;
    
    // Initialize shift register
    initial begin
        for (i = 0; i < 16; i = i + 1) begin
            shift_reg[i] = INIT[WIDTH-1:0];
        end
    end
    
    // Shift register operation
    always @(posedge CLK) begin
        if (CE) begin
            for (i = 15; i > 0; i = i - 1) begin
                shift_reg[i] <= shift_reg[i-1];
            end
            shift_reg[0] <= D;
        end
    end
    
    // Output based on address
    assign Q = shift_reg[address];
    
endmodule