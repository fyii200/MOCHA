% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Check surface boundary detection failures
function checkDetectionFailures(app, suppress)
   
   failures = {};

   % Primary mode
   if ~app.CMmodeCheckBox.Value

       if isempty(app.CORupPts), failures{end+1} = 'anterior cornea'; end
       if isempty(app.CORlwPts), failures{end+1} = 'posterior cornea'; end
       if isempty(app.lensUpPts), failures{end+1} = 'anterior crystalline lens'; end
       if isempty(app.leftIrisPts), failures{end+1} = 'left/right iris'; end
       if isempty(app.rightIrisPts), failures{end+1} = 'left/right iris'; end
       if ~app.CLcheckBox.Value, app.CLupPts = []; end

   % Ancillary mode
   else
       if isempty(app.CMupPts), failures{end+1} = 'anterior ciliary muscle'; end
       if isempty(app.CMlwPts), failures{end+1} = 'posterior ciliary muscle'; end
       if isempty(app.SCupPts), failures{end+1} = 'anterior sclera'; end
       if ~app.pxMode
           if isempty(app.CORupPts), failures{end+1} = 'anterior cornea'; end
           if isempty(app.CORlwPts), failures{end+1} = 'posterior cornea'; end
           if isempty(app.irisUpPts), failures{end+1} = 'anterior iris'; end
       end

   end

   if isempty(app.CLupPts) && app.CLcheckBox.Value, failures{end+1} = 'anterior contact lens'; end

   % single concise alert if any failed
   if ~isempty(failures)
       failures = unique(failures);
       app.detectionFailures = strjoin(failures, ' + ');
       if ~suppress, uialert(app.UIFigure, ['Failed to detect ' strjoin(failures, ' + ') '. Click or re-click Draw if necessary'], 'Detection Error'); end
   else
       app.detectionFailures = 'no';
   end

   % Update detection failure message flag
   app.suppressDetectionFailureMsg = true;
   
end