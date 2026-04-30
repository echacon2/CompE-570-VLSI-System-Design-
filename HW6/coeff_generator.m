% Generate coefficient memory file from HW6_BPF.mat
load('HW6_BPF.mat');
coeffs = coefficients;
% Convert to 10-bit fixed point (Q1.9)
coeffs_fixed = round(coeffs * 2^9);

% Take first 64 coefficients for 64-tap filter
if length(coeffs_fixed) > 64
    coeffs_fixed = coeffs_fixed(1:64);
elseif length(coeffs_fixed) < 64
    % Pad with zeros
    coeffs_fixed = [coeffs_fixed; zeros(64-length(coeffs_fixed), 1)];
end

% Write to memory file in hexadecimal
fid = fopen('hw6_bpf_coeffs.mem', 'w');
for i = 1:64
    % Convert to 24-bit hex, handling negative numbers
    if coeffs_fixed(i) < 0
        hex_str = dec2hex(coeffs_fixed(i) + 2^24, 6);
    else
        hex_str = dec2hex(coeffs_fixed(i), 6);
    end
    fprintf(fid, '%s\n', hex_str);
end
fclose(fid);

fprintf('Generated hw6_bpf_coeffs.mem with 64 coefficients\n');