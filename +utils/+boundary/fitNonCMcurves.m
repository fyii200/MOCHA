% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Fit polynomial of a given degree to non-ciliary muscle boundary points
function outCurvePts = fitNonCMcurves(pts, degree, varargin)

    p = inputParser;
    addRequired(p, 'pts');
    addRequired(p, 'degree');
    addParameter(p, 'smoothWindow', []);
    addParameter(p, 'pts2', []);
    addParameter(p, 'Xquery', []);
    addParameter(p, 'SSpts', []);
    parse(p, pts, degree, varargin{:});
    opt = p.Results;

    try
        
        % Set Xquery to the range of pts if not provided
        if isempty(opt.Xquery)
            Xquery = min(pts(:,1)):max(pts(:,1));
        else
            Xquery = opt.Xquery;
        end

        % Restrict pts to Xquery
        if ~isempty(opt.pts2)

            xRounded = round(pts(:,1));
            keep = ismember(xRounded, Xquery);
            pts = pts(keep,:);

            if isempty(pts) && ~isempty(opt.pts2)
                outCurvePts = opt.pts2; 
                return
            end
 
        end

        % Merge with alternative curve if provided (interpolate y2 onto x1)
        x = pts(:,1);
        y = pts(:,2);
        if ~isempty(opt.pts2)
            y2r = interp1(opt.pts2(:,1), opt.pts2(:,2), x, 'linear', NaN);
            y = median([y, y2r], 2, 'omitnan');
        end

        % Fill missing values if smoothWindow is provided
        if ~isempty(opt.smoothWindow)
            y = fillmissing(y, 'movmedian', opt.smoothWindow);
        else
            valid = isfinite(y);
            x = x(valid);
            y = y(valid);
        end

        % Check if there are enough finite points to fit
        finCount = sum(isfinite(y));
        if finCount > degree

            if isempty(opt.SSpts)

                p = polyfit(x, y, degree);
                yq = round(polyval(p, Xquery));
                outCurvePts = [Xquery(:), yq(:)];

            else

                M = [x.^2, x, ones(size(x))];
                aeq = [opt.SSpts(1)^2, opt.SSpts(1), 1; opt.SSpts(3)^2, opt.SSpts(3), 1];
                beq = [opt.SSpts(2); opt.SSpts(4)];
                p = lsqlin(M, y, [], [], aeq, beq);
                yq = polyval(p, Xquery);
                outCurvePts = [Xquery(:), yq(:)];

            end

        elseif ~isempty(opt.pts2)

            outCurvePts = opt.pts2;

        else

            outCurvePts = [];
        
        end

    catch

        outCurvePts = [];

    end

end
