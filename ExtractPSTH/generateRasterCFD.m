% created by Tian on Sep.27th. create a raster plot from neuralpixel
% recording 


clear all; close all;clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


dirName = dir('/media/tianwang/data/npx/TIBERIUS_CHK*');
eventsName = dir('/media/tianwang/data/npx/events/202*');


for dayn = 2:length(dirName)

baseDir = dirName(dayn).name
% baseDir = 'TIBERIUS_CHKDLAY_DLPFC_NPIX_062923_g0';

ksDirSuffix = [baseDir '_imec0/'];

myKsDir = ['/media/tianwang/data/npx/' baseDir '/' ksDirSuffix];

eventsDir = [eventsName(dayn).folder '/' eventsName(dayn).name '/']
% eventsDir = '/media/tianwang/data/npx/events/20230629/';

% load eventStructure
CFDevents = load([eventsDir 'CFDeventStruct.mat']).CFDeventStruct;
% CFDevents on neuropixel end has 1 more trial than datalogger
CFDevents = CFDevents(2:end);
CFDevents = CFDevents([CFDevents.correctness] == 1 | [CFDevents.correctness] == 99);



% load modulated units 
npxUnits = load('/home/tianwang/Documents/NpxPostProcessing/waveformUnits.mat').waveformUnits;
cluId = npxUnits(dayn-1).cluId;
fprintf("Modulated units: %d \n", length(cluId))
fprintf("cluId dates: %s\n",  npxUnits(dayn-1).date)

% load('/media/tianwang/data/npx/events/20230629/TFAllTrials.mat');
% allData = allTrials;
allData = CFDevents;




%% 
sp = loadKSdir(myKsDir);

% sp.st are spike times in seconds
% sp.clu are cluster identities
% spikes from clusters labeled "noise" have already been omitted


% Set some hyperparameters

% timeShift: shift of time in second
timeShift = 0;
% time in ms to remove the convolution edge
chopTime = 200;

% NI daq sampling rate
nidqSR = 20000;

% % specify alignment
% align = 'targets';
% 
% % pre and post time around alignment
% pre= -2.1;
% preV = abs(pre);
% post = 1-0.001;


% specify alignment
align = 'checkerboard';

% pre and post time around alignment
pre= -0.4;
preV = abs(pre);
post = 2.7-0.001;

allSpikeTime = sp.st + timeShift;
allSpikeClu = sp.clu;


%% 


eventStruct = CFDevents;



g = normpdf([-0.1:0.001:0.1], 0,0.025);

preV = abs(pre);
n = length(pre:0.001:post);


%%

parfor_progress(length(eventStruct));


parfor ii = 1:length(eventStruct)
        
    allRasterT = zeros(length(cluId), n);
    spikeTime = [];
    for jj = 1:length(cluId)
        
        id = cluId(jj);
        spikeTime = allSpikeTime(allSpikeClu == id);    

    
        
        switch (align)
            case 'targets'
                alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR;
            case 'checkerboard'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR;
            case 'movement'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + eventStruct(ii).RT/1000;
        end
        
                


        currIdx = spikeTime > alignment-preV & spikeTime < alignment+post;
        if ~isempty(spikeTime(currIdx))
            % RL
            
            rasterT = zeros(1, n);
            rasterT(ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
            allRasterT(jj,:) = rasterT;
            allData(ii).rasterT = uint8(allRasterT);
        else
        end
        
        
    end
    
    parfor_progress;

    
end
%         

parfor_progress(0);





%% sanity check: plot psth

% change raster to uint8
% for iii = 1:length(allData)
%    allData(iii).rasterT = uint8(allData(iii).rasterT); 
% end

temp = allData;

tempEvents = CFDevents;
RL = [tempEvents.chosenSide] == 1 & [tempEvents.cue] > 113;
RR = [tempEvents.chosenSide] == 2 & [tempEvents.cue] > 113;
GL = [tempEvents.chosenSide] == 1 & [tempEvents.cue] < 113;
GR = [tempEvents.chosenSide] == 2 & [tempEvents.cue] < 113;

FR_matrix = [];
for id = 1:length(temp)
    FR_matrix(:,:,id) = temp(id).rasterT;
end

g = normpdf([-0.1:0.001:0.1], 0,0.025);
FR = [];

for mm = 1:size(FR_matrix,1)
    for nn = 1:size(FR_matrix,3)
        oo = squeeze(FR_matrix(mm,:,nn));
        % change raster back to double
        oo = double(oo);
        FR(mm,:,nn) = conv(oo, g, 'same');
    end
end


RL_m = mean(FR(:,:,RL),3);
RR_m = mean(FR(:,:,RR),3);
GL_m = mean(FR(:,:,GL),3);
GR_m = mean(FR(:,:,GR),3);

% unit = 10;
% figure; hold on
% plot(RL_m(unit,:), 'r')
% plot(RR_m(unit,:), 'r--')
% plot(GL_m(unit,:), 'g')
% plot(GR_m(unit,:), 'g--')

%% calculate TC interval

% for idx = 1:length(allData)
%    D = find(allData(idx).contBehavior.PhotoBox);
%    cbTime = allTrials(idx).contBehavior.t - allTrials(idx).events.CheckerboardDrawnTime;
%    pBoxOn = find(D(cbTime > 0) > 1,1,'first');
%    
%    allData(idx).TCinterval = allTrials(idx).events.CheckerboardDrawnTime + pBoxOn - allTrials(idx).events.TargetsDrawnTime;
%    
%    % add time point to data
%    allData(idx).time = linspace(pre, post, n);
% 
% end


% save allData structure

save(['~/Desktop/CwaveformAllDataCFD', eventsName(dayn).name, '.mat'], 'allData', '-v7.3', '-nocompression');

fprintf("day %d finished \n", dayn);



end


