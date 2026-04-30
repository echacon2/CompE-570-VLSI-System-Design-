`timescale 1ns / 1ps
module srl16_chain #(
    parameter WIDTH = 24,
    parameter DEPTH = 63
) (
    input clk,
    input ce,
    input [WIDTH-1:0] din,
    output [WIDTH-1:0] dout
);
    
    // Implementation of SRL16 chain
    // For DEPTH=63, we need 4 SRL16s in series (16×4=64 taps)
    wire [WIDTH-1:0] srl_stages [0:3];
    
    // First SRL16
    SRL16E #(
        .WIDTH(WIDTH)
    ) srl_stage0 (
        .CLK(clk),
        .CE(ce),
        .D(din),
        .Q(srl_stages[0]),
        .A0(1'b0), .A1(1'b0), .A2(1'b0), .A3(1'b0)
    );
    
    // Remaining SRL16 stages
    genvar i;
    generate
        for (i = 1; i < 4; i = i + 1) begin : SRL_CHAIN
            SRL16E #(
                .WIDTH(WIDTH)
            ) srl_stage (
                .CLK(clk),
                .CE(ce),
                .D(srl_stages[i-1]),
                .Q(srl_stages[i]),
                .A0(1'b0), .A1(1'b0), .A2(1'b0), .A3(1'b0)
            );
        end
    endgenerate
    
    // Additional register for exact 63-tap delay
    reg [WIDTH-1:0] final_reg;
    always @(posedge clk) begin
        if (ce) begin
            final_reg <= srl_stages[3];
        end
    end
    
    assign dout = final_reg;
    
endmodule