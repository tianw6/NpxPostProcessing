% load a cluster info
dataInfo = load('dataInfoT.mat').dataInfo;

selectDate = '20240821';
temp = struct2table(dataInfo);
selectFolder = contains(temp.name, selectDate);
myKsDir = dataInfo(selectFolder).imecPath

% myKsDir = '~/HDD1/NPixExps/TIBERIUS_CHKDLAY_DLPFC_20240821_g0/TIBERIUS_CHKDLAY_DLPFC_20240821_g0_imec0/';

clusterInfo = tdfread([myKsDir '/kilosort4/cluster_info.tsv']);
% add path to Dan's package
addpath(genpath('/home/chandlab/Documents/NpxPostProcessing/utils/neuropixel-utils/'));

% channelMapFile = 'neuropixPhase3B2_kilosortChanMap.mat';
channelMapFile = [myKsDir 'single_long_column.mat'];

imec = Neuropixel.ImecDataset(myKsDir, 'channelMap', channelMapFile);

ks = Neuropixel.KilosortDataset([myKsDir 'kilosort4/'], 'channelMap', channelMapFile, 'imecDataset', imec);
ks.load();

metrics = ks.computeMetrics();

%% 
modUnits = dataInfo(selectFolder).cluId;
allCluId = clusterInfo.cluster_id;
waveform = double(metrics.cluster_waveform(:,:,1)); 

depth = clusterInfo.depth;
%% plot waveforms: modulated units are highlighted; 

% normalize waveforms
normWaveform = normalize(waveform, 2);

[M, imax] = max(waveform, [], 2);
[m, imin] = min(waveform, [], 2);

% find negative and positive waveforms
negativeWaveform = abs(m) > abs(M);

% specify width scale and height of waveforms 
xScale = 0.03;
yAmp = 10;

figure('Position', [100,2000,400,3000]); hold on
for ip = 1:size(waveform,1)

    xPos = (rand-0.5).*20 + (1:size(waveform,2)).*xScale;
    if negativeWaveform(ip) == 1

        if(ismember(allCluId(ip), modUnits) )
            plot(xPos, (normWaveform(ip,:).*yAmp + depth(ip)), 'Color',[0.9,0,0.7,0.9],'LineWidth',2)
        else
            plot(xPos, (normWaveform(ip,:).*yAmp + depth(ip)), 'Color',[0.9,0,0.7,0.3])
            
        end

    else

        if(ismember(allCluId(ip), modUnits) )
            plot(xPos, normWaveform(ip,:).*yAmp + depth(ip), 'color', 'b','LineWidth',2)
        else
            plot(xPos, normWaveform(ip,:).*yAmp + depth(ip), 'Color',[0,0,1,0.3])
        end

    end
end

% ylim([-100, 8000])
% yticks([linspace(-100,max(yticks),3)])
% yticklabels({'0','3840','7680'})
% set(gca, 'XTickLabel', {[]}, 'tickDir', 'out')

ylim([-100, 4000])
yticks([linspace(-100,max(yticks),3)])
yticklabels({'0','1920','3840'})
set(gca, 'XTickLabel', {[]}, 'tickDir', 'out')

% print('-painters', '-depsc', '~/Desktop/0613waveformsPMD.eps', '-r300')
