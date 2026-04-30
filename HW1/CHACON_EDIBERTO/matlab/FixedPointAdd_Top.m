%Let X = 3.14
X = 0.09375;
%Define the number format for the inputs X, Y, and the desired output Z.
WIx = 8;
WFx = 8;
signX = 1; %1 = Signed, 0 = Unsigned
WIy = 5;
WFy = 10;

%After we write the function, we can call it in our top-level scipt as
%follows
fpSquared = fpMult(X, X, WIx, WFx, WIx, WFx, WIy, WFy, signX, signX);
fpQuad = fpAdd(fpSquared, X, WIx, WFx, WIx, WFx, WIy, WFy, signX, signX);

%Let's compute the Z value using floating-point
Y = (X*X) + X;
doubleFPquad = double(fpQuad);
%Now we can compute the absolute error between the fixed-point and the
%floating-point values.
absError = abs(doubleFPquad - Y);
display(['Floating Point Result: ' num2str(Y)]);
display(['Fixed Point Result: ' num2str(doubleFPquad)]);
display(['Absolute error: ' num2str(absError)]);