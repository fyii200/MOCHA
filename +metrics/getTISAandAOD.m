% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute trabecular-iris space area (TISA) and angle opening distance (AOD)
function getTISAandAOD(app)

    % Primary mode
    if ~app.CMmodeCheckBox.Value

        % Left
        [app.leftAOD, app.leftTISA, app.leftTISAmask, app.TISAupThkPtsLeft, app.TISAlwThkPtsLeft] = ...
            compute(app.corrCORlwPts, app.corrLeftIrisUpPts, 1);

        % Right
        [app.rightAOD, app.rightTISA, app.rightTISAmask, app.TISAupThkPtsRight, app.TISAlwThkPtsRight] = ...
            compute(sortrows(app.corrCORlwPts,1,'descend'), sortrows(app.corrRightIrisUpPts,1,'descend'), 1);
                
    % Ancillary mode
    else
       
        app.TISAmaxMM = app.CORlwArcLength*0.75;
        [app.AOD, app.TISA, app.TISAmask, app.TISAupThkPts, app.TISAlwThkPts] = compute(app.corrCORlwPts, app.corrIrisUpPts, app.TISAmaxMM);
        app.AngleRefSpinner.Limits = [0.01, min(1, round(app.TISAmaxMM,1))];

    end

    % ----------------- Nested helper ----------------- %
    function [AOD, TISA, TISAmask, upThkPtsOut, lwThkPtsOut] = compute(upPts, lwPts, maxMMlimit)
        
        try

            diffs = diff(upPts,1,1) .* [app.mmPerPxWidth, app.mmPerPxHeight];
            cumLengths = cumsum(sqrt(sum(diffs.^2, 2))); 

            if ~app.pxMode
                mmVec = 0:app.AngleRefSpinner.Value:maxMMlimit;
            else
                arcLength = cumLengths(end);
                target = round(arcLength*app.AngleRefSpinner.Value);
                mmVec = 0:target:round(arcLength);
            end

            upThkInd = arrayfun(@(mm) find(abs(cumLengths - mm) == min(abs(cumLengths - mm)), 1, 'first') + 1, mmVec);

            if ~app.pxMode
                queryWindow = clip(round(0.25/app.mmPerPxWidth), 10, 50);
            else
                queryWindow = round(upThkInd(2)*0.1);
            end

            [thks, upThkPts, lwThkPts] = metrics.getThks(app, upThkInd, upPts, lwPts, queryWindow);

            % AOD
            upThkPtsOut = upThkPts(1:2, :);
            lwThkPtsOut = lwThkPts(1:2, :); 
            AOD = thks(2);

            % TISA
            [~, CORlwStart] = min(abs(upPts(:,1) - upThkPts(1,1)));
            [~, CORlwEnd] = min(abs(upPts(:,1) - upThkPts(2,1)));
            [~, TISAlwStart] = min(abs(lwPts(:,1) - lwThkPts(1,1)));
            [~, TISAlwEnd] = min(abs(lwPts(:,1) - lwThkPts(2,1)));
            TISAcorrectedX = [upPts(CORlwStart:CORlwEnd, 1); flip(lwPts(TISAlwStart:TISAlwEnd, 1))];
            TISAcorrectedY = [upPts(CORlwStart:CORlwEnd, 2); flip(lwPts(TISAlwStart:TISAlwEnd, 2))];
            TISAmask = poly2mask(TISAcorrectedX, TISAcorrectedY, app.imgHeight, app.imgWidth);
            TISA = sum(TISAmask, 'all') * (app.mmPerPxWidth * app.mmPerPxHeight);

        catch

            AOD = NaN; TISA = NaN; TISAmask = []; upThkPtsOut = []; lwThkPtsOut = [];

        end

    end

end



