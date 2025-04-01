dataSaveDir = '/media/tianwang/data/npx_Vinnie/VinnieDLPFCforPCA/';

folder = dir([dataSaveDir '202*.mat']);

totalDataframe = [];

for id =1:length(folder)
    temp = load([folder(id).folder '/' folder(id).name]).firingRatesAverage;
    totalDataframe = [totalDataframe; temp];
end

%% save totalDataframe 

% save([dataSaveDir 'totalDataframeC.mat'], 'totalDataframe');