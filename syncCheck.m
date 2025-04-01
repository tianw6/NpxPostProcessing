%% read sync pulse in imec
clear all;close all;clc

addpath(genpath('./spikes/'))
myKsDir = 'D:\neuropixelData\TIBERIUS_COLGRID_DLPFCPMD_20240627_g0\TIBERIUS_COLGRID_DLPFCPMD_20240627_g0_imec0';

nChansInFile = 385;
syncChanIndex = 385;
syncDat = double(extractSyncChannel(myKsDir, nChansInFile, syncChanIndex));

sp = 30000/12;

t1 = (1:length(syncDat))./sp;

%% read sync pulse in nidq

addpath('./SpikeGLX_Datafile_Tools/MATLAB/');

[meta, anaArray, ~] = DemoReadSGLXData('A');

% plot(anaArray(1,:));
syncNidq = (anaArray(2,:));


%%
nisp = 20000;
t2 = (1:length(syncNidq))./nisp;


% clean the analog data
temp = max(syncNidq, 1);
temp = min(temp, 2.5);

noise = (temp < 2.5 & temp > 1);
temp(noise) = 1;
%% 

MIrise = diff(syncDat) > 1;
NIrise = diff(temp) > 1;


sum(MIrise)
sum(NIrise)
%% 



MItime = t1(MIrise);
NItime = t2(NIrise);



% %% 
% 
% plot(syncNidq(66840000-nisp*10:66840000+nisp*10), 'b.')
% hold on
% plot(NIrise(66840000-nisp*10:66840000+nisp*10), 'k.')
% 
% 
% %% 
% 
% minSync = min(length(MItime), length(NItime));
% MItime = MItime(1:minSync);
% NItime = NItime(1:minSync);
%% process NItime

% temp = [];
cnt = 1;



diffTime = MItime - NItime;

figure; 
plot(diffTime*1000)
ylabel('ms')
title('MI-NI')

%% refer NItime to MItime (with y intercept)

X = [ones(length(diffTime),1), (0:length(NItime) - 1)'];
y = diffTime';
b = regress(y, X)


realNItime = double(NItime.*(1+b(2)) + b(1));

plot((realNItime - MItime).*1000);
ylabel('ms')
title('NItime - MItime')
%% refer NItime to MItime (no y intercept)
% b = (diffTime) / (0:length(NItime) - 1)
% 
% realNItime = double(NItime.*(1+b));
% 
% plot((realNItime - MItime).*1000);
% ylabel('ms')
% title('NItime - MItime')
%% 

figure; hold on

totalTime = 1;
baseTime = 1000;
nS1 = baseTime*sp + [1:sp*totalTime];
nS2 = baseTime*nisp + [1:nisp*totalTime];

plot(1000*(t1(nS1)-baseTime), syncDat(nS1),'r-')

plot(1000*(t2(nS2)-baseTime), temp(nS2),'g-')







%% check with datalogger

load('./eventStorage/20240627/TFeventStruct.mat');
correctness = [TFeventStruct.correctness];
TFeventStruct = TFeventStruct(correctness== 0 | correctness == 1);
events = [TFeventStruct.TrialEventTimes];

plot(temp(events(2).TrialStart: events(2).TrialEnd))



%% 
pBox = (anaArray(1,:));

plot(pBox(events(2).TrialStart: events(2).TrialEnd))


save('NpixPBox.mat', 'pBox')
