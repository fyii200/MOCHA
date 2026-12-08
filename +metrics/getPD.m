% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute pupil diameter
function getPD(app)

    try 

        leftIrisPupilPt = (app.corrLeftIrisLwPts(end,:) + app.corrLeftIrisUpPts(end,:)) / 2;
        rightIrisPupilPt = (app.corrRightIrisLwPts(1,:) + app.corrRightIrisUpPts(1,:)) / 2;
        x1 = rightIrisPupilPt(:,1)*app.mmPerPxWidth;
        y1 = rightIrisPupilPt(:,2)*app.mmPerPxHeight;
        x2 = leftIrisPupilPt(:,1)*app.mmPerPxWidth;
        y2 = leftIrisPupilPt(:,2)*app.mmPerPxHeight;
        app.pupilDiameter = sqrt((x1-x2)^2 + (y1-y2)^2);

    catch

        app.pupilDiameter = NaN;

    end

end