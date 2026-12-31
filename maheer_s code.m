%% step 6: heart rate histograms and box charts (maheer)
% steady 60-second analysis window shared across all three recordings
windowStart = 10;
windowEnd = 70; 

% extract R-peak timestamps and keep only those occurring inside the window
restPeakTimesAll = restTime(restLocs);
exerPeakTimesAll = exerTime(exerLocs);
breathPeakTimesAll = breathTime(breathLocs);

restWinPeakTimes = restPeakTimesAll((restPeakTimesAll >= windowStart) & (restPeakTimesAll <= windowEnd));
exerPeakTimesAll = exerPeakTimesAll((exerPeakTimesAll >= windowStart) & (exerPeakTimesAll <= windowEnd));
breathPeakTimesAll = breathPeakTimesAll((breathPeakTimesAll >= windowStart) & (breathPeakTimesAll <= windowEnd));

% verify two equivalent ways of computing resting R-R intervals: manual
% vector subtraction vs diff; ensure identical column orientations before
% isequal

rrHandRest = restWinPeakTimes(2:end) - restWinPeakTimes(1:end-1);
rrDiffRest = diff(restWinPeakTimes)
if isequal(rrHandRest(:), rrDiffRest(:))
    fprintf('Resting R-R interval check passed: manual subtraction matches diff.\n');
else
    fprintf('Resting R-R interval check warning: manual subtraction and diff differ.\n');
end

% compute beat-to-beat heart rate (bpm) for each condition inside the window
restBpm = computeHeartRate(restWinPeakTimes);
exerBpm = computeHeartRate(exerWinPeakTimes);
breathBpm = computeHeartRate(breathWinPeakTimes);

% 3x1 heart-rate histograms across conditions
fig8 = figure;

subplot(3, 1, 1);
histogram(restBpm);
xlabel('Heart Rate (bpm)');
ylabel('Beat Count');
title('Resting Heart Rate Distribution (60 s Window)');
grid on;
set(gca, 'FontSize', 14);

subplot(3, 1, 2);
histogram(exerBpm);
xlabel('Heart Rate (bpm)');
ylabel('Beat Count');
title('Exercise Heart Rate Distribution (60 s Window)');
grid on;
set(gca, 'FontSize', 14);

subplot(3, 1, 3);
histogram(breathBpm);
xlabel('Heart Rate (bpm)');
ylabel('Beat Count');
title('Box Breathing Heart Rate Distribution (60 s Window)');
grid on;
set(gca, 'FontSize', 14);

saveas(fig8, 'hr_histograms.png');

% stack heart rates into one column and build matching group labels
combinedData = [restBpm(:); exerBpm(:); breathBpm(:)];
group = [ ...
    1 * ones(size(restBpm(:))); ...
    2 * ones(size(exerBpm(:))); ...
    3 * ones(size(breathBpm(:))) ...
    ];

fig9 = figure;
boxchart(group, combinedData);
xticks([1, 2, 3]);
xticklabels({'Resting', 'Exercise', 'Box breathing'});
xlabel('Condition');
ylabel('Heart Rate (bpm)');
title('Heart Rate Comparison Across Conditions');
grid on;
set(gca, 'FontSize', 16);
saveas(fig9, 'hr_boxchart.png');

%% step 8: two-sample t-tests (maheer)
% test 1: compare resting vs. exercise beat-to-beat heart rates (h = 1 means
% we reject the null hypothesis of equal means at the default 5% level)
[hCond, ~] = ttest2(restBpm, exerBpm);
if hCond == 1
    fprintf('Test 1 result: There is statistically significant evidence that resting and exercise heart rates differ.\n');
else
    fprintf('Test 1 result: There is not enough evidence to conclude that resting and exercise heart rates differ.\n');
end

% test 2: compare R-R heart rates in the first 30s vs. last 30s of the
% 60-second resting window; intervals belong to a half when both bounding
% peaks fall inside that half-window
midTime = windowStart + 30;
firstHalfPeaks = restWinPeakTimes(restWinPeakTimes < midTime);
secondHalfPeaks = restWinPeakTimes(restWinPeakTimes >= midTime);

restBpmFirst30 = computeHeartRate(firstHalfPeaks);
restBpmLast30 = computeHeartRate(secondHalfPeaks);

[hHalf, ~] = ttest2(restBpmFirst30, restBpmLast30);
if hHalf == 1
    fprintf('Test 2 result: There is statistically significant evidence that resting heart rate differs between the first 30 s and last 30 s.\n');
else
    fprintf('Test 2 result: There is not enough evidence to conclude that resting heart rate differs between the first 30 s and last 30 s.\n');
end

%% bonus: how fast are R and T waves?
% for each resting R peak, locate the maximum ECG value between +0.1s and
% +0.4s later as the corresponding T peak, then compute max local dV/dt
% (mV/s) within +/- 10 samples around each R peak and each T peak
rSpeeds = zeros(numel(restLocs), 1);
tSpeeds = zeros(numel(restLocs), 1);
validWaveCount = 0;

for k = 1:numel(restLocs)
    rIdx = restLocs(k);
    rTime = restTime(rIdx);

    % find candidate samples in [rTime + 0.1, rTime + 0.4] s
    tWindowMask = (restTime >= rTime + 0.1) & (restTime <= rTime + 0.4);
    tCandidates = find(tWindowMask);

    % ensure both R and T windows stay inside valid sample indices
    if ~isempty(tCandidates)
        [~, relMaxIdx] = max(restECG(tCandidates));
        tIdx = tCandidates(relMaxIdx);

        rLow = max(2, rIdx - 10);
        rHigh = min(numel(restECG), rIdx + 10);
        tLow = max(2, tIdx - 10);
        tHigh = min(numel(restECG), tIdx + 10);

        if (rHigh > rLow) && (tHigh > tLow)
            validWaveCount = validWaveCount + 1;
            % largest consecutive voltage change (mV) divided by dt (s) -> mV/s
            rSpeeds(validWaveCount) = max(abs(diff(restECG(rLow:rHigh)))) / dt;
            tSpeeds(validWaveCount) = max(abs(diff(restECG(tLow:tHigh)))) / dt;
        end
    end
end

rSpeeds = rSpeeds(1:validWaveCount);
tSpeeds = tSpeeds(1:validWaveCount);

fig10 = figure;
histogram(rSpeeds);
hold on;
histogram(tSpeeds);
hold off;
xlabel('Maximum Voltage Rate of Change (mV/s)');
ylabel('Count');
title('Resting R-Wave vs. T-Wave Maximum Speed');
legend('R Wave Speed', 'T Wave Speed', 'Location', 'best');
grid on;
set(gca, 'FontSize', 14);
saveas(fig10, 'bonus_wave_speed.png');

%% function tests (maheer)
% test 1: computeHeartRate on known 0.5s and 1.0s intervals
testHrOut = computeHeartRate([0, 0.5, 1.5]);
testHrExpected = [120, 60];
if isequal(testHrOut, testHrExpected)
    fprintf('PASS: computeHeartRate test\n');
else
    fprintf('FAIL: computeHeartRate test\n');
end

% test 2: extractBeats drops index 19 because 19 + 2 > 20
testBeatsOut = extractBeats((1:20)', [5, 10, 19], 2);
testBeatsExpected = [3, 4, 5, 6, 7; 8, 9, 10, 11, 12];
if isequal(testBeatsOut, testBeatsExpected)
    fprintf('PASS: extractBeats test\n');
else
    fprintf('FAIL: extractBeats test\n');
end