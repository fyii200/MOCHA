% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Manual boundary refinement/correction through draggable waypoints
function app = dragCorrect(app)

    % Global settings
    app.stopCorrection = false;
    uiresume(app.UIFigure);
    app.SelectedCurve.Enable = 'off';
    app.ConfirmCorrection.Visible = true;
    cla(app.UIAxes, 'reset');
    hold(app.UIAxes, 'on');
    imshow(app.imageSlice, 'Parent', app.UIAxes);
    axis(app.UIAxes, 'tight');
    title(app.UIAxes, 'DRAG POINTS TO CORRECT - DOUBLE CLICK ON BOUNDARY TO CREATE A NEW POINT - CLICK RED TICK TO CONFIRM', 'FontSize',15,'Color','w');

    % Primary mode: make sure iris checkbox is present
    if ~app.CMmodeCheckBox.Value
        if ~isprop(app, 'iris') || isempty(app.iris) || ~isvalid(app.iris)
            app.iris = uitreenode(app.AllCurves);
            app.iris.Text = 'Iris';
        end
    end
    
    % Primary mode: create waypoints
    if ~app.CMmodeCheckBox.Value

        % left anterior iris
        leftIrisPoly = drawPoly(app.leftIrisPts, 20, 'bound', 'g');
        oriLeftIris = round(leftIrisPoly.Position);

        % right anterior iris
        rightIrisPoly = drawPoly(app.rightIrisPts, 20, 'bound', 'g');
        oriRightIris = round(rightIrisPoly.Position);

        % Anterior crystalline lens
        lensUpPoly = drawPoly(app.lensUpPts, 5, 'line', 'r');

        % Anterior contact lens
        CLupPoly = drawPoly(app.CLupPts, 10, 'line', 'y');

        % Anterior cornea
        CORupPoly = drawPoly(app.CORupPts, 10, 'line', 'b');

        % Posterior cornea
        CORlwPoly = drawPoly(app.CORlwPts, 10, 'line', 'b');

    % Ancillary mode: create waypoints
    else

        % Anterior ciliary muscle
        CMupPoly = drawPoly(app.CMupPts, 5, 'line', 'r');

        % Posterior ciliary muscle
        CMlwPoly = drawPoly(app.CMlwPts, 5, 'line', 'r');

        % Anterior sclera
        SCupPoly = drawPoly(app.SCupPts, 10, 'line', 'r');

        % Anterior contact lens
        CLupPoly = drawPoly(app.CLupPts, 5, 'line', 'y');

        % Anterior cornea
        CORupPoly = drawPoly(app.CORupPts, 5, 'line', 'b');

        % Posterior cornea 
        CORlwPoly = drawPoly(app.CORlwPts, 5, 'line', 'cyan');

        % Anterior iris
        irisUpPoly = drawPoly(app.irisUpPts, 12, 'line', 'cyan');

    end

    % Resume when user presses confirm correction button
    uiwait(app.UIFigure);

    % Primary mode: update curves/boundaries
    if ~app.CMmodeCheckBox.Value

        % Posterior cornea
        if ~isempty(CORlwPoly)

            tmp = round(CORlwPoly.Position);
            leftSS = tmp(tmp(:,1) == min(tmp(:,1)),:);
            rightSS = tmp(tmp(:,1) == max(tmp(:,1)),:);
            corneaXquery = leftSS(1):rightSS(1);
            app.CORlwPts = utils.boundary.fitNonCMcurves(tmp, 2, 'SSpts', [leftSS, rightSS]);
            app.SS = [app.CORlwPts(1,:), app.CORlwPts(end,:)];

        end

        % Anterior cornea
        if ~isempty(CORupPoly), app.CORupPts = utils.boundary.fitNonCMcurves(round(CORupPoly.Position), 2, 'Xquery', corneaXquery); end

        % Anterior contact lens
        if app.CLcheckBox.Value && ~isempty(CLupPoly), app.CLupPts = utils.boundary.fitNonCMcurves(round(CLupPoly.Position), 2, 'Xquery', corneaXquery); end

        % Left iris
        if ~isempty(leftIrisPoly)
            tmp = round(leftIrisPoly.Position);
            if ~isequaln(oriLeftIris, tmp)
                app.leftIrisPts = tmp;
            end
        end

        % Right iris
        if ~isempty(rightIrisPoly)
            tmp = round(rightIrisPoly.Position);
            if ~isequaln(oriRightIris, tmp)
                app.rightIrisPts = tmp;
            end
        end

        % Anterior crystalline lens
        if ~isempty(lensUpPoly), app.lensUpPts = utils.boundary.fitNonCMcurves(round(lensUpPoly.Position), 2); end

    % Ancillary mode: update curves/boundaries
    else

        % Anterior ciliary muscle
        if ~isempty(CMupPoly) & ~isempty(CMlwPoly)

            app.CMupPts = round(CMupPoly.Position);
            app.CMlwPts = round(CMlwPoly.Position);
            app.SS = app.CMupPts(1,:);
            app.PVL = app.CMupPts(end, :);

            if app.SSleftFlag
                app.SStoPVLx = app.SS(1) : app.PVL(1);
            else
                app.SStoPVLx = app.PVL(1) : app.SS(1);
            end

            [app.CMupPts, app.CMlwPts] = utils.boundary.fitCMcurves(app.CMupPts, app.CMlwPts, app.SS, app.PVL);

        end

        % Anterior sclera
        if ~isempty(SCupPoly)

            tmp = round(SCupPoly.Position);

            if app.CLcheckBox.Value

                tmp(:,2) = smoothdata(tmp(:,2), 'sgolay');
                x = app.SStoPVLx(:); 
                y = interp1(tmp(:,1), tmp(:,2), x, 'linear', 'extrap');
                app.SCupPts = [x, y];

            else

                app.SCupPts = utils.boundary.fitNonCMcurves(tmp, 2, 'Xquery', app.SStoPVLx);

            end

        end

        % Anterior iris
        if ~isempty(irisUpPoly)

            tmp = round(irisUpPoly.Position);

            if app.SSleftFlag
                app.irisUpX = min(tmp(:,1)):app.SS(1);
            else
                app.irisUpX = app.SS(1):max(tmp(:,1));
            end

            app.irisUpX = app.irisUpX(:);
            y = interp1(tmp(:,1), tmp(:,2), app.irisUpX, 'linear', 'extrap');
            app.irisUpPts = [app.irisUpX, y(:)];

        end

        % Anterior cornea
        if ~isempty(CORupPoly), app.CORupPts = utils.boundary.fitNonCMcurves(round(CORupPoly.Position), 2, 'Xquery', app.irisUpX); end

        % Posterior cornea
        if ~isempty(CORlwPoly), app.CORlwPts = utils.boundary.fitNonCMcurves(round(CORlwPoly.Position), 2, 'Xquery', app.irisUpX); end

        % Anterior contact lens
        if app.CLcheckBox.Value && ~isempty(CLupPoly), app.CLupPts = utils.boundary.fitNonCMcurves(round(CLupPoly.Position), 2); end

    end

    utils.updatePlot(app, 1.5, false);

    % If in ancillary mode, make sure original ordering is preserved
    if app.CMmodeCheckBox.Value

        if app.SSleftFlag

            if ~isempty(app.CMupPts), app.CMupPts = sortrows(app.CMupPts, 1, 'ascend'); end
            if ~isempty(app.CMlwPts), app.CMlwPts = sortrows(app.CMlwPts, 1, 'ascend'); end
            if ~isempty(app.SCupPts), app.SCupPts = sortrows(app.SCupPts, 1, 'ascend'); end
            if ~isempty(app.CORupPts), app.CORupPts = sortrows(app.CORupPts, 1, 'descend'); end
            if ~isempty(app.CORlwPts), app.CORlwPts = sortrows(app.CORlwPts, 1, 'descend'); end
            if ~isempty(app.irisUpPts), app.irisUpPts = sortrows(app.irisUpPts, 1, 'descend'); end
            if app.CLcheckBox.Value && ~isempty(app.CLupPts), app.CLupPts = sortrows(app.CLupPts, 1, 'descend'); end

        else

            if ~isempty(app.CMupPts), app.CMupPts = sortrows(app.CMupPts, 1, 'descend'); end
            if ~isempty(app.CMlwPts), app.CMlwPts = sortrows(app.CMlwPts, 1, 'descend'); end
            if ~isempty(app.SCupPts), app.SCupPts = sortrows(app.SCupPts, 1, 'descend'); end
            if ~isempty(app.CORupPts), app.CORupPts = sortrows(app.CORupPts, 1, 'ascend'); end
            if ~isempty(app.CORlwPts), app.CORlwPts = sortrows(app.CORlwPts, 1, 'ascend'); end
            if ~isempty(app.irisUpPts), app.irisUpPts = sortrows(app.irisUpPts, 1, 'ascend'); end
            if app.CLcheckBox.Value && ~isempty(app.CLupPts), app.CLupPts = sortrows(app.CLupPts, 1, 'ascend'); end

        end

    % If in primary mode, make sure iris masks are updated
    else
        if ~isempty(app.leftIrisPts)
            leftIrisMask = poly2mask(app.leftIrisPts(:,1), app.leftIrisPts(:,2), app.imgHeight, app.imgWidth); 
        else
            leftIrisMask = [];
        end
        if ~isempty(app.rightIrisPts)
            rightIrisMask = poly2mask(app.rightIrisPts(:,1), app.rightIrisPts(:,2), app.imgHeight, app.imgWidth); 
        else
            rightIrisMask = [];
        end
        if ~isempty(leftIrisMask) || ~isempty(rightIrisMask), app.irisMask = leftIrisMask | rightIrisMask; end

    end

    app.ConfirmCorrection.Visible = false;

end




% ----------------- Local helper function ----------------- %

function [polyObj] = drawPoly(pts, nQueryPts, polyType, col)

   if isempty(pts)
       polyObj = [];
       return; 
   end

   idxRange = round(linspace(1, size(pts, 1), nQueryPts));

   if strcmp(polyType, 'line')
       polyObj = drawpolyline('Position', pts(idxRange,:), 'Color', col);
   elseif strcmp(polyType, 'bound')
       polyObj = drawpolygon('Position', pts(idxRange,:), 'Color', col);
   end
   
end
