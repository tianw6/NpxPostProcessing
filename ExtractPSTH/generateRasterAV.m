% created by Tian on Sep.27th. create a raster plot from neuralpixel
% recording 


clear all; close all;clc
addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


myKsDir = '/home/chandlab/HDD1/NPixExps/TIBERIUS_AUDOVSL_DLPFC_20240820_g0/TIBERIUS_AUDOVSL_DLPFC_20240820_g0_imec0/';

clusterInfo = tdfread([myKsDir 'kilosort4/cluster_info.tsv']);
fprintf("Total units: %d \n", length(clusterInfo.cluster_id))


events = load('~/HDD1/AVevents/aug20events.mat').eventStruct;



%% sync signal 


% % 
% % nChansInFile = 385;
% % syncChanIndex = 385;
% % syncDat = double(extractSyncChannel(myKsDir, nChansInFile, syncChanIndex));
% % 
% % sp = 30000/12;
% % 
% % t1 = (1:length(syncDat))./sp;
% % 
% % % read sync pulse in nidq
% % 
% % addpath('../utils/SpikeGLX_Datafile_Tools/MATLAB/');
% % 
% % [meta, anaArray, ~] = DemoReadSGLXData('A');
% % 
% % % plot(anaArray(1,:));
% % syncNidq = (anaArray(2,:));
% % 
% % nisp = 20000;
% % t2 = (1:length(syncNidq))./nisp;
% % 
% % 
% % %% clean the analog data
% % temp = max(syncNidq, 1);
% % temp = min(temp, 2.5);
% % 
% % noise = (temp < 2.5 & temp > 1);
% % temp(noise) = 1;
% % %
% % 
% % MIrise = diff(syncDat) > 1;
% % NIrise = diff(temp) > 1;
% % sum(MIrise)
% % sum(NIrise)
% % 
% % % get MI time and NI time
% % MItime = t1(MIrise);
% % NItime = t2(NIrise);
% % 
% % %% process NItime
% % diffTime = MItime - NItime;
% % 
% % figure; 
% % plot(diffTime*1000)
% % ylabel('ms')
% % title('MI - NI')
% % 
% % % refer NI time to MI time
% % 
% % b = (NItime)'\diffTime'
% % 
% % realNItime = (1+b).*NItime;
% % 
% % figure;
% % plot((realNItime - MItime).*1000)
% % ylabel('ms')
% % title('realNItime - MItime')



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
% npxUnits = load('~/Documents/NpxPostProcessing/bank0Units.mat').units;
% cluId = npxUnits(1).cluId;
% fprintf("Modulated units: %d \n", length(cluId))
% fprintf("cluId dates: %s\n",  npxUnits(1).date)
% 



% load('/media/tianwang/data/npx/events/20230629/TFAllTrialsmat');
% allData = allTrials;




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
align = 'ShowVideo';

% pre and post time around alignment
pre= -0.4;
preV = abs(pre);
post = 1.8-0.001;

% % specify alignment
% align = 'checkerboard';
% 
% % pre and post time around alignment
% pre= -1;
% preV = abs(pre);
% post = 1-0.001;


allSpikeTime = sp.st + timeShift;
allSpikeClu = sp.clu;


% set the minimum spike numbers & amplitude 
n_spikeThresh = 100;
ampThresh = 9.5;

cluId = clusterInfo.cluster_id(clusterInfo.n_spikes > n_spikeThresh & clusterInfo.Amplitude > ampThresh);
channelId = clusterInfo.ch(clusterInfo.n_spikes > n_spikeThresh & clusterInfo.Amplitude > ampThresh);

%% 


eventStruct = events;



% g = normpdf([-0.1:0.001:0.1], 0,0.025);

preV = abs(pre);
n = length(pre:0.001:post);


%%

allData = events;


parfor_progress(length(eventStruct));

% loop each trial
parfor ii = 1:length(eventStruct)
        
    allRasterT = zeros(length(cluId), n);
    spikeTime = [];
    % loop each unit
    for jj = 1:length(cluId)
        
        id = cluId(jj);
        spikeTime = allSpikeTime(allSpikeClu == id);    

    
        % extract the event times with sync signal compensation
        switch (align)
            case 'ShowVideo'
                alignment = eventStruct(ii).TrialEventTimes.ShowVideo./nidqSR;
            case 'CloseVideo'
                alignment = eventStruct(ii).TrialEventTimes.CloseVideo./nidqSR;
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


temp = allData;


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

%% 


for unit = 1:size(FR,1)
    figure; hold on
    plot(squeeze(mean(FR(unit,:,:),3))', 'r')

    title(['unit: ' num2str(unit)])
    pause()
    close;

end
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

% save(['/media/chandlab/TianSSD/simultaneousRecording/20240718TFC_pmd.mat'], 'allData', '-v7.3', '-nocompression');

fprintf("day %d finished \n", dayn);





