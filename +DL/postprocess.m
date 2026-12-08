% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Postprocess segmentation masks
function [outMask] = postprocess(img, mask, varargin)

    p = inputParser;
    addRequired(p, 'img');
    addRequired(p, 'mask');
    addParameter(p, 'maxCC', []);
    parse(p, img, mask, varargin{:});
    opt = p.Results;
    mask = logical(mask);
    
    % Keep top nKeep connected components
    if ~isempty(opt.maxCC)
        
        % Find connected components
        cc = bwconncomp(mask);
        if cc.NumObjects == 0
            outMask = false(size(mask));
            return
        end

        % Sort by area (descending)
        areas = cellfun(@numel, cc.PixelIdxList);
        [~, sortIdx] = sort(areas, 'descend');

        keepIdx = sortIdx(1:min(opt.maxCC, numel(sortIdx)));
        keepPixels = vertcat(cc.PixelIdxList{keepIdx});
        mask = false(size(mask));
        mask(keepPixels) = true;

    end
    
    % Morphological closing and flood fill to close small gaps
    mask = imclose(mask,strel('disk', 5));
    outMask = imfill(mask,'holes');

end



