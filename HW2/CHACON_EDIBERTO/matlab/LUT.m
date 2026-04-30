N = 10; FRAC = 8; WL = 10;
scale = 2^FRAC;

vals = zeros(1,N,'int16');  % use int16, then mask to 10 bits
for i = 0:N-1
    a = atan(2.^(-i));          % radians
    q = int16(round(a*scale));  % Q1.8
    % mask into 10-bit two's complement
    u10 = uint16(typecast(q,'uint16'));
    u10 = bitand(u10, uint16(2^WL-1));
    vals(i+1) = typecast(u10,'int16');  % store back; $readmemh takes low 10 bits
end

fid = fopen('LUT.mem','w');
for k = 1:N
    fprintf(fid, '%03X\n', bitand(uint16(typecast(vals(k),'uint16')), uint16(1023)));
end
fclose(fid);
