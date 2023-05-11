clear; close all; clc

myKsDir1 = '/home/chandramoulichandrasekaran/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0/4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_imec0/';
filename = '4_25_TibsNeuropixelTest_Bottom_CFD2_noEyeTrack_g0_t0.imec0.ap.bin';
a = [myKsDir1 filename];
addpath('~/Documents/neuropixel-utils');

channelMapFile = 'neuropixPhase3A_kilosortChanMap.mat';

imec = Neuropixel.ImecDataset(myKsDir1, 'channelMap', channelMapFile);

ks = Neuropixel.KilosortDataset(myKsDir1, 'channelMap', channelMapFile);
ks.load();

metrics = ks.computeMetrics();

figure('Position', [1000,1000,1000,2000]); hold on
metrics.plotClusterWaveformAtCentroid()
% print('-painters', '-depsc', './waveformsAll.pdf', '-r300')