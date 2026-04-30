function CORDIC_PLOTS()
    WL   = 10;              % datapath width
    FRAC = 8;               % Q1.8
    N    = 10;              % iterations
    SCALE = 2^FRAC;

    %% CORDIC gain (pre-scale): K ≈ 0.607252935 -> Q1.8 = 155
    K_Q = int16(155);

    % atan(2^-k) LUT in Q1.8 (decimal). 
    atan_q = int16([201 119 63 32 16 8 4 2 1 0]);

    %% 256 ANGLES TESTED
    angles_rad = linspace(-0.98*pi/2, 0.98*pi/2, 256);

    %% quantize to Q1.8
    angle_q = int16(round(angles_rad * SCALE));

    %% run CORDIC in Q1.8
    [sin_q, cos_q] = CORDIC(angle_q, atan_q, K_Q, N);

    %% convert back to real for comparison
    s_fix = double(sin_q) / SCALE;
    c_fix = double(cos_q) / SCALE;

    s_ref = sin(double(angle_q) / SCALE);
    c_ref = cos(double(angle_q) / SCALE);

    err_s = abs(s_fix - s_ref);
    err_c = abs(c_fix - c_ref);

    %% plots: Verilog-style (fixed) vs MATLAB, then absolute error
    t = double(angle_q) / SCALE;       % radians

    figure('Name','CORDIC Q1.8 vs MATLAB');
    subplot(3,1,1);
    plot(t, s_ref, '-o'); hold on; plot(t, s_fix, 'x-'); grid on;
    legend('MATLAB sin','CORDIC Q1.8','Location','best');
    xlabel('angle [rad]'); ylabel('sin');

    subplot(3,1,2);
    plot(t, c_ref, '-o'); hold on; plot(t, c_fix, 'x-'); grid on;
    legend('MATLAB cos','CORDIC Q1.8','Location','best');
    xlabel('angle [rad]'); ylabel('cos');

    subplot(3,1,3);
    plot(t, err_s, '-o'); hold on; plot(t, err_c, '-x');
    yline(1/SCALE,'--','1 LSB'); grid on;
    legend('|sin error|','|cos error|','Location','best');
    xlabel('angle [rad]'); ylabel('absolute error');

    %% also write an HDL-like .mem-style text (10-bit hex, one line per angle)
    fid = fopen('CORDIC_OUTPUT.mem','w');
    for i = 1:numel(angle_q)
        ang_hex = dec2hex(typecast(angle_q(i),'uint16'), 3);
        sin_hex = dec2hex(typecast(sin_q(i)  ,'uint16'), 3);
        cos_hex = dec2hex(typecast(cos_q(i)  ,'uint16'), 3);
        es_q = int16(round(err_s(i) * SCALE));  % abs error in Q1.8
        ec_q = int16(round(err_c(i) * SCALE));
        es_hex = dec2hex(typecast(es_q,'uint16'), 3);
        ec_hex = dec2hex(typecast(ec_q,'uint16'), 3);
        fprintf(fid, '%s %s %s %s %s\n', ang_hex, sin_hex, cos_hex, es_hex, ec_hex);
    end
    fclose(fid);

    fprintf('Wrote plots, cordic_results_q1_8.csv, and cordic_results_q1_8.mem\n');
end


