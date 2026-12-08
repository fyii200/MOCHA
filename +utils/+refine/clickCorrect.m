% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Manual boundary refinement/correction using mouse clicks
function app = clickCorrect(app)

    % Global settings
    app.stopCorrection = false;
    uiresume(app.UIFigure);
    app.SelectedCurve.Enable = 'on';
    app.SelectedCurve.CheckedNodes = app.AllCurves;
    app.ConfirmCorrection.Visible = true;
    app.AllCurves.Text = 'Correct all boundaries';
    if ~app.CMmodeCheckBox.Value, app.iris.delete(); end

    % Correction mode active until user presses enter
    while ~app.stopCorrection

        utils.updatePlot(app, 1.5, false);
        title(app.UIAxes, 'CLICK TO GUIDE A CURVE INTO ITS CORRECT POSITION - CLICK RED TICK TO CONFIRM', 'FontSize', 15, 'Color', 'w');

        % One click at a time
        app.UIAxes.Toolbar.Visible = 'off'; % turn off figure toolbar temporarily to prevent it from interfering with point selection
        cp = drawpoint(app.UIAxes, 'MarkerSize', 0.1);

        % Stop correction if interrupted (confirm button pressed)
        if isempty(cp) || ~isprop(cp, 'Position') || numel(cp.Position) < 1
            app.ConfirmCorrection.Visible = false;
            return;
        end

        xi = cp.Position(1);
        yi = cp.Position(2);
        pt = [xi, yi];

        % Initialise all points
        minCORupDist = inf;
        minLensUpDist = inf;
        minCMupDist = inf;
        minCMlwDist = inf;
        minSCupDist = inf;
        minCORlwDist = inf;
        minIrisUpDist = inf;
        minCLupDist = inf;

        % Point closest to the selected point
        if ~app.CMmodeCheckBox.Value
            minCORupDist = computeDist(pt, app.CORupPts);
            minCORlwDist = computeDist(pt, app.CORlwPts);
            minIrisUpDist = computeDist(pt, app.irisUpPts);
            minLensUpDist = computeDist(pt, app.lensUpPts);
        else
            minCMupDist = computeDist(pt, app.CMupPts);
            minCMlwDist = computeDist(pt, app.CMlwPts);
            minSCupDist = computeDist(pt, app.SCupPts);
            if ~app.pxMode
                minCORupDist = computeDist(pt, app.CORupPts);
                minCORlwDist = computeDist(pt, app.CORlwPts);
                minIrisUpDist = computeDist(pt, app.irisUpPts);
            end
        end
        if app.CLcheckBox.Value == true, minCLupDist = computeDist(pt, app.CLupPts); end
        [~, minInd] = min([minCMupDist, minCMlwDist, minSCupDist, minCORupDist, minCORlwDist, minIrisUpDist, minCLupDist, minLensUpDist]);
        
        % Update y
        if ~app.pxMode
            w = round((0.1/app.mmPerPxWidth)*0.5 + (0.1/app.mmPerPxHeight)*0.5);
        else
            w = round((app.imgWidth*0.01 + app.imgHeight*0.01)/2);
        end

        % Quadratic function applied to all corrections except anterior iris 
        % and anterior sclera when contact lens checkbox is selected
        if app.currentlyInsideFig == true

            % Anterior ciliary muscle
            if (ismember(minInd, 1) && any(app.SelectedCurve.CheckedNodes == app.CMup)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.CMup))
                [~, idx] = min(abs(app.CMupPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.CMupPts(:,1)), idx+w);
                app.CMupPts(idxRange, 2) = yi;
                app.CMupPts(:,2) = polyval(polyfit(app.CMupPts(:,1), app.CMupPts(:,2), 2), app.CMupPts(:,1));
                [app.CMupPts, app.CMlwPts] = utils.boundary.fitCMcurves(app.CMupPts, app.CMlwPts, app.CMupPts(1,:), app.CMupPts(end,:));
                app.SS = app.CMupPts(1,:);
                app.PVL = app.CMupPts(end,:);

            % Posterior ciliary muscle
            elseif (ismember(minInd, 2) && any(app.SelectedCurve.CheckedNodes == app.CMlw)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.CMlw))
                [~, idx] = min(abs(app.CMlwPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.CMlwPts(:,1)), idx+w);
                app.CMlwPts(idxRange, 2) = yi;
                app.CMlwPts(:,2) = polyval(polyfit(app.CMlwPts(:,1), app.CMlwPts(:,2), 2), app.CMlwPts(:,1));
                [app.CMupPts, app.CMlwPts] = utils.boundary.fitCMcurves(app.CMupPts, app.CMlwPts, app.SS, app.CMlwPts(end,:));
           

            % Anterior sclera
            elseif (ismember(minInd, 3) && any(app.SelectedCurve.CheckedNodes == app.SCup)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.SCup))
                [~, idx] = min(abs(app.SCupPts(:,1) - xi));
                if app.CLcheckBox.Value
                    idxRange = max(1, idx-round(w/2)) : min(length(app.SCupPts(:,1)), idx+round(w/2));
                    app.SCupPts(idxRange, 2) = yi;
                    app.SCupPts(:,2) = smoothdata(app.SCupPts(:,2), 'sgolay');
                else
                    idxRange = max(1, idx-w) : min(length(app.SCupPts(:,1)), idx+w);
                    app.SCupPts(idxRange, 2) = yi;
                    app.SCupPts(:,2) = polyval(polyfit(app.SCupPts(:,1), app.SCupPts(:,2), 2), app.SCupPts(:,1));
                end

            % Anterior cornea
            elseif (ismember(minInd, 4) && any(app.SelectedCurve.CheckedNodes == app.CORup)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.CORup))
                [~, idx] = min(abs(app.CORupPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.CORupPts(:,1)), idx+w);
                app.CORupPts(idxRange, 2) = yi;
                app.CORupPts(:,2) = polyval(polyfit(app.CORupPts(:,1), app.CORupPts(:,2), 2), app.CORupPts(:,1));

            % Posterior cornea
            elseif (ismember(minInd, 5) && any(app.SelectedCurve.CheckedNodes == app.CORlw)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.CORlw))
                [~, idx] = min(abs(app.CORlwPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.CORlwPts(:,1)), idx+w);
                app.CORlwPts(idxRange, 2) = yi;
                app.CORlwPts(:,2) = polyval(polyfit(app.CORlwPts(:,1), app.CORlwPts(:,2), 2), app.CORlwPts(:,1));
                % app.CORlwPts(:,2) = smoothdata(app.CORlwPts(:,2), 'sgolay');
                if ~app.CMmodeCheckBox.Value, app.SS = [app.CORlwPts(1,:), app.CORlwPts(end,:)]; end

            % Anterior iris
            elseif (ismember(minInd, 6) && any(app.SelectedCurve.CheckedNodes == app.iris)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.iris))
                [~, idx] = min(abs(app.irisUpPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.irisUpPts(:,1)), idx+w);
                app.irisUpPts(idxRange, 2) = yi;
                app.irisUpPts(:,2) = smoothdata(app.irisUpPts(:,2), 'sgolay');

            % Anterior contact lens
            elseif (ismember(minInd, 7) && any(app.SelectedCurve.CheckedNodes == app.CLup)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.CLup))
                [~, idx] = min(abs(app.CLupPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.CLupPts(:,1)), idx+w);
                app.CLupPts(idxRange, 2) = yi;
                app.CLupPts(:,2) = polyval(polyfit(app.CLupPts(:,1), app.CLupPts(:,2), 2), app.CLupPts(:,1));

            % Anterior crystalline lens
            elseif (ismember(minInd, 8) && any(app.SelectedCurve.CheckedNodes == app.lensUp)) || (isscalar(app.SelectedCurve.CheckedNodes) && any(app.SelectedCurve.CheckedNodes == app.lensUp))
                [~, idx] = min(abs(app.lensUpPts(:,1) - xi));
                idxRange = max(1, idx-w) : min(length(app.lensUpPts(:,1)), idx+w);
                app.lensUpPts(idxRange, 2) = yi;
                app.lensUpPts(:,2) = polyval(polyfit(app.lensUpPts(:,1), app.lensUpPts(:,2), 2), app.lensUpPts(:,1));
            end

        end

    end
    
end




% ----------------- Local helper function ----------------- %

function [dist] = computeDist(selectedPt, pts)
   if ~isempty(pts)
       dist = min(vecnorm(selectedPt - pts, 2, 2));
   else
       dist = inf;
   end
end