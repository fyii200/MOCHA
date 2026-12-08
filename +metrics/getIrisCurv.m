% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute iris curvature
function getIrisCurv(app)

    % Left
    try
        [app.leftIrisCurvatureIdx, app.leftIrisCurvature, app.leftIrisCurvUpThk, app.leftIrisCurvLwThk] = compute(app.corrLeftIrisLwPts);
    catch
        app.leftIrisCurvature = NaN; app.leftIrisCurvUpThk = []; app.leftIrisCurvLwThk = [];
    end

    % Right
    try
        [app.rightIrisCurvatureIdx, app.rightIrisCurvature, app.rightIrisCurvUpThk, app.rightIrisCurvLwThk] = compute(app.corrRightIrisLwPts);
    catch
        app.rightIrisCurvature = NaN; app.rightIrisCurvUpThk = []; app.rightIrisCurvLwThk = [];
    end

    % ----------------- Nested helper ----------------- %
    function [curvIdx, curv, upThkPts, lwThkPts] = compute(irisLwPts)

        % Extract posterior iris points corresponding to the central 90% of its arc length
        iris = round(irisLwPts(all(isfinite(irisLwPts),2), :));
        diffs = diff(iris,1,1);
        lengths = sqrt(sum(diffs.^2, 2));
        arcLength = sum(lengths);
        idx = cumsum(lengths) >= arcLength*0.05 & cumsum(lengths) <= arcLength*0.95;
        iris = iris(idx, :);

        % Bowing direction based on quadratic function
        curve = polyfit(iris(:,1), iris(:,2), 2);
        bowingDirection = sign(curve(1)); % + indicates anterior bowing (towards cornea)

        % Straight reference line (chord) connecting the horizontal iris endpoints
        linEq = polyfit([min(iris(:,1)), max(iris(:,1))], [min(iris(1,2)), max(iris(length(iris),2))], 1);
        Ylin = polyval(linEq, iris(:,1));
        chord = [iris(:,1), Ylin];

        Ycurv = iris(:,2);
        iris = [iris(:,1), Ycurv];
        upThkInd = 1:length(iris);

        if ~app.pxMode
            queryWindow = clip(round(0.25/app.mmPerPxWidth), 10, 50);
        else
            queryWindow = round(arcLength*0.1);

        end

        % Compute maximum signed iris curvature (perpendicular distance from posterior iris to chord)
        [~, upThkPts, lwThkPts] = metrics.getThks(app, upThkInd, iris, chord, queryWindow);
        dx = (upThkPts(:,1) - lwThkPts(:,1))*app.mmPerPxWidth;
        dy = (upThkPts(:,2) - lwThkPts(:,2))*app.mmPerPxHeight;
        distances = sqrt(dx.^2 + dy.^2);
        [curv, curvIdx] = max(distances);
        curv = curv*bowingDirection;
        upThkPts = sortrows(upThkPts, 1);
        lwThkPts = sortrows(lwThkPts, 1);

    end

end