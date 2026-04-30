xmin = 0;
xmax = 2*pi;
xLength = xmax - xmin;
numSegments = 16;
segmentSize = xLength/numSegments;

% DEFINE FIXED-POINT PARAMETERS
WL = 16;
FL = 8;
signed = true;

numPoints_X = 16000;
x = linspace(xmin, xmax, numPoints_X);

segmentCoeff = zeros(2, numSegments);
xSplit = mat2cell(x, 1, ones(1, numSegments) .* length(x)/numSegments)';

fid_segs = fopen('segments.mem', 'w');
fid_coeffs = fopen('coeffs.mem', 'w');

edges = linspace(xmin, xmax, numSegments+1);
for i = 1 : numSegments+1
    fprintf(fid_segs, "%s\n", hex(fi(edges(i), signed, WL, FL)));
end

for j = 1 : numSegments
    cX = xSplit{j};
    cY = cos(cX);
    p = polyfit(cX, cY, 1);
    p_fixed = fi(p, signed, WL, FL);

    fprintf(fid_coeffs, "%s%s\n", hex(p_fixed(1)), hex(p_fixed(2)));

    segmentCoeff(:,j) = p_fixed';
end

fclose(fid_segs);
fclose(fid_coeffs);

y_actual = cos(x);
y_approximate = Compute_PLA_Gen(x, segmentCoeff, xSplit);
figure
subplot(2,1,1)
plot(x,y_actual, 'b');
hold on
plot(x,y_approximate, 'r')
hold off
subplot(2,1,2)
stem(x, abs(y_actual - y_approximate))

