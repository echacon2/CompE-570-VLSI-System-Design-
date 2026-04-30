function [fpOut] = fpMult(in1, in2, WI1, WF1, WI2, WF2, WIO, WFO, signed1, signed2)
    % Define the math rules for multiplication
    multRules = fimath('RoundingMethod','Floor','ProductMode','SpecifyPrecision','ProductWordLength',WIO + WFO,'ProductFractionLength', WFO);

    % Convert inputs to fixed-point with their own formats
    fpIn1 = fi(in1, signed1, WI1+WF1, WF1, multRules);
    fpIn2 = fi(in2, signed2, WI2+WF2, WF2, multRules);

    fpOut     = fpIn1 .* fpIn2;
end
