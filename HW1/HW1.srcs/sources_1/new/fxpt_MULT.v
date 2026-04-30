`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// FIXED POINT MULTIPLIER
// PARAMETERS: WI1, WF1, WI2, WF2, WIO, WFO
// INPUTS: in1, in2
// OUTPUTS: out, OVF
// DESCRIPTION:
//   Parametric fixed-point multiplier.  Handles sign/zero extension,
//   fractional truncation/extension, and overflow detection.
//////////////////////////////////////////////////////////////////////////////////
module fxpt_MULTIPLIER #(
    parameter WI1 = 4, WF1 = 4,
              WI2 = 4, WF2 = 4,
              WIO = 5, WFO = 5
)(
    input  signed [WI1+WF1-1:0] in1,
    input  signed [WI2+WF2-1:0] in2,
    input  CLK,
    output reg signed [WIO+WFO-1:0] out,
    output wire OVF
);
    // ---- Derived internal widths ----
    localparam intMAX = WI1 + WI2;     // integer bits (no +1, product already covers sign)
    localparam fMAX   = WF1 + WF2;     // fractional bits multiply combine

    // ---- Internal signals ----
    reg  signed [intMAX+fMAX-1:0] product;
    wire signed [WIO+WFO-1:0] tempOut;

    // === 1) Multiply (combinational) ===
    always @* begin
        product = in1 * in2;
        // product has total width = (WI1+WF1) + (WI2+WF2)
        // The effective integer part has intMAX bits and fraction has fMAX bits
    end

    // === 2) Fractional field adjustment ===
    generate
        if (WFO > fMAX) begin : frac_extend
            assign tempOut[WFO-1:0] = {product[fMAX-1:0], {(WFO-fMAX){1'b0}}};
        end else begin : frac_truncate
            // Take WFO bits from the top of the fractional field
            assign tempOut[WFO-1:0] = product[fMAX-1 -: WFO];
        end
    endgenerate

    // === 3) Integer field sizing + overflow check ===
    generate
        if (WIO >= intMAX) begin : int_extend
            // Sign-extend integer field
            assign tempOut[WIO+WFO-1:WFO] =
                {{(WIO-intMAX){product[fMAX+intMAX-1]}},
                 product[fMAX+intMAX-1:fMAX]};
            assign OVF = 1'b0;
        end else begin : int_shrink
            // Keep sign bit + next (WIO-1) bits
            assign tempOut[WIO+WFO-1:WFO] =
                {product[fMAX+intMAX-1],
                 product[fMAX+intMAX-2 -: (WIO-1)]};

            // Overflow if discarded MS bits differ from sign
            wire [intMAX-WIO-1:0] chopped =
                product[fMAX+intMAX-1 : fMAX+WIO];
            assign OVF =
                |(chopped ^ {(intMAX-WIO){product[fMAX+intMAX-1]}});
        end
    endgenerate

    // === 4) Registered output ===
    always @(posedge CLK)
        out <= tempOut;

endmodule
