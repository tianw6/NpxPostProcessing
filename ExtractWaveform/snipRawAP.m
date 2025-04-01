% created by Tian on Sep 4th. Plot a time window of neuropixel raw data

addpath('/home/chandlab/Documents/NpxPostProcessing/utils/neuropixel-utils/');

dataInfo = load('~/Documents/NpxPostProcessing/ExtractWaveform/dataInfoT.mat').dataInfo;
selectDate = '20240613';

temp = struct2table(dataInfo);
selectFolder = contains(temp.name, selectDate);
myKsDir = dataInfo(selectFolder).imecPath


% channelMapFile = [myKsDir 'single_long_column.mat']; 
% imec = Neuropixel.ImecDataset(myKsDir, 'channelMap', channelMapFile);

imec = Neuropixel.ImecDataset(myKsDir, 'channelMap', 'phase3b2');

%% 

% timeWindow = [102.5, 105]; % in seconds
timeWindow = [102.5, 105]; % in seconds

[data_partial, sampleIdx] = imec.readAP_timeWindow(timeWindow);

%% 
% channel = [2:2:384 1:2:383];
% imec.inspectAP_timeWindow(timeWindow, 'channels', channel, 'invertChannels', true)

%% 

cleanData = double(bsxfun(@minus, data_partial, median(data_partial, 2))); 

[b, a] = butter(6, 300/30000, 'high');
cleanData = filter(b, a, cleanData, [], 2); % causal forward filter
cleanData = fliplr(filter(b, a, fliplr(cleanData), [], 2)); % acausal reverse filter

%% for single column, channel 2 is the deepest; channel 1 is middle

% data = [cleanData(setdiff(2:4:384,210),:); cleanData(1:4:383,:)];

data = [cleanData(setdiff(2:2:384,[192 210]),:)];
% data = [cleanData(2:2:384,:)];


figure('units','normalized','outerposition',[0 1 1 1])
hold on
for ii = 1:size(data,1)
    plot(data(ii,1:4:end)*1.5 + (ii-1).*100, 'color',[0 0.0 0.6 0.7], 'LineWidth',0.25);
end
% ylim([0 8e4])
% xlim([0 size(data,2)])
% 
set(gca,'visible','off')

% print('-painters', '-depsc', '~/Desktop/snipRawAP0613PMD.eps')
