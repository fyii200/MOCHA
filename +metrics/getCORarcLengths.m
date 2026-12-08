% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute anterior and posterior corneal arc lengths
function getCORarcLengths(app)

    % Anterior arc length
    if ~isempty(app.corrCORupPts)
        
        try
            diffs = diff(app.corrCORupPts,1,1) .* [app.mmPerPxWidth, app.mmPerPxHeight];
            app.CORupArcLength = sum(sqrt(sum(diffs.^2, 2)));
        catch
            app.CORupArcLength = NaN;
        end

    else

        app.CORupArcLength = NaN;

    end

    % Posterior arc length
    if ~isempty(app.corrCORlwPts)

        try
            diffs = diff(app.corrCORlwPts,1,1) .* [app.mmPerPxWidth, app.mmPerPxHeight];
            app.CORlwArcLength = sum(sqrt(sum(diffs.^2, 2)));
        catch
            app.CORlwArcLength = NaN;
        end

    else

        app.CORlwArcLength = NaN;

    end
    
end