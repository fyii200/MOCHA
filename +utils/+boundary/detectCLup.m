% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Detect anterior surface boundary of contact lens
function [CLupPts] = detectCLup(img, upPts, degree, varargin)

    p = inputParser;
    addRequired(p, 'img');
    addRequired(p, 'upPts');
    addRequired(p, 'degree');
    addParameter(p, 'CMmode', 2);
    addParameter(p, 'SSleftFlag', true);
    parse(p, img, upPts, degree, varargin{:});
    opt = p.Results;

    % Preprocess
    img = medfilt2(img);
    BW = imbinarize(img);
    X = upPts(:,1);

    % Anterior-most foreground pixel
    CLupPts = [X(:), nan(length(X),1)];
    for i = 1:length(X)
        col = X(i);
        topPt = find(BW(:,col), 1, 'first');
        if ~isempty(topPt)
            CLupPts(i,2) = topPt;
        else
            CLupPts(i,2) = NaN; 
        end
    end

    % Remove outliers
    yDiffs = abs(CLupPts(:,2) - upPts(:,2));
    nonOutliers = (yDiffs < quantile(yDiffs, 0.9)) & (yDiffs > quantile(yDiffs, 0.1));
    CLupPts = CLupPts(nonOutliers, :);

    % Ancillary mode: reverse order if scleral spur is left
    if opt.CMmode && opt.SSleftFlag, CLupPts = flipud(CLupPts); end

    % Fit curve if enough points
    fin = isfinite(CLupPts(:,2));
    if sum(fin) > degree + 1
        Y = polyval(polyfit(CLupPts(fin,1), CLupPts(fin,2), degree), unique(X));
        CLupPts = [X, Y];
    end

end