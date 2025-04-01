
clear all; close all;clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


myKsDir = '/home/chandlab/HDD1/NPixExps/TIBERIUS_COLGRID_DLPFC_PMD_20240718_g0/TIBERIUS_COLGRID_DLPFC_PMD_g0_imec1/';


% load eventStructure
eventsDir = '/home/chandlab/HDD1/events/20240718/';

TFevents = load([eventsDir 'TFeventStruct.mat']).TFeventStruct;
TFevents = TFevents([TFevents.correctness] == 1 | [TFevents.correctness] == 0);


%% 

allTrials = load([eventsDir 'TFallTrials20240718.mat']).allTrials;

%% 

perf = [allTrials.performance];

cueV = [perf.CueV];
RT = [perf.RT];
cue = [TFevents.cue];



%% 



nChansInFile = 385;
syncChanIndex = 385;
syncDat = double(extractSyncChannel(myKsDir, nChansInFile, syncChanIndex));

sp = 30000/12;

t1 = (1:length(syncDat))./sp;

% read sync pulse in nidq

addpath('../utils/SpikeGLX_Datafile_Tools/MATLAB/');

[meta, anaArray, ~] = DemoReadSGLXData('A');

% plot(anaArray(1,:));
syncNidq = (anaArray(2,:));

nisp = 20000;
t2 = (1:length(syncNidq))./nisp;

%
% clean the analog data
temp = max(syncNidq, 1);
temp = min(temp, 4.5);

noise = (temp < 4.5 & temp > 1);
temp(noise) = 0;
%

MIrise = diff(syncDat) > 1;
NIrise = diff(temp) > 2;
sum(MIrise)
sum(NIrise)

% get MI time and NI time
MItime = t1(MIrise);
NItime = t2(NIrise);

% process NItime
diffTime = MItime - NItime;

figure; 
plot(diffTime*1000)
ylabel('ms')
title('MI - NI')

% refer NI time to MI time

b = (NItime)'\diffTime'

realNItime = (1+b).*NItime;

figure;
plot((realNItime - MItime).*1000)
ylabel('ms')
title('realNItime - MItime')

%% 

% % load modulated units 
% npxUnits = load('~/Documents/NpxPostProcessing/bank0Units.mat').units;
% cluId = npxUnits(1).cluId;
% fprintf("Modulated units: %d \n", length(cluId))
% fprintf("cluId dates: %s\n",  npxUnits(1).date)
% 

cluId = [0 2 8 20 24 25 27 28 34 37 50 51 52 56 59 63 66 70 71 72 74 ... 
	76 78 79 89 100 113 119 127 134 143 151 152 153 159 165 177 178 193 195 ...
	211 216 229 230 235 236 238 248 255 258 263 269 277 288 303 310 316 332 334 348 ...
	349 356 365 379 380 382 385 401 407 413 414 421 430 432 433 439 446]; 


% load('/media/tianwang/data/npx/events/20230629/TFAllTrialsmat');
% allData = allTrials;
allData = TFevents;




%% 
sp = loadKSdir([myKsDir 'kilosort4/']);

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

% specify alignment
align = 'movement';

% pre and post time around alignment
pre= -1;
preV = abs(pre);
post = 1-0.001;

% % specify alignment
% align = 'checkerboard';
% 
% % pre and post time around alignment
% pre= -1;
% preV = abs(pre);
% post = 1-0.001;


allSpikeTime = sp.st + timeShift;
allSpikeClu = sp.clu;


%% 


eventStruct = TFevents;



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

    
        % extract the event times with sync signal compensation
        switch (align)
            case 'targets'
                alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR.*(1+b);
            case 'checkerboard'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR.*(1+b);
            case 'movement'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR.*(1+b) + RT(ii)/1000;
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
    allData(ii).RT = RT(ii);

    parfor_progress;

    
end
%         

parfor_progress(0);





%% sanity check: plot psth


temp = allData;

tempEvents = TFevents;
RL = [temp.chosenSide] == 1 & [temp.cue] > 113;
RR = [temp.chosenSide] == 2 & [temp.cue] > 113;
GL = [temp.chosenSide] == 1 & [temp.cue] < 113;
GR = [temp.chosenSide] == 2 & [temp.cue] < 113;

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


for unit = 1:size(FR,1)
    figure; hold on
    plot(RL_m(unit,:), 'r')
    plot(RR_m(unit,:), 'r--')
    plot(GL_m(unit,:), 'g')
    plot(GR_m(unit,:), 'g--')
    title(['unit: ' num2str(unit)])
    pause()
    close;

end


%% 

save(['/media/chandlab/TianSSD/simultaneousRecording/20240718TFM_pmd.mat'], 'allData', '-v7.3', '-nocompression');
% 
% fprintf("day %d finished \n", dayn);