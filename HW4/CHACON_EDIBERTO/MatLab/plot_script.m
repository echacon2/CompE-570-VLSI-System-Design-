% compare_fir_results_reg_only.m
% Uses ONLY FIR_reg_out.txt (Verilog REG), compares vs MATLAB FIR and MA (L=4)

%% ---- Paths (edit if needed) ----
infile   = 'Neural_Signal_Sample.txt';   % one signed integer per line (Q2.10)
out_reg  = 'FIR_reg_out.txt';            % from tb_FIR_reg_...
out_csv  = 'All_Filter_Results_REG.csv'; % consolidated output (REG only)

%% ---- Fixed-point scales ----
FX_X_F  = 10;           % Q(2.10) input scale
FX_Y_F  = 10;           % Q(2.10) output scale
sx = 2^FX_X_F;
sy = 2^FX_Y_F;

%% ---- Load input and Verilog outputs ----
x_i   = readmatrix(infile);     % integers
yreg_i = readmatrix(out_reg);   % integers

if isempty(x_i), error('Input file is empty or not found: %s', infile); end
if isempty(yreg_i)
    error('FIR_reg_out.txt is empty or missing. Run your Verilog REG TB first.');
end

x    = double(x_i)    / sx;     % Q2.10 -> real
yreg = double(yreg_i) / sy;     % Q2.10 -> real

%% ---- FIR coefficients (from your Verilog a[1..6], Q1.15) ----
coeff_hex = {'D7AC','E464','AE68','5198','1B9C','2854'};
ci = double(typecast(uint16(hex2dec(coeff_hex)),'int16')); % signed
a  = ci / 2^15;     % Q1.15 -> real

%% ---- MATLAB filters ----
y_fir = filter(a, 1, x);               % FIR with same taps
L = 4;
y_ma  = filter(ones(1,L)/L, 1, x);     % moving average

%% ---- Auto-align MATLAB vs Verilog REG ----
align = @(ref, sig) local_align(ref, sig);   % helper below

[delay_reg_fir, y_fir_al, yreg_al] = align(y_fir, yreg);
[delay_reg_ma,  y_ma_al,  yreg_al2] = align(y_ma,  yreg);

% Choose pair for abs-diff subplot (MATLAB FIR vs Verilog REG by default)
minlen = min(length(y_fir_al), length(yreg_al));
absdiff = abs(y_fir_al(1:minlen) - yreg_al(1:minlen));

%% ---- Plots ----
figure('Name','FIR / Moving Average vs Verilog REG','Color','w');

% 1) MATLAB FIR vs Verilog FIR (REG)
subplot(3,1,1);
N1 = min(length(y_fir_al), length(yreg_al));
plot(y_fir_al(1:N1), 'LineWidth',1.0); hold on;
plot(yreg_al(1:N1),  'LineWidth',1.0);
grid on; xlabel('Sample'); ylabel('Amplitude');
title(sprintf('MATLAB FIR vs Verilog FIR (REG)  |  delay=%d', delay_reg_fir));
legend('MATLAB FIR (aligned)','Verilog FIR REG','Location','best');

% 2) MATLAB Moving Average (L=4) vs Verilog FIR (REG)
subplot(3,1,2);
N2 = min(length(y_ma_al), length(yreg_al2));
plot(y_ma_al(1:N2),  'LineWidth',1.0); hold on;
plot(yreg_al2(1:N2), 'LineWidth',1.0);
grid on; xlabel('Sample'); ylabel('Amplitude');
title(sprintf('MATLAB Moving Average (L=4) vs Verilog FIR (REG)  |  delay=%d', delay_reg_ma));
legend('MATLAB MA (aligned)','Verilog FIR REG','Location','best');

% 3) Absolute difference (MATLAB FIR vs Verilog REG)
subplot(3,1,3);
plot(absdiff, 'LineWidth',1.0);
grid on; xlabel('Sample'); ylabel('|difference|');
title('Absolute Difference: MATLAB FIR vs Verilog FIR (REG)');

%% ---- Write single consolidated output file (REG only) ----
% For the CSV, align lengths conservatively to the shortest available
K = min([length(x), length(y_fir), length(y_ma), length(yreg)]);
T = (1:K).';
Tcsv = table(T, ...
    x(1:K), ...
    y_fir(1:K), ...
    y_ma(1:K), ...
    yreg(1:K), ...
    'VariableNames', {'sample','x_real','matlab_fir','matlab_ma','verilog_fir_reg'});
writetable(Tcsv, out_csv);

fprintf('Done.\nDelays (samples): FIR-vs-REG=%d, MA-vs-REG=%d\n', delay_reg_fir, delay_reg_ma);
fprintf('Results written to %s\n', out_csv);

%% ================= helpers =================
function [d, ref_al, sig_al] = local_align(ref, sig)
    % Aligns 'ref' (MATLAB) and 'sig' (Verilog), returns delay d (samples)
    ref = ref(:); sig = sig(:);

    if isempty(sig) || isempty(ref)
        d = 0; ref_al = ref; sig_al = sig; return;
    end

    % Prefer finddelay if available (works with different lengths)
    if exist('finddelay','file') == 2
        d = finddelay(ref, sig);
    else
        % Remove DC (helps correlation peak if signals have offsets)
        refz = ref - mean(ref);
        sigz = sig - mean(sig);

        % Use 'none' when lengths differ
        [c,lags] = xcorr(refz, sigz, 'none');   % <-- key change
        [~,idx]  = max(abs(c));                 % use abs to be robust to sign
        d = lags(idx);
    end

    % Build aligned/truncated outputs
    if d >= 0
        % sig lags ref by d -> drop first d of ref
        N = min(length(ref)-d, length(sig));
        if N < 1, ref_al = []; sig_al = []; return; end
        ref_al = ref(1+d : d+N);
        sig_al = sig(1:N);
    else
        % sig leads ref by -d -> drop first -d of sig
        N = min(length(ref), length(sig)+d);
        if N < 1, ref_al = []; sig_al = []; return; end
        ref_al = ref(1:N);
        sig_al = sig(1-d : (1-d)+N-1);
    end
end
