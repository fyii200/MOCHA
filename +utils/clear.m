% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Clear/reset variables
function clear(app)

    app.header = [];
    app.SS = [];
    app.corrSS = [];
    app.PVL = [];
    app.SStoPVLx = [];
    app.irisUpX = [];
    app.CMupPts = [];
    app.corrCMupPts = [];
    app.CMlwPts = [];
    app.corrCMlwPts = [];
    app.SCupPts = [];
    app.corrSCupPts = [];
    app.CORupPts = [];
    app.corrCORupPts = [];
    app.CORlwPts = [];
    app.corrCORlwPts = [];
    app.irisUpPts = [];
    app.corrIrisUpPts = [];
    app.TISA = []; 
    app.leftTISA = [];
    app.rightTISA = [];
    app.pupilDiameter = [];
    app.AOD = [];
    app.leftAOD = [];
    app.rightAOD = [];
    app.lensUpPts = [];
    app.corrLensUpPts = [];
    app.LV = [];
    app.LVupPts = [];
    app.LVlwPts = [];
    app.CLupPts = [];
    app.CLedge = nan;
    app.leftIrisPts = [];
    app.leftIrisUpPts = [];
    app.corrLeftIrisUpPts = [];
    app.leftIrisLwPts = [];
    app.corrLeftIrisLwPts = [];
    app.rightIrisPts = [];
    app.rightIrisUpPts = [];
    app.corrRightIrisUpPts = [];
    app.rightIrisLwPts = [];
    app.corrRightIrisLwPts = [];
    app.CMmask = [];
    app.irisMask = [];
    app.corrLeftIrisMask = [];
    app.corrRightIrisMask = [];
    app.CORmask = [];
    app.binThres.MajorTicks = [];
    app.binThres.MinorTicks = [];
    app.UITable.Data = {};

    app.AngleRefSpinner.Limits = [0.01, 1];
    app.SliceSpinner.Limits = [1, 1];
    app.rotAngle = 0;

    app.stopCorrection = true;
    app.measured = false;
    app.fitted = false;
    app.pressedDraw = false;
    app.suppressDetectionFailureMsg = false;
    
    app.detectionFailures = 'no';
    app.ConfirmCorrection.Visible = 'off';
    app.CropButtonGroup.Enable = 'on';
    app.Rotate.Enable = 'on';
    app.SelectedCurve.Enable = 'on';
    
    app.SelectedCurve.CheckedNodes = app.AllCurves;
    app.AllCurves.Text = 'Display all boundaries';

    title(app.UIAxes, '');
    close(findall(0, 'Type', 'figure', 'Name', 'Unavailable in Ciliary Muscle Mode'))
    close(findall(0, 'Type', 'figure', 'Name', 'Unavailable in Primary Mode'))
    
    % Make sure iris checkbox is present
    if ~app.CMmodeCheckBox.Value
        if ~isprop(app, 'iris') || isempty(app.iris) || ~isvalid(app.iris)
            app.iris = uitreenode(app.AllCurves);
            app.iris.Text = 'Iris';
        end
    end

end