% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Localise scleral spur based on an initial estimate of its coordinates
function [SScoords] = locateSS(img, cropSize, initialSS, SSlocaliser)
   
    % 400 x 400 pixels crop centred on initialSS with padding if necessary
    img = (img - 0.0763 ) / 0.1286;
    [h,w] = size(img);
    initialX = initialSS(1);
    initialY = initialSS(2);
    crop = zeros(cropSize, cropSize, 'like', img);
    horLimLeft = round(initialX - cropSize/2); % left limit of crop
    x1 = max(horLimLeft, 1);
    verLimTop = round(initialY - cropSize/2); % top limit of crop
    y1 = max(verLimTop, 1);
    horLimRight = horLimLeft + cropSize - 1; % right limit of crop
    x2 = min(w, horLimRight);
    verLimBottom = verLimTop + cropSize - 1; % bottom limit of crop
    y2 = min(h, verLimBottom);

    % Corresponding coordinates in cropped image
    dx1 = max(1, x1 - horLimLeft);
    dy1 = max(1, y1 - verLimTop);
    dx2 = dx1 + (x2 - x1);
    dy2 = dy1 + (y2 - y1);

    % Copy available image region
    if x2 > x1 && y2 > y1
        crop(dy1:dy2, dx1:dx2) = img(y1:y2, x1:x2);
    end

    % Preprocess and move to GPU if available
    crop = single(crop);
    if canUseGPU, crop = gpuArray(crop); end 
    crop = dlarray(crop, 'SSCB'); % [H,W,1,1]
    
    % Predict coordinates
    croppedPred = predict(SSlocaliser, crop); % 0-1 relative position
    croppedPred = double(extractdata(croppedPred));
    croppedPred = croppedPred*cropSize; % Cartesian
    croppedInitialX = cropSize/2; 
    croppedInitialY = cropSize/2;
    predX = initialX - (croppedInitialX - croppedPred(1));
    predY = initialY - (croppedInitialY - croppedPred(2));
    SScoords = [predX, predY];

end