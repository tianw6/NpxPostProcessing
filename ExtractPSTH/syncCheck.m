%% read sync pulse in imec
clear all;close all;clc

addpath(genpath('./spikes/'))
myKsDir = '~/HDD1/NPixExps/TIBERIUS_COLGRID_DLPFCPMD_20240718_g0/TIBERIUS_COLGRID_DLPFC_PMD_g0_imec0/';

nChansInFile = 385;
syncChanIndex = 385;
syncDat = double(extractSyncChannel(myKsDir, nChansInFile, syncChanIndex));

sp = 30000/12;

t1 = (1:length(syncDat))./sp;

%% read sync pulse in nidq

addpath('../utils/SpikeGLX_Datafile_Tools/MATLAB/');

[meta, anaArray, ~] = DemoReadSGLXData('A');

% plot(anaArray(1,:));
syncNidq = (anaArray(2,:));

nisp = 20000;
t2 = (1:length(syncNidq))./nisp;

%%
% clean the analog data
temp = max(syncNidq, 1);
temp = min(temp, 4.5);

noise = (temp < 4.5 & temp > 1);
temp(noise) = 0;
%% 

MIrise = diff(syncDat) > 1;
NIrise = diff(temp) > 2;


sum(MIrise)
sum(NIrise)
%% 

MItime = t1(MIrise);
NItime = t2(NIrise);

%% process NItime

% temp = [];
cnt = 1;



diffTime = MItime - NItime;

figure; 
plot(diffTime*1000)
ylabel('ms')
title('MI - NI')

%% 
% [b,~ ,r] = regress(NItime', MItime')

b = (NItime)'\diffTime'

realNItime = (1+b).*NItime;

plot((realNItime - MItime).*1000)
ylabel('ms')
title('realNItime - MItime')


%% 

figure; hold on

totalTime = 1;
baseTime = 1000;
nS1 = baseTime*sp + [1:sp*totalTime];
nS2 = baseTime*nisp + [1:nisp*totalTime];

plot(1000*(t1(nS1)-baseTime), syncDat(nS1),'r-')

plot(1000*(t2(nS2)-baseTime), temp(nS2),'g-')