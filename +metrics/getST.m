% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute scleral thickness (ancillary mode only)
function getST(app)

   try

       % Anterior scleral arc length
       diffs = diff(app.corrSCupPts,1,1) .* [app.mmPerPxWidth, app.mmPerPxHeight];
       lengths = sqrt(sum(diffs.^2, 2));
       cumLengths = cumsum(sqrt(sum(diffs.^2, 2))); 
       app.SCarcLength = sum(lengths);
       
       % Fractional (25%, 50% 75%) and whole-mm targets along the arc length
       fracTargets = 0.25:0.25:0.75;
       app.maxSCmm = floor(app.SCarcLength);
       mmVec = 1:app.maxSCmm;

       % Boundary point indices closest to targets
       if ~app.pxMode

           upThkIndFrac = arrayfun(@(f) find(abs(cumLengths - (app.SCarcLength * f)) == min(abs(cumLengths - (app.SCarcLength * f))), 1, 'first') + 1, fracTargets);
           upThkIndMM = arrayfun(@(mm) find(abs(cumLengths - mm) == min(abs(cumLengths - mm)), 1, 'first') + 1, mmVec);
           upThkInd = [upThkIndFrac, upThkIndMM];
           
       else

           app.maxSCmm = [];
           upThkInd = arrayfun(@(f) find(abs(cumLengths - (app.SCarcLength * f)) == min(abs(cumLengths - (app.SCarcLength * f))), 1, 'first') + 1, fracTargets);
           
       end

       if ~app.pxMode
           queryWindow = clip(round(0.25/app.mmPerPxWidth), 10, 50);
       else
           queryWindow = round(app.SCarcLength*0.1); 
       end

       [app.SCthks, app.SCupThkPts, app.SClwThkPts] = metrics.getThks(app, upThkInd, app.corrSCupPts, app.corrCMupPts, queryWindow);

   catch

       app.SCthks = nan(length(app.SCthks),1)'; 
       app.SCupThkPts = []; 
       app.SClwThkPts = []; 
       app.maxSCmm = [];

   end
   
end