% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Identify index corresponding to the apex of a fitted quadratic curve
function [apexIdx] = getApexIdx(apexPts)

    p = polyfit(apexPts(:,1), apexPts(:,2), 2);
    a = p(1); b = p(2);
    xApex = round(-b/(2*a));
    apexIdx = find(round(apexPts(:,1)) == xApex);

    if isempty(apexIdx)
        diffs = diff(apexPts,1,1);
        lengths = sqrt(sum(diffs.^2, 2));
        [~,midIdx] = min(abs(cumsum(lengths) - (sum(lengths)/2)));
        apexIdx = apexPts(midIdx, :);
    end

    if length(apexIdx) > 1, apexIdx = apexIdx(1); end
    
end