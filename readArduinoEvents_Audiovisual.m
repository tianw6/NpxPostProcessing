% created by Tian Wang on 06/13/2023
% read digital events (channel 8-15) and trial start (channel 0)
% and analong photobox data (channel 1)
clear all;close all;clc
addpath('./utils/SpikeGLX_Datafile_Tools/MATLAB/');
[meta, dataArray, digArray] = DemoReadSGLXData('D');


%% 

% binName = 'testDigitalInput0501_g0_t0.nidq.meta';
% path = './testDigitalInput0501_g0/';


%% test the event time as pin 9

% for ii = 1:8
%     hold on
%     plot(digArray(ii,:) + ii);
% end

syn = digArray(8,:);
% timePt: the time point of each char
timePt = [];
for ii = 1:length(syn)-1
    if syn(ii) == 0 & syn(ii + 1) == 1
        timePt = [timePt ii+1];
    end
end

% extract the char 
t = zeros(8, length(timePt));
t(1:7,:) = digArray(1:7, timePt);



% extract all events 
events = [];
for ii = 1:size(t,2)
    temp = t(8:-1:1,ii);
    str = sprintf('%d', temp');
    % print the time point where there is a character
%     if (strcmp(str, '00000000') ~= 1)
%         disp(str)
%         disp(ii)
%     end
    dec = bin2dec(str);
    events(ii) = dec;
%     events(ii) = char(dec);
end

events = char(events);


%% 1st way to read events (according to Chand's code)

% bug in the code: always double the first trial. It is a bug in events
% transferring always has 2 TRSTART at beginning of each
% task (same for cerebus events send )

% TrialEnd event time is not properly written

% unique trial ID is slightly diferent from datalogger
% round the datalogger to get the same 
asciiEvents = {'NEWPARS','INITTRL','SHOWVID','CLOSVID','INTERTR'};
EventNames =  {'GetNewParams','InitTrialTime','ShowVideo','CloseVideo','ITIStart'};


% onset = regexp(events, asciiEvents)
% tp = timePt(onset);

TrialStarts = regexp(events,'NEWPARS');
eventTable = table(asciiEvents', EventNames','VariableNames',{'asciiEvents','EventNames'});

% outcomes = {'CORRCHO','WRNGCHO','NOSTART','NOREACH','BRKCENT','BRKTARG'};
% outcomeLabels = {'CORRECT','WRONG','DID NOT START','DID NOT REACH','BROKE CENTER','BROKE TARGET'};

SAMPLING_RATE = 20000;


% create a structure with each trial events and outcome 

% 
% % extract outcome events
% OutcomeLoc1 = regexp(events,'<V>');
% OutcomeLoc2 = regexp(events,'</V>');
% OutcomeData = events(OutcomeLoc1+3:OutcomeLoc2-1);
% 
% % read trial parameters 
% ParameterLoc1 = regexp(events,'</p>');
% ParameterLoc2 = regexp(currTrialData,'</p>');
% ParameterData = events(ParameterLoc1+3:ParameterLoc2-1);
% 


eventStruct= struct;

for b=1:length(TrialStarts)
    TrialEnds = regexp(events(TrialStarts(b):end),'INTERTR');
    TrialSpecificTimes = timePt(TrialStarts(b):end);
    if ~isempty(TrialEnds)
       
        currTrialData = events(TrialStarts(b):TrialStarts(b)+TrialEnds(1));
%         currTrialTP = timePt(TrialStarts(b):TrialStarts(b)+TrialEnds(1));
        
%         for oC = 1:length(outcomes)
%             y = regexp(currTrialData, outcomes{oC});
%             if ~isempty(y)
%                 break;
%             end
%         end
        
        TrialEventTimes.TrialStart = timePt(TrialStarts(b));
        for aE = 2:length(eventTable.asciiEvents)
            y = regexp(currTrialData, eventTable.asciiEvents{aE});
            if ~isempty(y)
                TrialEventTimes.(eventTable.EventNames{aE}) = TrialSpecificTimes(y(1) - 4);  % why y(1) - 4?
            else
                TrialEventTimes.(eventTable.EventNames{aE}) = NaN;
            end
        end
        TrialEventTimes.TrialEnd = TrialSpecificTimes(TrialEnds(1));        

        eventStruct(b).TrialEventTimes = TrialEventTimes;



%         % extract outcome events
%         OutcomeLoc1 = regexp(currTrialData,'<V>');
%         OutcomeLoc2 = regexp(currTrialData,'</V>');
%         OutcomeData = currTrialData(OutcomeLoc1+3:OutcomeLoc2-1);
%         
%         eventStruct(b).OutcomeData = OutcomeData;
%         outcome = str2double(regexp(OutcomeData, '\d+', 'match'));     
%         eventStruct(b).RT = outcome(1);
%         eventStruct(b).correctness = outcome(2);
%         eventStruct(b).chosenSide = outcome(3);


        % read trial parameters 
        ParameterLoc1 = regexp(currTrialData,'<p>');
        ParameterLoc2 = regexp(currTrialData,'</p>');
        ParameterData = currTrialData(ParameterLoc1+3:ParameterLoc2-1);
        
        eventStruct(b).ParameterData = ParameterData;
% 
%         taskType = currTrialData(ParameterLoc1-11:ParameterLoc1-5);
%         eventStruct(b).taskType = taskType;      
        
        parameters = str2double(regexp(ParameterData, '\d+', 'match')); 
        eventStruct(b).trialId = parameters(6);
        eventStruct(b).saveTag = parameters(7);
        eventStruct(b).UID = parameters(8);

        
    end
end


%% check for bug: whether there are trials with both left and right reaches: 
% print the trial number
% for im = 1:length(eventStruct)
%     if (isnan(eventStruct(im).TrialEventTimes.LeftTargetAcquiredTime) ~= 0 & isnan(eventStruct(im).TrialEventTimes.RightTargetAcquiredTime) == 0)
%         im
%     end
% end

%% extract CFD and TF trials

date = '20240910';


save(['./' date 'eventStruct105mm.mat'], 'eventStruct');


%% sanity check 

correct = [TFeventStruct.correctness];
TFeventStruct = TFeventStruct(correct == 0 | correct == 1);



%% compare interval between Targets and checkerboard between Npx events and datalogger
% aa = [];
% for im = 1:length(TFeventStruct)
%     aa(im) = (TFeventStruct(im).TrialEventTimes.CheckerboardDrawnTime - TFeventStruct(im).TrialEventTimes.TargetsDrawnTime)./SAMPLING_RATE;
% end

%% 

aa = [];
for im = 1:length(eventStruct)
    aa(im) = (eventStruct(im).TrialEventTimes.CloseVideo - eventStruct(im).TrialEventTimes.ShowVideo)./SAMPLING_RATE;
end



%% 


for id = 1:length(eventStruct)
    eventStruct(id).params = DLaug20(id).params;
end
