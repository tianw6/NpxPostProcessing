% created by Tian on Jan 2nd 2025
% store modulated units waveforms for all recording sessions

load('/home/chandlab/Documents/NpxPostProcessing/ExtractWaveform/dataInfoT.mat');

for im = 1:length(dataInfo)

    date = dataInfo(im).date;
    area = dataInfo(im).area;
    % load a cluster info
    myKsDir = dataInfo(im).imecPath
    
    clusterInfo = tdfread([dataInfo(im).kilosortPath '/cluster_info.tsv']);
    
    % add path to Dan's package
    addpath(genpath('/home/chandlab/Documents/NpxPostProcessing/utils/neuropixel-utils/'));
    
    if (strcmp(dataInfo(im).channelMap, '3B1') == 1)
        imec = Neuropixel.ImecDataset(myKsDir, 'channelMap', 'phase3b1');
        ks = Neuropixel.KilosortDataset(dataInfo(im).kilosortPath, 'channelMap', 'phase3b1', 'imecDataset', imec);
        
    elseif (strcmp(dataInfo(im).channelMap, '3B2') == 1)    
        imec = Neuropixel.ImecDataset(myKsDir, 'channelMap', 'phase3b2');
        ks = Neuropixel.KilosortDataset(dataInfo(im).kilosortPath, 'channelMap', 'phase3b2', 'imecDataset', imec);
    end
    
    
    ks.load();
    
    
    metrics = ks.computeMetrics();
    
    
    %%
    % % plot all templete waveforms: what is plotted here are templates
    % figure('Position', [1000,1000,1000,2000]); hold on
    % metrics.plotClusterWaveformAtCentroid('waveformScale', 5, 'z_scored', true, 'posNeg', true, 'waveformHeight', 20)
    
    %% select units
    
    % time snip of the waveform
    timeSnip = [-20 41];
    spike_num = 1000;
    
    
    % waveformUnits = load('../waveformUnits').waveformUnits;
    % units = waveformUnits(2).cluId;
    % 
    units = dataInfo(im).cluId;
    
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
    
    
    %% plot units stored in goodUnits structure
    
    % for iii = 1:length(goodUnits)
    %     figure; hold on
    %     waveforms = goodUnits(iii).waveforms;
    % 
    %     % s = randsample(1:size(waveforms,2), 100);
    %     % aa = goodUnits(iii).waveforms(:,s);
    %     % plot(aa, 'color', [1,1,1].*0.7)
    %     % plot(mean(aa,2), 'r')
    % 
    % 
    %     aa = goodUnits(iii).waveforms;
    %     meanAA = mean(aa,2);
    %     plot(meanAA./max(meanAA), 'r')
    %     bb = goodUnits(iii).cluster_waveforms;
    %     meanBB = bb(:,1);
    %     plot(meanBB./max(meanBB), 'k') 
    % 
    %     pause()
    %     close
    % 
    % end
    
    
    %% save the data 
    
    save(['/media/chandlab/TianSSD/TiberiusNpix/waveforms/' date '_' area 'waveforms.mat'], 'goodUnits', '-v7.3', '-nocompression');
    
    fprintf('date: %s_%s finished; NumUnits: %d\n', date, area, length(goodUnits))


end