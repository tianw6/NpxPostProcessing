% created by Tian 

addpath('fieldtrip-20240110');
ft_defaults;
global ft_default
ft_default.showcallinfo = 'no';
ft_default.trackusage = 'no';
ft_warning off;


baseDir = '~/Desktop/LFPdata/';

folder = dir(fullfile(baseDir, 'subSampled*.mat'));

%% plot average trial

for ii = 1
    
    subSampledLFP = load([folder(ii).folder '/' folder(ii).name]).subSampledLFP;
        
    [relpow1 nonnormpow1] = relpow_from_rawLFP(subSampledLFP, 1000); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox
    FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot

end


%% plot single trial
lfpFs = 1000;

for ii = 2
    
    lfp1 = load([folder(ii).folder '/' folder(ii).name]).subSampledLFP;
        
    lfp1 = lfp1(:,:,1);
    [relpow1 nonnormpow1] = relpow_from_rawLFP1(lfp1, lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox
    FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot

end


%% plot restLFP neuropixel data bank1

lfp1 = load('~/Desktop/LFPdata/0328Bank1.mat').lfpLeft;
lfp1 = flipdim(lfp1,1);

lfpFs = 2500;
[relpow1 nonnormpow1] = relpow_from_rawLFP1(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox

FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot

%% plot restLFP neuropixel data bank0

lfp1 = load('~/Desktop/LFPdata/0328Bank0.mat').lfpLeft;
lfp1 = flipdim(lfp1,1);

lfpFs = 2500;
[relpow1 nonnormpow1] = relpow_from_rawLFP1(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox

FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot


%% plot trial average LFP neuropixel data bank 1

load('~/Desktop/LFPdata/20240326trialLFPBank1.mat');

leftLFP = lfp(1:2:end-1,:,:);

lfp1 = flipdim(leftLFP,1);

lfpFs = 2500;
[relpow1 nonnormpow1] = relpow_from_rawLFP1(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox

FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot

%% 

load('~/Desktop/LFPdata/20240326trialLFPBank0.mat');

leftLFP = lfp(1:2:end-1,:,:);

lfp1 = flipdim(leftLFP,1);

lfpFs = 2500;
[relpow1 nonnormpow1] = relpow_from_rawLFP1(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox

FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot
