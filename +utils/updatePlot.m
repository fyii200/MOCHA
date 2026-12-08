% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Update figure
function updatePlot(app, lw, showRIcorrected)

    cla(app.UIAxes, 'reset');
    hold(app.UIAxes, 'on');

    if ~app.CMmodeCheckBox.Value

        if all(~isempty(app.irisMask) & ~app.CMmodeCheckBox.Value)
            app.SelectedCurve.Enable = 'on';
            app.segOverlay = labeloverlay(app.imageSlice, app.irisMask, 'Colormap', [0 1 0], Transparency = 0.8);
        end
        imshow(app.segOverlay, 'Parent', app.UIAxes);

    else

        imshow(app.imageSlice, 'Parent', app.UIAxes);

    end

    axis(app.UIAxes, 'tight');
    selAll = strcmpi(string(app.AllCurves.Text), 'Correct all boundaries');
    isSelected = @(node) selAll || any(ismember(node, app.SelectedCurve.CheckedNodes));

    % Uncorrected boundaries or fitted curves
    if app.CMmodeCheckBox.Value

        safePlot(app.SCupPts, '-r', lw, isSelected(app.SCup));
        safePlot(app.CMupPts, '-r', lw, isSelected(app.CMup));
        safePlot(app.CMlwPts, '-r', lw, isSelected(app.CMlw));
        safePlot(app.CORlwPts, '-c', lw, isSelected(app.CORlw), 'HandleVisibility','on');
        safePlot(app.irisUpPts, '-c', lw, isSelected(app.iris), 'HandleVisibility','on');
        safePlot(app.CORupPts, '-b', lw, isSelected(app.CORup));
        if ~isempty(app.SS), plot(app.UIAxes, app.SS(1), app.SS(2), '.r', 'MarkerSize', 25); end

    else

        safePlot(app.CORupPts, '-b', lw, isSelected(app.CORup));
        nPts = length(app.CORlwPts);
        safePlot(app.CORlwPts(2:nPts-1,:), '-b', lw, isSelected(app.CORlw), 'HandleVisibility','on');
        safePlot(app.lensUpPts, '-m', lw, isSelected(app.lensUp));

        if app.stopCorrection
            safePlot(app.leftIrisUpPts, '-g', lw, isSelected(app.iris));
            safePlot(app.leftIrisLwPts, '-g', lw, isSelected(app.iris));
            safePlot(app.rightIrisUpPts, '-g', lw, isSelected(app.iris));
            safePlot(app.rightIrisLwPts, '-g', lw, isSelected(app.iris));
        end

        if ~isempty(app.SS) && numel(app.SS) >= 4
            plot(app.UIAxes, app.SS(1), app.SS(2), '.r', 'MarkerSize', 15);
            plot(app.UIAxes, app.SS(3), app.SS(4), '.r', 'MarkerSize', 15);
        end

    end

    % Contact lens curve (if present)
    if app.CLcheckBox.Value && ~isempty(app.CLupPts)
        if isSelected(app.CLup), plot(app.UIAxes, app.CLupPts(:,1), app.CLupPts(:,2), '-y', 'LineWidth', lw-1); end
    end

    % Refraction-corrected curves/boundaries, overlays and metrics
    if showRIcorrected == true, plotRICurvesAndMetrics(); end




% ----------------- Local helper functions ----------------- %

% HELPER 1
function safePlot(pts, style, linewidth, cond, varargin)

    if nargin < 6, varargin = {}; end
    if isempty(pts) || ~cond, return; end
    plot(app.UIAxes, pts(:,1), pts(:,2), style, 'LineWidth', linewidth, varargin{:});

end


% HELPER 2
function plotRICurvesAndMetrics()

    % Primary mode: refraction-corrected curves/lines
    if ~app.CMmodeCheckBox.Value

        if ~isempty(app.corrCORlwPts)

            % Posterior cornea and central corneal thickness line
            plot(app.UIAxes, app.corrCORlwPts(:,1), app.corrCORlwPts(:,2), '--b', 'LineWidth', 2);
            safePlotLine([app.TISAupThkPts; app.CORupThkPts], '-b', 2)

            % Scleral spur
            if ~isempty(app.corrSS)
                plot(app.UIAxes, [app.corrSS(1), app.corrSS(2)], [app.corrSS(3), app.corrSS(4)], ...
                    'o', 'MarkerEdgeColor', 'r', 'MarkerFaceColor', 'none', 'MarkerSize', 4, 'LineWidth', 1.5);
            end

        end

        % Anterior cornea
        if ~isempty(app.corrCORupPts) && app.CLcheckBox.Value, plot(app.UIAxes, app.corrCORupPts(:,1), app.corrCORupPts(:,2), '--b', 'LineWidth', 2); end

        % Iris outlines
        if ~isempty(app.corrLeftIrisUpPts), plot(app.UIAxes, app.corrLeftIrisUpPts(:,1), app.corrLeftIrisUpPts(:,2), '--g', 'LineWidth', 2); end
        if ~isempty(app.corrRightIrisUpPts), plot(app.UIAxes, app.corrRightIrisUpPts(:,1), app.corrRightIrisUpPts(:,2), '--g', 'LineWidth', 2); end
        if ~isempty(app.corrLeftIrisLwPts), plot(app.UIAxes, app.corrLeftIrisLwPts(:,1), app.corrLeftIrisLwPts(:,2), '--g', 'LineWidth', 2); end
        if ~isempty(app.corrRightIrisLwPts), plot(app.UIAxes, app.corrRightIrisLwPts(:,1), app.corrRightIrisLwPts(:,2), '--g', 'LineWidth', 2); end

        % Left posterior iris curvature
        if ~isempty(app.leftIrisCurvUpThk) && ~isempty(app.leftIrisCurvLwThk)
            plot(app.leftIrisCurvLwThk(:,1), app.leftIrisCurvLwThk(:,2), '-w', 'LineWidth', 1)
            safePlotLine([app.leftIrisCurvLwThk(app.leftIrisCurvatureIdx,:); app.leftIrisCurvUpThk(app.leftIrisCurvatureIdx,:)], '-w', 1);
        end

        % Right posterior iris curvature
        if ~isempty(app.rightIrisCurvUpThk) && ~isempty(app.rightIrisCurvLwThk)
            plot(app.rightIrisCurvLwThk(:,1), app.rightIrisCurvLwThk(:,2), '-w', 'LineWidth', 1)
            safePlotLine([app.rightIrisCurvLwThk(app.rightIrisCurvatureIdx,:); app.rightIrisCurvUpThk(app.rightIrisCurvatureIdx,:)], '-w', 1);
        end

        % Anterior crystalline lens
        if ~isempty(app.corrLensUpPts), plot(app.UIAxes, app.corrLensUpPts(:,1), app.corrLensUpPts(:,2), '--m', 'LineWidth', 2); end

        % left AOD + TISA
        if ~isempty(app.leftTISAmask)
            cmapImg = cat(3, zeros(size(app.leftTISAmask)), ones(size(app.leftTISAmask)), ones(size(app.leftTISAmask)));
            h = imagesc(app.UIAxes, cmapImg);
            set(h, 'AlphaData', 0.45 * double(app.leftTISAmask));
            uistack(h, 'top');
        end
        safePlotLine([app.TISAlwThkPtsLeft(2,:); app.TISAupThkPtsLeft(2,:)], 'cyan', 2);

        % Right AOD + TISA
        if ~isempty(app.rightTISAmask)
            cmapImg = cat(3, zeros(size(app.rightTISAmask)), ones(size(app.rightTISAmask)), ones(size(app.rightTISAmask)));
            h = imagesc(app.UIAxes, cmapImg);
            set(h, 'AlphaData', 0.45 * double(app.rightTISAmask));
            uistack(h, 'top');
        end
        safePlotLine([app.TISAlwThkPtsRight(2,:); app.TISAupThkPtsRight(2,:)], 'cyan', 2);

        % Pupil diameter, anterior chamber depth, lens vault and spur-to-spur distance
        safePlotLine([app.corrLeftIrisLwPts(end,:); app.corrRightIrisLwPts(1,:)], '--c', 2);
        safePlotLine([app.ACDlwPts; app.ACDupPts], '-m', 2);
        safePlotLine([app.LVlwPts; app.LVupPts], '-r', 2);
        safePlotLine([app.corrSS(1,:); app.corrSS(2,:)], '--r', 1);
    
    % Ancillary mode: refraction-corrected curves/lines
    else

        % Ciliary muscle curves and thickness lines
        if ~isempty(app.corrCMupPts) && ~isempty(app.corrCMlwPts)

            plot(app.UIAxes, app.corrCMupPts(:,1), app.corrCMupPts(:,2), '--r', 'LineWidth', 2);
            plot(app.UIAxes, app.corrCMlwPts(:,1), app.corrCMlwPts(:,2), '--r', 'LineWidth', 2);

            if ~isempty(app.CMlwThkPts)
                for i = 1:size(app.CMlwThkPts, 1)
                    col = 'blue'; if i < 4, col = 'magenta'; end
                    plot(app.UIAxes, [app.CMlwThkPts(i,1), app.CMupThkPts(i,1)], ...
                        [app.CMlwThkPts(i,2), app.CMupThkPts(i,2)], '-', 'LineWidth', 2, 'Color', col)
                end
            end

        end

        % Scleral spur
        if ~isempty(app.corrSS)
            plot(app.UIAxes, app.corrSS(1), app.corrSS(2), 'o', 'MarkerEdgeColor', 'r', 'MarkerFaceColor', 'none', 'MarkerSize', 8, 'LineWidth', 1.5);
        end

        % Scleral thickness lines
        if ~isempty(app.SClwThkPts)

            for i = 1:size(app.SClwThkPts,1)
                col = 'blue'; if i < 4, col = 'magenta'; end
                plot(app.UIAxes, [app.SClwThkPts(i,1), app.SCupThkPts(i,1)], ...
                    [app.SClwThkPts(i,2), app.SCupThkPts(i,2)], '-', 'LineWidth', 2, 'Color', col)
            end

        end

        % Posterior cornea,  anterior iris, TISA and AOD
        if ~isempty(app.corrCORlwPts) && ~isempty(app.corrIrisUpPts)

            plot(app.UIAxes, app.corrCORlwPts(:,1), app.corrCORlwPts(:,2), '--c', 'LineWidth', 2);
            plot(app.UIAxes, app.corrIrisUpPts(:,1), app.corrIrisUpPts(:,2), '--c', 'LineWidth', 2);

            if ~isempty(app.TISAmask)
                cmapImg = cat(3, zeros(size(app.TISAmask)), ones(size(app.TISAmask)), ones(size(app.TISAmask)));
                h = imagesc(app.UIAxes, cmapImg);
                set(h, 'AlphaData', 0.45 * double(app.TISAmask));
                uistack(h, 'top');
            end

            % Anterior cornea and sclera (if contact lens is present)
            if app.CLcheckBox.Value && ~isempty(app.corrCORupPts) && ~isempty(app.corrSCupPts)
                plot(app.UIAxes, app.corrCORupPts(:,1), app.corrCORupPts(:,2), '--b', 'LineWidth', 2);
                plot(app.UIAxes, app.corrSCupPts(:,1), app.corrSCupPts(:,2), '--r', 'LineWidth', 2);
            end

        end

    end

end


% HELPER 3
function safePlotLine(pts, line, lwid)

    if isempty(pts) | isnan(pts) | size(pts,1)<2, return; end
    p1 = pts(1,:);
    p2 = pts(2,:);
    plot(app.UIAxes, [p1(1), p2(1)], [p1(2), p2(2)], line, 'LineWidth', lwid);

end


end
