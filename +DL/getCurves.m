% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Extract surface boundary points and fit curves (where applicable)
function getCurves(app)

   img = app.imageSlice;

   % Smooth window
   if ~app.pxMode
       smoothWindow = round(1/(app.mmPerPxWidth*0.5 + app.mmPerPxHeight*0.5));
   else
       smoothWindow = round(((size(img,1)*0.05) + (size(img,1)*0.05))/2);
   end
   
   % --- Primary mode --- %
   if ~app.CMmodeCheckBox.Value

       % Iris boundary points
       [app.nIris, app.leftIrisPts, app.leftIrisUpPts, app.leftIrisLwPts, ...
        app.rightIrisPts, app.rightIrisUpPts, app.rightIrisLwPts] = utils.boundary.extractIrisBoundaryPts(app.irisMask, smoothWindow);

       % Scleral spurs
       [~, app.CORlwPts] = utils.boundary.extractSurfBoundaryPts(app.CORmask, smoothWindow); % posterior corneosclera
       initLeftSS = utils.anatomy.getIrisBasedSSpts(app.CORlwPts, app.leftIrisUpPts, 'left'); 
       initRightSS = utils.anatomy.getIrisBasedSSpts(app.CORlwPts, app.rightIrisUpPts, 'right');
       [leftSS] = DL.locateSS(app.DLimageSlice, 400, initLeftSS, app.SSlocaliser);
       [rightSS] = DL.locateSS(app.DLimageSlice, 400, initRightSS, app.SSlocaliser);
       app.SS = [leftSS, rightSS];
       
       % Extract corneal points and fit curves
       [app.CORmask] = utils.anatomy.cutCORmaskToSS(app.CORmask, leftSS, rightSS);
       [app.CORupPts, app.CORlwPts] = utils.boundary.extractSurfBoundaryPts(app.CORmask, smoothWindow);
       app.CORupPts = utils.boundary.fitNonCMcurves(app.CORupPts, 2); % anterior cornea
       app.CORlwPts = utils.boundary.fitNonCMcurves(app.CORlwPts, 2, 'SSpts', [leftSS, rightSS]); % posterior cornea
       
       % Contact lens
       if app.CLcheckBox.Value
           try
               app.CLupPts = utils.boundary.detectCLup(img, app.CORupPts, 2); 
           catch
               app.CLupPts = [];
           end
       end

       % Anterior crystalline lens
       try
           app.lensUpPts = utils.boundary.detectLensUp(img, app.leftIrisUpPts, app.leftIrisLwPts, app.rightIrisUpPts, app.rightIrisLwPts, app.CORlwPts);
       catch
           app.lensUpPts = [];
       end
   
   % --- Ancillary mode --- %
   else
       
       % Extract ciliary muscle points
       [app.CMupPts, app.CMlwPts] = utils.boundary.extractSurfBoundaryPts(app.CMmask, smoothWindow);
       
       % Scleral spur laterality
       app.SSleftFlag = utils.anatomy.getSSlaterality(img, app.CMmask, app.irisMask);
       
       % Scleral spur
       [initSS, app.PVL, app.CMupPts, app.CMlwPts] = utils.anatomy.getSSandPVLpts(app.SSleftFlag, app.CMupPts, app.CMlwPts); % initial estimate
       [app.SS] = round(DL.locateSS(app.DLimageSlice, 400, initSS, app.SSlocaliser));
       
       % Fit ciliary muscle curves
       [app.CMupPts, app.CMlwPts] = utils.boundary.fitCMcurves(app.CMupPts, app.CMlwPts, app.SS, app.PVL);
       
       % Cornea and sclera
       SStoPVLx = app.CMupPts(:,1);
       [SCupCORupPts, SClwCORlwPts] = utils.boundary.extractSurfBoundaryPts(app.CORmask, smoothWindow);
       if app.SSleftFlag
           SCvalid = (SCupCORupPts(:,1) <= app.PVL(1)) & (SCupCORupPts(:,1) >= app.SS(1));
           app.SCupPts = SCupCORupPts(SCvalid, :);
           CORvalid = SCupCORupPts(:,1) <= app.SS(1);
           app.CORupPts = flip(SCupCORupPts(CORvalid, :)); % make sure x starts at SS
           app.CORlwPts = flip(SClwCORlwPts(CORvalid, :));
       else
           SCvalid = (SCupCORupPts(:,1) >= app.PVL(1)) & (SCupCORupPts(:,1) <= app.SS(1));
           app.SCupPts = flip(SCupCORupPts(SCvalid, :)); % make sure x starts at SS
           CORvalid = SCupCORupPts(:,1) >= app.SS(1);
           app.CORupPts = flip(SCupCORupPts(CORvalid, :)); 
           app.CORlwPts = flip(SClwCORlwPts(CORvalid, :));
       end

       % Anterior iris
       if app.SSleftFlag
           irisUpX = 1:app.SS(1);
           irisUpX = round(flip(irisUpX));
       else
           irisUpX = app.SS(1):size(img,2);
       end
       [app.irisUpPts, ~] = utils.boundary.extractSurfBoundaryPts(app.irisMask, [], 'searchCols', irisUpX);
       
       % Curve fitting or smooth boundaries
       app.SCupPts = utils.boundary.fitNonCMcurves(app.SCupPts, 2, 'smoothWindow', smoothWindow, 'Xquery', SStoPVLx);
       app.CORupPts = utils.boundary.fitNonCMcurves(app.CORupPts, 2, 'smoothWindow', smoothWindow, 'Xquery', irisUpX);
       app.CORlwPts = utils.boundary.fitNonCMcurves(app.CORlwPts, 2, 'smoothWindow', smoothWindow, 'Xquery', irisUpX);
       app.irisUpPts(:, 2) = smooth(app.irisUpPts(:, 2));
       app.irisUpPts(:,2) = fillmissing(app.irisUpPts(:,2), 'movmedian', smoothWindow);
       
       % Contact lens
       if app.CLcheckBox.Value
           try
               app.CLupPts = utils.boundary.detectCLup(img, app.CORupPts, 2, 'CMmode', true, 'SSleftFlag', app.SSleftFlag); 
           catch
               app.CLupPts = [];
           end
       end

       if app.pxMode, app.CORupPts = []; app.CORlwPts = []; app.irisUpPts = []; end
       
   end
   
end