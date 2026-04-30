function [fpOut] = fpAdd(in1, in2, WI1, WF1, WI2, WF2, WIO, WFO, signed1, signed2)
    %Define the math rules for addition
    addRules = fimath('RoundingMethod','Floor','SumMode', 'SpecifyPrecision',...
    'SumWordLength', WIO+WFO, 'SumFractionLength', WFO);
    
    %Convert the in1 and in2 to fixed point given the format above
    fpIn1 = fi(in1, signed1, WI1+WF1, WF1, addRules);
    fpIn2 = fi(in2, signed2, WI2+WF2, WF2, addRules);
    %Perform the addition (the + operator is overloaded to handle the fi
    %objects using the addRules defined above.
    fpOut = fpIn1 + fpIn2;
end