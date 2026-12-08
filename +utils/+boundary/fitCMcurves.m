% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Fit quadratic function to upper and lower ciliary muscle boundary points
% Anterior curve passes through scleral spur (SS) and posterior visible limit (PVL)
% Posterior curve passes through PVL
function [CMupPts, CMlwPts] = fitCMcurves(CMupPts, CMlwPts, SS, PVL)

    if isempty(CMupPts) || isempty(CMlwPts)
        CMupPts = [];
        CMlwPts = [];
        return
    end
    
    % try
        
        % Create x range from SS to PVL
        yDiff = abs(CMupPts(:,2) - CMlwPts(:,2));
        [~, idx] = max(yDiff);
        lwFitPts = CMlwPts;
        if PVL(1) > SS(1) % left SS laterality
            SStoPVLx = SS(1):PVL(1);
            if length(idx:length(CMlwPts)) > 3, lwFitPts = CMlwPts(idx:end, :); end
        else
            SStoPVLx = PVL(1):SS(1);
            SStoPVLx = flip(SStoPVLx);
            if length(1:idx) > 3, lwFitPts = CMlwPts(1:idx, :); end
        end

        % Anterior curve
        X = CMupPts(:, 1);
        Y = CMupPts(:, 2);
        M = [X.^2, X, ones(size(X))];
        aeq = [SS(1)^2, SS(1), 1; PVL(1)^2, PVL(1), 1];
        beq = [SS(2); PVL(2)];
        p = lsqlin(M, Y, [], [], aeq, beq);
        yq = polyval(p, SStoPVLx);
        CMupPts = [SStoPVLx; yq]';

        % Posterior curve
        X = lwFitPts(:,1);
        Y = lwFitPts(:,2);
        M = [X.^2, X, ones(size(X))];
        aeq = [PVL(1)^2, PVL(1), 1];
        beq = [PVL(2)];
        p = lsqlin(M, Y, [], [], aeq, beq);
        yq = polyval(p, SStoPVLx);
        CMlwPts = [SStoPVLx; yq]';

    % catch
    % 
    %     CMupPts = [];
    %     CMlwPts = [];
    % 
    % end

end
