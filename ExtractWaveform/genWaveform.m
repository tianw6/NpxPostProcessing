% Created by Tian on 05/11/2023
% read data from kilosort & phy, plot waveform templates 
% and raw waveforms.
% Required package: neuropixel-util developed by Daniel O'Shea

clear; close all; clc

% location of neuropixel raw data. Make sure the kilosort output is also
% there
% myKsDir1 = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_imec0/';
% filename = '4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_t0.imec0.ap.bin';

myKsDir1 = '/media/chandramoulichandrasekaran/TianSSD/testNeuropixel/TIBERIUS_DLPFC_COLGRID_0613_TFD_bottombank_2_g0/TIBERIUS_DLPFC_COLGRID_0613_TFD_bottombank_2_g0_imec0';
filename = 'TIBERIUS_DLPFC_COLGRID_0613_TFD_bottombank_2_g0_imec0.ap.bin';

% add path to Dan's package
addpath('~/Documents/neuropixel-utils');

channelMapFile = 'neuropixPhase3A_kilosortChanMap.mat';

imec = Neuropixel.ImecDataset(myKsDir1, 'channelMap', channelMapFile);

ks = Neuropixel.KilosortDataset(myKsDir1, 'channelMap', channelMapFile);
ks.load();

metrics = ks.computeMetrics();

% plot all templete waveforms: what is plotted here are templates
figure('Position', [1000,1000,1000,2000]); hold on
metrics.plotClusterWaveformAtCentroid()

% print('-painters', '-depsc', '~/Desktop/waveformsAll.eps', '-r300')

%% extract raw waveforms
% all of the channel id here has base of 1, while channel id in phy has
% base of 0

% load a cluster info
myKsDir = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/';
clusterInfo = tdfread([myKsDir 'cluster_info.tsv']);

id = 10;
clusterId = clusterInfo.cluster_id(id);
% plot all spikes
% n_spikes = clusterInfo.n_spikes(id);
% plot 50 spikes
n_spikes = 100;

% plot best channel waveforms
best_n_channels = 1;
snippetSet = ks.getWaveformsFromRawData('cluster_ids', clusterId, ...
    'num_waveforms', n_spikes, 'best_n_channels', best_n_channels, 'car', true);


figure; hold on
plot(squeeze(snippetSet.data), 'color', [1,1,1].*0.7)
plot(mean(squeeze(snippetSet.data),2), 'r')
title(['clusterId ' num2str(clusterId) ' channelId ' num2str(clusterInfo.ch(id))])

%% plot density view and spikes for 10 channels with highest amplitude

n_spikes = 100;
snippetSet1 = ks.getWaveformsFromRawData('cluster_ids', clusterId, ...
    'num_waveforms', n_spikes, 'best_n_channels', 10, 'car', true);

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

yticks([1:10]);
yticklabels(cha);
xlabel('time (samples)'); 
ylabel('channel number'); 
colormap(jet);
