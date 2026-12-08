% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute ciliary muscle thickness (ancillary mode only)
function getCMT(app)

   try

       % Anterior ciliary muscle arc length
       diffs = diff(app.corrCMupPts,1,1) .* [app.mmPerPxWidth, app.mmPerPxHeight];
       lengths = sqrt(sum(diffs.^2, 2));
       cumLengths = cumsum(sqrt(sum(diffs.^2, 2))); 
       app.CMarcLength = sum(lengths);
       
       % Fractional (25%, 50% 75%) and whole-mm targets along the arc length
       fracTargets = 0.25:0.25:0.75;
       app.maxCMmm = floor(app.CMarcLength);
       mmVec = 1:app.maxCMmm;

       % Boundary point indices closest to targets
       if ~app.pxMode

           upThkIndFrac = arrayfun(@(f) find(abs(cumLengths - (app.CMarcLength * f)) == min(abs(cumLengths - (app.CMarcLength * f))), 1, 'first') + 1, fracTargets);
           upThkIndMM = arrayfun(@(mm) find(abs(cumLengths - mm) == min(abs(cumLengths - mm)), 1, 'first') + 1, mmVec);
           upThkInd = [upThkIndFrac, upThkIndMM];
           
       else

           app.maxCMmm = [];
           upThkInd = arrayfun(@(f) find(abs(cumLengths - (app.CMarcLength * f)) == min(abs(cumLengths - (app.CMarcLength * f))), 1, 'first') + 1, fracTargets);
           
       end

       if ~app.pxMode
           queryWindow = clip(round(0.25/app.mmPerPxWidth), 10, 50);
       else
           queryWindow = round(app.CMarcLength*0.1); 
       end

       [app.CMthks, app.CMupThkPts, app.CMlwThkPts] = metrics.getThks(app, upThkInd, app.corrCMupPts, app.corrCMlwPts, queryWindow);

   catch

       app.CMthks = nan(length(app.CMthks),1)'; 
       app.CMupThkPts = []; 
       app.CMlwThkPts = []; 
       app.maxCMmm = [];

   end
   
end