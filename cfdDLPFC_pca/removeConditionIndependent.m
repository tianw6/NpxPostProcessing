%% generate a pca

firingRatesAverage = load('/media/tianwang/data/npx/TiberiusCFDDLPFCforPCA/totalDataframeT.mat').totalDataframe;
firingRatesAverage = firingRatesAverage(:,:,:,1:2100);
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


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% you adjust the number here to select different PCs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
traj = orthF([1 2 3],:,:);

medianTon = 1800;
medianCon = 100;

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
    % plot targets onset
    plot3(traj(1,medianTon,ii), traj(2,medianTon,ii),traj(3,medianTon,ii),'k.', 'markersize', 30);
    % plot checkerboard onset 
    plot3(traj(1,medianCon,ii), traj(2,medianCon,ii),traj(3,medianCon,ii),'m.', 'markersize', 50);

end



% cosmetic code

set(gcf, 'Color', 'w');
axis off; 
axis tight;
set(gca, 'LooseInset', [ 0 0 0 0 ]);
xlabel('PC1');
ylabel('PC2');
zlabel('PC3');
axis vis3d;
axis equal


view([-54 44])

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
print('-painters', '-depsc', '~/Desktop/CFDPCA.eps', '-r300')


%% 

%% plot pc 1 to 10 vs time 
for ii = 1:7
    figure; hold on
    plot(squeeze(orthF(ii, :, 1)), 'r-')
    plot(squeeze(orthF(ii, :, 2)), 'r--')
    plot(squeeze(orthF(ii, :, 3)), 'g-')
    plot(squeeze(orthF(ii, :, 4)), 'g--')
    
    xline(2100);
    xline(1800);
    title(['pc ' num2str(ii)]);
end


%% 

%% plot psth
for ii = 1:100
    figure; hold on
    plot(squeeze(firingRatesAverage(ii,1, 1, :)), 'r-')
    plot(squeeze(firingRatesAverage(ii,1, 2, :)), 'r--')
    plot(squeeze(firingRatesAverage(ii,2, 1, :)), 'g-')
    plot(squeeze(firingRatesAverage(ii,2, 2, :)), 'g--')
    title(['pc ' num2str(ii)]);
    
    pause()
    close
end