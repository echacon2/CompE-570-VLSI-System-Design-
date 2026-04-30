function [sin_q, cos_q] = CORDIC(angle_q, atan_q, K_Q, N)
    % CORDIC rotation in Q1.8, mirroring your Verilog datapath
    SCALE = 256;                  % 2^8
    M     = numel(angle_q);
    sin_q = zeros(1,M,'int16');
    cos_q = zeros(1,M,'int16');

    for j = 1:M
        x = K_Q;                  % start at (K,0)
        y = int16(0);
        z = angle_q(j);

        for k = 0:N-1
            d  = int16(1); if z < 0, d = int16(-1); end
            xs = bitshift(x, -k);   % arithmetic right shift for int16
            ys = bitshift(y, -k);

            x  = int16(x - d*ys);
            y  = int16(y + d*xs);
            z  = int16(z - d*atan_q(k+1));
        end

        cos_q(j) = x;
        sin_q(j) = y;
    end
end