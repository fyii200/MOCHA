% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Manually draw (trace) surface boundaries and mark scleral spur position
function drawCurves(app)

    % Global settings
    cla(app.UIAxes, 'reset');
    imshow(app.imageSlice, 'Parent', app.UIAxes);
    hold(app.UIAxes, 'on');
    axis(app.UIAxes, 'tight');

    % Primary mode
    if ~app.CMmodeCheckBox.Value

        opts = {'Scleral spur', 'Anterior cornea', 'Posterior cornea', 'Left iris', 'Right iris', 'Anterior crystalline lens'};
        if app.CLcheckBox.Value, opts = [opts, {'Anterior contact lens'}]; end
        
        % Draw and fit curves (if applicable)
        if isempty(app.SS)

            app.SS = getSS();

        else

            corneaXquery = app.SS(1):app.SS(3);
            [idx, ok] = listdlg('ListString', opts, 'SelectionMode', 'single', 'Name', 'Select boundary');
            if ok, choice = opts{idx}; else, return; end

            if strcmp(choice, 'Scleral spur')

                app.SS = getSS();

            elseif strcmp(choice, 'Posterior cornea')

                app.CORlwPts = drawBoundary(app, app.CORlwPts, 'degree', 2);
                app.SS = [app.CORlwPts(1,:), app.CORlwPts(end,:)];
                corneaXquery = app.SS(1):app.SS(3);

            elseif strcmp(choice, 'Anterior cornea')

                showDrawWindow(app, choice, 'SSx', [app.SS(1), app.SS(3)]);
                app.CORupPts = drawBoundary(app, app.CORupPts, 'degree', 2, 'xQuery', corneaXquery);

            elseif strcmp(choice, 'Left iris')

                app.leftIrisPts = drawBoundary(app, app.leftIrisPts, 'closed', true);

            elseif strcmp(choice, 'Right iris')

                app.rightIrisPts = drawBoundary(app, app.rightIrisPts, 'closed', true);

            elseif strcmp(choice, 'Anterior crystalline lens')

                app.lensUpPts = drawBoundary(app, app.lensUpPts, 'degree', 2);

            elseif strcmp(choice, 'Anterior contact lens')
                
                showDrawWindow(app, choice, 'SSx', [app.SS(1), app.SS(3)]);
                app.CLupPts = drawBoundary(app, app.CLupPts, 'degree', 2, 'xQuery', corneaXquery);
                
            end
            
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

        try

            % Anterior cornea
            app.CORupPts = utils.boundary.fitNonCMcurves(app.CORupPts, 2, 'Xquery', corneaXquery);

            % Anterior contact lens
            if app.CLcheckBox.Value, app.CLupPts = utils.boundary.fitNonCMcurves(app.CLupPts, 2, 'Xquery', corneaXquery); end

            % Posterior cornea
            app.CORlwPts = utils.boundary.fitNonCMcurves(app.CORlwPts, 2, 'SSpts', app.SS, 'Xquery', corneaXquery);
            app.SS = [app.CORlwPts(1,:), app.CORlwPts(end,:)];

        catch ME

            fprintf(2, 'Error in drawCurves try-block:\n%s\n', getReport(ME,'extended'));
        end

        utils.checkDetectionFailures(app, false);

    % Ancillary mode
    else

        % Draw and fit curves (if applicable)
        opts = {'Ciliary muscle', 'Anterior sclera', 'Anterior cornea', 'Posterior cornea', 'Anterior iris'};
        if app.CLcheckBox.Value, opts = [opts, {'Anterior contact lens'}]; end

        if any(~app.pressedDraw | ~isprop(app, 'SStoPVLx') | isempty(app.SStoPVLx) | ~isprop(app, 'irisUpX') | isempty(app.irisUpX))
            choice = 'Ciliary muscle';
        else
            [idx, ok] = listdlg('ListString', opts, 'SelectionMode', 'single', 'Name', 'Select boundary');
            if ok, choice = opts{idx}; else, return; end
        end

        if strcmp(choice, 'Ciliary muscle')

            if any(isempty(app.irisMask) | isempty(app.CORmask))
                outputs = DL.predict(app.DLimageSlice, app.corneaIrisSegmenter, app.lesionSegmenter, app.CMmodeCheckBox.Value);
                app.CORmask = outputs{1};
                app.irisMask = outputs{2};
            end

            [app.SSleftFlag, app.SS, app.PVL, app.SStoPVLx, app.irisUpX, app.CMupPts, app.CMlwPts] = getCMlandmarks(app.imageSlice);
            [app.CMupPts, app.CMlwPts] = utils.boundary.fitCMcurves(app.CMupPts, app.CMlwPts, app.SS, app.PVL);
            
            app.SCupPts = utils.boundary.fitNonCMcurves(app.SCupPts, 2, 'Xquery', app.SStoPVLx);
            app.CORupPts = utils.boundary.fitNonCMcurves(app.CORupPts, 2, 'Xquery', app.irisUpX);
            app.CORlwPts = utils.boundary.fitNonCMcurves(app.CORlwPts, 2, 'Xquery', app.irisUpX);

            try
                irisUpY = interp1(app.irisUpPts(:,1), app.irisUpPts(:,2), app.irisUpX, 'linear', 'extrap');
                app.irisUpPts = [app.irisUpX(:), irisUpY(:)];
            catch
                app.irisUpPts = [];
            end

            utils.checkDetectionFailures(app, false);

        elseif strcmp(choice, 'Anterior sclera')

            showDrawWindow(app, choice, 'SSx', app.SS(1), 'PVLx', app.PVL(1))

            if app.CLcheckBox.Value
                app.SCupPts = drawBoundary(app, app.SCupPts, 'xQuery', app.SStoPVLx);
            else
                app.SCupPts = drawBoundary(app, app.SCupPts, 'degree', 2, 'xQuery', app.SStoPVLx);
            end

        elseif strcmp(choice, 'Anterior iris')

            showDrawWindow(app, choice, 'irisUpX', app.irisUpX)
            app.irisUpPts = drawBoundary(app, app.irisUpPts, 'xQuery', app.irisUpX);
            irisUpY = interp1(app.irisUpPts(:,1), app.irisUpPts(:,2), app.irisUpX, 'linear', 'extrap');
            app.irisUpPts = [app.irisUpX(:), irisUpY(:)];

        elseif strcmp(choice, 'Anterior cornea')

            showDrawWindow(app, choice, 'irisUpX', app.irisUpX)
            app.CORupPts = drawBoundary(app, app.CORupPts, 'degree', 2, 'xQuery', app.irisUpX);

        elseif strcmp(choice, 'Posterior cornea')

            showDrawWindow(app, choice, 'irisUpX', app.irisUpX)
            app.CORlwPts = drawBoundary(app, app.CORlwPts, 'degree', 2, 'xQuery', app.irisUpX);

        elseif strcmp(choice, 'Anterior contact lens')

            app.CLupPts = drawBoundary(app, app.CLupPts);

        end

    end

    app.pressedDraw = true;
    
end




% ----------------- Local helper functions ----------------- %

% HELPER 1
function [SSleftFlag, SS, PVL, SStoPVLx, irisUpX, CMupPts, CMlwPts] = getCMlandmarks(img)

   title('CLICK SCLERAL SPUR', 'FontSize', 14, 'Color', 'w');
   SS = drawpoint('Visible', 'off');
   SS = round(SS.Position);

   title('CLICK POSTERIOR VISIBLE LIMIT', 'FontSize', 14, 'Color', 'w');
   PVL = drawpoint('Visible', 'off');
   PVL = round(PVL.Position);

   title('CLICK INNER APEX', 'FontSize', 14, 'Color', 'w');
   IA = drawpoint('Visible', 'off');
   IA = round(IA.Position);
   xMidpoint = min(SS(1), PVL(1)) + (abs(PVL(1) - SS(1))/2);
   xline(xMidpoint, 'LineWidth', 2, 'Color', 'r');

   title('CLICK WHERE THE UPPER BOUNDARY INTERSECTS THE LINE', 'FontSize', 14, 'Color', 'w');
   CMmidUp = drawpoint('Visible', 'off');
   CMmidUp = round(CMmidUp.Position);

   title('CLICK WHERE THE LOWER BOUNDARY INTERSECTS THE LINE', 'FontSize', 14, 'Color', 'w');
   CMmidLw = drawpoint('Visible', 'off');
   CMmidLw = round(CMmidLw.Position); 
   SSleftFlag = PVL(1) > SS(1);

   if SSleftFlag
       SStoPVLx = SS(1):PVL(1);
       irisUpX = 1:SS(1);
       irisUpX = round(flip(irisUpX));
   else
       SStoPVLx = PVL(1):SS(1);
       SStoPVLx = flip(SStoPVLx);
       irisUpX = SS(1):size(img,2);
   end

   CMupPts = [[SS(1); CMmidUp(1); PVL(1)], [SS(2); CMmidUp(2); PVL(2)]];
   CMlwPts = [[IA(1); CMmidLw(1); PVL(1)], [IA(2); CMmidLw(2); PVL(2)]];

end


% HELPER 2
function SS = getSS()

   title('CLICK LEFT SCLERAL SPUR', 'FontSize', 14, 'Color', 'w');
   SSleft = drawpoint('Visible', 'off');
   SSleft = round(SSleft.Position);

   title('CLICK RIGHT SCLERAL SPUR', 'FontSize', 14, 'Color', 'w');
   SSright = drawpoint('Visible', 'off');
   SSright = round(SSright.Position);
   SS = [SSleft, SSright];

end


% HELPER 3
function showDrawWindow(app, structure, varargin)

   p = inputParser;
   addRequired(p, 'structure');
   addParameter(p, 'SSx', [])
   addParameter(p, 'PVLx', [])
   addParameter(p, 'irisUpX', [])
   parse(p, structure, varargin{:});
   opt = p.Results;
   
   if app.CMmodeCheckBox.Value
       if ~isempty(opt.SSx) && ~isempty(opt.PVLx)
           midX = round(min(opt.SSx, opt.PVLx) + (abs(opt.PVLx - opt.SSx)/2));
           xline(opt.SSx, '--r', 'LineWidth', 1);
           xline(opt.PVLx, '--r', 'LineWidth', 1);
       elseif ~isempty(opt.irisUpX)
           midX = round(min(opt.irisUpX) + (abs(opt.irisUpX(1) - opt.irisUpX(end))/2));
           xline(opt.irisUpX(1), '--r', 'LineWidth', 1);
           xline(opt.irisUpX(end), '--r', 'LineWidth', 1);
       end

   else
       if ~isempty(opt.SSx)
           leftSSx = opt.SSx(1);
           rightSSx = opt.SSx(2);
           midX = round((leftSSx + rightSSx)/2);
           xline(leftSSx, '--r', 'LineWidth', 1);
           xline(rightSSx, '--r', 'LineWidth', 1);
       end
   end

   yMid = round(app.imgHeight/20);
   text(midX, yMid, strcat(string(opt.structure), ' window'), 'Color', 'r', 'FontSize', 12, 'HorizontalAlignment', 'center');

end


% HELPER 4
function pts = drawBoundary(app, pts, varargin)

    p = inputParser;
    addRequired(p, 'pts');
    addParameter(p, 'degree', [])
    addParameter(p, 'xQuery', [])
    addParameter(p, 'closed', false)
    parse(p, pts, varargin{:});
    opt = p.Results;
    
    % Close polygon if needed
    if opt.closed
        title(app.UIAxes, 'CLICK TO CREATE POINTS - BACKSPACE TO DELETE PREVIOUS POINT - CLICK FIRST POINT WHEN FINISHED', 'FontSize', 15, 'Color', 'w');
        h = drawpolygon(app.UIAxes, 'StripeColor', 'r');
    else
        title(app.UIAxes, 'CLICK TO CREATE POINTS - BACKSPACE TO DELETE PREVIOUS POINT - DOUBLE CLICK WHEN FINISHED', 'FontSize', 15, 'Color', 'w');
        h = drawpolyline(app.UIAxes, 'StripeColor', 'r');
    end

    if isempty(h), title(app.UIAxes, '' ); pts = []; return; end
    if isempty(h) || isempty(h.Position), title(app.UIAxes ,'' ); pts = []; return; end
    tmp = h.Position;

    if opt.closed
        if ~isequal(tmp(1,:), tmp(end,:))
            tmp(end+1,:) = tmp(1,:);
        end
        pts = round(tmp);
        title(app.UIAxes,'');
        return
    end

    % Get query points
    if ~isempty(opt.xQuery)
        x = opt.xQuery;
    else
        x = min(tmp(:,1)) : max(tmp(:,1));
    end

    % Update points
    x = x(:);
    if ~isempty(opt.degree) && length(tmp) > opt.degree
        y = polyval(polyfit(tmp(:,1), tmp(:,2), opt.degree), x);
    else
        y = interp1(tmp(:,1), tmp(:,2), x, 'linear', 'extrap');
    end

    pts = [x, y];
    pts = round(pts);
    title(app.UIAxes, '');

end
