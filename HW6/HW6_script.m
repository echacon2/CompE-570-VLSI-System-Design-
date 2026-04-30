x = load("HW6_BPF.mat");
y = load("Neural_Signal_Sample.mat");


% Convert to 10-bit fixed point (Q1.9)
coeffs_fixed = round(x .* 2^9);
coeffs_fixed = min(max(coeffs_fixed, -2^9), 2^9-1);

% Write to memory file in hexadecimal
fid = fopen('hw6_bpf_coeffs.mem', 'w');
for i = 1:64
    if coeffs_fixed(i) < 0
        hex_str = dec2hex(coeffs_fixed(i) + 2^24, 6);
    else
        hex_str = dec2hex(coeffs_fixed(i), 6);
    end
    fprintf(fid, '%s\n', hex_str);
end
fclose(fid);

% Write to memory file in hexadecimal
fid = fopen('Neural_Signal_Sample.mem', 'w');
for i = 1:length(y)
    if coeffs_fixed(i) < 0
        hex_str = dec2hex(coeffs_fixed(i) + 2^10, 6);
    else
        hex_str = dec2hex(coeffs_fixed(i), 6);
    end
    fprintf(fid, '%s\n', hex_str);
end
fclose(fid);
