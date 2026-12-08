% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Detect anterior surface boundary of crystalline lens
function [lensUpPts] = detectLensUp(img, leftIrisUpPts, leftIrisLwPts, rightIrisUpPts, rightIrisLwPts, CORlwPts)

    leftIrisPupilPt = (leftIrisLwPts(end,:) + leftIrisUpPts(end,:)) / 2;
    rightIrisPupilPt = (rightIrisLwPts(1,:) + rightIrisUpPts(1,:)) / 2;
    x1 = leftIrisPupilPt(:,1); 
    y1 = leftIrisPupilPt(:,2);
    x2 = rightIrisPupilPt(:,1);
    y2 = rightIrisPupilPt(:,2);
    pupilDiameter = sqrt((x1-x2)^2 + (y1-y2)^2);

    if length(leftIrisUpPts)<5 | length(leftIrisLwPts)<5 | length(rightIrisUpPts)<5 | length(rightIrisLwPts)<5 
        lensUpPts = [];
        return
    end

    img = medfilt2(img);
    BW = imbinarize(img);
    lensCols = (x1+10):(x2-10);
    lensUpY = nan(size(lensCols));

    % Anterior and posterior limits of pupillary search area
    CORlwThres = max(CORlwPts(CORlwPts(:,1) == lensCols(1), 2), CORlwPts(CORlwPts(:,1) == lensCols(end), 2));
    leftBool  = leftIrisLwPts(:,1)  >= median(leftIrisLwPts(:,1));
    rightBool = rightIrisLwPts(:,1) <= median(rightIrisLwPts(:,1));
    irisLwThres = max([leftIrisLwPts(leftBool, 2); rightIrisLwPts(rightBool, 2)]);

    % Search for the anterior-most point in each column
    for i = 1:length(lensCols)

        tmp = find(BW(:, lensCols(i)));

        if ~isempty(tmp)

            idx = find(tmp > CORlwThres & tmp < irisLwThres, 1, 'first');

            if ~isempty(idx), lensUpY(i) = tmp(idx); end

        end

    end

    valid = ~isnan(lensUpY(:));
    lensUpY = lensUpY(valid);
    lensCols = lensCols(valid);
    lensUpPts = [lensCols; lensUpY]';

    % Outlier detection based on median absolute deviation
    devs = abs(lensUpY - median(lensUpY)); 
    madThreshold = 3 * median(devs);
    inliers = devs < madThreshold;
    lensUpY = lensUpY(inliers);
    lensCols = lensCols(inliers);

    % Verify that lens width is at least 50% of pupil width and fit quadratic function to inliers
    lensDiameter = lensCols(end) - lensCols(1);
    if ~isempty(lensUpY) && (lensDiameter / pupilDiameter) > 0.5
        lensUpPts(:,2) = polyval(polyfit(lensCols, lensUpY, 2), lensUpPts(:,1));
    else
        lensUpPts = [];
    end

end