
`timescale 1ns / 1ps
// Rounding from Q(WI.WF) to Q(WI.WR)
// WL must equal WI + WF.
// Outputs are WI + WR wide.

module rounding #(
    parameter integer WL     = 16,  // total input width
    parameter integer WR     = 3,   // output fractional bits
    parameter integer WI     = 8,   // integer bits
    parameter integer WF     = 8,   // input fractional bits
    parameter integer SIGNED = 1    // 1 = two's complement signed, 0 = unsigned
)(
    input  wire [WL-1:0]                y,   // Q(WI.WF)
    output reg  [(WI+WR)-1:0]           y_z, // toward zero
    output reg  [(WI+WR)-1:0]           y_u, // half-up (ties away from zero)
    output reg  [(WI+WR)-1:0]           y_e  // nearest-even
);

    localparam integer WO   = WI + WR;       // output width
    localparam integer DROP = WF - WR;       // LSBs to drop

    // Basic protections
    // If WR > WF, we treat DROP < 0 as "no drop" here to stay index-safe.
    // For strict designs, assert(WF >= WR) in simulation.
    wire drop_nonneg = (WF >= WR);

    // Keep upper WO bits (after dropping the lower DROP bits)
    wire [WO-1:0] keep = drop_nonneg ? y[WL-1 -: WO] : 
                          // If WR > WF, zero-extend on the right (rare usage)
                          { y[WL-1 -: (WI+WF)], { (WR-WF){1'b0} } };

    // Rounding flags (only meaningful if DROP > 0)
    wire guard  = (drop_nonneg && (DROP > 0)) ? y[DROP-1]          : 1'b0; // bit just below new LSB
    wire sticky = (drop_nonneg && (DROP > 1)) ? (|y[DROP-2:0])     : 1'b0; // OR of lower dropped bits
    wire lsb    = keep[0];

    // Sign
    wire sign = (SIGNED != 0) ? y[WL-1] : 1'b0;

    // Wide temps for +/- 1 ulp of output
    wire [WO:0] keep_plus1  = {1'b0, keep} + {{WO{1'b0}}, 1'b1};
    wire [WO:0] keep_minus1 = {1'b0, keep} - {{WO{1'b0}}, 1'b1};

    // Helper: any dropped bit set?
    wire any_dropped = (drop_nonneg && (DROP > 0)) ? (guard | sticky) : 1'b0;

    always @* begin
        // -------- 1) Toward zero --------
        if (SIGNED && sign) begin
            // Negative numbers: truncation floors; to go toward zero, bump up magnitude
            // if any dropped bits are 1 (i.e., value was more negative than the kept part).
            if (any_dropped)
                y_z = keep_plus1[WO-1:0];
            else
                y_z = keep;
        end else begin
            // Unsigned or positive: simple truncation equals toward zero
            y_z = keep;
        end

        // -------- 2) Half-up (ties away from zero) --------
        if (!drop_nonneg || DROP == 0) begin
            y_u = keep; // nothing to round
        end else begin
            if (!sign) begin
                // Positive: add 1 if guard==1 (>= .5 ulp)
                y_u = guard ? keep_plus1[WO-1:0] : keep;
            end else begin
                // Negative: ties go AWAY from zero -> decrement (more negative) if guard==1
                y_u = guard ? keep_minus1[WO-1:0] : keep;
            end
        end

        // -------- 3) Nearest-even --------
        if (!drop_nonneg || DROP == 0) begin
            y_e = keep;
        end else begin
            // "Round" when strictly greater than half, or tie with odd LSB:
            // round = guard && (sticky || lsb)
            // For negatives, rounding goes toward -inf (decrement); for positives, increment.
            if (guard && (sticky || lsb)) begin
                y_e = sign ? keep_minus1[WO-1:0] : keep_plus1[WO-1:0];
            end else begin
                y_e = keep;
            end
        end
    end
endmodule







//`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////////

//module rounding #(parameter WL = 16, WR = 3, WI = 8, WF = 8, SIGNED = 1)
//                 (input [WL - 1 : 0] y,
//                  output reg [WI - 1 : 0] y_z,
//                  output reg [(WI+WR) - 1 : 0] y_u,
//                  output reg [(WI+WR) - 1 : 0] y_e
//                 );
//       reg [(WI+WR) - 1 : 0] temp;
//       always @* begin
//            y_z = y[WL-1 -: WI];                            // ROUND TOWARD ZERO
//            temp = {y[WL-1 -: (WI+WR+1)]} + 1'b1;            // ROUND HALF-UP
//            y_u = temp[WL-1 -: (WI+WR)];                     
//            if ( y[(WL-1)-WI-WR-1] == 0 )                   // ROUND HALF-EVEN
//                y_e = y[WL-1 -: (WI+WR)];
//            else if ( y[(WL-1)-WI-WR-1] == 1 && y[(WL-1)-WI-WR-2] == 1 ) begin
//                temp = y[(WL-1) -: (WI+WR+1)] + 1'b1;
//                y_e = temp[(WL-1) -: (WI+WR)];
//            end
//            else if ( y[(WL-1)-WI-WR-1] == 1 && y[(WL-1)-WI-WR-2] == 0 )
//                y_e = {y[(WL-1) -: (WI+WR-1)], 1'b0};                 
//       end 
//endmodule
