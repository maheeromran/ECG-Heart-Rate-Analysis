%% Step 3 and 4: Find R Peaks 
% DETECTRPEAKS: This function will plot the R peaks on an ECG
% The function will take ECG vectors, sampling rate, and, minimum peak
% height and return the indices of the R peaks.
% input 1 - ECG vector
% input 2 - Sampling Rate (sample/sec)
% input 3 - Minimum Peak Height (mV)
% output - locs
data_rest = load("Resting.mat");
data_exer = load("Exercise.mat");
data_box = load("BoxBreathing.mat");

[pks, locs] = findpeaks(data_rest.b1(1:600,2))
y = data_rest.b1(1:600,1);

subplot(1,2,1)
plot(data_rest.b1(1:600, 1), data_rest.b1(1:600,2))
xlabel('Time (sec)')
ylabel('Beats')
title('Raw Resting ECG')
subplot(1,2,2)
plot(data_rest.b1(1:600, 1), data_rest.b1(1:600,2))
hold on
plot(y(locs), pks, 'rs', 'MarkerSize', 7)
hold off
xlabel('Time (sec)')
ylabel('Beats')
title('Resting ECG with Peaks')
saveas(gcf,'default_peaks_resting.png')


[pks,locs] = findpeaks(data_exer.b1(400:1000,2));
x = data_exer.b1(400:1000,1);

subplot(1,2,1)
plot(data_exer.b1(400:1000, 1), data_exer.b1(400:1000,2))
xlim([2,5])
xlabel('Time (sec)')
ylabel('Beats')
title('Raw Exercise ECG')
subplot(1,2,2)
plot(data_exer.b1(400:1000, 1), data_exer.b1(400:1000,2))
hold on 
plot(x(locs), pks, 'rs', 'MarkerSize', 7)
hold off
xlim([2,5])
xlabel('Time (sec)')
ylabel('Beats')
title('Exercise ECG with Peaks')
saveas(gcf,'default_peaks_exercise.png')



% minheight = 0.25, from the graphs, it appeared that all of the T waves
% were underneath the value 0.25.


function locs = detectRPeaks(ecg, fs, minHeight)

    arguments 
    ecg double
    fs double = 200;
    minHeight double = 0.25;
    end

    [~,locs] = findpeaks(ecg, MinPeakHeight = minHeight, MinPeakDistance = fs * 0.3);
end

restLocs = detectRPeaks(data_rest.b1(:,2), 200, 0.25);
exerLocs = detectRPeaks(data_exer.b1(:,2), 200, 0.25);
boxLocs = detectRPeaks(data_box.b1(:,2), 200, 0.25);

