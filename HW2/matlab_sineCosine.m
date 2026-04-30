for i = 0 : 9
    degree = atan(2.^(-i)) * 180 / pi;
    fprintf('%d\t%.4f\t%.4f\t%.4f\n', i, degree, cosd(degree), sind(degree));
end