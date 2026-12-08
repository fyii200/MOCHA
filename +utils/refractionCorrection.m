% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Refraction correction by raytracing
% Based on Usman et al. 2026 (https://ieeexplore.ieee.org/abstract/document/11626122)
function refractionCorrection(app)

   if ~app.RIcorrectionCheckBox.Value
       app.corrSS = keepFinite(app.SS);
       app.corrCMupPts = keepFinite(app.CMupPts);
       app.corrCMlwPts = keepFinite(app.CMlwPts);
       app.corrSCupPts = keepFinite(app.SCupPts);
       app.corrCORupPts = keepFinite(app.CORupPts);
       app.corrCORlwPts = keepFinite(app.CORlwPts);
       app.corrLensUpPts = keepFinite(app.lensUpPts);
       app.corrIrisUpPts = keepFinite(app.irisUpPts);
       app.corrLeftIrisUpPts = keepFinite(app.leftIrisUpPts);
       app.corrRightIrisUpPts = keepFinite(app.rightIrisUpPts);
       app.corrLeftIrisLwPts = keepFinite(app.leftIrisLwPts);
       app.corrRightIrisLwPts = keepFinite(app.rightIrisLwPts);
       if ~app.CMmodeCheckBox.Value && size(app.corrSS, 1) == 1 
           app.corrSS = [[app.corrSS(1,1), app.corrSS(1,2)]; [app.corrSS(1,3), app.corrSS(1,4)]]; 
       end
       return;
   end

   % Key variables
   mmPerPxHeight = app.mmPerPxHeight;
   mmPerPxWidth = app.mmPerPxWidth;
   SCn = app.SCnSpinner.Value;
   CMn = app.CMnSpinner.Value;
   CORn = app.CORnSpinner.Value;
   AHn = app.AHnSpinner.Value;
   CLn = app.CLnSpinner.Value;

   % Initialise outputs
   app.corrCMupPts = []; 
   app.corrSS = []; 
   app.corrCMlwPts = []; 
   app.corrSCupPts = [];
   app.corrCORupPts = []; 
   app.corrCORlwPts = []; 
   app.corrLensUpPts = [];
   app.corrLeftIrisUpPts = []; 
   app.corrRightIrisUpPts = []; 
   app.corrLeftIrisLwPts = []; 
   app.corrRightIrisLwPts = []; 
   app.corrIrisUpPts = [];


   % --- Extract relevant coordinates --- %
   
   % Anterior and posterior cornea
   if ~app.CMmodeCheckBox.Value && (~isNonEmpty(app.CORupPts) || ~isNonEmpty(app.CORlwPts))
       return
   elseif ~isNonEmpty(app.CORupPts) || ~isNonEmpty(app.CORlwPts)
       CORupX = []; CORupY = [];
       CORlwX = []; CORlwY = [];
   else
       CORupX = app.CORupPts(:,1); CORupY = app.CORupPts(:,2);
       CORlwX = app.CORlwPts(:,1); CORlwY = app.CORlwPts(:,2);
   end

   % Contact lens
   if isNonEmpty(app.CLupPts) && app.CLcheckBox.Value
       CLupX = app.CLupPts(:,1); 
       CLupY = app.CLupPts(:,2); 
       CL = true; 
   else
       CLupX = []; 
       CLupY = []; 
       CL = false; 
   end

   % Anterior and posterior ciliary muscle
   if isNonEmpty(app.CMupPts) && isNonEmpty(app.CMlwPts)
       CMupY = app.CMupPts(:,2);
       CMlwY = interp1(app.CMlwPts(:,1), app.CMlwPts(:,2), app.CMupPts(:,1), 'linear');
   else
       CMupY = []; 
       CMlwY = [];
   end

   % Anterior sclera
   if isNonEmpty(app.SCupPts), SStoPVLx = app.SCupPts(:,1); SCupY = app.SCupPts(:,2); else, SStoPVLx = []; SCupY = []; end

   % Anterior iris (ancillary mode)
   if isNonEmpty(app.irisUpPts), irisUpY = app.irisUpPts(:,2); else, irisUpY = []; end

   % Left anterior iris (primary mode)
   if ~isNonEmpty(app.leftIrisUpPts), app.leftIrisUpPts = []; end

   % Right anterior iris (primary mode)
   if ~isNonEmpty(app.rightIrisUpPts), app.rightIrisUpPts = []; end

   % Left posterior iris (primary mode)
   if isNonEmpty(app.leftIrisLwPts)

       [leftIrisLwX, ia] = unique(app.leftIrisLwPts(:,1), 'sorted');
       leftIrisLwY = app.leftIrisLwPts(ia,2);

       % Restrict anterior iris to matching posterior iris x (nearest match)
       if ~isempty(app.leftIrisUpPts)
           [xu, iu] = unique(app.leftIrisUpPts(:,1), 'sorted');
           yu = app.leftIrisUpPts(iu,2);
           [~, idxClosest] = arrayfun(@(x) min(abs(xu - x)), leftIrisLwX);
           leftIrisUpX = xu(idxClosest);
           leftIrisUpY = yu(idxClosest);
       else
           leftIrisUpX = []; leftIrisUpY = [];
       end

       CORupY_leftIris = interp1(CORupX, CORupY, leftIrisLwX, 'linear');
       CORlwY_leftIris = interp1(CORlwX, CORlwY, leftIrisLwX, 'linear');
       if CL, CLupY_leftIris = interp1(CLupX, CLupY, leftIrisLwX, 'linear'); end

   else

       leftIrisLwX = []; 
       leftIrisLwY = []; 
       CORupY_leftIris = []; 
       CORlwY_leftIris = []; 
       CLupY_leftIris = [];
       leftIrisUpX = []; 
       leftIrisUpY = [];

   end

   % Right posterior iris
   if isNonEmpty(app.rightIrisLwPts)

       [rightIrisLwX, ia] = unique(app.rightIrisLwPts(:,1), 'sorted');
       rightIrisLwY = app.rightIrisLwPts(ia,2);

       % Restrict anterior iris to matching posterior iris x (nearest match)
       if ~isempty(app.rightIrisUpPts)
           [xu, iu] = unique(app.rightIrisUpPts(:,1), 'sorted');
           yu = app.rightIrisUpPts(iu,2);
           [~, idxClosest] = arrayfun(@(x) min(abs(xu - x)), rightIrisLwX);
           rightIrisUpX = xu(idxClosest);
           rightIrisUpY = yu(idxClosest);
       else
           rightIrisUpX = []; rightIrisUpY = [];
       end

       CORupY_rightIris = interp1(CORupX, CORupY, rightIrisLwX, 'linear');
       CORlwY_rightIris = interp1(CORlwX, CORlwY, rightIrisLwX, 'linear');
       if CL, CLupY_rightIris = interp1(CLupX, CLupY, rightIrisLwX, 'linear'); end
       
   else

       rightIrisLwX = []; 
       rightIrisLwY = []; 
       CORupY_rightIris = []; 
       CORlwY_rightIris = []; 
       CLupY_rightIris = [];
       rightIrisUpX = []; 
       rightIrisUpY = [];

   end

   % Anterior crystalline lens
   if ~isempty(app.lensUpPts)

       lensUpX = app.lensUpPts(:,1); 
       lensUpY = app.lensUpPts(:,2);
       CORupY_lensUp = interp1(CORupX, CORupY, lensUpX, 'linear');
       CORlwY_lensUp = interp1(CORlwX, CORlwY, lensUpX, 'linear');
       if CL, CLupY_lensUp = interp1(CLupX, CLupY, lensUpX, 'linear'); end

   else

       lensUpX = []; 
       lensUpY = []; 
       CORupY_lensUp = []; 
       CORlwY_lensUp = []; 
       CLupY_lensUp = [];

   end

   % Smooth window
   smoothWindow = round(app.imgWidth/200);
   
   % Anterior-most incident ray unit vector
   Iair = [0, 1];


   % --- Correct for contact lens' RI if applicable --- %

   % Primary mode
   if ~app.CMmodeCheckBox.Value

       if CL

           % Air -> CL interface (full)
           [app.corrCORupPts, CLrefracVecTowardsCOR] = traceRay(Iair, [CLupX, CLupY], 1, CLn, CLupY, CORupY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           % Air -> CL interface (above left iris)
           [corrCORupPts_leftIris, CLrefracVecTowardsCOR_leftIris] = traceRay(Iair, [leftIrisLwX, CLupY_leftIris], 1, CLn, CLupY_leftIris, CORupY_leftIris, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           % Air -> CL interface (above right iris)
           [corrCORupPts_rightIris, CLrefracVecTowardsCOR_rightIris] = traceRay(Iair, [rightIrisLwX, CLupY_rightIris], 1, CLn, CLupY_rightIris, CORupY_rightIris, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           % Air -> CL interface (above lensUp)
           [corrCORupPts_lensUp, CLrefracVecTowardsCOR_lens] = traceRay(Iair, [lensUpX, CLupY_lensUp], 1, CLn, CLupY_lensUp, CORupY_lensUp, mmPerPxWidth, mmPerPxHeight, smoothWindow);

       else

           app.corrCORupPts  = [CORupX, CORupY];
           corrCORupPts_leftIris  = [leftIrisUpX, CORupY_leftIris];
           corrCORupPts_rightIris  = [rightIrisUpX, CORupY_rightIris];
           corrCORupPts_lensUp  = [lensUpX, CORupY_lensUp];

       end

   % Ancillary mode
   else

       if CL

           % Air -> CL interface (above CORup)
           CLupY_CORup = interp1(CLupX, CLupY, CORupX, 'linear'); % e.g. CLup y above CORup
           [app.corrCORupPts, CLrefracVecTowardsCOR] = traceRay(Iair, [CORupX, CLupY_CORup], 1, CLn, CLupY_CORup, CORupY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           % Air -> CL interface (above SCup)
           CLupY_SCup = interp1(CLupX, CLupY, SStoPVLx, 'linear'); 
           [~, CLedgeInd] = min(abs(app.CLupPts(1,1) - SStoPVLx));
           CLupY_SCup(CLedgeInd:end) = SCupY(CLedgeInd:end);
           [app.corrSCupPts, CLrefracVecTowardsSC] = traceRay(Iair, [SStoPVLx, CLupY_SCup], 1, CLn, CLupY_SCup, SCupY, mmPerPxWidth, mmPerPxHeight, smoothWindow);

       else

           app.corrCORupPts = [CORupX, CORupY];
           app.corrSCupPts = [SStoPVLx, SCupY];

       end
       
   end


   % --- Correct for ciliary muscle's RI if in ancillary mode--- %
   if app.CMmodeCheckBox.Value

       if CL
           % CL -> SC interface
           [app.corrCMupPts, SCrefracVec] = traceRay(CLrefracVecTowardsSC, app.corrSCupPts, CLn, SCn, SCupY, CMupY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       else
           % Air -> SC interface
           [app.corrCMupPts, SCrefracVec] = traceRay(Iair, app.SCupPts, 1, SCn, SCupY, CMupY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       end

       % SC -> CM interface
       [app.corrCMlwPts, ~] = traceRay(SCrefracVec, app.corrCMupPts, SCn, CMn, CMupY, CMlwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);

   end


   % --- Correct for TISA/AC components' RI --- %
   % Primary mode
   if ~app.CMmodeCheckBox.Value
       
       if CL
           % CL -> COR interface
           [app.corrCORlwPts, ~] = traceRay(CLrefracVecTowardsCOR, app.corrCORupPts, CLn, CORn, CORupY, CORlwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           [corrCORlwPts_leftIris, CORrefracVec_leftIris] = traceRay(CLrefracVecTowardsCOR_leftIris, corrCORupPts_leftIris, CLn, CORn, CORupY_leftIris, CORlwY_leftIris, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           [corrCORlwPts_rightIris, CORrefracVec_rightIris] = traceRay(CLrefracVecTowardsCOR_rightIris, corrCORupPts_rightIris, CLn, CORn, CORupY_rightIris, CORlwY_rightIris, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           [corrCORlwPts_lensUp, CORrefracVec_lens] = traceRay(CLrefracVecTowardsCOR_lens, corrCORupPts_lensUp, CLn, CORn, CORupY_lensUp, CORlwY_lensUp, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       else
           % Air -> COR interface
           [app.corrCORlwPts, ~] = traceRay(Iair, app.CORupPts, 1, CORn, CORupY, CORlwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           [corrCORlwPts_leftIris, CORrefracVec_leftIris] = traceRay(Iair, [leftIrisUpX, CORupY_leftIris], 1, CORn, CORupY_leftIris, CORlwY_leftIris, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           [corrCORlwPts_rightIris, CORrefracVec_rightIris] = traceRay(Iair, [rightIrisUpX, CORupY_rightIris], 1, CORn, CORupY_rightIris, CORlwY_rightIris, mmPerPxWidth, mmPerPxHeight, smoothWindow);
           [corrCORlwPts_lensUp, CORrefracVec_lens] = traceRay(Iair, [lensUpX, CORupY_lensUp], 1, CORn, CORupY_lensUp, CORlwY_lensUp, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       end

       % COR -> AH interface
       [app.corrLeftIrisUpPts, AHrefracVec_leftIris] = traceRay(CORrefracVec_leftIris, corrCORlwPts_leftIris, CORn, AHn, CORlwY_leftIris, leftIrisUpY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       [app.corrRightIrisUpPts, AHrefracVec_rightIris] = traceRay(CORrefracVec_rightIris, corrCORlwPts_rightIris, CORn, AHn, CORlwY_rightIris, rightIrisUpY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       [app.corrLensUpPts, ~] = traceRay(CORrefracVec_lens, corrCORlwPts_lensUp, CORn, AHn, CORlwY_lensUp, lensUpY, mmPerPxWidth, mmPerPxHeight, smoothWindow);

       % AH -> iris interface
       [app.corrLeftIrisLwPts, ~] = traceRay(AHrefracVec_leftIris, app.corrLeftIrisUpPts, AHn, AHn, leftIrisUpY, leftIrisLwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       [app.corrRightIrisLwPts, ~] = traceRay(AHrefracVec_rightIris, app.corrRightIrisUpPts, AHn, AHn, rightIrisUpY, rightIrisLwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);

   % Ancillary mode
   else

       if CL && ~app.pxMode
           % CL -> COR interface
           [app.corrCORlwPts, CORrefracVec] = traceRay(CLrefracVecTowardsCOR, app.corrCORupPts, CLn, CORn, CORupY, CORlwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       elseif ~app.pxMode
           % Air -> COR interface
           [app.corrCORlwPts, CORrefracVec] = traceRay(Iair, app.CORupPts, 1, CORn, CORupY, CORlwY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       end

       if  ~app.pxMode
           % COR -> AH interface
           [app.corrIrisUpPts, ~] = traceRay(CORrefracVec, app.corrCORlwPts, CORn, AHn, CORlwY, irisUpY, mmPerPxWidth, mmPerPxHeight, smoothWindow);
       end

   end

   % Remove posterior cornea x points that overlap with anterior ciliary muscle points
   if app.CMmodeCheckBox.Value && ~isempty(app.corrCORlwPts) && ~isempty(app.corrCMupPts)

       cmX = app.corrCMupPts(:,1);
       CORlwX = app.corrCORlwPts(:,1);
       cmX = cmX(isfinite(cmX));
       CORlwX = CORlwX(isfinite(CORlwX));

       if ~isempty(cmX) && ~isempty(CORlwX)
           xmin = min(cmX);
           xmax = max(cmX);
           keepMask = (app.corrCORlwPts(:,1) < xmin) | (app.corrCORlwPts(:,1) > xmax);
           app.corrCORlwPts = app.corrCORlwPts(keepMask, :);

           if ~isempty(app.corrIrisUpPts)
               keepMaskLw = (app.corrIrisUpPts(:,1) < xmin) | (app.corrIrisUpPts(:,1) > xmax);
               app.corrIrisUpPts = app.corrIrisUpPts(keepMaskLw, :);
           end

       end

   end
   

   % --- Sort and clean corrected points ---
   % Primary mode
   if ~app.CMmodeCheckBox.Value

       app.corrCORupPts = postprocess(app.corrCORupPts, app.imgWidth, app.imgHeight, smoothWindow);
       app.corrCORlwPts = postprocess(app.corrCORlwPts, app.imgWidth, app.imgHeight, smoothWindow);
       app.corrLeftIrisUpPts = postprocess(app.corrLeftIrisUpPts, app.imgWidth, app.imgHeight, smoothWindow);
       app.corrRightIrisLwPts = postprocess(app.corrRightIrisLwPts, app.imgWidth, app.imgHeight, smoothWindow);
       app.corrLeftIrisLwPts = postprocess(app.corrLeftIrisLwPts, app.imgWidth, app.imgHeight, smoothWindow);
       app.corrRightIrisUpPts = postprocess(app.corrRightIrisUpPts, app.imgWidth, app.imgHeight, smoothWindow);
       app.corrLensUpPts = postprocess(app.corrLensUpPts, app.imgWidth, app.imgHeight, smoothWindow);

       if ~isempty(app.corrCORlwPts)
           app.corrSS = app.corrCORlwPts([1,end],:);
       else
           app.corrSS = [];
       end

   % Ancillary mode
   else

       if isNonEmpty(app.corrCMupPts) && app.corrCMupPts(1,1) < app.corrCMupPts(end,1)
           CMdirection = 'ascend'; TISAdirection = 'descend';
       else
           CMdirection = 'descend'; TISAdirection = 'ascend';
       end

       app.corrCMupPts = postprocess(app.corrCMupPts, app.imgWidth, app.imgHeight, smoothWindow, 'direction', CMdirection);
       app.corrCMlwPts = postprocess(app.corrCMlwPts, app.imgWidth, app.imgHeight, smoothWindow, 'direction', CMdirection);
       app.corrSCupPts = postprocess(app.corrSCupPts, app.imgWidth, app.imgHeight, smoothWindow, 'direction', CMdirection);
       app.corrCORupPts = postprocess(app.corrCORupPts, app.imgWidth, app.imgHeight, smoothWindow, 'direction', TISAdirection);
       app.corrCORlwPts = postprocess(app.corrCORlwPts, app.imgWidth, app.imgHeight, smoothWindow, 'direction', TISAdirection);
       app.corrIrisUpPts = postprocess(app.corrIrisUpPts, app.imgWidth, app.imgHeight, smoothWindow, 'direction', TISAdirection);
       if ~isempty(app.corrCMupPts), app.corrSS = app.corrCMupPts(1,:); end

   end

end




% ----------------- Local helper functions ----------------- %

% HELPER 1
function [bool] = isNonEmpty(A)

    bool = ~isempty(A) && size(A,1)>5;

end


% HELPER 2
function out = keepFinite(A)

    if isempty(A) || size(A,2) < 2
        out = [];
    else
        out = A(isfinite(A(:,2)), :);
    end

end


% HELPER 3: Ray tracing using the vector form of Snell's law
% curSurfPts: surface points between media with refractive indices n1 and n2
% rawCurSurfY and rawNextSurfY: uncorrected y coordinates of curSurfPts and the next surface 
function [corrPts, refracVec] = traceRay(I, curSurfPts, n1, n2, rawCurSurfY, rawNextSurfY, mmPerPxWidth, mmPerPxHeight, smoothWindow)

   if isempty(curSurfPts) || isempty(I)
       corrPts = [];
       refracVec = [];
       return
   end

   % Pixel space -> physical space
   curSurfXmm = curSurfPts(:,1) * mmPerPxWidth;
   curSurfYmm = curSurfPts(:,2) * mmPerPxHeight;

   % Smoothed surface (tangent) slope
   dx = gradient(curSurfXmm);
   dy = gradient(curSurfYmm);
   surfaceSlopes = movmedian(safeDivide(dy, dx), smoothWindow, 'omitnan');

   % Normal unit 2D vector (medium n1 -> n2)
   normX = -surfaceSlopes ./ sqrt(1 + surfaceSlopes.^2);
   normY = ones(length(surfaceSlopes),1) ./ sqrt(1 + surfaceSlopes.^2);
   N = [normX, normY];

   % Refracted 2D vector
   refracVec = (n1/n2) .* I + N .* sqrt(1 - (n1/n2).^2 * (1 - sum(N .* I, 2).^2)) - (n1/n2) .* sum(N .* I, 2) .* N;

   % Optical distance -> geometrical distance (from current uncorrected surface to next surface along y)
   rawCurSurfYmm = rawCurSurfY * mmPerPxHeight;
   rawNextSurfYmm = rawNextSurfY * mmPerPxHeight;
   geomYdist = (rawNextSurfYmm - rawCurSurfYmm) ./ n2;

   % Refraction corrected coordinates in physical space (mm)
   corrPts = [curSurfXmm + (refracVec(:,1) .* geomYdist), curSurfYmm + (refracVec(:,2) .* geomYdist)];

   % Revert to pixel space
   corrPts(:,1) = corrPts(:,1)/mmPerPxWidth;
   corrPts(:,2) = corrPts(:,2)/mmPerPxHeight;

   % Nested helper
    function out = safeDivide(a,b)
        out = a ./ b;
        out(~isfinite(out)) = NaN;
    end

end


% HELPER 4
function [corrPts] = postprocess(corrPts, w, h, smoothWindow, varargin)
    
    p = inputParser;
    addRequired(p, 'corrPts');
    addRequired(p, 'w');
    addRequired(p, 'h');
    addRequired(p, 'smoothWindow');
    addParameter(p, 'direction', []);
    parse(p, corrPts, w, h, smoothWindow, varargin{:});
    opt = p.Results;

   % Smooth, sort and clip to image borders
   if isNonEmpty(corrPts)

       corrPts = corrPts(isfinite(corrPts(:,2)),:);
       if isempty(opt.direction), opt.direction = 'ascend'; end
       corrPts = sortrows(corrPts, 1, opt.direction);       
       corrPts(:,1) = min(corrPts(:,1), w);
       corrPts(:,2) = min(corrPts(:,2), h);
       corrPts = max(corrPts, 0);
       if ~isempty(smoothWindow), corrPts = smoothdata(corrPts, 'movmedian', smoothWindow); end

   else

       corrPts = [];

   end

end
