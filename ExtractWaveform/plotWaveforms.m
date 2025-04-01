% run this code after genWaveform.m 
% clear
% 
load('~/Desktop/metrics0425.mat')
template = metrics.template_waveform;
template_ch = metrics.template_waveform_ch;
template_cen = metrics.template_centroid;

template_cen(:,1) = template_cen(:,1) + randi([-3,3], size(template_cen,1),1);

template_amp = metrics.template_amplitude;

thresh = template_amp > 1.5e4;
template = template(thresh,:);
template_ch = template_ch(thresh);
template_cen = template_cen(thresh,:);


normTemp = normalize(template, 2);
 

spikeMax = max(normTemp,[],2);
spikeMin = min(normTemp,[],2);

positiveUnits = abs(spikeMax) > abs(spikeMin);
negativeUnits = abs(spikeMax) <= abs(spikeMin);



%%
% leftCol = mod(template_ch, 2) == 1;
% rightCol = mod(template_ch, 2) == 0;
% 
% leftNeg = find(leftCol & negativeUnits);
% leftPos = find(leftCol & positiveUnits);
% rightNeg = find(rightCol & negativeUnits);
% rightPos = find(rightCol & positiveUnits);
% 
% 
% 
% figure; hold on
% 
% for ii = 1:length(leftNeg)
%     plot(normTemp(leftNeg(ii,:),:) + (leftNeg(ii,:) + 1).*100, 'r')
% end
% 
% for ii = 1:length(rightNeg)
%     plot(80:140, normTemp(rightNeg(ii,:),:) + (rightNeg(ii,:)).*100, 'r')
% end
% 
% for ii = 1:length(leftPos)
%     plot(normTemp(leftPos(ii,:),:) + (leftPos(ii,:) + 1).*100, 'b')
% end
% 
% for ii = 1:length(rightPos)
%     plot(80:140, normTemp(rightPos(ii,:),:) + (rightPos(ii,:)).*100, 'b')
% end


%% 

% 
% leftCol = find(mod(template_ch, 2) == 1);
% rightCol = find(mod(template_ch, 2) == 0);
% 
% leftOff = double((template_ch(leftCol)+1).*10);
% rightOff = double(template_ch(rightCol).*10);
% 
% leftUnits = normTemp(leftCol,:);
% rightUnits = normTemp(rightCol,:);
% 
% 
% xscale = 0.1;
% waveformHeight = 200;
% waveformYSpace = 10;
% 
% figure('Position', [1000,1000,800,2000]); hold on
% for ii = 1:length(leftCol)
%     plot(xscale.*(0:60)+randi([-10,10], 1,1), waveformHeight.*leftUnits(ii,:) + waveformYSpace.*leftOff(ii))
% end
% 
% for ii = 1:length(rightCol)
%     plot(xscale.*(80:140)+randi([-10,10], 1,1), waveformHeight.*rightUnits(ii,:) + waveformYSpace.*rightOff(ii))
% end

%% 


xscale = 0.015;
waveformHeight = 150;
waveformYSpace = 150;

leftCol = mod(template_ch, 2) == 1;
waveformOff = double(template_ch);
waveformOff(leftCol) = template_ch(leftCol)+1;

figure('Position', [1000,1000,400,1000]); hold on
% figure; hold on
for ii = 1:length(leftCol)
    if (negativeUnits(ii) == 1)
        plot(xscale.*(1:size(normTemp,2))+(rand-0.5).*10, waveformHeight.*normTemp(ii,:) + waveformYSpace.*waveformOff(ii), 'r')
    else
        plot(xscale.*(1:size(normTemp,2))+(rand-0.5).*10, waveformHeight.*normTemp(ii,:) + waveformYSpace.*waveformOff(ii), 'b')
    end
        
end

ylim([-1000, 6e4])
yticks([linspace(0,max(yticks),3)])
yticklabels({'0','1920','3840'})
set(gca, 'XTickLabel', {[]}, 'tickDir', 'out')


% print('-painters', '-depsc', '~/Desktop/0425waveforms.eps', '-r300')

%% 

xscale = 0.5;
waveformXSpace = 5;
waveformHeight = 200;
waveformYSpace = 10;

figure('Position', [1000,1000,800,2000]); hold on
for ii = 1:size(normTemp,1)
    if (negativeUnits(ii) == 1)
        plot(template_cen(ii,1).*waveformXSpace + xscale.*(0:60), waveformHeight.*normTemp(ii,:) + waveformYSpace.*template_cen(ii,2), 'r')
    else
        plot(template_cen(ii,1).*waveformXSpace + xscale.*(0:60), waveformHeight.*normTemp(ii,:) + waveformYSpace.*template_cen(ii,2), 'b')
    end
end





%% plot wavefroms sacled by amplitude

template = metrics.template_waveform;
template_ch = metrics.template_waveform_ch;
template_cen = metrics.template_centroid;

template_cen(:,1) = template_cen(:,1) + randi([-3,3], size(template_cen,1),1);
template_amp = metrics.template_amplitude;

waveAmp = max(template, [], 2) - min(template, [],2);
waveAmpFactor = double(waveAmp ./ median(waveAmp));


thresh = template_amp > 1.5e4;
template = template(thresh,:);
template_ch = template_ch(thresh);
template_cen = template_cen(thresh,:);

waveAmpFactor = waveAmpFactor(thresh);
waveAmpFactor(waveAmpFactor > 3) = 3;


normTemp = normalize(template, 2);


spikeMax = max(normTemp,[],2);
spikeMin = min(normTemp,[],2);

positiveUnits = abs(spikeMax) > abs(spikeMin);
negativeUnits = abs(spikeMax) <= abs(spikeMin);


xscale = 0.04;
waveformHeight = 100;
waveformYSpace = 150;

leftCol = mod(template_ch, 2) == 1;
waveformOff = double(template_ch);
waveformOff(leftCol) = template_ch(leftCol)+1;

figure('Position', [1000,1000,800,2000]); hold on
% figure; hold on
for ii = 1:length(leftCol)
    if (negativeUnits(ii) == 1)
        plot(xscale.*(1:size(normTemp,2))+randi([-10,10], 1,1), waveAmpFactor(ii).*waveformHeight.*normTemp(ii,:) + waveformYSpace.*waveformOff(ii), 'r')
    else
        plot(xscale.*(1:size(normTemp,2))+randi([-10,10], 1,1) + 20, waveAmpFactor(ii).*waveformHeight.*normTemp(ii,:) + waveformYSpace.*waveformOff(ii), 'b')
    end
        
end


%% 
template_loc = waveformOff./100;

waveforms = struct;
waveforms.template = template;
waveforms.template_ch = template_ch;
waveforms.template_amp = template_amp;
waveforms.template_loc = template_loc;