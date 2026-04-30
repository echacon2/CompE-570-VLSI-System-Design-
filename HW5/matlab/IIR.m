function IIR
M=4; WI=2; WF=14; WL=WI+WF; SOS_WI=2; SOS_WF=10;

% ---- Load uploaded coeffs/scales ----
S = load('Quantized_LPF_SOS.mat');
SOS = S.sos; g = S.g(:);

b0 = SOS(:,1);
b1 = SOS(:,2)./b0;   b2 = SOS(:,3)./b0;
a1 = SOS(:,5);       a2 = SOS(:,6);
g(2:end) = g(2:end).*b0;

% ---- Load signal ----
x = readmatrix('Neural_Signal_Sample.txt'); 
x = double(x(:));

% ---- Tiny fixed-point helpers ----
toQ   = @(v,WI,WF) cast(max(min(round(v*2^WF), 2^(WI+WF-1)-1), -2^(WI+WF-1)),'int32');
hexw  = @(v,WL) upper(dec2hex(mod(double(v),2^WL),ceil(WL/4)));
wmem  = @(f,lines) (fclose(fopen(f,'w'))|cellfun(@(s)fprintf(fopen(f,'a'),'%s\n',s),cellstr(lines)));
mul64 = @(a,b) int64(a).*int64(b);
slice = @(w,WFwide,WIO,WFO) cast(max(min(bitsra(w,WFwide-WFO),2^(WIO+WFO-1)-1),-2^(WIO+WFO-1)),'int32');

% ---- Quantize and write mem files (Q2.14) ----
a1_q=toQ(a1,WI,WF); a2_q=toQ(a2,WI,WF);
b1_q=toQ(b1,WI,WF); b2_q=toQ(b2,WI,WF);
g_q =toQ(g ,WI,WF); x_q =toQ(x ,WI,WF);
wmem('a1.mem',hexw(a1_q,WL)); wmem('a2.mem',hexw(a2_q,WL));
wmem('b1.mem',hexw(b1_q,WL)); wmem('b2.mem',hexw(b2_q,WL));
wmem('g.mem' ,hexw(g_q ,WL)); wmem('stim_in.mem',hexw(x_q,WL));

% Global input scale g(1): (Q2.14*Q2.14)->Q2.14
xk = slice(mul64(x_q,g_q(1)), WF+WF, WI, WF);
for k=1:M
    z1x=int32(0); z2x=int32(0); z1y=int32(0); z2y=int32(0);
    yk = zeros(size(xk),'int32');
    for n=1:numel(xk)
        % feedforward: x[n] + b1*x[n-1] + b2*x[n-2]
        ff = bitshift(int64(xk(n)),WF) + mul64(z1x,b1_q(k)) + mul64(z2x,b2_q(k));
        % feedback: a1*y[n-1] + a2*y[n-2]
        fb = mul64(z1y,a1_q(k)) + mul64(z2y,a2_q(k));
        outWide = ff + fb;                            % wide (frac=2*WF)
        y_sos   = slice(outWide, WF+WF, SOS_WI, SOS_WF);        % Q2.10 before gain
        yk(n)   = slice(mul64(y_sos,g_q(k+1)), SOS_WF+WF, WI, WF); % apply g(k+1)
        % DF-I state updates
        z2x=z1x; z1x=xk(n); z2y=z1y; z1y=yk(n);
    end
    xk = yk;
end
y_fp = double(xk)/2^WF;

% ---- Optional: overlay RTL output if present ----
yn_fpga = [];
if exist('verilog_out.txt','file')
    T = readmatrix('verilog_out.txt'); if size(T,2)>=2, yn_fpga = double(T(:,2))/2^WF; end
end

% ---- Plot ----
figure('Color','w');
subplot(2,1,1); hold on; grid on;
plot(double(x_q)/2^WF,'DisplayName','Input (Q2.14)');
plot(y_fp,'DisplayName','MATLAB emu');
if ~isempty(yn_fpga), plot(yn_fpga,'DisplayName','FPGA'); end
legend; title('Signals'); xlabel('Sample'); ylabel('Amplitude');
subplot(2,1,2); grid on;
if ~isempty(yn_fpga)
    L=min(numel(y_fp),numel(yn_fpga)); plot(abs(y_fp(1:L)-yn_fpga(1:L)));
    title('|FPGA - MATLAB emu|');
else
    title('Run RTL (verilog_out.txt) to see FPGA error');
end
end
