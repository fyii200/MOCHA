% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Determine scleral spur laterality
function [leftSS] = getSSlaterality(img, CMmask, irisMask)

    % Get number of CM pixels in the first/last edgeWindow columns
    [H, W] = size(img);

    if ~isempty(CMmask) && any(CMmask(:))

        cols = find(any(CMmask, 1));
        midCol = round(mean([cols(1), cols(end)]));

        CMleftCount  = sum(CMmask(:, 1:midCol), 'all');
        CMrightCount = sum(CMmask(:, midCol+1:W), 'all');
        CMleftPct  = CMleftCount  / (H*W);
        CMrightPct = CMrightCount / (H*W);

    else

        CMleftPct = 0; 
        CMrightPct = 0;

    end

    % If iris mask is provided, get number of iris pixels in left/right image halves
    if ~isempty(irisMask) && any(irisMask(:))

        midCol = round(W/2);
        irisLeftCount  = sum(irisMask(:, 1:midCol), 'all');
        irisRightCount = sum(irisMask(:, midCol+1:W), 'all');
        irisLeftPct  = irisLeftCount  / (H*W);
        irisRightPct = irisRightCount / (H*W);

    else

        irisLeftPct = 0;
        irisRightPct = 0;

    end

    % Determine laterality based on combined score
    leftSSscore = irisLeftPct + CMleftPct;
    rightSSscore = irisRightPct + CMrightPct;
    leftSS = leftSSscore > rightSSscore; 

end
