% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute anterior chamber depth
function getACD(app)

    try

        if ~app.pxMode
            queryWindow = round(0.25/app.mmPerPxWidth); % pixels equivalent to 0.25mm
            queryWindow = clip(queryWindow, 10, 50); % guard against extreme values
        else
            queryWindow = round(app.CORlwArcLength*0.1); % 10% of arc length
        end

        upThkInd = metrics.getApexIdx(app.corrCORlwPts);
        [app.ACD, app.ACDupPts, app.ACDlwPts] = metrics.getThks(app, upThkInd, app.corrCORlwPts, app.corrLensUpPts, queryWindow);

    catch

        app.ACD = NaN;
        app.ACDupPts = [];
        app.ACDlwPts = [];

    end

end