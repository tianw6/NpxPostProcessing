%%

firingRatesAverage = [];
firingRates = [];
n_trials = length(eventStruct);
pre= -1;
preV = abs(pre);
post = 4-0.001;
align = 'StartDelay'
figure;
fg = 1;

[~,iV] = sort(channelId);
cluIdv = cluId(iV);

for ii = [194]

    cnt = 1;
    for jj = 1:length(cluIdv)
        fprintf('.');

        id = cluIdv(jj);
        spikeTime = allSpikeTime(allSpikeClu == id);
        switch (align)
            case 'GrabObject'
                alignment = eventStruct(ii).TrialEventTimes.GrabObject./nidqSR;
                align2 = eventStruct(ii).TrialEventTimes.EndDelay./nidqSR;
                RT = align2-alignment;
            case 'GiveReward'
                alignment = eventStruct(ii).TrialEventTimes.GiveReward./nidqSR;
                align2 = eventStruct(ii).TrialEventTimes.EndDelay./nidqSR;
                RT = align2-alignment;
            case 'EndDelay'
                alignment = eventStruct(ii).TrialEventTimes.EndDelay./nidqSR;
                align2 = eventStruct(ii).TrialEventTimes.GiveReward./nidqSR;
                RT = abs(align2-alignment);
            case 'StartDelay'
                alignment = eventStruct(ii).TrialEventTimes.StartDelay./nidqSR;
                align2 = eventStruct(ii).TrialEventTimes.EndDelay./nidqSR;
                RT = abs(align2-alignment);
        end
        saveRT = [saveRT ; RT];
        delayV = eventStruct(ii).TrialEventTimes.EndDelay - eventStruct(ii).TrialEventTimes.StartDelay;
        giveReward = eventStruct(ii).TrialEventTimes.GiveReward - eventStruct(ii).TrialEventTimes.StartDelay;
        currIdx = spikeTime       > alignment-preV & spikeTime < alignment+post;
        if ~isempty(spikeTime(currIdx))
            hold on;
            
            xV = ceil(1000.*(spikeTime(currIdx)-alignment));
            line([xV xV]',repmat([0 0.8]+cnt, length(xV), 1)','color',[0.8 0.4 0]);
            cnt = cnt + 1;
        end

    end
    
    E(1) = xline(0);
    E(2) = xline(1000*delayV./nidqSR);
    E(3) = xline(1000*giveReward./nidqSR);
    fg = fg + 1;
    axis tight;
    set(gca,'tickdir','out')
    
    g = gca;
    set(g,'ytick',[10:10:cnt]);
    for m=1:3
        E(m).LineWidth=2;
        E(m).LineStyle = '--';
    end
   
end