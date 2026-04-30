function [y] = Compute_PLA_Gen(x, segCoeff, segX)
    y = zeros(size(x,1), size(x,2));
    for i = 1 : length(x)
        % Find in which segment the x lies in
        SegmentIndex = SegmentDecoder(x(i), segX);
        if(SegmentIndex ~= 0)
            multCoeff = segCoeff(1, SegmentIndex);
            addCoeff = segCoeff(2, SegmentIndex);
            y(i) = (x(i) * multCoeff) + addCoeff;
        else
            y(i) = 0;
        end
    end
end

