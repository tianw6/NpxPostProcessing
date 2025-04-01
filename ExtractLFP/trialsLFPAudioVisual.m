% created by Tian
% create LFP for each trial 

%% add the repositories to your path

clear; clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


% set paths for where to find your data

myKsDir = '/media/tianwang/data/LFP/TIBERIUS_AUDOVSL_DLPFC_20240821_g0_imec0/';
% myKsDir = '/media/tianwang/data/npx_Vinnie/VINNIE_COLGRID_DLPFC_NPIX45_08112023_g0/VINNIE_COLGRID_DLPFC_NPIX45_08112023_g0_imec0/';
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

%% load events

eventsDir = '/media/tianwang/data/npx/events/20240821/';

% load eventStructure
eventStruct = load([eventsDir '20240821eventStruct99.mat']).eventStruct;



% specify alignment
align = 'ShowVideo';

% pre and post time around alignment
pre= -0.4;
preV = abs(pre);
post = 1-deltaT;


%% 

trialLFP = [];

for ii = 1:length(eventStruct)
        switch (align)
            case 'ShowVideo'
                alignment = eventStruct(ii).TrialEventTimes.ShowVideo./nidqSR;             
            case 'CloseVideo'
                alignment = eventStruct(ii).TrialEventTimes.CloseVideo./nidqSR;
        end
        
        istart = ceil((alignment - preV).*lfpFs);
        dataLen = (post-pre)/deltaT;
        trialLFP(:,:,ii) = rawLFP(:,istart:istart + dataLen);
        
end

        
%% LFP layer analysis for 1 long shank



addpath('~/code/LFPLayerAnalysis/fieldtrip-20240110');
addpath('~/code/LFPLayerAnalysis/');
ft_defaults;
global ft_default
ft_default.showcallinfo = 'no';
ft_default.trackusage = 'no';
ft_warning off;

upperBank = trialLFP(1:2:end-1,:,:);
lowerBank = trialLFP(2:2:end-1,:,:);

flipUpperBank = flipdim(upperBank, 1);
flipLowerBank = flipdim(lowerBank, 1);


lfp1 = [flipUpperBank; flipLowerBank];
% remove the grounding channel 
lfp1(289,:,:) = [];

% % 1st cortex
% lfp1 = lfp1(1:120,:,:);
% 
% % 2nd cortex
% lfp1 = lfp1(121:240,:,:);
% 
% % 3rd cortex
lfp1 = lfp1(241:end,:,:);



lfpFs = 2500;
[relpow1 nonnormpow1] = relpow_from_rawLFP(lfp1,lfpFs); % lfp should be in dimension format: nchans x trialtime x ntrials % assumes lfp data in 1 kHz resolution % requires fieldtrip toolbox


FLIPAnalysis(nonnormpow1,0:size(relpow1,1)-1,1:size(relpow1,2),1); % plot

% print('-painters', '-depsc', '~/Desktop/lfp0821_bot.eps')
