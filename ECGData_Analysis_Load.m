% LOAD_DATA - Load Data and print both figures of raw signals as specified
% Author: Shellsea
% Date: December 2026
% Description: This script reads ECG results during rest, exercise, and
% breathing and generates 2 figures with subplots that covers all
% conditions
% Inputs: name of .mat data file
% Outputs: Time vector(s) and ECG vector(mV), both columns.


%%Step 1: Load Data
[restTime, restECG] = loadECG('Resting.mat');
[exerTime, exerECG] = loadECG('Exercise.mat');
[breathTime, breathECG] = loadECG('BoxBreathing.mat');

time = restTime(2) - restTime(1); % Starts at 1 not 0, and is 2-1 because it is consecutive and early
%fs = 1 / time between two consecutive samples (which time vector? does not matter because all three files use the same rate- can pick any)
fs = 1 / time;

% length of each recording in seconds needs to be each rest time from end
% to 1, not 0
rTLength = restTime(end)-restTime(1);
eTLength = exerTime(end)-exerTime(1);
bTLength = breathTime(end)-breathTime(1);

% print everything with fprintf
fprintf('fs: %.2f\n', fs)
fprintf('Rest Time Length: %.2f\n', rTLength)
fprintf('Exercise Time Length: %.2f\n', eTLength)
fprintf('Breath Time Length: %.2f\n', bTLength)

function [time, ecg] = loadECG(filename)
    if~isfile(filename)
        error('File not found: %s', filename)
    end
    data = load(filename);
    time = data.b1(:, 1);
    ecg = data.b1(:, 2);
end


%% Step 2: Plot the Raw Signals
x = restTime;
y = restECG;
plot(x, y, 'LineWidth', 2)
xlim([0, 5])
ylim([-1, 1])
xlabel('Time (s)')
ylabel('ECG reading (mV)')
title('Resting ECG 10 seconds')
grid on;
set(gca, 'FontSize', 16)
saveas(gcf, 'resting_10s.png' )

subplot(3, 1, 1);
xRT = restTime;
yRT = restECG;
xET = exerTime;
yET = exerECG;
xBT = breathTime;
yBT = breathECG;
plot(xRT, yRT); ...
xlim([0, 60])
ylim([-1,1])
xlabel('Time (s)')
ylabel('ECG reading (mV)')
title('Resting')
grid on;
set(gca, 'FontSize', 16)

subplot(3,1,2)
plot(xET, yET);
xlim([0, 60])
ylim([-1,1])
xlabel('Time (s)')
ylabel('Exercise ECG reading (mV)')
title('Exercise')
grid on;
set(gca, 'FontSize', 16)

subplot(3, 1, 3)
plot(xBT, yBT);
xlim([0, 60])
ylim([-1,1])
xlabel('Time (s)')
ylabel('ECG reading (mV)')
title('Breathing')
grid on;
set(gca, 'FontSize', 16)

saveas(gcf, 'all_conditions_60s.png')


%% Step 7: Save Your Results
save('ecg_results.mat', 'restBpm', 'exerBpm', 'breathBpm')

meanBpm = [mean(restBpm); mean(exerBpm); mean(breathBpm)];
stdBpm = [std(restBpm); std(exerBpm); std(breathBpm)];

conditionNames = {'Resting'; 'Exercise'; 'Box breathing'};
summaryTable = table(conditionNames, meanBpm, stdBpm, ...
    'VariableNames', {'Condition', 'MeanBPM', 'StdBPM'});
writetable(summaryTable, 'heart_rate_summary.csv');