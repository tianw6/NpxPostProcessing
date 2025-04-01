%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% in scripts to select units, we only average trials that have spikes
%%%% while igrnoing zero-spiking trials 
%%%% In scripts to generate rasters, if a unit does not fire at all in a
%%%% trial, we just use a bunch of zeros. As a results, rasters will result in lower firing rates for some units 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


clear all; close all;clc

addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))


% baseDir = '/media/chandlab/NPixProcessing/TIBERIUS_AUDOVSL_DLPFC_bank1_g0/TIBERIUS_AUDOVSL_DLPFC_bank1_g0_imec0/';
baseDir = '/home/chandlab/HDD1/NPixExps/TIBERIUS_AUDOVSL_DLPFC_20240820_g0/TIBERIUS_AUDOVSL_DLPFC_20240820_g0_imec0/'

myKsDir = [baseDir 'kilosort4/'];

 
clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);
fprintf("Total units: %d \n", length(clusterInfo.cluster_id))

% load eventStructure
events = load('~/HDD1/AVevents/aug20events.mat').eventStruct;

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

% set the minimum spike numbers & amplitude 
n_spikeThresh = 100;
ampThresh = 9.5;


% NI daq sampling rate
nidqSR = 20000;

% specify alignment
align = 'ShowVideo';

% pre and post time around alignment
pre= -0.4;
preV = abs(pre);
post = 1.8-0.001;


allSpikeTime = sp.st + timeShift;
allSpikeClu = sp.clu;


%% 



g = normpdf([-0.1:0.001:0.1], 0,0.025);

preV = abs(pre);
n = length(pre:0.001:post);


% cluId = clusterInfo.cluster_id(clusterInfo.n_spikes > n_spikeThresh & clusterInfo.Amplitude > ampThresh);
% channelId = clusterInfo.ch(clusterInfo.n_spikes > n_spikeThresh & clusterInfo.Amplitude > ampThresh);
% 

% manual sorting results
manualChannels = clusterInfo.ch;
ksLabel = clusterInfo.KSLabel;
manualClusterId = clusterInfo.cluster_id;
goodIds = [];
for i = 1:size(ksLabel,1)
    if ksLabel(i,1:4) == 'good'
        goodIds = [goodIds, i];
    end
end

channelId = manualChannels(goodIds);
cluId = manualClusterId(goodIds);

%%

params = [events.params];
videoNum = [params.VideoNum];

%%
firingRatesAverage = [];

for jj = length(cluId):-1:1
     fprintf('.');
    
    id = cluId(jj);
    spikeTime = allSpikeTime(allSpikeClu == id);    


    cat1 = zeros(1,n); 
    cat2 = zeros(1,n); 
    cat3 = zeros(1,n);
    
    rFR_cat1 = [];              
    rFR_cat2 = [];
    rFR_cat3 = [];
     
                           
    lrcnt = 1;
    rrcnt = 1;
    lgcnt = 1;
    figure(1)
    clf;

    figure(2);
    
    clf;
    hold on;
    for ii = 1:length(events)
    
        
        switch (align)
            case 'ShowVideo'
                alignment = events(ii).TrialEventTimes.ShowVideo./nidqSR;
            case 'CloseVideo'
                alignment = events(ii).TrialEventTimes.CloseVideo./nidqSR;
        end
        
                

        currIdx = spikeTime > alignment-preV & spikeTime < alignment+post;
        if ~isempty(spikeTime(currIdx))
            % RL
            if ismember(videoNum(ii), [1 4 7 10]) 
                    cat1(lrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_cat1(lrcnt,:) = conv(cat1(lrcnt,:),g,'same');


                     subplot(5,1,2); hold on
                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lrcnt,'.','color',[.8 0 0]);

                    lrcnt = lrcnt + 1;

            end
    
            % RR
            if ismember(videoNum(ii), [2 5 8 11]) 
                    cat2(rrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_cat2(rrcnt,:) = conv(cat2(rrcnt,:),g,'same');

                    
                     subplot(5,1,3); hold on
                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rrcnt,'.','color',[.4 0 0]);

                    rrcnt = rrcnt + 1;   


            end
    
            % GL
            if ismember(videoNum(ii), [3 6 9 12]) 
                    cat3(lgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_cat3(lgcnt,:) = conv(cat3(lgcnt,:),g,'same');


                     subplot(5,1,4); hold on
                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lgcnt,'.','color',[0 0 1]);  

                    lgcnt = lgcnt + 1;   

            end
    
%             % GR
%             if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 2
%                     rRG(rgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment)))= 1;
%                     rFR_RG(rgcnt,:) = conv(rRG(rgcnt,:),g,'same');
%                     GR = rFR_RG(:,chopTime+1:end-chopTime);
% 
% 
% %                     subplot(5,1,5); hold on
% %                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rgcnt,'.','color',[0 0.4 0]);
% 
%                     rgcnt = rgcnt + 1;  
% 
%             end        
    
    
        end                                
    
    
    
    end
    
    % remove convolution edge
    RL = rFR_cat1(:,chopTime+1:end-chopTime);
    RR = rFR_cat2(:,chopTime+1:end-chopTime);
    GL = rFR_cat3(:,chopTime+1:end-chopTime);
    % GR = rFR_RG(:,chopTime+1:end-chopTime);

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
    % if sum(isnan(GR)) | isempty(GR)
    %     GR = zeros(1,n-chopTime*2);
    % end    
    
    
%     subplot(5,1,1); 
%     hold on
    
    if 1
        figure(1);
        
        
        t = [pre+chopTime./1000:0.001:post-chopTime./1000]*1000;

        errorbar(t,nanmean(RL),nanstd(RL)./sqrt(size(RL,1)),'color',[0,1,0]);
        hold on
         errorbar(t,nanmean(RR),nanstd(RR)./sqrt(size(RL,1)),'color',[1,0,0]);
        hold on
       errorbar(t,nanmean(GL),nanstd(GL)./sqrt(size(GL,1)),'color',[0,0,1]);
        hold on
        
        xline([0],'color','k','linestyle','--');
        yline([5],'color','k','linestyle','--');
        
        legend('[14710]', '[25811]', '[36912]')
        title(['cluster: ' num2str(id) ' channelId: ' num2str(channelId(jj))])
        
        % ylim([0, 40])
        pause();
        close;
    end


    firingRatesAverage(jj,1,:) = nanmean(RL,1);
    firingRatesAverage(jj,2,:) = nanmean(RR,1);
    firingRatesAverage(jj,3,:) = nanmean(GL,1);

end


%%
% tempFiringRatesForChand = firingRatesAverage;
% 
% %% generate a pca
% %  CFDfiringRates = firingRatesAverage;
% firingRatesAverage = tempFiringRatesForChand(:,:,:,1:end);
% %% first way of removal: remove the averaging 
% 
% 
% processedFR = [];
% 
% for ii = 1:size(firingRatesAverage,1)
%     temp = squeeze(firingRatesAverage(ii,:,:,:));
% 
%     %%%%%%%%%%%%% normalize the data (divided by sqrt of 99% ile of each unit separately)
%     normFactor = prctile(temp(:), 99) + 2;
%     temp = temp./sqrt(normFactor);
%     %%%%%%%%%%%%%
% 
%     average = mean(mean(temp));
%     temp2 = [];
%     for jj = 1:2
%         for kk = 1:2
%            temp2 = [temp2 squeeze(temp(jj, kk,:) - average)'];
% %%%             processedFR(ii,jj,kk,:) = temp(jj, kk,:) - average;
%             % no condition independent removal
% %             temp2 = [temp2 squeeze(temp(jj, kk,:))'];
% 
%         end
%     end
%     processedFR(ii,:) = temp2;
% end
% 
% %% 
% 
% test = processedFR';
% 
% 
% [coeff, score, latent] = pca(test);
% 
% % B = rotatefactors(coeff(:,1:10));
% 
% % score = test*B;
% 
% m = size(firingRatesAverage,2) + size(firingRatesAverage,3);
% t = size(firingRatesAverage,4);
% 
% orthF = [];
% for thi = 1 : m
%     orthF(:,:,thi) = (score( (1:t) + (thi-1)*t, :))';
% end
% 
% 
% 
% 
% %% color
% 
% 
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %%% you adjust the number here to select different PCs
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% traj = orthF([1 2 3],:,:);
% 
% medianTon = 100;
% medianCon = 800;
% 
% figure;
% 
% cc = [0,1,0;
%     1,0,0;
%     0,0.4,0.2;
%     0.4,0,0.2];
% 
% plot3(traj(1,:,1), traj(2,:,1),traj(3,:,1), 'r',  'linewidth', 2);
% hold on
% plot3(traj(1,:,2), traj(2,:,2),traj(3,:,2),'color', [0.4 0 0.2], 'linestyle', '--', 'linewidth', 2);
% plot3(traj(1,:,3), traj(2,:,3),traj(3,:,3), 'g', 'linewidth', 2);
% plot3(traj(1,:,4), traj(2,:,4),traj(3,:,4),'color', [0 0.4 0.2], 'linestyle', '--', 'linewidth', 2);
% 
% 
% % plot time events
% for ii = 1:m
%     % plot checkerboard onset
%     plot3(traj(1,medianTon,ii), traj(2,medianTon,ii),traj(3,medianTon,ii),'m.', 'markersize', 30);
%     % plot RT 
%     plot3(traj(1,medianCon,ii), traj(2,medianCon,ii),traj(3,medianCon,ii),'c.', 'markersize', 50);
% 
% end
% 
% 
% 
% % cosmetic code
% 
% set(gcf, 'Color', 'w');
% axis off; 
% axis tight;
% set(gca, 'LooseInset', [ 0 0 0 0 ]);
% xlabel('PC1');
% ylabel('PC3');
% zlabel('PC4');
% axis vis3d;
% axis equal
% 
% 
% % view([-28 -17])
% 
% tv = ThreeVector(gca);
% tv.axisInset = [1 1]; % in cm [left bottom]
% tv.vectorLength = 2; % in cm
% tv.fontSize = 15; % font size used for axis labels
% tv.fontColor = 'k'; % font color used for axis labels
% tv.lineWidth = 3; % line width used for axis vectors
% tv.lineColor = 'k'; % line color used for axis vectors
% tv.update();
% rotate3d on;
% 
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %%%%%% very important: set ax.SortMethod = 'childorder' to solve the dash
% %%%%%% line export error
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ax = gca;
% ax.SortMethod = 'childorder';
% 
% % print('-painters','-depsc',['~/Desktop/DLPFC_pca','.eps']);
% 
% 
% %% plot pc 1 to 10 vs time 
% for ii = 1:7
%     figure; hold on
%     plot(squeeze(orthF(ii, :, 1)), 'r-')
%     plot(squeeze(orthF(ii, :, 2)), 'r--')
%     plot(squeeze(orthF(ii, :, 3)), 'g-')
%     plot(squeeze(orthF(ii, :, 4)), 'g--')
%     title(['pc ' num2str(ii)]);
% end


%% 

% save('/media/tianwang/data/npx_Vinnie/VinnieDLPFCforPCA/20230728C.mat', 'firingRatesAverage')