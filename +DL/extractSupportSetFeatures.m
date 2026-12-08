% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Compute prototypes from support images + masks
% Based on Yang et al. (2020): https://github.com/Yang-Bob/PMMs/tree/master
function prototypes = extractSupportSetFeatures(CMencoder, nClusters)

    % Support set path
    if isdeployed
        candidates = dir(fullfile(ctfroot, '**', 'CMsupportSet'));
        if isempty(candidates), error('Could not locate ciliary muscle support set under %s', ctfroot); end
        base = fullfile(candidates(1).folder, candidates(1).name);
    else
        base = fullfile('CMsupportSet');
    end
    
    supportImgDir  = fullfile(base, 'images');
    supportMaskDir = fullfile(base, 'masks');
    files = dir(fullfile(supportImgDir, '*.png'));
    files = files(~startsWith({files.name}, '._'));
    
    numImages = numel(files);
    BGflat = cell(numImages, 1);
    CMflat = cell(numImages, 1);
    
    for k = 1:numel(files)
        
        name = files(k).name;
        img = imread(fullfile(supportImgDir, name));
        mask = single(imread(fullfile(supportMaskDir, name)) > 0);
        
        % Preprocess
        mask = imresize(mask,[256 256],'nearest');
        img = imresize(img, [256 256], 'bilinear');
        img = single(img) / max(single(img), [], 'all');
        img = (img - 0.1412) / 0.1482;
        
        % Extract features from the current support image (2nd to 5th encoder stages)
        [~, f2, f3, f4, f5, ~] = forward(CMencoder, dlarray(single(img),'SSCB'));
        supportFeatures = {f2, f3, f4, f5}; % each feature map: [H, W, C, B]
        
        % Resize feature maps to a common resolution
        targetSize = size(extractdata(supportFeatures{1}),1:2);
        numLayers = numel(supportFeatures);
        resizedSupportFeatures = cell(1,numLayers);
        
        for i = 1:numLayers
            temp = extractdata(supportFeatures{i}); % dlarray -> standard array
            if ndims(temp) == 3
                temp = reshape(temp, size(temp,1), size(temp,2), size(temp,3), 1);
            end
            resizedSupportFeatures{i} = imresize(temp, targetSize, 'bilinear');
        end
        
        % Concatenate feature maps along C [H, W, C]
        fusedSupportFeatures = cat(3, resizedSupportFeatures{:});
        C = size(fusedSupportFeatures, 3);
        mask = imresize(mask, targetSize, 'nearest'); % [H, W] target size (same as feature maps)
        
        % Flatten
        flatMask = reshape(mask, [], 1); % [H, W] -> [H*W, 1]
        flatFeatures = reshape(fusedSupportFeatures, [], C); % [H, W, C] -> [H*W, 1]
        CMflat{k} = flatFeatures .* flatMask;
        BGflat{k} = flatFeatures .* (1 - flatMask);

    end

    % Pool all flattened masked features
    CMflat = cat(1, CMflat{:});
    BGflat = cat(1, BGflat{:});
    
    % Get prototypes [nClusters, C]
    CMprotos = EM(CMflat, nClusters, 10);
    BGprotos = EM(BGflat,  nClusters, 10);
    prototypes = {BGprotos, CMprotos};

end




% ----------------- Local helper function ----------------- %

% HELPER 1: Expectation-maximisation algorithm
function proto = EM(spportFeatures, nClusters, nIter)
    
    % Initialisation using values drawn randomly from Gaussian dist
    [~, C] = size(spportFeatures);
    proto = sqrt(2/nClusters) * randn(nClusters, C, 'single'); 
    proto = proto ./ vecnorm(proto, 2, 2);
    
    for iter = 1:nIter
        
        % E step
        kappa = 20;
        z = kappa * (spportFeatures * proto');  
        z = softmax(z')'; % [H*W, nClusters]
        
        % M step
        zNorm = z ./ (1e-6 + sum(z,1));            
        proto = (zNorm' * spportFeatures); 
        proto = proto ./ (1e-6 + vecnorm(proto, 2, 2)); % [nClusters, C]

    end
    
end

