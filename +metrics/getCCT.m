% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute central corneal thickness (measured at anterior corneal apex)
function getCCT(app)

   try
       
       if ~app.pxMode
           queryWindow = clip(round(0.25/app.mmPerPxWidth), 10, 50);
       else
           queryWindow = round(app.CORupArcLength*0.1);
       end

       upThkInd = metrics.getApexIdx(app.corrCORupPts);
       [app.CCT, app.CORupThkPts, app.TISAupThkPts] = metrics.getThks(app, upThkInd, app.corrCORupPts, app.corrCORlwPts, queryWindow);

   catch

       app.CCT = NaN;
       app.CORupThkPts = [];
       app.TISAupThkPts = [];
       
   end
   
end