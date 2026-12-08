% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Load trained deep learning models
function [corneaIrisSegmenter, CMencoder, SSlocaliser] = loadModels(progressDlg)

    % Check if models were previously cached locally 
    matFile = fullfile(fileparts(mfilename('fullpath')), 'cachedModels.mat');
    if isfile(matFile)
        S = load(matFile, 'corneaIrisSegmenter', 'CMencoder', 'SSlocaliser');
        corneaIrisSegmenter = S.corneaIrisSegmenter;
        CMencoder = S.CMencoder;
        SSlocaliser = S.SSlocaliser;
        return
    end

    % Import from ONNX (slow) if models were not previously cached
    if nargin >= 1 && isvalid(progressDlg)
        progressDlg.Value = 0.25;
        progressDlg.Message = "Importing corneoscleral + iris segmenter...";
        drawnow;
    end
    corneaIrisSegmenter = importNetworkFromONNX(fullfile('weights', 'corneaIrisSegmenter.onnx'));

    if nargin >= 1 && isvalid(progressDlg)
        progressDlg.Value = 0.50;
        progressDlg.Message = "Importing ciliary muscle segmenter...";
        drawnow;
    end
    CMencoder = importNetworkFromONNX(fullfile('weights', 'CMencoder.onnx'));

    if nargin >= 1 && isvalid(progressDlg)
        progressDlg.Value = 0.75;
        progressDlg.Message = "Importing scleral spur localiser...";
        drawnow;
    end
    SSlocaliser = importNetworkFromONNX(fullfile('weights', 'SSlocaliser.onnx'));
    
    if nargin >= 1 && isvalid(progressDlg)
        progressDlg.Value = 1.0;
        progressDlg.Message = "Caching all models for future use...";
        drawnow;
    end
    save(matFile, 'corneaIrisSegmenter', 'CMencoder', 'SSlocaliser', '-v7.3');
    
end




