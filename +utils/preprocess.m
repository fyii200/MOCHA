% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Image preprocessing
function [outVis, out, boundingBox, imgHeight, imgWidth] = preprocess(app, img)

    % Ensure B-scan is grayscale
    if size(img,3) == 3, img = rgb2gray(img); end
    img = im2double(img);

    % Resize image to get square pixels
    resizedH = round(size(img,1)*app.resizeScale);
    img = imresize(img, [resizedH, size(img, 2)], 'bicubic');
    app.mmPerPxHeight = app.mmPerPxWidth;

    % Scale to 0-1 
    img = img/max(img, [], 'all');

    % contrast enhancement to aid visualisation (exclude from DL preprocessing)
    imgVis = imadjust(img, stretchlim(img));

    % Rotation
    if app.rotAngle ~= 0 
        img = rot90(img, app.rotAngle/90);
        imgVis = rot90(imgVis, app.rotAngle/90);
    end

    % If manual crop option is selected
    if strcmp(app.CropButtonGroup.SelectedObject.Text, 'Manual crop')

        try

            title(app.UIAxes, 'CLICK AND DRAG TO DRAW A CROP BOX, THEN DOUBLE CLICK TO CONFIRM', 'FontSize', 15, 'Color', 'w');
            [out, boundingBox] = imcrop(img);
            title(app.UIAxes, '');
            if ~isempty(boundingBox) && isnumeric(boundingBox) && all(isfinite(boundingBox))
                outVis = imcrop(imgVis, boundingBox);
            end

        catch

            abortErrorStr = 'User aborted manual crop - please click restart to continue';
            uialert(app.UIFigure, abortErrorStr, 'Abort Error', 'Modal', true);

        end

    % If automated crop
    elseif strcmp(app.CropButtonGroup.SelectedObject.Text, 'Auto crop')
        
        BW = false(size(imgVis));
        
        mmLength = 1;
        pxLength = round(mmLength/app.mmPerPxWidth); 
        for deg = -25:25:25
            opened  = imopen(imgVis, strel('line', pxLength, deg));
            BW = BW | imfill(imbinarize(opened), 'holes');
        end

        % Bounding box
        if sum(BW, 'all') > 0
            
            [rows, cols] = find(BW);
            top = min(rows);
            bottom = max(rows);
            left = min(cols);
            right = max(cols);
            rawW = right - left + 1;
            rawH = bottom - top + 1;
            rawBox = [left, top, rawW, rawH]; % [xmin, ymin, width, height]

            % Add padding (pixels). Use a fraction of the max dimension for robustness
            padPixels = round(0.05 * max(rawBox(3), rawBox(4))); % 5% padding

            % Ensure a minimum padding of 10 pixels
            padPixels = max(padPixels, 10);

            % Create padded box centred on rawBox midpoint
            centreX = rawBox(1) + rawBox(3)/2;
            centreY = rawBox(2) + rawBox(4)/2;
            paddedW = rawBox(3) + 2*padPixels;
            paddedH = rawBox(4) + 2*padPixels;
            x1 = round(centreX - paddedW/2);
            y1 = round(centreY - paddedH/2);
            w  = round(paddedW);
            h  = round(paddedH);

            % Clip to image boundaries
            [imgH, imgW] = size(img);
            x1 = max(1, x1);
            y1 = max(1, y1);
            if x1 + w - 1 > imgW
                w = imgW - x1 + 1;
            end
            if y1 + h - 1 > imgH
                h = imgH - y1 + 1;
            end
            boundingBox = [x1, y1, w, h];

            % Crop
            out = imcrop(img, boundingBox);
            outVis = imcrop(imgVis, boundingBox);

        % Skip cropping if automated pipeline failed
        else

            out = img;
            outVis = imgVis;
            boundingBox = [1,1,size(out,2),size(out,1)];

        end

    % No cropping
    else

        out = img;
        outVis = imgVis;
        boundingBox = [1,1,size(out,2),size(out,1)];

    end
    
    [imgHeight, imgWidth] = size(outVis);
    
end