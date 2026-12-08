% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Few-shot ciliary muscle segmentation
% Based on Yang et al. (2020): https://github.com/Yang-Bob/PMMs/tree/master
function [CMmask] = fewShotSegmentCM(CMencoder, prototypes, img, nClusters, thres)
    
    oriImg = img;
    [oriH, oriW] = size(oriImg, 1:2);
    
    % Unpack prototypes
    BGprotos = prototypes{1};
    CMprotos = prototypes{2};
    allProtos = cat(1, BGprotos, CMprotos);
    
    % Resize image to 256 x 256 and normalise based on training dataset's mean and std 
    img = imresize(oriImg,[256 256],'bilinear');
    img = (img - 0.1412) / 0.1482;
    
    % Extract features using the 2nd to 5th encoder stages
    [~, f2, f3, f4, f5, ~] = forward(CMencoder, dlarray(single(img), 'SSCB'));
    features = {f2, f3, f4, f5}; % each feature map: [H, W, C, B=1] 
    
    % Resize feature maps to a common resolution
    targetSize = size(features{1},1:2);
    features{1} = extractdata(features{1});
    for i = 2:numel(features)
        x = extractdata(features{i});
        features{i} = imresize(x, targetSize, 'bilinear');
    end
    
    % Concatenate feature maps along C [H, W, C]
    fusedFeatures = cat(3, features{:});
    [H, W, C] = size(fusedFeatures); 
    
    % Flatten features [H, W, C] -> [H*W, C]
    flatFeatures = reshape(fusedFeatures, [], C);
    
    % Cosine similarity and probability map
    sim = flatFeatures * allProtos'; % [H*W, C] * [C, nClusters*2] -> [H*W, nClusters*2]
    probs = softmax(sim')';
    probsCM = sum(probs(:, nClusters+1:end), 2); 
    probsCM = reshape(probsCM, H, W);
    probsCM = imresize(probsCM, [oriH, oriW], 'bilinear');

    CMmask = probsCM > thres;
    CMmask = DL.postprocess(img, CMmask, 'maxCC', 1);

end
