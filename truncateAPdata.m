% created by Tian on Aug.7th, 2023. Only choose a segment of ap.bin data
clear all;close all;clc
addpath(genpath('./utils/neuropixel-utils/'));



dataDir = '~/HDD1/NPixExps/TIBERIUS_CHKDLAY_DLPFCPMD_20240910_g0/TIBERIUS_CHKDLAY_DLPFCPMD_20240910_g0_imec1/';
filename = 'TIBERIUS_CHKDLAY_DLPFCPMD_20240910_g0_t0.imec1.ap.bin';


channelMapFile = 'neuropixPhase3B2_kilosortChanMap.mat';

imec = Neuropixel.ImecDataset(dataDir, 'channelMap', channelMapFile);

% read meta
meta = imec.readAPMeta();

%% read specific time window (out of memory)

% timeWindow = [0 imec.nSamplesAP/imec.fsAP-200];
% 
% a = imec.readAP_timeWindow(timeWindow);


idxWindow = [1: imec.nSamplesAP - imec.fsAP*200];
data_partial = imec.readAP_idx(idxWindow);
%% excising time windows

timeShifts = Neuropixel.TimeShiftSpec.buildToExciseGaps(1, imec.nSamplesAP - imec.fsAP*200);


%% output file
outPath = '~/HDD1/NPixExps/TIBERIUS_CHKDLAY_DLPFCPMD_20240910_g0/TIBERIUS_CHKDLAY_DLPFCPMD_20240910_g0_imec1/';
imecOut = imec.saveTransformedDataset(outPath, 'timeShiftsAP', timeShifts, 'writeAP', true,'stem', 'truncatedV');