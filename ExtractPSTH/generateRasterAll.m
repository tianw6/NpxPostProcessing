% created by Tian on Sep.27th. create a raster plot from neuralpixel
% recording 


clear all; close all;clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))
addpath('../utils/SpikeGLX_Datafile_Tools/MATLAB/');

dataInfo = load('~/Documents/NpxPostProcessing/ExtractWaveform/dataInfoT.mat').dataInfo;

eventsDir = '/home/chandlab/HDD1/combinedEvents/';


for dayn = 31:length(dataInfo)

% load eventStructure

myKsDir = dataInfo(dayn).imecPath

date = dataInfo(dayn).date
area = dataInfo(dayn).area;
TFevents = load([eventsDir 'TFallTrials' date '.mat']).TFallTrials;
TFevents = TFevents([TFevents.correctness] == 1 | [TFevents.correctness] == 0);



%% sync signal 



nChansInFile = 385;
syncChanIndex = 385;
syncDat = double(extractSyncChannel(myKsDir, nChansInFile, syncChanIndex));

sp = 30000/12;

t1 = (1:length(syncDat))./sp;

% read sync pulse in nidq
imecPathSplit = split(myKsDir, '/');
nidqPath = myKsDir(1:end-length(imecPathSplit{end}));

nidqFolder = dir([nidqPath '*.bin']);
nidqBinName = nidqFolder.name;

[meta, anaArray, ~] = DemoReadSGLXDataTian('A', nidqBinName, nidqPath);
% [meta, anaArray, ~] = DemoReadSGLXData('A');


% plot(anaArray(1,:));
syncNidq = (anaArray(2,:));

nisp = 20000;
t2 = (1:length(syncNidq))./nisp;


%% clean the analog data
temp = max(syncNidq, 1);
temp = min(temp, 2.5);

noise = (temp < 2.5 & temp > 1);
temp(noise) = 1;
%

MIrise = diff(syncDat) > 1;
NIrise = diff(temp) > 1;
sum(MIrise)
sum(NIrise)

% get MI time and NI time
MItime = t1(MIrise);
NItime = t2(NIrise);

%% process NItime
diffTime = MItime - NItime;

figure; 
plot(diffTime*1000)
ylabel('ms')
title('MI - NI')


%% refer NItime to MItime (with y intercept)

X = [ones(length(diffTime),1), (0:length(NItime) - 1)'];
y = diffTime';
b = regress(y, X)


realNItime = double(NItime.*(1+b(2)) + b(1));

plot((realNItime - MItime).*1000);
ylabel('ms')
title('NItime - MItime')


% refer NI time to MI time (no y-intercept)

% b = (NItime)'\diffTime'
% 
% realNItime = (1+b).*NItime;
% 
% figure;
% plot((realNItime - MItime).*1000)
% ylabel('ms')
% title('realNItime - MItime')



%% debug: if NItime and MItime has different length: run this section

% figure; 
% plot(NItime-MItime(1:length(NItime)));
% 
% % then find the the discontinuity point 
% discont = 2216;
% % then plot the raw nidq sync pulse and thresholed sync pulse
% figure; hold
% 
% plot(temp(MItime(discont).*nisp - nisp*10 : MItime(discont).*nisp+nisp*10), 'm.')
% plot(syncNidq(MItime(discont).*nisp - nisp*10 : MItime(discont).*nisp+nisp*10), 'k')
% % most of the issue came from the fact that analog channel has noise, which
% % make the applied threshold too large or small. Then adjust the threshold
% % applieed to temp and the diff 


%% 

% % load modulated units 


cluId = dataInfo(dayn).cluId
allData = TFevents;




%% 
kilosortPath = dataInfo(dayn).kilosortPath;
sp = loadKSdir(kilosortPath);



% Set some hyperparameters

% timeShift: shift of time in second
timeShift = 2.9762;
% time in ms to remove the convolution edge
chopTime = 200;

% NI daq sampling rate
nidqSR = 20000;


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


allSpikeTime = sp.st + timeShift;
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
                alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR.*(1+b(2)) + b(1);
            case 'checkerboard'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR.*(1+b(2)) + b(1) + pBoxOn./1000;
            case 'movement'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR.*(1+b(2)) + b(1) + pBoxOn./1000 + eventStruct(ii).DLperformance.RT/1000;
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
% 

%% remove low firing rate units
% lowFR = [13 53];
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
        save(['/media/chandlab/TianSSD/TiberiusNpix/checkerboardAligned/' date area '.mat'], 'allData', '-v7.3', '-nocompression');
    case 'targets'
        save(['/media/chandlab/TianSSD/TiberiusNpix/targetAligned/' date area '.mat'], 'allData', '-v7.3', '-nocompression');
    case 'movement'
        save(['/media/chandlab/TianSSD/TiberiusNpix/movementAligned/' date area '.mat'], 'allData', '-v7.3', '-nocompression');    
end


close all

end