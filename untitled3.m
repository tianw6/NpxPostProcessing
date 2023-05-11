
%% load tsv files (meta data)
myKsDir = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/';

clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);
%% load npy files 

aa = readNPY([myKsDir '_phy_spikes_subset.waveforms.npy']);

bb = readNPY([myKsDir '_phy_spikes_subset.channels.npy']);
cc = readNPY([myKsDir '_phy_spikes_subset.spikes.npy']);


%% 

[a, ia, ic] = unique(bb, 'rows');

% 
cluster = 1;
idx = [];
for ii = 1:size(bb,1)
    if (bb(ii,:) == a(cluster,:))
        idx = [idx, ii];
    end
end

%% 

clu1 = squeeze(aa(idx,:,1));



figure; hold on

plot(mean(clu1,1));
title(['channel ' num2str(a(cluster,1))])

%% extract all waveforms


wf = struct;

for ii = 1:size(a, 1)
    idx = [];
    for jj = 1:size(bb,1)
        if (bb(jj,:) == a(ii,:))
            idx = [idx, jj];
        end
    end
    clu1 = squeeze(aa(idx,:,1));
    
    wf(ii).waveform = clu1;
    wf(ii).meanWF = mean(clu1,1);
    wf(ii).channel = a(ii,1);
    wf(ii).amp = sum(abs(mean(clu1,1)));
    wf(ii).spikeNum = size(clu1,1);
end

%% filtered waveform: all spikes above a threshold

% threshold = 200;
% filteredWF = struct;
% cnt = 1;
% for ii = 1:length(wf)
%     temp = wf(ii).waveform;
%     if (size(temp,1) > threshold)
%         filteredWF(cnt).wf = temp;
%         filteredWF(cnt).channel = wf(ii).channel;
%         cnt = cnt + 1;
%     end
% end

%% filtered waveform: all spikes above a threshold (some has low spike counts)


% for ii = 1:length(wf)
%     temp = sum(abs(wf(ii).meanWF));
% 
% end
% 
% sortAmp = sort([wf.amp], 'descend');
% 
% threshold = sortAmp(100);
% filteredWF = struct;
% cnt = 1;
% for ii = 1:length(wf)
%     temp = wf(ii).amp;
%     if (temp > threshold)
%         filteredWF(cnt).meanWF = wf(ii).meanWF;
%         filteredWF(cnt).waveform = wf(ii).waveform;
%         filteredWF(cnt).amp = wf(ii).amp;
%         filteredWF(cnt).channel = wf(ii).channel;
%         cnt = cnt + 1;
%     end
% end


%% 
filteredWF = struct;
sortAmp = sort([wf.amp], 'descend');
ampThres = sortAmp(300);

spikeNumThres = 200;

validIdx = ([wf.amp] > ampThres) & ([wf.spikeNum] > spikeNumThres);
filteredWF = wf(validIdx);

%% plot the channel map and waveforms 

x2 = linspace(5,20,40);
x4 = linspace(22,37,40);
x1 = linspace(38,53,40);
x3 = linspace(54,69,40);

factor = 1;
figure('Position', [1000,1000,600,2000]); hold on
for ii = 1:length(filteredWF)
    channel = filteredWF(ii).channel;
    yPos = factor.*double(floor(channel / 2).*20 + 20);
    xPos = mod(channel,4);
    if xPos == 0
        plot(x1, filteredWF(ii).meanWF(26:65)./10 + yPos);
    elseif xPos == 1
        plot(x2, filteredWF(ii).meanWF(26:65)./10 + yPos);
    
    elseif xPos == 2
        plot(x3, filteredWF(ii).meanWF(26:65)./10 + yPos);
    
    elseif xPos == 3
        plot(x4, filteredWF(ii).meanWF(26:65)./10 + yPos);
    end
        

end

xcoords = sp.xcoords;
ycoords = sp.ycoords;
p = plot(xcoords, factor.*ycoords, '.', 'markersize', 12, 'color', 0.7.*[1,1,1])
ylim([-50,3500])
ylabel('y (um)')
xlabel('x (um)')
set(gca, 'tickdir', 'out')

% print('-painters', '-depsc', './waveforms.eps', '-r300')