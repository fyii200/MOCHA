% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Estimate initial scleral spur position from iris and cornea masks
function [irisBasedSS] = getIrisBasedSSpts(CORlwPts, irisUpPts, laterality)

    irisBasedSS = [];

    if ~isempty(CORlwPts) && ~isempty(irisUpPts)
 
        diffs = diff(irisUpPts,1,1);
        lengths = sqrt(sum(diffs.^2, 2));
        arcLength = sum(lengths);

        if strcmp(laterality, 'left') % left or right iris?
            thres = arcLength * 0.05;
        else
            thres = arcLength * 0.95;
        end

        [~, thresIdx] = min(abs(thres - cumsum(lengths)));
        irisUpPt = irisUpPts(thresIdx, :);
        dx = irisUpPt(:,1) - CORlwPts(:,1)';
        dy = irisUpPt(:,2) - CORlwPts(:,2)';
        D = sqrt(dx.^2 + dy.^2);
        [~, CORlwIdx] = min(D); % min Euclidean from indexed anterior iris point to posterior cornea
        irisBasedSS = CORlwPts(CORlwIdx, :);
    end

end
