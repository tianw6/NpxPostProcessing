% PCA analysis after the condition indepentdent signal removal 

clear all; close all; clc;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%% path of all dpca core code %%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
addpath("/Users/tianwang/Documents/MATLAB/ChandLab/dPCA/matlab");

% load DLPFC data:

% firingRatesAverage = load('/Volumes/TianSSD/TiberiusDLPFCforDPCA/all_new_g30/totalDataframeA.mat').totalDataframe;
firingRatesAverage = load('/Volumes/TianSSD/TiberiusDLPFCforDPCA/all_new/totalDataframeAB5.mat').totalDataframe;
% firingRatesAverage = load('/Volumes/TianSSD/TiberiusDLPFCforDPCA/all_new/totalDataframeAB1_4.mat').totalDataframe;



firingRatesAverage = firingRatesAverage(:,:,:,301:1600);
size(firingRatesAverage)

%% first way of removal: remove the averaging 


processedFR = [];

for ii = 1:size(firingRatesAverage,1)
    temp = squeeze(firingRatesAverage(ii,:,:,:));
    
    %%%%%%%%%%%%% normalize the data (divided by sqrt of 99% ile of each unit separately)
    normFactor = prctile(temp(:), 99) + 2;
    temp = temp./sqrt(normFactor);
    %%%%%%%%%%%%%
    
    average = mean(mean(temp));
    temp2 = [];
    for jj = 1:2
        for kk = 1:2
            temp2 = [temp2 squeeze(temp(jj, kk,:) - average)'];
%%%             processedFR(ii,jj,kk,:) = temp(jj, kk,:) - average;
            % no condition independent removal
%             temp2 = [temp2 squeeze(temp(jj, kk,:))'];

        end
    end
    processedFR(ii,:) = temp2;
end


%% second way of removal: through DPCA 

% 
% combinedParams = {{1, [1 3]}, {2, [2 3]}, {3}, {[1 2], [1 2 3]}};
% % margNames = {'Stimulus', 'Decision', 'Condition-independent', 'S/D Interaction'};
% margNames = {'Color', 'Decision', 'Condition-independent', 'C/D Interaction'};
% 
% margColours = [23 100 171; 187 20 25; 150 150 150; 114 97 171]/256;
% 
% % For two parameters (e.g. stimulus and time, but no decision), we would have
% % firingRates array of [N S T E] size (one dimension less, and only the following
% % possible marginalizations:
% %    1 - stimulus
% %    2 - time
% %    [1 2] - stimulus/time interaction
% % They could be grouped as follows: 
% %    combinedParams = {{1, [1 2]}, {2}};
% 
% % Time events of interest (e.g. stimulus onset/offset, cues etc.)
% % They are marked on the plots with vertical lines
% 
% 
% % time of checkerbaord and movement aligned
% % time = linspace(-0.8, 0.8, size(firingRatesAverage, 4));
% % timeEvents = 0;
% 
% % time of  target aligned
% time = linspace(-0.4, 1.2, size(firingRatesAverage, 4));
% timeEvents = [0 0.735];
% 
% 
% %% Step 3: dPCA without regularization and ignoring noise covariance
% 
% % This is the core function.
% % W is the decoder, V is the encoder (ordered by explained variance),
% % whichMarg is an array that tells you which component comes from which
% % marginalization
% 
% tic
% [W,V,whichMarg] = dpca(firingRatesAverage, 20, ...
%     'combinedParams', combinedParams);
% toc
% 
% explVar = dpca_explainedVariance(firingRatesAverage, W, V, ...
%     'combinedParams', combinedParams);
% 
% dpca_plot(firingRatesAverage, W, V, @dpca_plot_default, ...
%     'explainedVar', explVar, ...
%     'marginalizationNames', margNames, ...
%     'marginalizationColours', margColours, ...
%     'whichMarg', whichMarg,                 ...
%     'time', time,                        ...
%     'timeEvents', timeEvents,               ...
%     'timeMarginalization', 3, ...
%     'legendSubplot', 16, ...
%     'numCompToShow', 20);
% 
% 
% 
% %% 
% 
% % WT = W(:,[1 2 3 5 6 7 10 11 15 17])';
% WT = W(:,[1 2 3 4 6 7 8 9 12 13 16 19])';
% 
% conditionIndependent = [];
% % V1 = V(:,[1 2 3 5 6 7 10 11 15 17]);
% V1 = V(:,[1 2 3 4 6 7 8 9 12 13 16 19]);
% 
% 
% for ii = 1:2
%     for jj = 1:2
%         conditionIndependent(:,ii, jj, :) =  V1 * WT * squeeze(firingRatesAverage(:,ii, jj, :));
%     end
% end
% 
% processedFR_4D = firingRatesAverage - conditionIndependent;
% 
% 
% 
% processedFR = [];
% 
% for ii = 1:size(processedFR_4D,1)
%     temp = squeeze(processedFR_4D(ii,:,:,:));
%     temp2 = [];
%     for jj = 1:2
%         for kk = 1:2
%             temp2 = [temp2 squeeze(temp(jj, kk,:))'];
% %             processedFR(ii,jj,kk,:) = temp(jj, kk,:) - average;
%         end
%     end
%     processedFR(ii,:) = temp2;
% end


%% 
test = processedFR';


[coeff, score, latent] = pca(test);

% B = rotatefactors(coeff(:,1:10));

% score = test*B;

m = size(firingRatesAverage,2) + size(firingRatesAverage,3);
t = size(firingRatesAverage,4);

orthF = [];
for thi = 1 : m
    orthF(:,:,thi) = (score( (1:t) + (thi-1)*t, :))';
end




%% color

addpath('/Users/tianwang/Documents/MATLAB/ChandLab/DLPFC_analysis/LabCode');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% you adjust the number here to select different PCs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
traj = orthF([1 3 5],:,:);

targetOn = 100;
medianCOn = targetOn+735;
% medianRT = 527+400+735;

figure;

cc = [0,1,0;
    1,0,0;
    0,0.4,0.2;
    0.4,0,0.2];

plot3(traj(1,:,1), traj(2,:,1),traj(3,:,1), 'r',  'linewidth', 2);
hold on
plot3(traj(1,:,2), traj(2,:,2),traj(3,:,2),'color', [0.4 0 0.2], 'linestyle', '--', 'linewidth', 2);
plot3(traj(1,:,3), traj(2,:,3),traj(3,:,3), 'g', 'linewidth', 2);
plot3(traj(1,:,4), traj(2,:,4),traj(3,:,4),'color', [0 0.4 0.2], 'linestyle', '--', 'linewidth', 2);


% plot time events
for ii = 1:m
    % plot target onset
    plot3(traj(1,targetOn,ii), traj(2,targetOn,ii),traj(3,targetOn,ii),'k.', 'markersize', 50);
    % plot checkerboard onset
    plot3(traj(1,medianCOn,ii), traj(2,medianCOn,ii),traj(3,medianCOn,ii),'m.', 'markersize', 50);
    % plot RT 
%     plot3(traj(1,medianRT,ii), traj(2,medianRT,ii),traj(3,medianRT,ii),'c.', 'markersize', 50);

end


% plot(traj(1,:,1), traj(2,:,1), 'r',  'linewidth', 2);
% hold on
% plot(traj(1,:,2), traj(2,:,2),'color', [0.4 0 0.2], 'linestyle', '--', 'linewidth', 2);
% plot(traj(1,:,3), traj(2,:,3), 'g', 'linewidth', 2);
% plot(traj(1,:,4), traj(2,:,4),'color', [0 0.4 0.2], 'linestyle', '--', 'linewidth', 2);
% 
% 
% % plot time events
% for ii = 1:m
%     % plot target onset
%     plot(traj(1,targetOn,ii), traj(2,targetOn,ii),'k.', 'markersize', 50);
%     % plot checkerboard onset
%     plot(traj(1,medianCOn,ii), traj(2,medianCOn,ii),'m.', 'markersize', 50);
%     % plot RT 
% %     plot3(traj(1,medianRT,ii), traj(2,medianRT,ii),traj(3,medianRT,ii),'c.', 'markersize', 50);
% 
% end


set(gcf, 'Color', 'w');
axis off; 
axis tight;
set(gca, 'LooseInset', [ 0 0 0 0 ]);
xlabel('PC1');
ylabel('PC4');
zlabel('PC3');
axis vis3d;
axis equal


view([-58 -20])

tv = ThreeVector(gca);
tv.axisInset = [1 1]; % in cm [left bottom]
tv.vectorLength = 2; % in cm
tv.fontSize = 15; % font size used for axis labels
tv.fontColor = 'k'; % font color used for axis labels
tv.lineWidth = 3; % line width used for axis vectors
tv.lineColor = 'k'; % line color used for axis vectors
tv.update();
rotate3d on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%% very important: set ax.SortMethod = 'childorder' to solve the dash
%%%%%% line export error
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ax = gca;
ax.SortMethod = 'childorder';

% print('-painters','-depsc',['~/Desktop/DLPFC_pcaD','.eps']);


%% plot pc 1 to 4 vs time 
for ii = 1:10
    figure; hold on
    plot(squeeze(orthF(ii, :, 1)), 'r-')
    plot(squeeze(orthF(ii, :, 2)), 'r--')
    plot(squeeze(orthF(ii, :, 3)), 'g-')
    plot(squeeze(orthF(ii, :, 4)), 'g--')
    title(['pc ' num2str(ii)]);
end

%% save pca trajectories

% pcaResult.proj = orthF;
% pcaResult.latent = latent;
% save('DLPFC_pcaResult.mat', 'pcaResult');



