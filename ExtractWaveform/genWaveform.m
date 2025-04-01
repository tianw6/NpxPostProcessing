% Created by Tian on 05/11/2023
% read data from kilosort & phy, plot waveform templates 
% and raw waveforms.
% Required package: neuropixel-util developed by Daniel O'Shea

clear; close all; clc

% location of neuropixel raw data. Make sure the kilosort output is also
% there
% myKsDir1 = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_imec0/';
% filename = '4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_t0.imec0.ap.bin';


% load a cluster info
% myKsDir1 = '/home/chandlab/HDD1/NPixExps/Tiberius_CHKDLAY_DLPFC_0328_bank1_g0/Tiberius_CHKDLAY_DLPFC_0328_bank1_g0_imec0/';

myKsDir1 = ('~/HDD1/NPixExps/TIBERIUS_DELGRSP_PMD_20240913_g0/TIBERIUS_DELGRSP_PMD_20240913_g0_imec0/');

clusterInfo = tdfread([myKsDir1 'cluster_info.tsv']);

% add path to Dan's package
addpath(genpath('/home/chandlab/Documents/NpxPostProcessing/utils/neuropixel-utils/'));

channelMapFile = 'neuropixPhase3B2_kilosortChanMap.mat';
channelMapFile = '~/Desktop/single_long_column.mat';

imec = Neuropixel.ImecDataset(myKsDir1, 'channelMap', 'phase3b2');

ks = Neuropixel.KilosortDataset(myKsDir1, 'channelMap', 'phase3b2');
ks.load();

metrics = ks.computeMetrics();


% plot all templete waveforms: what is plotted here are templates
figure('Position', [1000,1000,1000,2000]); hold on
metrics.plotClusterWaveformAtCentroid('waveformScale', 5, 'z_scored', true, 'posNeg', true, 'waveformHeight', 20)
%print('-painters', '-depsc', '~/Desktop/WaveformsAll20240913_bank0.eps', '-r300')


%% extract raw waveforms
% all of the channel id here has base of 1, while channel id in phy has
% base of 0

% load a cluster info
myKsDir = ('/home/chandlab/HDD1/NPixExps/TIBERIUS_DELGRSP_PMD_20240913_g0/TIBERIUS_DELGRSP_PMD_20240913_g0_imec0/kilosort4/');
clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);

id = 99;
% clusterId: 0 based; channelId: 0 based
clusterId = clusterInfo.cluster_id(id);
% plot all spikes
% n_spikes = clusterInfo.n_spikes(id);
% plot certain number of spikes
n_spikes = 250;

clusterId = 1;
% plot best channel waveforms
best_n_channels = 1;
snippetSet = ks.getWaveformsFromRawData('cluster_ids', clusterId, ...
    'num_waveforms', n_spikes, 'best_n_channels', best_n_channels, 'car', true);


figure; hold on
plot(squeeze(snippetSet.data), 'color', [1,1,1].*0.7)
plot(mean(squeeze(snippetSet.data),2), 'r')
title(['clusterId ' num2str(clusterId) ' channelId ' num2str(clusterInfo.ch(id))])

%% plot density view and spikes for 10 channels with highest amplitude
num_channels = 16;
n_spikes = 100;
snippetSet1 = ks.getWaveformsFromRawData('cluster_ids', clusterId, ...
    'num_waveforms', n_spikes, 'best_n_channels', num_channels, 'car', true);

% plot waveforms on each channel
figure;
snippetSet1.plotAtProbeLocations('alpha', 0.8);

mean10Ch = squeeze(mean(snippetSet1.data,3));

temp = snippetSet1.channel_ids_by_snippet(:,1);
[cha, ind] = sort(temp);
mean10Ch = mean10Ch(ind,:);

% density view
figure('Position', [1000,1000,800,400]);
imagesc(mean10Ch)

% density view on either linear channel
imagesc(mean10Ch(2:2:num_channels,:)) % odds
%imagesc(mean10Ch(1:2:num_channels-1,:)) % evens

yticks([1:num_channels]);
yticklabels(cha);
xlabel('time (samples)'); 
ylabel('channel number'); 
colormap(jet);
colorbar

%%

cluster_id = 108;
metrics.plotClusterImage(cluster_id, 'ymag', 10, 'xmag', 2)
