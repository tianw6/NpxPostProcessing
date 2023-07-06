clear all; close all;
addpath(genpath('~/Documents/spikes'))
addpath(genpath('~/npy-matlab'))


myKsDir = '/home/chandramoulichandrasekaran/TIBERIUS_DLPFC_CFDTF/';
clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);

% load eventStructure
TFevents = load([myKsDir 'TFevents.mat']).TF;
CFDevents = load([myKsDir 'CFDevents.mat']).CFD;
TFevents = TFevents([TFevents.correctness] == 1);
CFDevents = CFDevents([CFDevents.correctness] == 1);
%% 
sp = loadKSdir(myKsDir);

% sp.st are spike times in seconds
% sp.clu are cluster identities
% spikes from clusters labeled "noise" have already been omitted


allSpikeTime = sp.st;
allSpikeClu = sp.clu;

nidqSR = 20000;
%% 

isTF = 0;

if isTF == 1
    eventStruct = TFevents;
else
    eventStruct = CFDevents; 
end


g = normpdf([-0.1:0.001:0.1],0,0.025);

pre= -1.2;
preV = abs(pre);
post = 0.8-0.001;
n = length(pre:0.001:post);


% set the minimum spike numbers 
n_spikeThresh = 5000;

cluId = clusterInfo.cluster_id(clusterInfo.n_spikes > n_spikeThresh);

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

    figure('position', [1000,1000,800,600]);
    for ii = 1:length(eventStruct)
    

        % align to targets
        alignment = eventStruct(ii).TrialEventTimes.TargetDrawnTime./nidqSR;
        % align to checkerboard
%        alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR;
        % align to movement
%         alignment = eventStruct(ii).TrialEventTimes.CheckerboardDrawnTime./nidqSR + eventStruct(ii).RT/1000;


        currIdx = spikeTime > alignment-preV & spikeTime < alignment+post;
        if ~isempty(spikeTime(currIdx))
            % RL
            if eventStruct(ii).cue > 113 & eventStruct(ii).chosenSide == 1
                    rLR(lrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_LR(lrcnt,:) = conv(rLR(lrcnt,:),g,'same');
                    RL = rFR_LR(:,201:end-200);

%                     subplot(5,1,2); hold on
%                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lrcnt,'.','color',[.8 0 0]);

                    lrcnt = lrcnt + 1;

            end
    
            % RR
            if eventStruct(ii).cue > 113 & eventStruct(ii).chosenSide == 2
                    rRR(rrcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_RR(rrcnt,:) = conv(rRR(rrcnt,:),g,'same');
                    RR = rFR_RR(:,201:end-200);

%                     subplot(5,1,3); hold on
%                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rrcnt,'.','color',[.4 0 0]);

                    rrcnt = rrcnt + 1;   


            end
    
            % GL
            if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 1
                    rLG(lgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment))) = 1;
                    rFR_LG(lgcnt,:) = conv(rLG(lgcnt,:),g,'same');
                    GL = rFR_LG(:,201:end-200);

%                     subplot(5,1,4); hold on
%                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),lgcnt,'.','color',[0 0.8 0]);  

                    lgcnt = lgcnt + 1;   

            end
    
            % GR
            if eventStruct(ii).cue < 113 & eventStruct(ii).chosenSide == 2
                    rRG(rgcnt,ceil(1000.*(spikeTime(currIdx)+preV-alignment)))= 1;
                    rFR_RG(rgcnt,:) = conv(rRG(rgcnt,:),g,'same');
                    GR = rFR_RG(:,201:end-200);

%                     subplot(5,1,5); hold on
%                     plot(ceil(1000.*(spikeTime(currIdx)+preV-alignment)),rgcnt,'.','color',[0 0.4 0]);

                    rgcnt = rgcnt + 1;  

            end        
    
    
        end
    
    
    
    end
    
    
%     subplot(5,1,1); 
    hold on
    
    t = [pre+0.2:0.001:post-0.2];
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

    title(['cluster: ' num2str(id)])
%     set(gcf,'position',[1000,1000,5000,5000])

    pause();


    firingRatesAverage(jj,1,1,:) = nanmean(RL);
    firingRatesAverage(jj,1,2,:) = nanmean(RR);
    firingRatesAverage(jj,2,1,:) = nanmean(GL);
    firingRatesAverage(jj,2,2,:) = nanmean(GR);

end


%% generate a pca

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
traj = orthF([1 2 3],1:1300,:);

medianCOn = 1000;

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
    plot3(traj(1,medianCOn,ii), traj(2,medianCOn,ii),traj(3,medianCOn,ii),'m.', 'markersize', 30);
    % plot RT 
%     plot3(traj(1,medianRT,ii), traj(2,medianRT,ii),traj(3,medianRT,ii),'c.', 'markersize', 50);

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


view([-28 -17])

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
