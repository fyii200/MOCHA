% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute iris area
function getIrisArea(app)

    % Left
    try

        app.corrLeftIrisMask = poly2mask([app.corrLeftIrisUpPts(:,1); flip(app.corrLeftIrisLwPts(:,1))], ...
                                         [app.corrLeftIrisUpPts(:,2); flip(app.corrLeftIrisLwPts(:,2))], ...
                                          app.imgHeight, app.imgWidth);
        app.leftIrisArea = sum(app.corrLeftIrisMask, 'all') * (app.mmPerPxWidth * app.mmPerPxHeight);

    catch

        app.leftIrisArea = NaN; 

    end

    % Right
    try

        app.corrRightIrisMask = poly2mask([app.corrRightIrisUpPts(:,1); flip(app.corrRightIrisLwPts(:,1))], ...
                                          [app.corrRightIrisUpPts(:,2); flip(app.corrRightIrisLwPts(:,2))], ...
                                           app.imgHeight, app.imgWidth);
        app.rightIrisArea = sum(app.corrRightIrisMask, 'all') * (app.mmPerPxWidth * app.mmPerPxHeight);

    catch

        app.rightIrisArea = NaN; 

    end

end