% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Get scleral spur and posterior visible limit coordinates
function [SS, PVL, CMupPts, CMlwPts] = getSSandPVLpts(leftSS, CMupPts, CMlwPts)

    % Based on anterior ciliary muscle curve
    if leftSS
    
        SSx = min(CMupPts(:,1));
        SSy = CMupPts(CMupPts(:,1) == SSx, 2);
        
        if max(CMupPts(:,1)) < max(CMlwPts(:,1))

            PVLx = max(CMupPts(:,1));
            PVLy = CMupPts(CMupPts(:,1) == PVLx, 2);
            CMlwPts = [CMlwPts; [PVLx, PVLy]];

        else

            PVLx = max(CMlwPts(:,1));
            PVLy = CMlwPts(CMlwPts(:,1) == PVLx, 2);
            CMupPts = [CMupPts; [PVLx, PVLy]];

        end

    else

        SSx = max(CMupPts(:,1));
        SSy = CMupPts(CMupPts(:,1) == SSx, 2);

        if min(CMupPts(:,1)) < min(CMlwPts(:,1))

            PVLx = min(CMupPts(:,1));
            PVLy = CMupPts(CMupPts(:,1) == PVLx, 2);
            CMlwPts = [[PVLx, PVLy]; CMlwPts];

        else

            PVLx = min(CMlwPts(:,1));
            PVLy = CMlwPts(CMlwPts(:,1) == PVLx, 2);
            CMupPts = [[PVLx, PVLy]; CMupPts];

        end

    end

    % Ensure similar mapping
    [~, idxUp] = unique(CMupPts(:,1), 'stable');
    [~, idxLw] = unique(CMlwPts(:,1), 'stable');
    CMupPts = CMupPts(idxUp, :);
    CMlwPts = CMlwPts(idxLw, :);
    CMlwX = CMupPts(:,1);
    CMlwY = interp1(CMlwPts(:,1), CMlwPts(:,2), CMlwX, 'linear');
    CMlwPts = [CMlwX(:), CMlwY(:)];

    SS = [SSx, SSy];
    PVL = [PVLx, PVLy];

end
