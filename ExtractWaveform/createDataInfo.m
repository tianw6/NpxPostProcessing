allUnits = load('TiberiusUnits.mat').units;

a = dir('~/HDD1/NPixExps/T*_CHKD*202*');
b = dir('~/HDD1/NPixExps/T*_COLGRID*202*');
c = [a; b];


for ii = 1:length(c)
    mm = dir([c(ii).folder '/' c(ii).name '/*imec0']); 
    c(ii).imecPath = [mm.folder '/' mm.name];
    c(ii).kilosortPath = [c(ii).imecPath '/kilosort4/'];
end
%% 
dataInfo = c(1);

for id = 1:length(allUnits)
    selectDate = allUnits(id).date;
    
    temp = struct2table(c);
    selectFolder = contains(temp.name, selectDate);

    d = c(selectFolder);
    dataInfo = [dataInfo; c(selectFolder)];
end

dataInfo = dataInfo(2:end);


%% 

for id = 1:4
    dataInfo(id).channelMap = '3B1';
end

for id = 5:length(dataInfo)
    dataInfo(id).channelMap = '3B2';
end

for id = 1:length(dataInfo)
    dataInfo(id).area = allUnits(id).area;
    dataInfo(id).cluId = allUnits(id).cluId;
    dataInfo(id).date = allUnits(id).date;

end



%% after manually editing some of the dataInfo values

% save('~/Documents/NpxPostProcessing/ExtractWaveform/dataInfo.mat', 'dataInfo');
