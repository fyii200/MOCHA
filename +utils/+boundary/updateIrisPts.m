% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Update iris boundary points
function updateIrisPts(app)

    if ~isempty(app.leftIrisPts) || ~isempty(app.rightIrisPts)

        if ~app.pxMode
            smoothWindow = round(1/(app.mmPerPxWidth*0.5 + app.mmPerPxHeight*0.5));
        else
            smoothWindow = round(((size(app.imageSlice,1)*0.05) + (size(app.imageSlice,1)*0.05)) / 2);
        end

        app.irisMask = DL.postprocess(app.imageSlice, app.irisMask, 'maxCC', 2);
        [~, app.leftIrisPts, app.leftIrisUpPts, app.leftIrisLwPts, app.rightIrisPts, app.rightIrisUpPts, app.rightIrisLwPts] = utils.boundary.extractIrisBoundaryPts(app.irisMask, smoothWindow);

    end

end