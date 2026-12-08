% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Measure thickness perpendicularly from upPts at upThkInd to lwPts
function [thks, upThkPts, lwThkPts] = getThks(app, upThkInd, upPts, lwPts, queryWindow)

    thks = zeros(1, length(upThkInd)); 
    upThkPts = zeros(length(upThkInd), 2); 
    lwThkPts = zeros(length(upThkInd), 2); 

    for k = 1:numel(upThkInd)

        i = upThkInd(k);

        % Normal line
        x = max(1, i-queryWindow) : min(size(upPts, 1), i+queryWindow);
        tangent = polyfit(upPts(x, 1), upPts(x, 2), 1);
        slope = tangent(1);
        pSlope  = -1/slope; % normal line slope
        pInter  = upPts(i, 2) - pSlope * upPts(i, 1); % normal line intercept
        sampledPlineX = lwPts(:,1);
        sampledPlineY = pSlope*sampledPlineX + pInter;

        % Find closest point between the normal line and lower curve
        dy = sampledPlineY - lwPts(:,2);
        dist = sqrt(dy.^2); % Euclidean distance (note dx is always 0 since x values are sampled from the same source) 
        [~, idx] = min(dist(:));
        lwThkPt = lwPts(idx, :);
        lwThkPts(k, :) = lwThkPt;
        upThkPt = upPts(i, :); 
        upThkPts(k, :) = upThkPt;
        dx = (lwThkPt(1) - upThkPt(1)) * app.mmPerPxWidth;   
        dy = (lwThkPt(2) - upThkPt(2)) * app.mmPerPxHeight; 
        thk = sqrt(dx.^2 + dy.^2);
        thks(k) = thk;

    end

end
