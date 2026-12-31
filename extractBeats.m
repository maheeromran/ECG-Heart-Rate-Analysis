
% EXTRACTBEATS - Finds the heartbeats from an ecg vector
% INPUT - ECG: vector
% INPUT - LOCS: vector
% INPUT - HALFWIDTH : intger
%
% OUTPUT - BEATS: matrix



function locs = detectRPeaks(ecg, fs, minHeight)

    arguments 
        ecg double
        fs double = 200;
        minHeight double = 0.25;
    end

    [~,locs] = findpeaks(ecg, MinPeakHeight = minHeight, MinPeakDistance = fs * 0.3);
end


function beats = extractBeat(ecg, locs, halfWidth)

    validLocs = locs(1 + halfWidth <= locs & locs <= length(ecg) - halfWidth);

    p = validLocs;
     
    beats = zeros(length(p) , 2*halfWidth +1);
    
    numbeats = numel(validLocs);

    for k = 1:numbeats
        p = validLocs(k);
        beats(k,:) = ecg(p-halfWidth:p+halfWidth);
    end

end

restLocs = detectRPeaks(data_rest.b1(:,2), 200, 0.25);
exerLocs = detectRPeaks(data_exer.b1(:,2), 200, 0.25);
boxLocs = detectRPeaks(data_box.b1(:,2), 200, 0.25);

restBeats = extractBeat(data_rest.b1, restLocs, 80);
exerBeats = extractBeat(data_exer.b1, exerLocs, 80);
boxBeats = extractBeat(data_box.b1, boxLocs, 80);

beatTime = linspace(-0.4,0.4,161);


subplot(3,1,1)
plot(beatTime, restBeats', 'LineWidth', 0.5)
title('Resting Beat Overlay')
ylim([-1.5, 2.5])
xlim([-0.4,0.4])
xlabel('Time Relative to R Peak')
ylabel('ECG Amplitude (mV)')
grid on
set(gca, 'FontSize', 14)

subplot(3,1,2)
plot(beatTime, exerBeats', 'LineWidth', 0.5)
title('Exercising Beat Overlay')
ylim([-1.5,2.5])
xlim([-0.4,0.4])
xlabel('Time Relative to R Peak')
ylabel('ECG Amplitude (mV)')
grid on
set(gca, 'FontSize', 14)

subplot(3,1,3)
plot(beatTime, boxBeats', 'LineWidth', 0.5)
title('Boxing Beat Overlay')
ylim([-1.5, 2.5])
xlim([-0.4,0.4])
xlabel('Time Relative to R Peak')
ylabel('ECG Amplitude (mV)')
grid on
set(gca, 'FontSize', 14)