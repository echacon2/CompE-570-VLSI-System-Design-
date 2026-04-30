%Let X = 3.14, and Y = 2.341
X = 3.14;
Y = 2.341;
%Define the number format for the inputs X, Y, and the desired output Z.
WIx = 4;
WFx = 12;
signX = 1; %1 = Signed, 0 = Unsigned
WIy = 3;
WFy = 6;
signY = 1; %1 = Signed, 0 = Unsigned
WIz = 5;
WFz = 10;

%After we write the function, we can call it in our top-level scipt as
%follows
fpZ = fpAdd(X, Y, WIx, WFx, WIy, WFy, WIz, WFz, signX, signY);

%Let's compute the Z value using floating-point
Z = X + Y;
doubleFPZ = double(fpZ);
%Now we can compute the absolute error between the fixed-point and the
%floating-point values.
absError = abs(doubleFPZ - Z);
display(['Floating Point Result: ' num2str(Z)]);
display(['Fixed Point Result: ' num2str(doubleFPZ)]);
display(['Absolute error: ' num2str(absError)]);