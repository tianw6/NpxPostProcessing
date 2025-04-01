clear; close all; clc

% directory with npx spike data
npxDir = dir('/media/tianwang/data/npx_Vinnie/VINNIE*');
% file contain modulated units for each day
overlapUnits = load('~/Documents/NpxPostProcessing/overlapUnits.mat').overlapUnits;
% data save directory
dataSaveDir = '/media/tianwang/data/npx/composionality/TF/';

for dayn = 1:length(overlapUnits)


    % extract cluster info
    myKsDir = [npxDir(dayn).folder '/' npxDir(dayn).name '/' npxDir(dayn).name '_imec0/'];
    % extract events 
    eventsDir = [npxDir(dayn).folder '/' npxDir(dayn).name '/events/'];

    clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);
    fprintf("Total units: %d \n", length(clusterInfo.cluster_id))

    TFevents = load([eventsDir 'TFeventStruct.mat']).TFeventStruct;
    % CFDevents = load([eventsDir 'CFDeventStruct.mat']).CFDeventStruct;

    % only choose correct trials
    TFevents = TFevents([TFevents.correctness] == 1);
    % CFDevents = CFDevents([CFDevents.correctness] == 1);


    % modulated units (cluster Id)
    temp = split(npxDir(dayn).name, '_');
    npxDate = ['2023', temp{5}(1:4)];
    allCluDate = {overlapUnits.date};
    cluDate = strcmp(allCluDate, npxDate);
    
    % date
    date = allCluDate{cluDate};
    cluId = overlapUnits(cluDate).cluId;




    %% 
    sp = loadKSdir(myKsDir);

    % sp.st are spike times in seconds
    % sp.clu are cluster identities
    % spikes from clusters labeled "noise" have already been omitted


    allSpikeTime = sp.st;
    allSpikeClu = sp.clu;

    nidqSR = 20000;

    %% 

    isTF = 1;

    if isTF == 1
        eventStruct = TFevents;
    else
        eventStruct = CFDevents; 
    end


    g = normpdf([-0.1:0.001:0.1],0,0.025);

    pre= -1;
    preV = abs(pre);
    post = 1-0.001;
    n = length(pre:0.001:post);

    chopTime = 200;

    % set the minimum spike numbers 
    n_spikeThresh = 500;


    % cluId = clusterInfo.cluster_id(clusterInfo.n_spikes > n_spikeThresh);\
    % channelId = clusterInfo.ch(clusterInfo.n_spikes > n_spikeThresh);




    firingRatesAverage = [];

    for jj = 1:length(cluId)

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

    %     figure('position', [1000,1000,800,600]);
        for ii = 1:length(eventStruct)


            % align to targets
    %          alignment = eventStruct(ii).TrialEventTimes.TargetsDrawnTime./nidqSR;
            % align to checkerboard
           alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR;
    %         % align to movement
    %         alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + eventStruct(ii).RT/1000;


            currIdx = spikeTime > alignment-preV & spikeTime < alignment+post;
            if ~isempty(spikeTime(currIdx))
                % RL
                if eventStruct(ii).cue > 113 & eventStruct(ii).chosenSide == 1
                        rLR(lrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                        rFR_LR(lrcnt,:) = conv(rLR(lrcnt,:),g,'same');
%                         RL = rFR_LR(:,chopTime+1:end-chopTime);

    %                     subplot(5,1,2); hold on
    %                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lrcnt,'.','color',[.8 0 0]);

                        lrcnt = lrcnt + 1;

                end

                % RR
                if eventStruct(ii).cue > 113 & eventStruct(ii).chosenSide == 2
                        rRR(rrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                        rFR_RR(rrcnt,:) = conv(rRR(rrcnt,:),g,'same');
%                         RR = rFR_RR(:,chopTime+1:end-chopTime);

    %                     subplot(5,1,3); hold on
    %                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rrcnt,'.','color',[.4 0 0]);

                        rrcnt = rrcnt + 1;   


                end

                % GL
                if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 1
                        rLG(lgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                        rFR_LG(lgcnt,:) = conv(rLG(lgcnt,:),g,'same');
%                         GL = rFR_LG(:,chopTime+1:end-chopTime);

    %                     subplot(5,1,4); hold on
    %                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lgcnt,'.','color',[0 0.8 0]);  

                        lgcnt = lgcnt + 1;   

                end

                % GR
                if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 2
                        rRG(rgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment)))= 1;
                        rFR_RG(rgcnt,:) = conv(rRG(rgcnt,:),g,'same');
%                         GR = rFR_RG(:,chopTime+1:end-chopTime);

    %                     subplot(5,1,5); hold on
    %                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rgcnt,'.','color',[0 0.4 0]);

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
    %     
    %     t = [pre+chopTime./1000:0.001:post-chopTime./1000]*1000;
    %     plot(t,nanmean(RR),'--','color',[0.4 0 0.2])
    %     hold on
    %     plot(t,nanmean(RL),'-','color',[ 0.8 0 0]);
    %     hold on
    %     plot(t,nanmean(GR),'--','color',[0 0.4 0.2])
    %     hold on
    %     plot(t,nanmean(GL),'-','color',[ 0.0 0.8 0]);
    %     hold on
    %     
    %     xline([0],'color','k','linestyle','--');
    %     yline([5],'color','k','linestyle','--');
    % 
    %     title(['cluster: ' num2str(id) ' channelId: ' num2str(channelId(jj))])
    % 
    %     ylim([0, 40])
    %     pause();
    %     close;


        firingRatesAverage(jj,1,1,:) = nanmean(RL, 1);
        firingRatesAverage(jj,1,2,:) = nanmean(RR, 1);
        firingRatesAverage(jj,2,1,:) = nanmean(GL, 1);
        firingRatesAverage(jj,2,2,:) = nanmean(GR, 1);

    end


    % save firingRatesAverage
    save([dataSaveDir, date, 'C.mat'], 'firingRatesAverage');
    disp(['Day ' date ' finished'])

end