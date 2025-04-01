%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% in scripts to select units, we only average trials that have spikes
%%%% while igrnoing zero-spiking trials 
%%%% In scripts to generate rasters, if a unit does not fire at all in a
%%%% trial, we just use a bunch of zeros. As a results, rasters will result in lower firing rates for some units 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


clear all; clc

addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


baseDir = '~/HDD1/NPixExps/BILBO_CHKDLAY_DLPFC_03252025_g0/BILBO_CHKDLAY_DLPFC_03252025_g0_imec0/';

myKsDir = [baseDir 'kilosort4/'];

eventsDir = '/home/chandlab/HDD1/events/Bilbo/20250325/';
% eventsDir = '/home/chandlab/HDD1/combinedEvents/TFallTrials20240328B1';

clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);
fprintf("Total units: %d \n", length(clusterInfo.cluster_id))

% load eventStructure
% TFevents = load([eventsDir 'TFeventStruct.mat']).TFeventStruct;
CFDevents = load([eventsDir 'CFDeventStruct.mat']).CFDeventStruct;
% CFevents = load([eventsDir 'CFeventStruct.mat']).CFeventStruct;


% TFevents = load([eventsDir '.mat']).TFallTrials;


% TFevents = TFevents([TFevents.correctness] == 1);
CFDevents = CFDevents([CFDevents.correctness] == 1);
% CFevents = CFevents([CFevents.correctness] == 1);

%% specify savetag
value = [];
for ii = 1:length(CFDevents)
    a = CFDevents(ii).ParameterData;

    pattern = 'ST:(\d+)';
    tokens = regexp(a, pattern, 'tokens');
    ST(ii) = str2double(tokens{1}{1});
end


savetag = [7 8 9 11 12 13];
selectedTrials = ismember(ST, savetag);

CFDevents = CFDevents(selectedTrials);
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



% whether it's TF or CFD task
task = 'CFD';

% NI daq sampling rate
nidqSR = 20000;

% specify alignment
align = 'targets';

% pre and post time around alignment
pre= -1.7;
preV = abs(pre);
post = 1-0.001;


allSpikeTime = sp.st + timeShift;
allSpikeClu = sp.clu;


%% 


switch(task)
    case('TF')
        eventStruct = TFevents;
    case('CF')
        eventStruct = CFevents;
    case('CFD')
        eventStruct = CFDevents;
end


g = normpdf([-0.1:0.001:0.1], 0,0.025);

preV = abs(pre);
n = length(pre:0.001:post);


% set the minimum spike numbers & amplitude 
n_spikeThresh = 7000;
ampThresh = 10;

cluId = clusterInfo.cluster_id(clusterInfo.n_spikes > n_spikeThresh & clusterInfo.Amplitude > ampThresh);
channelId = clusterInfo.ch(clusterInfo.n_spikes > n_spikeThresh & clusterInfo.Amplitude > ampThresh);


% manual sorting results

% manualChannels = clusterInfo.ch;
% manualLabels = clusterInfo.group;
% manualClusterId = clusterInfo.cluster_id;
% goodIds = [];
% for i = 1:size(manualLabels,1)
%     if manualLabels(i,1:4) == 'good'
%         goodIds = [goodIds, i];
%     end
% end
% 
% channelId = manualChannels(goodIds);
% cluId = manualClusterId(goodIds);


% cluId = [119,180 202 235 249 257 278];
% channelId =  clusterInfo.ch(ismember(clusterInfo.cluster_id, cluId));
%%
firingRatesAverage = [];

for jj = 1:length(cluId)
     fprintf('.');  
    
    id = cluId(jj);
    spikeTime = allSpikeTime(allSpikeClu == id);    
    rLR = zeros(1,n); 
    rRR = zeros(1,n); 
    rLG = zeros(1,n);  
    rRG = zeros(1,n); 
    
    rFR_LR = [];              
    rFR_RR = [];
    rFR_LG = [];
    rFR_RG = [];
     
                          
    lrcnt = 1;
    rrcnt = 1;        
    lgcnt = 1;
    rgcnt = 1;  
    

    figure('position', [1000 ,1500,1000,800]);
    for ii = 1:length(eventStruct)
    
        
        switch (align)
            case 'targets'
                alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR;
            case 'checkerboard' 
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR;
            case 'delay' 
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + 0.9;                
            case 'movement'
                alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + eventStruct(ii).RT/1000;
        end
        
                
        % align to targets
%           alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR;
        % align to checkerboard
%        alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR;
%         % align to movement
%         alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + eventStruct(ii).RT/1000;


        currIdx = spikeTime       > alignment-preV & spikeTime < alignment+post;
        if ~isempty(spikeTime(currIdx))
            % RL
            if eventStruct(ii).cue > 113 & eventStruct(ii).chosenSide == 1
                    rLR(lrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_LR(lrcnt,:) = conv(rLR(lrcnt,:),g,'same');

 
                    % subplot(5,1,2); hold on
                    % plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lrcnt,'.','color',[.8 0 0]);

                    lrcnt = lrcnt + 1;

            end
    
            % RR
            if eventStruct(ii).cue > 113 & eventStruct(ii).chosenSide == 2
                    rRR(rrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_RR(rrcnt,:) = conv(rRR(rrcnt,:),g,'same');

                    
                    % subplot(5,1,3); hold on
                    % plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rrcnt,'.','color',[.4 0 0]);

                    rrcnt = rrcnt + 1;   


            end
    
            % GL
            if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 1
                    rLG(lgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_LG(lgcnt,:) = conv(rLG(lgcnt,:),g,'same');


                    % subplot(5,1,4); hold on
                    % plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lgcnt,'.','color',[0 0.8 0]);  

                    lgcnt = lgcnt + 1;   

            end
    
            % GR
            if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 2
                    rRG(rgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment)))= 1;
                    rFR_RG(rgcnt,:) = conv(rRG(rgcnt,:),g,'same');
                    GR = rFR_RG(:,chopTime+1:end-chopTime);

                    
                    % subplot(5,1,5); hold on
                    % plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rgcnt,'.','color',[0 0.4 0]);

                    rgcnt = rgcnt + 1;  

            end        
    
    
        end                                
    
    
    
    end
    
    % remove convolution edge
    RL = rFR_LR(:,chopTime+1:end-chopTime);
    RR = rFR_RR(:,chopTime+1:end-chopTime);
    GL = rFR_LG(:,chopTime+1:end-chopTime);
    GR = rFR_RG(:,chopTime+1:end-chopTime);

    % make sure there is no nan 
    if sum(isnan(RL)) | isempty(RL)
        RL = zeros(1,n-chopTime*2);
    end
    if sum(isnan(RR)) | isempty(RR)
        RR = zeros(1,n-chopTime*2);
    end
    if sum(isnan(GL)) | isempty(GL)
        GL = zeros(1,n-chopTime*2);
    end
    if sum(isnan(GR)) | isempty(GR)
        GR = zeros(1,n-chopTime*2);
    end    
    
    
%     subplot(5,1,1); 
%     hold on
    
    if 1
        figure('position', [2000,1500,800,600]);
        
        t = [pre+chopTime./1000:0.001:post-chopTime./1000]*1000;
        plot(t,nanmean(RR),'--','color',[0.4 0 0.2])
        hold on
        plot(t,nanmean(RL),'-','color',[ 0.8 0 0]);
        hold on
        plot(t,nanmean(GR),'--','color',[0 0.4 0.2])
        hold on
        plot(t,nanmean(GL),'-','color',[ 0.0 0.8 0]);
        hold on
         
        xline([0],'color','k','linestyle','--');
        yline([5],'color','k','linestyle','--');
        
        title(['cluster: ' num2str(id) ' channelId: ' num2str(channelId(jj))])
        
        % ylim([0, 40])
        pause();
        close all;
    end


    firingRatesAverage(jj,1,1,:) = nanmean(RL,1);
    firingRatesAverage(jj,1,2,:) = nanmean(RR,1);
    firingRatesAverage(jj,2,1,:) = nanmean(GL,1);
    firingRatesAverage(jj,2,2,:) = nanmean(GR,1);

end

disp('finished')

%%
tempFiringRatesForChand = firingRatesAverage;

%% generate a pca
%  CFDfiringRates = firingRatesAverage;
firingRatesAverage = tempFiringRatesForChand(:,:,:,1:end);
%% first way of removal: remove the averaging 


processedFR = [];

for ii = 1:size(firingRatesAverage,1)
    temp = squeeze(firingRatesAverage(ii,:,:,:));
    
    %%%%%%%%%%%%% normalize the data (divided by sqrt of 99% ile of each unit separately)
    normFactor = prctile(temp(:), 99) + 2;
    temp = temp./sqrt(normFactor);
    %%%%%%%%%%%%%
    
    average = mean(mean(temp));
    temp2 = [];
    for jj = 1:2
        for kk = 1:2
           temp2 = [temp2 squeeze(temp(jj, kk,:) - average)'];
%%%             processedFR(ii,jj,kk,:) = temp(jj, kk,:) - average;
            % no condition independent removal
%             temp2 = [temp2 squeeze(temp(jj, kk,:))'];

        end
    end
    processedFR(ii,:) = temp2;
end

%% 

test = processedFR';


[coeff, score, latent] = pca(test);

% B = rotatefactors(coeff(:,1:10));

% score = test*B;

m = size(firingRatesAverage,2) + size(firingRatesAverage,3);
t = size(firingRatesAverage,4);

orthF = [];
for thi = 1 : m
    orthF(:,:,thi) = (score( (1:t) + (thi-1)*t, :))';
end




%% color


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% you adjust the number here to select different PCs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
traj = orthF([1 2 3],:,:);

medianTon = 100;
medianCon = 800;

figure;

cc = [0,1,0;
    1,0,0;
    0,0.4,0.2;
    0.4,0,0.2];

plot3(traj(1,:,1), traj(2,:,1),traj(3,:,1), 'r',  'linewidth', 2);
hold on
plot3(traj(1,:,2), traj(2,:,2),traj(3,:,2),'color', [0.4 0 0.2], 'linestyle', '--', 'linewidth', 2);
plot3(traj(1,:,3), traj(2,:,3),traj(3,:,3), 'g', 'linewidth', 2);
plot3(traj(1,:,4), traj(2,:,4),traj(3,:,4),'color', [0 0.4 0.2], 'linestyle', '--', 'linewidth', 2);


% plot time events
for ii = 1:m
    % plot checkerboard onset
    plot3(traj(1,medianTon,ii), traj(2,medianTon,ii),traj(3,medianTon,ii),'m.', 'markersize', 30);
    % plot RT 
    plot3(traj(1,medianCon,ii), traj(2,medianCon,ii),traj(3,medianCon,ii),'c.', 'markersize', 50);

end



% cosmetic code

set(gcf, 'Color', 'w');
axis off; 
axis tight;
set(gca, 'LooseInset', [ 0 0 0 0 ]);
xlabel('PC1');
ylabel('PC3');
zlabel('PC4');
axis vis3d;
axis equal


% view([-28 -17])

tv = ThreeVector(gca);
tv.axisInset = [1 1]; % in cm [left bottom]
tv.vectorLength = 2; % in cm
tv.fontSize = 15; % font size used for axis labels
tv.fontColor = 'k'; % font color used for axis labels
tv.lineWidth = 3; % line width used for axis vectors
tv.lineColor = 'k'; % line color used for axis vectors
tv.update();
rotate3d on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%% very important: set ax.SortMethod = 'childorder' to solve the dash
%%%%%% line export error
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ax = gca;
ax.SortMethod = 'childorder';

% print('-painters','-depsc',['~/Desktop/DLPFC_pca','.eps']);


%% plot pc 1 to 10 vs time 
for ii = 1:7
    figure; hold on
    plot(squeeze(orthF(ii, :, 1)), 'r-')
    plot(squeeze(orthF(ii, :, 2)), 'r--')
    plot(squeeze(orthF(ii, :, 3)), 'g-')
    plot(squeeze(orthF(ii, :, 4)), 'g--')
    title(['pc ' num2str(ii)]);
end


%% 

% save('/media/tianwang/data/npx_Vinnie/VinnieDLPFCforPCA/20230728C.mat', 'firingRatesAverage')