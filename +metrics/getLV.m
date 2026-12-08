% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute lens vault
function getLV(app)

    try

        leftSS = app.corrSS(1,:);
        rightSS = app.corrSS(end,:);
        linEq = polyfit([leftSS(:,1), rightSS(:,1)], [leftSS(:,2), rightSS(:,2)], 1);
        Ylin = polyval(linEq, app.corrLensUpPts(:,1)); % line connecting the scleral spurs
        SShorLinePts = [app.corrLensUpPts(:,1), Ylin]; 

        if ~app.pxMode
            queryWindow = clip(round(0.25/app.mmPerPxWidth), 10, 50);
        else
            queryWindow = round(app.CORupArcLength*0.1);
        end

        diffs = diff(app.corrLensUpPts,1,1) .* [app.mmPerPxWidth, app.mmPerPxHeight];
        lengths = sqrt(sum(diffs.^2, 2));
        cumLengths = cumsum(lengths); 
        arcLength = sum(lengths);
        [~, upThkInd] = min(abs(cumLengths - arcLength*0.5));

        [app.LV, app.LVupPts, app.LVlwPts] = metrics.getThks(app, upThkInd, app.corrLensUpPts, SShorLinePts, queryWindow);
        if app.LVupPts(:,2) > app.LVlwPts(:,2), app.LV = -app.LV; end

    catch

        app.LV = NaN; app.LVupPts = NaN; app.LVlwPts = NaN;

    end

end