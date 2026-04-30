function [segmentIndex] = SegmentDecoder(num, segmentVals)
    noSegments = size(segmentVals, 1);
    segmentIndex = 0;
    for i = 1 : noSegments
        currentSegmentVals = segmentVals{i};
        if(num <= currentSegmentVals(end))
            segmentIndex = i;
            break;
        end
    end
 end

