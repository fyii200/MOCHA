% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Extract left and right iris boundary points from a binary mask
function [nIris, leftPts, upLeftPts, lwLeftPts, rightPts, upRightPts, lwRightPts] = extractIrisBoundaryPts(mask, smoothWindow)

    % Trace iris boundaries
    [boundaries, ~] = bwboundaries(mask, 'noholes');
    nIris = length(boundaries);

    % Left and right iris separately (note: laterality pertains to nasal/temporal)
    if ~isempty(boundaries) 
    
        % None detected
        if nIris == 0

            leftPts = []; rightPts = [];

        % One connected component
        elseif nIris == 1

            boundary = boundaries{1};
            x = boundary(:,2);
            y = boundary(:,1);
            leftPts = [x, y];
            rightPts = [];
        
        % Two connected component
        elseif nIris == 2

            boundary1 = boundaries{1};
            boundary2 = boundaries{2};
            X1 = boundary1(:,2);
            Y1 = boundary1(:,1);
            X2 = boundary2(:,2);
            Y2 = boundary2(:,1);

            if median(X1) < median(X2)
                leftPts = [X1, Y1];
                rightPts = [X2, Y2];
            else
                leftPts = [X2, Y2];
                rightPts = [X1, Y1];
            end

        end

    end

    % Extract the upper and lower coordinates from the left outline
    if ~isempty(leftPts) && length(leftPts) > 5

        xs = unique(leftPts(:,1));
        upLeftPts = nan(length(leftPts),2);
        lwLeftPts = nan(length(leftPts),2);

        for i = 1:length(xs)
            xi = xs(i);
            ys = leftPts(leftPts(:,1) == xi, 2);
            upLeftPts(i,1) = xi;
            upLeftPts(i,2) = min(ys);
            lwLeftPts(i,1) = xi;
            lwLeftPts(i,2) = max(ys);
        end

        upLeftPts = upLeftPts(all(isfinite(upLeftPts),2), :);
        lwLeftPts = lwLeftPts(all(isfinite(lwLeftPts),2), :);
        upLeftPts(:,2) = smoothdata(upLeftPts(:,2), 'sgolay', smoothWindow);
        lwLeftPts(:,2) = smoothdata(lwLeftPts(:,2), 'sgolay', smoothWindow);

    else

        leftPts = [];
        upLeftPts = []; 
        lwLeftPts = []; 

    end

    % Extract the upper and lower coordinates from the right outline
    if ~isempty(rightPts) && length(rightPts) > 5

        xs = unique(rightPts(:,1));
        upRightPts = nan(length(rightPts),2);
        lwRightPts = nan(length(rightPts),2);

        for i = 1:length(xs)
            xi = xs(i);
            ys = rightPts(rightPts(:,1) == xi, 2);
            upRightPts(i,1) = xi;
            upRightPts(i,2) = min(ys);
            lwRightPts(i,1) = xi;
            lwRightPts(i,2) = max(ys);
        end

        upRightPts = upRightPts(all(isfinite(upRightPts),2), :);
        lwRightPts = lwRightPts(all(isfinite(lwRightPts),2), :);
        upRightPts(:,2) = smoothdata(upRightPts(:,2), 'sgolay', smoothWindow);
        lwRightPts(:,2) = smoothdata(lwRightPts(:,2), 'sgolay', smoothWindow);

    else

        rightPts = [];
        upRightPts = []; 
        lwRightPts = [];

    end

end