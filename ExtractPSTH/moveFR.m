
sT = [allTrials.SaveTag]; %get savetags
histc(sT,[1:9])
pre= -0.8;
preV = abs(pre);
post = .8-0.001;
n = length(pre:0.001:post);

% define which savetag wanna plot
whichTrials = ismember(sT,[7 8 9]); %ismember(sT,[S

rLR = zeros(1,n);
rRR = zeros(1,n);
rLG = zeros(1,n);
rRG = zeros(1,n);



currTrials = allTrials(whichTrials);
spikeCnt = 1;

rFR_LR = [];
rFR_RR = [];
rFR_LG = [];
rFR_RG = [];


lrcnt = 1;
rrcnt = 1;
lgcnt = 1;
rgcnt = 1;


% define which channel and units (unitV = -1: plot psth of all units together)
chosenChannel= 8;
unitV = -1;

perf = [currTrials.performance];
RTv = [perf.RT];
[~,ixSort] = sort(RTv);
currTrials = currTrials(ixSort);


figure;
V = [];
for n=1:length(currTrials)
   % ;
   V = [V; currTrials(n).spikes.data(currTrials(n).spikes.channelId==chosenChannel & currTrials(n).spikes.unit==1,:)];
    if mod(n,100)==1
        plot(currTrials(n).spikes.data(currTrials(n).spikes.channelId==chosenChannel & currTrials(n).spikes.unit==0,:)','m-');
        hold on;
        plot(currTrials(n).spikes.data(currTrials(n).spikes.channelId==chosenChannel & currTrials(n).spikes.unit==1,:)','m-');
        hold on;
        plot(currTrials(n).spikes.data(currTrials(n).spikes.channelId==chosenChannel & currTrials(n).spikes.unit==2,:)','c-');
        
    end
end

%%
% figure;
% subplot(121);
% plot(V1(1:50:end,:)','color',[0.5 0 0 0.1]);
% hold on;
% plot(V2(1:50:end,:)','color',[0.0 0 0.4 0.1]);
% hold on;



%%

figure;
set(gcf,'units','normalized','position',[0.3887    0.0042    0.2227    0.9132]);
g = normpdf([-0.1:0.001:0.1],0,0.025);

for f=1:length(currTrials)
    if ~isempty(currTrials(f).spikes)
        
        D = currTrials(f).contBehavior.PhotoBox;
        cbTime = currTrials(f).contBehavior.t - currTrials(f).events.CheckerboardDrawnTime;
        pBoxOn = find(D(cbTime > 0) > 1,1,'first');
        
        c = currTrials(f).spikes.channelId;
        u = currTrials(f).spikes.unit;
        
        if unitV >= 0
            iV = c == chosenChannel & u == unitV;
        else
            iV = c == chosenChannel;
        end
        
        % align to movement onset
        currSpikes = [currTrials(f).spikes.xPCtimeStamp(iV) - (currTrials(f).events.CheckerboardDrawnTime+pBoxOn + currTrials(f).performance.RT)]./1000;
        % align to checkerboard onset
%         currSpikes = [currTrials(f).spikes.xPCtimeStamp(iV) - (currTrials(f).events.CheckerboardDrawnTime+pBoxOn )]./1000;
        % align to target onset
%          currSpikes = [currTrials(f).spikes.xPCtimeStamp(iV) - (currTrials(f).events.TargetsDrawnTime )]./1000;
        
        RT = currTrials(f).performance.RT;     
        delay = currTrials(f).events.CheckerboardDrawnTime - currTrials(f).events.TargetsDrawnTime;
        
        
        currIdx = currSpikes > pre & currSpikes < post;
        if ~isempty(currSpikes(currIdx))
            if strcmp(currTrials(f).performance.ChosenSide,'left')==1 && strcmp(currTrials(f).performance.ChosenColor,'red')==1
                
                subplot(5,1,2);
                plot(currSpikes(currIdx),lrcnt,'.','color',[.8 0 0]);
               
                hold on;
                plot(RT./1000,lrcnt,'kd');
               
                
                rLR(lrcnt,floor(1000*currSpikes(currIdx))+preV*1000) = 1;
                rFR_LR(lrcnt,:) = conv(rLR(lrcnt,:),g,'same');
                lrcnt = lrcnt + 1;
                
            end
            
            if strcmp(currTrials(f).performance.ChosenSide,'right')==1 && strcmp(currTrials(f).performance.ChosenColor,'red')==1
                subplot(5,1,3);
                plot(currSpikes(currIdx),rrcnt,'.','color',[.4 0 0]);
                hold on
                plot(RT./1000,rrcnt,'kd');
                
                rRR(rrcnt,floor(1000*currSpikes(currIdx))+preV*1000) = 1;
                rFR_RR(rrcnt,:) = conv(rRR(rrcnt,:),g,'same');
                rrcnt = rrcnt + 1;
                
            end
            
            
             if strcmp(currTrials(f).performance.ChosenSide,'left')==1 && strcmp(currTrials(f).performance.ChosenColor,'green')==1
                
                subplot(5,1,4);
                plot(currSpikes(currIdx),lgcnt,'.','color',[0 0.8 0]);
                hold on;
                plot(RT./1000,lgcnt,'kd');
                
                rLG(lgcnt,floor(1000*currSpikes(currIdx))+preV*1000) = 1;
                rFR_LG(lgcnt,:) = conv(rLG(lgcnt,:),g,'same');
                lgcnt = lgcnt + 1;
                
            end
            
            if strcmp(currTrials(f).performance.ChosenSide,'right')==1 && strcmp(currTrials(f).performance.ChosenColor,'green')==1
                subplot(5,1,5);
                plot(currSpikes(currIdx),rgcnt,'.','color',[0 0.4 0]);
                hold on
                plot(RT./1000,rgcnt,'kd');
                
                rRG(rgcnt,floor(1000*currSpikes(currIdx))+preV*1000) = 1;
                rFR_RG(rgcnt,:) = conv(rRG(rgcnt,:),g,'same');
                rgcnt = rgcnt + 1;
                
            end
        else
        
        end
        
        hold on;
    else
        
    end
    RTall(f) = RT;
end

for n=1:5
    subplot(5,1,n);
    xlim([pre post]);
end


subplot(5,1,1);
t = [pre:0.001:post];
plot(t,nanmean(rFR_RR),'--','color',[0.4 0 0.2])
hold on
plot(t,nanmean(rFR_LR),'-','color',[ 0.8 0 0]);
hold on

plot(t,nanmean(rFR_RG),'--','color',[0 0.4 0.2])
hold on
plot(t,nanmean(rFR_LG),'-','color',[ 0.0 0.8 0]);
hold on

line([0 0],get(gca,'ylim'),'color','k','linestyle','--');
hold on;
% line([0 0] + median(RTall)./1000,get(gca,'ylim'),'color','k','linestyle','--');
hold on;



%%

