% created by Tian
% create LFP for each trial 

%% add the repositories to your path

clear; clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


monkey = 'Vinnie';
selectDate = '20230818';

% set paths for where to find your data
switch monkey
    case 'Vinnie'
        dataInfo = load('~/Documents/NpxPostProcessing/ExtractWaveform/dataInfoV.mat').dataInfo;
    case 'Tiberius'
        dataInfo = load('~/Documents/NpxPostProcessing/ExtractWaveform/dataInfoT.mat').dataInfo;
end
        

temp = struct2table(dataInfo);
selectFolder = find(contains(temp.name, selectDate) == 1);
myKsDir = dataInfo(selectFolder(2)).imecPath
%%

lfpD = dir(fullfile(myKsDir, '*.lf.bin')); % LFP file from spikeGLX specifically
lfpFilename = fullfile(myKsDir, lfpD(1).name);

% NI daq sampling rate
nidqSR = 20000;
lfpFs = 2500;  % neuropixels phase3b
deltaT = 1/lfpFs;
nChansInFile = 385;  % neuropixels phase3b, from spikeGLX

freqBand = [];
if ~isempty(freqBand) && ~iscell(freqBand)
    freqBand = {freqBand};
end
nF = length(freqBand);


% load nClips one-sec samples
d = dir(lfpFilename); 
nSamps = d.bytes/2/nChansInFile;

mmf = memmapfile(lfpFilename, 'Format', {'int16', [nChansInFile nSamps], 'x'});



% pull out the data
% thisDat = double(mmf.Data.x(:, (1:nClipSamps)+sampStarts(n)));
rawLFP = double(mmf.Data.x(:, :));

% median subtract? 
%     thisDat = bsxfun(@minus, thisDat, median(thisDat));
rawLFP = bsxfun(@minus, rawLFP, mean(rawLFP,2));

%% try a notch filter to remove 60 Hz on rawLFP

% Define the matrix dimensions
[rows, cols] = size(rawLFP);

% Define the sampling frequency (adjust `fs` to match your data)
fs = 2500; % Example: 1000 Hz sampling rate

% Design notch filters for 60 Hz and 120 Hz
f0_60 = 60;  % First notch frequency (60 Hz)
f0_120 = 120; % Second notch frequency (120 Hz)

notchFilter60 = designfilt('bandstopiir', 'FilterOrder', 2, ...
                           'HalfPowerFrequency1', f0_60-1, ...
                           'HalfPowerFrequency2', f0_60+1, ...
                           'SampleRate', fs);

notchFilter120 = designfilt('bandstopiir', 'FilterOrder', 2, ...
                            'HalfPowerFrequency1', f0_120-1, ...
                            'HalfPowerFrequency2', f0_120+1, ...
                            'SampleRate', fs);

% Preallocate for the filtered data
filteredLFP = zeros(size(rawLFP));

% Apply the notch filters sequentially along the 2nd dimension
parfor i = 1:rows
    tempData = filtfilt(notchFilter60, rawLFP(i, :)); % Apply 60 Hz filter
    filteredLFP(i, :) = filtfilt(notchFilter120, tempData); % Apply 120 Hz filter
end

%% load events

switch (monkey)
    case 'Vinnie'
        eventsDir = '~/HDD1/combinedEvents/Vinnie/';
    case 'Tiberius'
        eventsDir = '~/HDD1/combinedEvents/';
end

% load eventStructure
TFevents = load([eventsDir 'TFallTrials' selectDate 'B1.mat']).TFallTrials;
% CFDevents = load([eventsDir 'CFDeventStructBank0.mat']).CFDeventStruct;
TFevents = TFevents([TFevents.correctness] == 1);
% CFDevents = CFDevents([CFDevents.correctness] == 1);


% specify alignment
align = 'center';

% pre and post time around alignment
pre= -0.4;
preV = abs(pre);
post = 1-deltaT;

isTF = 1;

if isTF == 1
    eventStruct = TFevents;
else
    eventStruct = CFDevents; 
end

%% 

trialLFP = [];

for ii = 1:length(eventStruct)
        switch (align)
            case 'center'
                alignment = eventStruct(ii).TrialEventTimes.CenterDrawnTime./nidqSR;             
            case 'targets'
                alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR;
            case 'checkerboard'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR;
            case 'movement'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + eventStruct(ii).RT/deltaT;
        end
        
        istart = ceil((alignment - preV).*lfpFs);
        dataLen = (post-pre)/deltaT;
        trialLFP(:,:,ii) = filteredLFP(:,istart:istart + dataLen);
        
end


%% if rest LFP, segment based on 2 second
% 
% % 1 second segment 
% segment = 1.4;
% segLen = segment*lfpFs;
% 
% % Calculate the number of segments
% num_segments = ceil(size(rawLFP, 2) / segLen);
% 
% % Initialize the 3D matrix to store the segments
% trialLFP = zeros(size(rawLFP, 1), segLen, num_segments);
% 
% % Loop through each segment and assign it to the 3D matrix
% for ii = 1:num_segments
%     start_idx = (ii - 1) * segLen + 1;
%     end_idx = min(ii * segLen, size(rawLFP, 2));
%     trialLFP(:, 1:end_idx-start_idx+1, ii) = rawLFP(:, start_idx:end_idx);
% end
%% LFP layer analysis for 2 shanks



addpath('~/Documents/NpxPostProcessing/utils/LFPLayerAnalysis/fieldtrip-20240110');
addpath('~/Documents/NpxPostProcessing/utils/LFPLayerAnalysis/');
ft_defaults;
global ft_default
ft_default.showcallinfo = 'no';
ft_default.trackusage = 'no';
ft_warning off;

leftLFP = trialLFP(2:2:end,:,:);

lfp1 = flipdim(leftLFP,1);

lfpFs = 2500;
[relpow1 nonnormpow1] = relpow_from_rawLFP(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox

FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot

% print('-painters', '-depsc', '~/Desktop/lfp0425.eps')

%% for 1 long shank

% addpath('~/Documents/NpxPostProcessing/utils/LFPLayerAnalysis/fieldtrip-20240110');
% addpath('~/Documents/NpxPostProcessing/utils/LFPLayerAnalysis/');
% ft_defaults;
% global ft_default
% ft_default.showcallinfo = 'no';
% ft_default.trackusage = 'no';
% ft_warning off;
% 
% upperBank = trialLFP(1:2:end-1,:,:);
% lowerBank = trialLFP(2:2:end-1,:,:);
% 
% flipUpperBank = flipdim(upperBank, 1);
% flipLowerBank = flipdim(lowerBank, 1);
% 
% 
% lfp1 = [flipUpperBank; flipLowerBank];
% % remove the grounding channel 
% lfp1(289,:,:) = [];
% 
% % % 1st cortex
% % lfp1 = lfp1(1:120,:,:);
% % 
% % % 2nd cortex
% % lfp1 = lfp1(121:240,:,:);
% % 
% % % 3rd cortex
% % lfp1 = lfp1(241:end,:,:);
% 
% 
% 
% lfpFs = 2500;
% [relpow1 nonnormpow1] = relpow_from_rawLFP(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox
% 
% FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot


%%

figure('Position', [1000,1000,800,3000]); 
imagesc(relpow1([1:96,98:end],:))
colorbar
% print('-painters', '-depsc', '~/Desktop/0818LFPVinnie.eps', '-r300')
