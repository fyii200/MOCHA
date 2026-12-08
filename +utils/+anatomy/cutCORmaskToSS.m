% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Restrict corneal borders to the scleral spurs
function [cutCORmask] = cutCORmaskToSS(CORmask, leftSS, rightSS, varargin)

    p = inputParser;
    addRequired(p, 'CORmask');
    addRequired(p, 'leftSS')
    addRequired(p, 'rightSS')
    addParameter(p, 'CORupPtNormalToLeftSS', [])
    addParameter(p, 'CORupPtNormalToRightSS', [])
    parse(p, CORmask, leftSS, rightSS, varargin{:});
    opt = p.Results;

    p1 = leftSS;

    % Restrict to normal point x if provided; otherwise to scleral spur x
    if ~isempty(opt.CORupPtNormalToLeftSS)
        x2 = opt.CORupPtNormalToLeftSS(1);
    else
        x2 = leftSS(1);
    end

    p2 = [x2, 0];

    if ~isempty(opt.CORupPtNormalToRightSS)
        x3 = opt.CORupPtNormalToRightSS(1);
    else
        x3 = rightSS(1);
    end

    p3 = [x3, 0];
    p4 = rightSS;
    
    polyX = [p1(1), p2(1), p3(1), p4(1)];
    polyY = [p1(2), p2(2), p3(2), p4(2)];

    maskBetweenNormals = poly2mask(polyX, polyY, size(CORmask,1), size(CORmask,2));

    % Clip
    cutCORmask = CORmask & maskBetweenNormals;

end