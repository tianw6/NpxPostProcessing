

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
addpath(genpath('~/Documents/spikes'))
addpath(genpath('~/npy-matlab'))


%% set paths for where to find your data

% myKsDir = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/';
myKsDir = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_imec0/';

% myEventTimes = load('C:\...\data\someEventTimes.mat'); % a vector of times in seconds of some event to align to

%% Loading data from kilosort/phy easily

sp = loadKSdir(myKsDir)

% sp.st are spike times in seconds
% sp.clu are cluster identities
% spikes from clusters labeled "noise" have already been omitted



%% Plotting some basics about LFPs

lfpD = dir(fullfile(myKsDir, '*.lf.bin')); % LFP file from spikeGLX specifically
lfpFilename = fullfile(myKsDir, lfpD(1).name);

lfpFs = 2500;  % neuropixels phase3a
nChansInFile = 385;  % neuropixels phase3a, from spikeGLX

[lfpByChannel, allPowerEst, F, allPowerVar] = ...
    lfpBandPower(lfpFilename, lfpFs, nChansInFile, []);

chanMap = readNPY(fullfile(myKsDir, 'channel_map.npy'));
nC = length(chanMap);

allPowerEst = allPowerEst(:,chanMap+1)'; % now nChans x nFreq

% plot LFP power
dispRange = [0 100]; % Hz
marginalChans = [10:50:nC];
freqBands = {[1.5 4], [4 10], [10 30], [30 80], [80 200]};

plotLFPpower(F, allPowerEst, dispRange, marginalChans, freqBands);


