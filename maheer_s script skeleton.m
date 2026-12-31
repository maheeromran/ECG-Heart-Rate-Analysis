%% Header & Team Roles
% Purpose: Analyze resting, exercise, and box-breathing ECG recordings in MATLAB.
% Group Number: [Insert Group #]
% Team Members & Roles:
%   - Shellsea        — Function Owner 1 (Data): loadECG, computeHeartRate; Steps 1, 2, 7
%   - Kyamarra Mutuse — Function Owner 2 (Signal): detectRPeaks, extractBeats; Steps 3, 4, 5
%   - Maheer Omran    — Integrator and Tester: script skeleton, %% Function tests, Steps 6 & 8, final merge
% Date: 12/2/2026
%
% Required Input Files (must be in the same folder as this script when run):
%   - Resting.mat
%   - Exercise.mat
%   - BoxBreathing.mat
%   (Each .mat file contains struct field b1 with time in col 1 and ECG in col 2.)
%
% Expected Output Files:
%   - Figures (.png): resting_10s.png, all_conditions_60s.png,
%     default_peaks_resting.png, default_peaks_exercise.png,
%     rpeaks_resting.png, rpeaks_exercise.png, beat_overlay.png,
%     hr_histograms.png, hr_boxchart.png, bonus_wave_speed.png
%   - Data files: ecg_results.mat, heart_rate_summary.csv
%
% Style Rules: No break, continue, global, or while true. All local functions
% must stay at the very bottom of this file after all %% script sections.

%% Step 1: Load the Data
% Owner: Shellsea
% Goal: Read all three ECG recordings into memory, find the sampling rate (fs),
% and print the sampling rate and total length (in seconds) of each recording.
% Expected variables created: restTime, restECG, exerTime, exerECG,
% breathTime, breathECG, fs.

%% Step 2: Plot the Raw Signals
% Owner: Shellsea
% Goal: Visually inspect the raw ECG before analyzing peaks.
%   1) Plot a steady 10-second resting window with a thick line and large font
%      (16 pt) -> save as resting_10s.png.
%   2) Plot the first 60 seconds of all three conditions in a 3x1 subplot using
%      the same y-axis limits so amplitudes compare fairly -> save as
%      all_conditions_60s.png.

%% Step 3: Try findpeaks with Default Settings
% Owner: Kyamarra Mutuse
% Goal: See what plain findpeaks detects on a short window (about 3-4 beats)
% for resting and exercise—it marks smaller P and T waves in addition to tall
% R peaks. Plot raw ECG on top and default peaks (red circles) on bottom for
% both conditions -> save as default_peaks_resting.png and
% default_peaks_exercise.png. Pick a minHeight threshold above T waves but
% below R peaks, and explain why in a comment.

%% Step 4: Detect Only the R Peaks
% Owner: Kyamarra Mutuse
% Goal: Use detectRPeaks with minHeight across all three recordings to get
% R-peak indices (restLocs, exerLocs, breathLocs). Redo the two short-window
% plots from Step 3 showing only R peaks -> save as rpeaks_resting.png and
% rpeaks_exercise.png. Adjust minHeight if any T waves still get marked.

%% Step 5: Overlay Every Heartbeat
% Owner: Kyamarra Mutuse
% Goal: Line up every heartbeat on its R peak (time = 0 s) using a +/- 0.4 s
% window via extractBeats. Plot all beats together with semi-transparent thin
% lines ([0 0 1 0.1]) in a 3x1 subplot with matching axis limits to see how
% consistent each beat shape is -> save as beat_overlay.png.

%% Step 6: Heart Rate Histograms and Box Chart
% Owner: Maheer Omran
% Goal: Focus on a steady 60-second window [windowStart, windowEnd] and keep
% only R-peak times inside that window using logical indexing. Check resting
% R-R intervals two ways (manual subtraction vs. diff) using isequal. Compute
% beat-to-beat heart rate (restBpm, exerBpm, breathBpm) with computeHeartRate.
% Plot a 3x1 histogram figure -> save as hr_histograms.png, and plot a labeled
% 3-group boxchart -> save as hr_boxchart.png.

%% Step 7: Save Your Results
% Owner: Shellsea
% Goal: Save restBpm, exerBpm, and breathBpm to ecg_results.mat. Build a
% table with columns Condition, MeanBPM, and StdBPM for the three conditions
% and write it to heart_rate_summary.csv using writetable.

%% Step 8: Two-Sample T-Tests
% Owner: Maheer Omran
% Goal: Use ttest2 to test for statistically significant differences (h = 1 vs.
% h = 0) and print clear plain-language sentences using if/else:
%   1) Resting heart rate vs. exercise heart rate.
%   2) First 30 seconds vs. last 30 seconds of the resting window.

%% Bonus: How Fast Are the R and T Waves?
% Owner: Team (Optional +5 pts)
% Goal: For each resting R peak, find the highest ECG point (T peak) between
% +0.1 s and +0.4 s later. Within +/- 10 samples around each R peak and each
% T peak, compute the fastest voltage change per second (max |dV/dt| in mV/s)
% and plot both distributions on one histogram with a legend -> save as
% bonus_wave_speed.png.

%% Function tests
% Owner: Maheer Omran
% Goal: Run two required checks using isequal and if/else, printing PASS or FAIL:
%   1) computeHeartRate([0 0.5 1.5]) matches [120 60]
%   2) extractBeats((1:20)', [5 10 19], 2) matches [3 4 5 6 7; 8 9 10 11 12]

%% LOCAL FUNCTIONS
% Rule: All local functions must appear below all script sections above, and
% each function must end with its own 'end'. Do not plot, print, or use globals.

function [time, ecg] = loadECG(filename)
%LOADECG Stub — Shellsea writes full implementation (check file exists with
%isfile, error if missing, load struct data = load(filename), return cols 1 & 2
%of data.b1).
end

function locs = detectRPeaks(ecg, fs, minHeight)
%DETECTRPEAKS Stub — Kyamarra writes full implementation (call findpeaks with
%'MinPeakHeight' = minHeight and 'MinPeakDistance' = 0.3*fs, return indices).
end

function bpm = computeHeartRate(peakTimes)
%COMPUTEHEARTRATE Stub — Shellsea writes full implementation (R-R intervals via
%diff, then 60 ./ intervals in beats/min).
end

function beats = extractBeats(ecg, locs, halfWidth)
%EXTRACTBEATS Stub — Kyamarra writes full implementation (filter edge peaks
%with logical indexing, preallocate with zeros, copy transposed windows in loop).
end