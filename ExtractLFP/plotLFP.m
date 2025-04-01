

% Example script for some of the functions in the spikes repository. 
%
% These functions make it easy to work with spiking data from kilosort/phy 
% (or, for many functions, from anywhere)
%
% Please make an issue if this function is missing some dependencies.
%
% See https://github.com/cortex-lab/neuropixels/wiki/Other_analysis_methods
% for more explanation. 

%% add the repositories to your path

clear; clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


%% set paths for where to find your data

% myKsDir = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/';
myKsDir = '/media/tianwang/data/LFP/Tiberius_RESTLFP_DLPFC_0328_bank0_g0/Tiberius_RESTLFP_DLPFC_0328_bank0_g0_imec0/';


% myEventTimes = load('C:\...\data\someEventTimes.mat'); % a vector of times in seconds of some event to align to



%% extract raw LFP 
lfpD = dir(fullfile(myKsDir, '*.lf.bin')); % LFP file from spikeGLX specifically
lfpFilename = fullfile(myKsDir, lfpD(1).name);

lfpFs = 2500;  % neuropixels phase3a
nChansInFile = 385;  % neuropixels phase3a, from spikeGLX

freqBand = [];

if ~isempty(freqBand) && ~iscell(freqBand)
    freqBand = {freqBand};
end
nF = length(freqBand);


% load nClips one-sec samples
d = dir(lfpFilename); 
nSamps = d.bytes/2/nChansInFile;
sampStarts = 1; 

mmf = memmapfile(lfpFilename, 'Format', {'int16', [nChansInFile nSamps], 'x'});



% pull out the data
% thisDat = double(mmf.Data.x(:, (1:nClipSamps)+sampStarts(n)));
lfpRaw = double(mmf.Data.x(:, :));

% median subtract? 
%     thisDat = bsxfun(@minus, thisDat, median(thisDat));
lfpRaw = bsxfun(@minus, lfpRaw, mean(lfpRaw,2));



imagesc(lfpRaw(1:2:end,1:10000))



lfpLeft = lfpRaw(1:2:end-1,:);

% save('~/Desktop/LFPdata/0328Bank0.mat', 'lfpLeft');


%% Plotting some basics about LFPs

lfpD = dir(fullfile(myKsDir, '*.lf.bin')); % LFP file from spikeGLX specifically
lfpFilename = fullfile(myKsDir, lfpD(1).name);

lfpFs = 2500;  % neuropixels phase3a
nChansInFile = 385;  % neuropixels phase3a, from spikeGLX

[lfpByChannel, allPowerEst, F, allPowerVar] = ...
    lfpBandPower(lfpFilename, lfpFs, nChansInFile, []);

chanMap = readNPY(fullfile('/media/tianwang/data/LFP/', 'channel_map.npy'));
nC = length(chanMap);

allPowerEst = allPowerEst(:,chanMap+1)'; % now nChans x nFreq

% plot LFP power
dispRange = [0 150]; % Hz
marginalChans = [10:50:nC];
freqBands = {[1.5 4], [4 10], [10 30], [30 80], [80 200]};

plotLFPpower(F, allPowerEst, dispRange, marginalChans, freqBands);


