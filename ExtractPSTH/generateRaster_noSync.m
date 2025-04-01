% created by Tian on Sep.27th. create a raster plot from neuralpixel
% recording 


clear all; close all;clc

dataInfo = load('~/Documents/NpxPostProcessing/ExtractWaveform/dataInfoV.mat').dataInfo;

addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))

eventsDir = '/home/chandlab/HDD1/combinedEvents/Vinnie/';


for dayn = 4

myKsDir = dataInfo(dayn).imecPath

% eventsDir = [eventsName(dayn).folder '/' eventsName(dayn).name '/']
% eventsDir = '/media/tianwang/data/npx/events/20230628/';

% load eventStructure

date = dataInfo(dayn).date
area = dataInfo(dayn).area;
TFevents = load([eventsDir 'TFallTrials' date 'B1.mat']).TFallTrials;
TFevents = TFevents([TFevents.correctness] == 1 | [TFevents.correctness] == 0);



%% 

% % load modulated units 

cluId = dataInfo(dayn).cluId;

allData = TFevents;




%% 
kilosortPath = dataInfo(dayn).kilosortPath;
sp = loadKSdir(kilosortPath);

% Set some hyperparameters

% timeShift: shift of time in second
timeShift = 0;
% time in ms to remove the convolution edge
chopTime = 200;

% NI daq sampling rate
nidqSR = 19999.72;
% real sampling rate
real_sample_rate = 30000.10391;


% specify alignment
align = 'movement';


switch(align)
    case 'checkerboard'
        % pre and post time around alignment
        pre= -1;
        preV = abs(pre);
        post = 1-0.001;
    case 'targets'
        % pre and post time around alignment
        pre= -0.4;
        preV = abs(pre);
        post = 2-0.001;
    case 'movement'
        pre= -1;
        preV = abs(pre);
        post = 1-0.001;        
end


allSpikeTime = sp.st.*30000./real_sample_rate + timeShift;
allSpikeClu = sp.clu;


%% 


eventStruct = TFevents;



g = normpdf([-0.1:0.001:0.1], 0,0.025);

preV = abs(pre);
n = length(pre:0.001:post);


%%

parfor_progress(length(eventStruct));

% loop each trial
parfor ii = 1:length(eventStruct)
        
    allRasterT = zeros(length(cluId), n);
    spikeTime = [];

    % calculate photobox on 
    D = eventStruct(ii).DLcontBehavior.PhotoBox;
    cbTime = eventStruct(ii).DLcontBehavior.t - eventStruct(ii).DLevents.CheckerboardDrawnTime;
    pBoxOn = find(D(cbTime > 0) > 1, 1, 'first');


    % loop each unit
    for jj = 1:length(cluId)
        
        id = cluId(jj);
        spikeTime = allSpikeTime(allSpikeClu == id);    

    
        % extract the event times with sync signal compensation
        switch (align)
            case 'targets'
                alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR;
            case 'checkerboard'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + pBoxOn./1000;
            case 'movement'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + pBoxOn./1000 + eventStruct(ii).DLperformance.RT/1000;
        end
        
                


        currIdx = spikeTime > alignment-preV & spikeTime < alignment+post;
        if ~isempty(spikeTime(currIdx))
            % RL
            
            rasterT = zeros(1, n);
            rasterT(ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
            allRasterT(jj,:) = rasterT;
        else
        end
    
        
    end

    allData(ii).rasterT = uint8(allRasterT);
    allData(ii).Trange = [pre post];
    
    parfor_progress;

    
end
%         

parfor_progress(0);





%% sanity check: plot psth


% temp = allData;
% 
% RL = [temp.chosenSide] == 1 & [temp.cue] > 113;
% RR = [temp.chosenSide] == 2 & [temp.cue] > 113;
% GL = [temp.chosenSide] == 1 & [temp.cue] < 113;
% GR = [temp.chosenSide] == 2 & [temp.cue] < 113;
% 
% FR_matrix = [];
% for id = 1:length(temp)
%     FR_matrix(:,:,id) = temp(id).rasterT;
% end
% 
% g = normpdf([-0.1:0.001:0.1], 0,0.025);
% FR = [];
% 
% for mm = 1:size(FR_matrix,1)
%     for nn = 1:size(FR_matrix,3)
%         oo = squeeze(FR_matrix(mm,:,nn));
%         % change raster back to double
%         oo = double(oo);     
%         FR(mm,:,nn) = conv(oo, g, 'same');
%     end
% end
% 
% 
% RL_m = mean(FR(:,:,RL),3);
% RR_m = mean(FR(:,:,RR),3);
% GL_m = mean(FR(:,:,GL),3);
% GR_m = mean(FR(:,:,GR),3);
% 
% 
% for unit = 1:size(FR,1)
%     figure; hold on
%     plot(RL_m(unit,:), 'r')
%     plot(RR_m(unit,:), 'r--')
%     plot(GL_m(unit,:), 'g')
%     plot(GR_m(unit,:), 'g--')
%     title(['unit: ' num2str(unit)])
%     pause()
%     close;
% 
% end


%% remove low firing rate units
% lowFR = [20 30];
% 
% for ic = 1:length(allData)
%     allData(ic).rasterT(lowFR,:) = [];
% end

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
switch align
    case 'checkerboard'
        save(['/media/chandlab/TianSSD/VinnieNpix/checkerboardAligned/' date area '.mat'], 'allData', '-v7.3', '-nocompression');
    case 'targets'
        save(['/media/chandlab/TianSSD/VinnieNpix/targetAligned/' date area '.mat'], 'allData', '-v7.3', '-nocompression');
    case 'movement'
        save(['/media/chandlab/TianSSD/VinnieNpix/movementAligned/' date area '.mat'], 'allData', '-v7.3', '-nocompression');    
end



end

