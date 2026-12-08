% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Corneoscleral and iris segmentation (ASnet)
function [outputs] = segment(img, corneaIrisSegmenter)
   
    % Resize to 256 x 256 and normalise based on training dataset's mean and std
    img = single(img);
    resizedImg = imresize(img, [256 256], 'bilinear', 'AntiAliasing', false);
    resizedImg = (resizedImg - 0.1412) / 0.1482; 
    if canUseGPU, resizedImg = gpuArray(resizedImg); end % move input image to GPU if available
    
    % Convert from 2D array to [H,W,1,1]
    resizedImg = dlarray(resizedImg, 'SSCB');
    
    % Logit mask [H, W, 3] where channel 2=sclera/cornea and 3=iris
    logits = predict(corneaIrisSegmenter, resizedImg);
    
    % Convert back to 2D array
    logits = extractdata(logits);
    
    % Binarised sclera/cornea and iris
    [~, mask] = max(logits, [], 3);
    corneaMask = mask == 2;
    irisMask = mask == 3;
    
    % Resize masks to match the original image size
    corneaMask = imresize(corneaMask, size(img), 'nearest');
    irisMask = imresize(irisMask, size(img), 'nearest');
    
    outputs = {corneaMask, irisMask};

end
