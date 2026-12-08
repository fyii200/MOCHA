% Author : Fabian Yii 
% Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com
% MATLAB : R2026a
% ------------------------------------------------------------------------------------------
% Read image and extract relevant metadata if available
function [imgSlice] = imgReader(app, fileIdx, sliceIdx, warning)
   
    % Extract current B-scan
    app.filePath = app.filePaths(fileIdx);
    
    % Check image file extension
    isDicom = endsWith(app.filePath, {'.dcm', 'ex.dcm'}, 'IgnoreCase', true);
    missingPixelScaling = false;

    % Extract metadata if DICOM
    if isDicom
       
       app.image = double(dicomread(char(app.filePath)));

       if isempty(app.image)
           imgSlice = [];
           return;
       end

       info = dicominfo(char(app.filePath), 'UseDictionaryVR', true);
       
       % pixel spacing
       if isfield(info, 'PixelSpacing') && ~isempty(info.PixelSpacing)

           imageSpacing = info.PixelSpacing;
           app.mmPerPxHeight = imageSpacing(1); 
           app.mmPerPxWidth = imageSpacing(2);  

       elseif isfield(info, 'SharedFunctionalGroupsSequence') 

           try isstruct(info.SharedFunctionalGroupsSequence);
               imageSpacing = info.SharedFunctionalGroupsSequence.Item_1.PixelMeasuresSequence.Item_1.PixelSpacing;
               app.mmPerPxHeight = imageSpacing(1);
               app.mmPerPxWidth = imageSpacing(2);
           catch
               missingPixelScaling = true;
           end

       else

           missingPixelScaling = true;

       end

    % PNG or JPG
    else

        app.image = double(imread(char(app.filePath)));

        if isempty(app.image)
            imgSlice = [];
            return;
        end

        missingPixelScaling = true;

    end

    % Display missing pixel spacing info warning
    if missingPixelScaling

        app.mmPerPxHeight = 1; app.mmPerPxWidth = 1; app.pxMode = true;

        if warning
            if ~ispref('MOCHA','suppressMissingPixelSpacing') || ~getpref('MOCHA','suppressMissingPixelSpacing')
                uialert(app.UIFigure, 'Pixel spacing information is unavailable for the current image. Measurements will be performed in pixel space instead of physical units. This message will only be shown once per session.', 'Missing Pixel Spacing Info');
                setpref('MOCHA','suppressMissingPixelSpacing', true);
            end
        end

    else

        app.pxMode = false;

    end

    % Master scale factor for resizing the image to square pixels (in preprocess.m)
    app.resizeScale = app.mmPerPxHeight / app.mmPerPxWidth;
    
    % Set slice spinner maximum value to number of slices 
    maxSlice = size(app.image, 3); if length(size(app.image)) == 2, maxSlice = 1; end
    app.SliceSpinner.Limits = [1, maxSlice];
    imgSlice = app.image(:, :, sliceIdx);
    
end