module CORDIC
#(parameter WL=10, FRAC=8, N=10)
(
    input                     clk,
    input                     rst,
    input                     start,                   // begin
    input  signed [WL-1:0]    angle,                   // Q1.8 radians
    output reg                valid,                   // 1-cycle when done
    output reg signed [WL-1:0] sine,                   // Q1.8
    output reg signed [WL-1:0] cosine                  // Q1.8
);

    reg signed [WL-1:0] x, y, z;
    reg signed [WL-1:0] x_next, y_next, z_next;
    reg signed [WL-1:0] xs, ys;       
    reg [3:0]           k;       
    reg                 busy;

    // Direction from sign of residual angle
    wire signed [1:0] d = z[WL-1] ? -1 : 1;

    // atan(2^-k) LUT in Q1.8 (10-bit words)
    integer t;
    reg  signed [WL-1:0] gammaLUT [0:N-1];
    initial begin
        for (t = 0; t < N; t = t + 1) gammaLUT[t] = 1'b0;
        $readmemh("LUT.mem", gammaLUT);
    end
    // Pre-scale K ≈ 0.607252935 in Q1.8 → 10'sd155
    localparam signed [WL-1:0] K_Q = 10'sd155;

    // -------- Combinational next-state --------
    always @* begin
        xs     = x >>> k;
        ys     = y >>> k;
        x_next = x - (d * ys);
        y_next = y + (d * xs);
        z_next = z - (d * gammaLUT[k]);
    end

    // -------- Registers / control --------
    always @(posedge clk) begin
        if (rst) begin
            busy   <= 1'b0; valid <= 1'b0; k <= 4'd0;
            x <= 0; y <= 0; z <= 0; sine <= 0; cosine <= 0;
        end else begin
            valid <= 1'b0;
            if (start && !busy) begin
                x <= K_Q; y <= 0; z <= angle; k <= 4'd0; busy <= 1'b1;
            end else if (busy) begin
                x <= x_next; y <= y_next; z <= z_next;
                if (k == N-1) begin
                    busy   <= 1'b0;
                    valid  <= 1'b1;
                    cosine <= x_next;
                    sine   <= y_next;
                end else begin
                    k <= k + 1'b1;
                end
            end
        end
    end
endmodule
