% similar manner as plotWaveform.m but use a different format of input
clear all; clc

addpath(genpath('~/Documents/NpxPostProcessing/utils/spikes/'))
addpath(genpath('~/Documents/NpxPostProcessing/utils/npy-matlab'))
baseDir = '~/HDD1/NPixExps/TIBERIUS_CHKDLAY_DLPFC_20240821_g0/TIBERIUS_CHKDLAY_DLPFC_20240821_g0_imec0/';

myKsDir = [baseDir 'kilosort4_top/'];


clusterInfo_t = tdfread([myKsDir 'cluster_info.tsv']);
depth_t = clusterInfo_t.depth;
load('~/Desktop/waveforms0821Top.mat');
waveform_t = double(Obj.waveform);

waveform_t = waveform_t(:,15:end-15);

%% bottom

myKsDir = [baseDir 'kilosort4/'];


clusterInfo_b = tdfread([myKsDir 'cluster_info.tsv']);
depth_b = clusterInfo_b.depth;
load('~/Desktop/template0821Bot.mat');
waveform_b = double(template);


%% combine waveforms

waveform = [waveform_b; waveform_t];
depth = [depth_b; depth_t];
%% normalize amplitude of each unit and identify positive and negative




normWaveform = normalize(waveform, 2);

[M, imax] = max(waveform, [], 2);
[m, imin] = min(waveform, [], 2);

negativeWaveform = abs(m) > abs(M);


xScale = 0.03;
yAmp = 20;

% plot(normWaveform(negativeWaveform,:)')
figure('Position', [100,2000,400,3000]); hold on
for ip = 1:size(waveform,1)

    xPos = (rand-0.5).*20 + (1:size(waveform,2)).*xScale;
    if negativeWaveform(ip) == 1
        plot(xPos, (normWaveform(ip,:).*yAmp + depth(ip)), 'r')

    else
        plot(xPos, normWaveform(ip,:).*yAmp + depth(ip), 'b')
    end
end

ylim([-100, 8000])
yticks([linspace(-100,max(yticks),3)])
yticklabels({'0','3840','7680'})
set(gca, 'XTickLabel', {[]}, 'tickDir', 'out')

% print('-painters', '-depsc', '~/Desktop/0821waveforms.eps', '-r300')
