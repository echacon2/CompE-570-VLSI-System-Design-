%% Plot rounding outputs vs actual cosine, plus absolute errors

% ---- Load tables (SIGNED variants) ----
Tz = readtable('round_zero_signed.csv');       % columns: time_ns,input_int_s,input_real,output_int_s,output_real
Tu = readtable('round_half_up_signed.csv');
Te = readtable('round_nearest_even_signed.csv');

% ---- Use the input grid from one file ----
x = Tz.input_real;

% If inputs arrived out of order, sort for prettier plots
[x, idx] = sort(x);
yZ = Tz.output_real(idx);
yU = Tu.output_real(idx);
yE = Te.output_real(idx);

% ---- Ground truth cosine ----
    yTrue = cos(x);

% ---- Absolute errors ----
eZ = abs(yZ - yTrue);
eU = abs(yU - yTrue);
eE = abs(yE - yTrue);

% ---- Plot ----
figure('Name','Cosine Approximation vs Verilog Rounding','NumberTitle','off');
set(gcf,'Position',[120 120 1000 700]);

% 1) Rounding outputs vs actual cosine
subplot(2,1,1);
plot(x, yTrue, 'k-',  'LineWidth', 1.5, 'DisplayName','cos (ground truth)'); hold on;
plot(x, yZ,    'o-',  'DisplayName','truncate (toward zero)');
plot(x, yU,    's--', 'DisplayName','half-up (ties away)');
plot(x, yE,    'x-.', 'DisplayName','nearest-even');
grid on; xlabel('Input');
ylabel('Value');
title('Verilog Rounding Outputs vs Actual Cosine');
legend('Location','best');

% 2) Absolute difference vs actual cosine
subplot(2,1,2);
plot(x, eZ, 'o-',  'DisplayName','|truncate - cos|'); hold on;
plot(x, eU, 's--', 'DisplayName','|half-up - cos|');
plot(x, eE, 'x-.', 'DisplayName','|nearest-even - cos|');
grid on; xlabel('Input');
ylabel('Absolute Error');
title('Absolute Error of Rounding Outputs vs Cosine');
legend('Location','best');
