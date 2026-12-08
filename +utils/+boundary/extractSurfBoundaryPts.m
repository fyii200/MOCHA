% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Extract anterior and posterior boundary points from a binary mask
function [upPts, lwPts] = extractSurfBoundaryPts(mask, smoothWindow, varargin)

    p = inputParser;
    addRequired(p, 'mask');
    addRequired(p, 'smoothWindow')
    addParameter(p, 'searchCols', [])
    parse(p, mask, smoothWindow, varargin{:});
    opt = p.Results;

    % Only run if there are enough foreground pixels
    if sum(any(mask, 1)) < 5
        upPts = [];
        lwPts = [];
        return
    end

    % Start extracting
    if ~isempty(opt.searchCols)
        cols = opt.searchCols;
    else
        cols = find(any(mask, 1));
    end
    upY = nan(size(cols));
    lwY = nan(size(cols));
    for i = 1:length(cols)
        tmp = find(mask(:, cols(i)));
        if ~isempty(tmp)
            upY(i) = min(tmp);
            lwY(i) = max(tmp);
        end
    end

    % Fills missing values using local median and then smooth boundaries
    if ~isempty(smoothWindow)
        upY = fillmissing(upY, 'movmedian', smoothWindow);
        upY = smooth(upY, smoothWindow);
        lwY = fillmissing(lwY, 'movmedian', smoothWindow);
        lwY = smooth(lwY, smoothWindow);
    end

    cols = double(cols(:));
    upY = double(upY(:));
    lwY = double(lwY(:));  

    upPts = [cols, upY];
    lwPts = [cols, lwY];

end
