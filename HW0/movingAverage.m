
load('HW0_Input.mat');

input = [2,3,4,5,6,8];
window_size = 4;
summation = 0;
memory = input;
memory_size = numel(memory);
average = zeros(1,memory_size);

for i = 1:memory_size    
    if i <= window_size
        summation = summation + memory(i);
    else 
        old_value = i - window_size;
        summation = summation - memory(old_value) + memory(i);
    end
    average(i) = summation/window_size;
end

figure();
subplot(2,1,1);
plot(memory, average, '-k', 'LineWidth', 2);
hold on
%Add legend
legend('MATLAB', 'Moving Average');
%Add the axis labels and make the formatting nice
xlabel('Input sample');
ylabel('Average');
box on
grid on
set(gca, 'FontSize', 12, 'FontAngle', 'italic', 'FontWeight', 'bold');

binaryInput = dec2bin(memory,8);
binaryOutput = dec2bin(average,8);

binaryCellInput = cellstr(binaryInput);
binaryCellOutput = cellstr(binaryOutput);

file = fopen('binaryAverage.txt', 'wt');

for i = 1:memory_size
    fprintf(file, 'input: %-10s | output: %-10s\n', binaryCellInput{i}, binaryCellOutput{i});
end
fclose(file);

disp('output saved to binaryAverage.txt');