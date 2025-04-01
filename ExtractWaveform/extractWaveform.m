% created by Tian on Nov. 7th, 2023
% store 500 waveforms 

clear; close all; clc

% load a cluster info
myKsDir = '~/HDD1/NPixExps/VINNIE_COLGRID_DLPFC_NPIX45_08182023_g0/VINNIE_COLGRID_DLPFC_NPIX45_08182023_g0_imec0/';
% myKsDir1 = '~/HDD1/NPixExps/Tiberius_CHKDLAY_DLPFC_0328_bank0_1_g0/Tiberius_CHKDLAY_DLPFC_0328_bank0_1_g0_imec0';

clusterInfo = tdfread([myKsDir '/kilosort4/cluster_info.tsv']);

% add path to Dan's package
addpath(genpath('/home/chandlab/Documents/NpxPostProcessing/utils/neuropixel-utils/'));

channelMapFile = 'neuropixPhase3B2_kilosortChanMap.mat';

imec = Neuropixel.ImecDataset(myKsDir, 'channelMap', 'phase3b2');

ks = Neuropixel.KilosortDataset([myKsDir 'kilosort4/'], 'channelMap', 'phase3b2', 'imecDataset', imec);
ks.load();


metrics = ks.computeMetrics();

%%
% % plot all templete waveforms: what is plotted here are templates
% figure('Position', [1000,1000,1000,2000]); hold on
% metrics.plotClusterWaveformAtCentroid('waveformScale', 5, 'z_scored', true, 'posNeg', true, 'waveformHeight', 20)

%% select units

% time snip of the waveform
timeSnip = [-20 41];
spike_num = 2000;

% waveformUnits = load('../waveformUnits').waveformUnits;
% units = waveformUnits(2).cluId;
% 
units = [4 7 10 11 15 25 42 43 45 47 48 52 53 56 58 59 62 66 73 79 ...
	96 109 126 127 149 151 162 169 170 175 182 192 202 213 216 224 233 239 240 242 ...
	249 258 272 276 331 334 338 362 378 381 389 391 396 400 404 405 415 416 417 424 ...
	430 431 441 448 455 465 490 503 505 514 523 531 538 539 547 554 560 566 571 572 ...
	578 581 583 591 595 596 601 605 611 615 618 621 623 625 629 630 638 641 642 643 ...
	644 645 646 649 653 672 676 678 679 692 694 701];

% if wannt to save every good unit instead of modulated units: 
% manualChannels = clusterInfo.ch;
% manualLabels = clusterInfo.group;
% manualClusterId = clusterInfo.cluster_id;
% goodIds = [];
% for i = 1:size(manualLabels,1)
%     if manualLabels(i,1:4) == 'good'
%         goodIds = [goodIds, i];
%     end
% end
% 
% channelId = manualChannels(goodIds);
% units = manualClusterId(goodIds);


goodUnits = struct;
 
% start parallel for loop

tic
parfor id = 1:length(units)
    
    cluId = units(id);
    cluIdx =find(clusterInfo.cluster_id == cluId);
    
        % store cluster id
        goodUnits(id).cluId = cluId;
        
        % store firing rates
        goodUnits(id).fr = clusterInfo.fr(cluIdx);
        
        % store depth 
        goodUnits(id).depth = clusterInfo.depth(cluIdx);
        

        % store waveform & n_spikes
        if clusterInfo.n_spikes(cluIdx) < spike_num
            n_spikes = clusterInfo.n_spikes(cluIdx)
        else
            n_spikes = spike_num;
        end
        % n_spikes = clusterInfo.n_spikes(cluIdx);


        % plot best 1 channel waveforms
        best_n_channels = 1;
        snippetSet = ks.getWaveformsFromRawData('cluster_ids', cluId, ...
            'num_waveforms', n_spikes, 'best_n_channels', best_n_channels, 'car', true, 'window', timeSnip);

        goodUnits(id).waveforms = squeeze(snippetSet.data); 
        goodUnits(id).waveformTimeRelative = timeSnip;
        
        % cluster waveform given by Dan's code
        goodUnits(id).cluster_waveforms = squeeze(metrics.cluster_waveform(cluIdx,:,:));
        goodUnits(id).cluster_waveforms_time_relative = metrics.templateTimeRelative;

        % % plot best 1 channel waveforms
        % figure; hold on
        % plot(squeeze(snippetSet.data), 'color', [1,1,1].*0.7)
        % plot(mean(squeeze(snippetSet.data),2), 'r')
        % title(['clusterId ' num2str(cluId) ' channelId ' num2str(clusterInfo.ch(cluIdx)) ...
        %     ' Amp: ' num2str(clusterInfo.Amplitude(cluIdx)) ' KSlabel: ' clusterInfo.KSLabel(cluIdx,:)])
        % 
        % pause()
        % close      
        
        % store some meta data
        goodUnits(id).st = ks.spike_times(ks.spike_clusters == cluId);
        goodUnits(id).Amplitude = clusterInfo.Amplitude(cluIdx);
        goodUnits(id).amp = clusterInfo.amp(cluIdx);
        goodUnits(id).channelId = clusterInfo.ch(cluIdx);
        goodUnits(id).depth = clusterInfo.depth(cluIdx);
        goodUnits(id).n_spikes = clusterInfo.n_spikes(cluIdx);
                        

    
end

toc
% save(['~/Desktop/Waveforms20230621.mat'], 'goodUnits', '-v7.3', '-nocompression');


%% plot units stored in goodUnits structure

for iii = 1:length(goodUnits)
    figure; hold on
    waveforms = goodUnits(iii).waveforms;
    
    % s = randsample(1:size(waveforms,2), 100);
    % aa = goodUnits(iii).waveforms(:,s);
    % plot(aa, 'color', [1,1,1].*0.7)
    % plot(mean(aa,2), 'r')


    aa = goodUnits(iii).waveforms;
    meanAA = mean(aa,2);
    plot(meanAA./max(meanAA), 'r')
    bb = goodUnits(iii).cluster_waveforms;
    meanBB = bb(:,1);
    plot(meanBB./max(meanBB), 'k') 

    pause()
    close

end







%% plot density view and spikes for 10 channels with highest amplitude

% id = 10;
% % clusterId: 0 based; channelId: 0 based
% clusterId = clusterInfo.cluster_id(id);
% 
% 
% n_spikes = 100;
% snippetSet1 = ks.getWaveformsFromRawData('cluster_ids', clusterId, ...
%     'num_waveforms', n_spikes, 'best_n_channels', 10, 'car', true);
% 
% % plot waveforms on each channel
% figure;
% snippetSet1.plotAtProbeLocations('alpha', 0.8);
% 
% mean10Ch = squeeze(mean(snippetSet1.data,3));
% 
% temp = snippetSet1.channel_ids_by_snippet(:,1);
% [cha, ind] = sort(temp);
% mean10Ch = mean10Ch(ind,:);
% 
% % density view
% figure('Position', [1000,1000,800,400]);
% imagesc(mean10Ch)
% 
% yticks([1:10]);
% yticklabels(cha);
% xlabel('time (samples)'); 
% ylabel('channel number'); 
% colormap(jet);
